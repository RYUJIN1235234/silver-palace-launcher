#!/usr/bin/env python3
"""Test only, never for a release: count how a program polls DXMT's queries, and optionally let a
poll that finds a query not ready yet sleep a little instead of returning at once.

  dxmt-getdata.py apply  <DXMT source dir>
  dxmt-getdata.py revert <DXMT source dir>

apply keeps the changed file next to it as <file>.getdata-orig; revert puts it back.
Changes src/d3d11/d3d11_context_imm.cpp only (ID3D11DeviceContext::GetData of the immediate context).

What the changed build reads from the environment:
  WINE_SILVER_TEST_GETDATA_LOG=1      every 5 seconds one line on stderr ("silver-getdata: ..."):
                                      GetData calls per second by query type, how many of them found
                                      the query not ready (S_FALSE), how many of those flushed, and
                                      the share of the calls made by the busiest calling thread
  WINE_SILVER_TEST_GETDATA_SLEEP_US=N when an EVENT, TIMESTAMP or TIMESTAMP_DISJOINT query is not ready
                                      and the same thread already got "not ready" on its previous
                                      call, sleep N microseconds before returning (N 1..2000; unset
                                      or 0: never). A program that polls in a loop then sleeps
                                      instead of spinning; one that asks once is not slowed.
"""
import os
import sys

MARK = 'silver-getdata'
PATH = 'src/d3d11/d3d11_context_imm.cpp'

HELPERS = '''/* silver-getdata (test only): see runtime/test/dxmt-getdata.py in silver-palace-launcher */
namespace silver_getdata {
static uint64_t env_number(const char *name) {
  char text[16];
  DWORD n = GetEnvironmentVariableA(name, text, sizeof(text));
  uint64_t value = 0;
  if (n >= sizeof(text))
    return 0;
  for (DWORD i = 0; i < n && text[i] >= '0' && text[i] <= '9'; i++)
    value = value * 10 + (text[i] - '0');
  return value;
}
static bool log_on() {
  static const bool on = env_number("WINE_SILVER_TEST_GETDATA_LOG") != 0;
  return on;
}
static uint64_t sleep_us() {
  static const uint64_t us = [] {
    uint64_t v = env_number("WINE_SILVER_TEST_GETDATA_SLEEP_US");
    if (v > 2000)
      v = 2000;
    if (v)
      WARN("silver-getdata: a repeated poll of a query that is not ready sleeps ", v, " us");
    return v;
  }();
  return us;
}
/* [query type 0..7][0 calls, 1 not ready, 2 flushed] */
static std::atomic<uint64_t> counts[8][3];
static std::atomic<uint64_t> slept;
static std::atomic<uint64_t> window_start;
static std::atomic<uint32_t> top_thread;
static std::atomic<uint64_t> top_thread_calls, all_calls_in_window;
static thread_local uint32_t my_calls_in_window, my_window;
static thread_local bool previous_not_ready;

static void note(D3D11_QUERY type, bool not_ready, bool flushed) {
  if (!log_on())
    return;
  unsigned t = (unsigned)type < 8 ? (unsigned)type : 7;
  counts[t][0].fetch_add(1, std::memory_order_relaxed);
  if (not_ready)
    counts[t][1].fetch_add(1, std::memory_order_relaxed);
  if (flushed)
    counts[t][2].fetch_add(1, std::memory_order_relaxed);
  uint64_t now = GetTickCount64();
  uint64_t start = window_start.load(std::memory_order_relaxed);
  if (!start) {
    window_start.compare_exchange_strong(start, now);
    start = window_start.load(std::memory_order_relaxed);
  }
  uint32_t window = (uint32_t)(start / 1000);
  if (my_window != window) {
    my_window = window;
    my_calls_in_window = 0;
  }
  all_calls_in_window.fetch_add(1, std::memory_order_relaxed);
  if (++my_calls_in_window > top_thread_calls.load(std::memory_order_relaxed)) {
    top_thread_calls.store(my_calls_in_window, std::memory_order_relaxed);
    top_thread.store(GetCurrentThreadId(), std::memory_order_relaxed);
  }
  if (now - start < 5000 || !window_start.compare_exchange_strong(start, now))
    return;
  double secs = (now - start) / 1000.0;
  static const char *names[8] = {"event", "occlusion", "timestamp", "disjoint",
                                 "pipeline", "predicate", "stats", "other"};
  std::string line = "silver-getdata: per second";
  for (unsigned i = 0; i < 8; i++) {
    uint64_t c = counts[i][0].exchange(0), n = counts[i][1].exchange(0), f = counts[i][2].exchange(0);
    if (!c)
      continue;
    line += std::string(" | ") + names[i] + " " + std::to_string((uint64_t)(c / secs)) +
            " (not ready " + std::to_string((uint64_t)(n / secs)) + ", flushed " +
            std::to_string((uint64_t)(f / secs)) + ")";
  }
  uint64_t all = all_calls_in_window.exchange(0), top = top_thread_calls.exchange(0);
  line += " | busiest thread " + std::to_string(top_thread.load()) + " made " +
          std::to_string(all ? top * 100 / all : 0) + "% | slept " +
          std::to_string((uint64_t)(slept.exchange(0) / secs)) + "/s";
  WARN(line);
}

static void maybe_sleep(D3D11_QUERY type, bool not_ready) {
  bool repeat = not_ready && previous_not_ready;
  previous_not_ready = not_ready;
  if (!repeat || !sleep_us())
    return;
  if (type != D3D11_QUERY_EVENT && type != D3D11_QUERY_TIMESTAMP && type != D3D11_QUERY_TIMESTAMP_DISJOINT)
    return;
  LARGE_INTEGER interval;
  interval.QuadPart = -(LONGLONG)(sleep_us() * 10); /* relative, in 100 ns */
  typedef LONG(WINAPI * delay_fn)(BOOLEAN, LARGE_INTEGER *);
  static const delay_fn delay = (delay_fn)(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtDelayExecution");
  if (delay) {
    delay(FALSE, &interval);
    if (log_on())
      slept.fetch_add(1, std::memory_order_relaxed);
  }
}
} // namespace silver_getdata

'''

EDITS = [
    # the helpers, inside namespace dxmt
    ('''namespace dxmt {
''', HELPERS, 'after'),
    # count and maybe sleep, at the one return of a known query type
    ('''    if (hr == S_FALSE && (GetDataFlags & D3D11_ASYNC_GETDATA_DONOTFLUSH) == 0) {
      cmd_queue.CurrentFrameStatistics().event_stall++;
      Flush();
    }
    return hr;
  }
''', '''    bool silver_flush = hr == S_FALSE && (GetDataFlags & D3D11_ASYNC_GETDATA_DONOTFLUSH) == 0; /* silver-getdata */
    silver_getdata::note(desc.Query, hr == S_FALSE, silver_flush);
    if (hr == S_FALSE && (GetDataFlags & D3D11_ASYNC_GETDATA_DONOTFLUSH) == 0) {
      cmd_queue.CurrentFrameStatistics().event_stall++;
      Flush();
    }
    silver_getdata::maybe_sleep(desc.Query, hr == S_FALSE); /* silver-getdata */
    return hr;
  }
''', 'replace'),
]


def apply(root):
    path = os.path.join(root, PATH)
    with open(path, encoding='utf-8') as f:
        text = f.read()
    if MARK in text or os.path.exists(path + '.getdata-orig'):
        sys.exit('ERROR: %s is already changed (run revert first)' % path)
    for old, new, how in EDITS:
        if text.count(old) != 1:
            sys.exit('ERROR: %s is not as this test expects it (%s); nothing changed'
                     % (path, old.splitlines()[0].strip()))
        text = text.replace(old, new if how == 'replace' else old + new)
    if '#include <string>' not in text:
        text = '#include <string>\n#include <atomic>\n' + text
    os.rename(path, path + '.getdata-orig')
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)
    print('changed ' + path)


def revert(root):
    path = os.path.join(root, PATH)
    if os.path.exists(path + '.getdata-orig'):
        os.replace(path + '.getdata-orig', path)
        os.utime(path)   # newer than the object built from the changed file, so ninja builds it again
        print('put back ' + path)
    else:
        with open(path, encoding='utf-8') as f:
            if MARK in f.read():
                sys.exit('ERROR: %s is changed but its .getdata-orig is gone' % path)
        print('unchanged ' + path)


if len(sys.argv) != 3 or sys.argv[1] not in ('apply', 'revert'):
    sys.exit(__doc__)
(apply if sys.argv[1] == 'apply' else revert)(sys.argv[2])
