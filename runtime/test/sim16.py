#!/usr/bin/env python3
"""Test only, never for a release: make a Silver Wine build tell programs it runs on a smaller Mac.

  sim16.py apply  <Wine source dir> <DXMT source dir>
  sim16.py revert <Wine source dir> <DXMT source dir>

apply keeps each file it changes next to it as <file>.sim16-orig; revert puts those back.
The DXMT source must already have silver-dxmt-vram v1 (runtime/build-wine.sh dxmt-edits).

What the changed build reads from the environment (unset or 0: the real value):
  WINE_SILVER_TEST_RAM_MB    ntdll: the RAM size Windows programs are told, in MB (the free memory
                             they are told is the real one, at most that size)
  WINE_SILVER_TEST_METAL_MB  DXMT dxgi: Metal's recommendedMaxWorkingSetSize, in MB
  WINE_SILVER_TEST_VRAM_OLD  DXMT dxgi: 1 = report graphics memory as DXMT 0.80 does without
                             silver-dxmt-vram (video memory = half the recommended size, local and
                             non-local budget = the recommended size each)
Every process says once on stderr what it was told ("silver-sim16: ...").
The memory that is really free is not changed by this: hold the difference with sp-memhog.
"""
import os
import sys

MARK = 'silver-sim16'

NTDLL_VIRTUAL = ('dlls/ntdll/unix/virtual.c', [
    ('''    if (!sysctlbyname( "hw.memsize", &memsize, &len, NULL, 0 ))
        info->MmHighestPhysicalPage = max(1, memsize / page_size);
''', '''    {   /* silver-sim16 (test only) */
        const char *silver_sim = getenv( "WINE_SILVER_TEST_RAM_MB" );
        if (silver_sim && atoi( silver_sim ) > 0)
            info->MmHighestPhysicalPage = max(1, ((ULONG64)atoi( silver_sim ) << 20) / page_size);
    }
''', 'after'),
])

NTDLL_SYSTEM = ('dlls/ntdll/unix/system.c', [
    ('''    /* Titan Quest refuses to run if TotalPageFile <= TotalPhys */
''', '''    {   /* silver-sim16 (test only) */
        const char *silver_sim = getenv( "WINE_SILVER_TEST_RAM_MB" );
        if (silver_sim && atoi( silver_sim ) > 0)
        {
            static int silver_said;
            totalram = (unsigned long long)atoi( silver_sim ) << 20;
            if (freeram > totalram) freeram = totalram;
            if (!silver_said++)
                fprintf( stderr, "silver-sim16: ntdll reports %llu MB of RAM, %llu MB of it free\\n",
                         totalram >> 20, freeram >> 20 );
        }
    }
''', 'before'),
])

DXGI_ADAPTER = ('src/dxgi/dxgi_adapter.cpp', [
    ('''static uint64_t SilverUnifiedMemoryCap(WMT::Device device) {
''', '''/* silver-sim16 (test only): another Mac's numbers from the environment */
static uint64_t SilverTestMB(const char *name) {
  char text[32];
  DWORD n = GetEnvironmentVariableA(name, text, sizeof(text));
  uint64_t value = 0;
  if (n >= sizeof(text))
    return 0;
  for (DWORD i = 0; i < n && text[i] >= '0' && text[i] <= '9'; i++)
    value = value * 10 + (text[i] - '0');
  return value;
}

static bool SilverTestOld() {
  static const bool old = SilverTestMB("WINE_SILVER_TEST_VRAM_OLD") != 0;
  return old;
}

static uint64_t SilverTestRecommended(WMT::Device device) {
  static const uint64_t fake = [&]() -> uint64_t {
    uint64_t mb = SilverTestMB("WINE_SILVER_TEST_METAL_MB");
    uint64_t recommended = mb ? mb << 20 : device.recommendedMaxWorkingSetSize();
    if (SilverTestOld())
      WARN("silver-sim16: DXMT reports as without silver-dxmt-vram: video memory ", recommended >> 21,
           " MB, local and non-local budget ", recommended >> 20, " MB each (Metal's size given: ", mb, " MB)");
    else if (mb)
      WARN("silver-sim16: DXMT takes ", mb, " MB for Metal's recommended size");
    return mb << 20;
  }();
  return fake ? fake : device.recommendedMaxWorkingSetSize();
}

''', 'before'),
    ('''    uint64_t recommended = device.recommendedMaxWorkingSetSize();
''', '''    uint64_t recommended = SilverTestRecommended(device); /* silver-sim16 */
''', 'replace'),
    ('''      pDesc->DedicatedVideoMemory = SilverUnifiedMemoryCap(device_); /* silver-dxmt-vram v1 */
''', '''      pDesc->DedicatedVideoMemory = SilverTestOld() ? SilverTestRecommended(device_) / 2 /* silver-sim16 */
                                                    : SilverUnifiedMemoryCap(device_);
''', 'replace'),
    ('''    if (device_.hasUnifiedMemory()) {
      /* silver-dxmt-vram v1: unified memory has no second pool''', '''    if (device_.hasUnifiedMemory() && !SilverTestOld()) { /* silver-sim16 */
      /* silver-dxmt-vram v1: unified memory has no second pool''', 'replace'),
    ('''      pVideoMemoryInfo->Budget = device_.recommendedMaxWorkingSetSize();
''', '''      pVideoMemoryInfo->Budget = SilverTestRecommended(device_); /* silver-sim16 */
''', 'replace'),
])


def targets(wine, dxmt):
    return [(os.path.join(wine, NTDLL_VIRTUAL[0]), NTDLL_VIRTUAL[1]),
            (os.path.join(wine, NTDLL_SYSTEM[0]), NTDLL_SYSTEM[1]),
            (os.path.join(dxmt, DXGI_ADAPTER[0]), DXGI_ADAPTER[1])]


def apply(wine, dxmt):
    new = []
    for path, edits in targets(wine, dxmt):
        with open(path, encoding='utf-8') as f:
            text = f.read()
        if MARK in text or os.path.exists(path + '.sim16-orig'):
            sys.exit('ERROR: %s is already changed (run revert first)' % path)
        for old, add, how in edits:
            if text.count(old) != 1:
                sys.exit('ERROR: %s is not as this test expects it (%s); nothing changed'
                         % (path, old.splitlines()[0].strip()))
            text = text.replace(old, add if how == 'replace' else old + add if how == 'after' else add + old)
        new.append((path, text))
    for path, text in new:
        os.rename(path, path + '.sim16-orig')
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text)
        print('changed ' + path)


def revert(wine, dxmt):
    for path, _ in targets(wine, dxmt):
        if os.path.exists(path + '.sim16-orig'):
            os.replace(path + '.sim16-orig', path)
            os.utime(path)   # newer than the objects built from the changed file, so make builds it again
            print('put back ' + path)
        else:
            with open(path, encoding='utf-8') as f:
                if MARK in f.read():
                    sys.exit('ERROR: %s is changed but its .sim16-orig is gone' % path)
            print('unchanged ' + path)


if len(sys.argv) != 4 or sys.argv[1] not in ('apply', 'revert'):
    sys.exit(__doc__)
(apply if sys.argv[1] == 'apply' else revert)(sys.argv[2], sys.argv[3])
