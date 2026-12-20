wine speed-ups taken from endfield finewine (github.com/stoicswe/Endfield_FineWine, patches/runtime at 1731f43, gpl-3).
they're made on wine 12.0-rc1; these three also go onto our crossover 26.3 tree as is (0033 with a line of fuzz).
build-wine.sh applies them in file name order after its own edits. files are unchanged copies.

- 0033 winemac: switching back to the game re-reads the displays only when they changed (was a ~2 s stall each time). FINEWINE_DISPLAY_RESYNC=always = old way
- 0075 wininet/iphlpapi: InternetGetConnectedState keeps its answer for a moment instead of walking every network adapter per call
- 0159 msync: setting an event / releasing a semaphore or mutex nobody waits on skips the wake syscall. changes the shared memory layout, so the server and every process must be the same build (stop the prefix before switching builds)

not taken: 0161 (sync wait rewrite, needs a hand port around azur's semaphore code), 0070 (raw mouse, needs a hand port),
0038 (crossover already answers that query for d3dmetal).
