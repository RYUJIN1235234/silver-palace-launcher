wine speed-ups taken from endfield finewine (github.com/stoicswe/Endfield_FineWine, patches/runtime at 1731f43, gpl-3).
they're made on wine 12.0-rc1. 0033, 0075, 0159 go onto our crossover 26.3 tree as is (0033 with a line of fuzz),
0062 and 0076 are ported (hunk offsets/context only, same code). build-wine.sh applies them in file name order after its own edits.

- 0033 winemac: switching back to the game re-reads the displays only when they changed (was a ~2 s stall each time). FINEWINE_DISPLAY_RESYNC=always = old way
- 0062 ntdll: timer due time overflow fixed, iosb stored right, FlushFileBuffers' thread walk no longer hangs. ported: crossover's virtual.c has the tgrpvs pthread_once check first, the lock is taken after it
- 0075 wininet/iphlpapi: InternetGetConnectedState keeps its answer for a moment instead of walking every network adapter per call
- 0076 winemac: a full-screen game comes back after Command-Tab instead of staying behind. needs 0033 first (sorts after it, keep it that way). ported: cocoa_app.h context
- 0159 msync: setting an event / releasing a semaphore or mutex nobody waits on skips the wake syscall. changes the shared memory layout, so the server and every process must be the same build (stop the prefix before switching builds)

not taken: 0161 (sync wait rewrite, needs a hand port around azur's semaphore code), 0070 (raw mouse, needs a hand port),
0038 (crossover already answers that query for d3dmetal), 0126 (force-ends threads, too risky with ace),
0072 (doesn't apply to crossover), 0041 and 0069 (need real ports; 0041 also has to reset silver_audio_cushion's state; later).
