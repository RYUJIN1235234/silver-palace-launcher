/* spgpu.dylib: shows a different graphics card to some Windows programs only (setting launcher_gpu).
 *
 * The official launcher (and its installer) warns that the Mac is below the minimum spec, because the graphics card
 * D3DMetal names is not one it knows. D3DMetal takes the card it reports from D3DM_VENDOR_ID, D3DM_DEVICE_ID and
 * D3DM_DEVICE_DESCRIPTION. Setting those on the official launcher would leak them into the game: the game is started
 * by the launcher, and Wine hands every child its parent's environment. So silverctl loads this library into every
 * Wine process (DYLD_INSERT_LIBRARIES) with
 *   SILVER_LGPU_EXES  file names, separated by ':', that get the card (lower case, e.g. silverpalacelauncherglobal.exe)
 *   SILVER_LGPU_ENV   NAME=VALUE pairs, separated by ';', to set in those programs
 * and before Wine starts (so before it copies the environment into the Windows side) it does this:
 *   - in a listed program: remember each NAME's earlier value in SILVER_LGPU_OLD_<NAME> (once: a listed program
 *     started by another listed one keeps the first saved value), then set NAME=VALUE;
 *   - in every other program (the game, its helpers): put back each NAME as SILVER_LGPU_OLD_<NAME> says and drop the
 *     SILVER_LGPU_OLD_ names. So the game sees exactly what it would have seen without this setting.
 * Without both variables it changes nothing. One line goes to stderr for each program it changes.
 *
 *   clang -O2 -Wall -dynamiclib -arch x86_64 -arch arm64 -mmacosx-version-min=14.0 -o spgpu.dylib app/spgpu.c */
#include <crt_externs.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define OLD_PREFIX "SILVER_LGPU_OLD_"

/* Wine's command line is "<loader> <program> <args>". The program is the first word ending in .exe; it may be a
 * Windows path (C:\...\x.exe) or a Unix one, and a path with spaces is split into words, so take the part after the
 * last \ or /. Lower case. */
static int program_name(char *out, size_t size)
{
    char ***argvp = _NSGetArgv();
    int *argcp = _NSGetArgc();
    int i;

    if (!argvp || !argcp) return 0;
    for (i = 0; i < *argcp; i++)
    {
        const char *a = (*argvp)[i], *b, *p;
        size_t n, k;
        if (!a) continue;
        n = strlen(a);
        if (n < 4 || strcasecmp(a + n - 4, ".exe")) continue;
        for (b = p = a; *p; p++) if (*p == '\\' || *p == '/') b = p + 1;
        for (k = 0; b[k] && k + 1 < size; k++) out[k] = (char)tolower((unsigned char)b[k]);
        out[k] = 0;
        return k > 0;
    }
    return 0;
}

static int listed(const char *list, const char *name)
{
    size_t n = strlen(name);
    const char *p = list;

    while (*p)
    {
        const char *e = strchr(p, ':');
        size_t len = e ? (size_t)(e - p) : strlen(p);
        if (len == n && !strncasecmp(p, name, n)) return 1;
        if (!e) break;
        p = e + 1;
    }
    return 0;
}

__attribute__((constructor)) static void spgpu_init(void)
{
    const char *exes = getenv("SILVER_LGPU_EXES"), *env = getenv("SILVER_LGPU_ENV");
    char prog[256], *pairs, *pair, *save = NULL;
    int target, restored = 0;

    if (!exes || !*exes || !env || !*env) return;
    if (!program_name(prog, sizeof(prog))) return;   /* wineserver and other non-program processes: leave alone */
    target = listed(exes, prog);
    if (!(pairs = strdup(env))) return;

    for (pair = strtok_r(pairs, ";", &save); pair; pair = strtok_r(NULL, ";", &save))
    {
        char *eq = strchr(pair, '='), oldname[256];
        const char *cur, *old;
        if (!eq || eq == pair) continue;
        *eq = 0;
        if (snprintf(oldname, sizeof(oldname), OLD_PREFIX "%s", pair) >= (int)sizeof(oldname)) continue;
        old = getenv(oldname);
        if (target)
        {
            if (!old)   /* "1<value>" = had this value, "0" = was not set */
            {
                size_t n;
                char *saved;
                cur = getenv(pair);
                n = (cur ? strlen(cur) : 0) + 2;
                if (!(saved = malloc(n))) continue;
                snprintf(saved, n, "%s%s", cur ? "1" : "0", cur ? cur : "");
                setenv(oldname, saved, 1);
                free(saved);
            }
            setenv(pair, eq + 1, 1);
        }
        else if (old)
        {
            if (old[0] == '1') setenv(pair, old + 1, 1); else unsetenv(pair);
            unsetenv(oldname);
            restored = 1;
        }
    }
    free(pairs);
    if (target) fprintf(stderr, "spgpu: pid %d %s gets the launcher graphics card\n", (int)getpid(), prog);
    else if (restored) fprintf(stderr, "spgpu: pid %d %s keeps the real graphics card\n", (int)getpid(), prog);
}
