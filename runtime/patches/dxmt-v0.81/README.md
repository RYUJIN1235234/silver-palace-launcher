dxmt fixes taken from endfield finewine (github.com/stoicswe/Endfield_FineWine, patches/dxmt at 1731f43, gpl-3).
they're made on dxmt 0060b56 (two commits before v0.81) and apply on v0.81 as is, in file name order, before our own dxmt edits.
build-wine.sh only uses this folder when DXMT_VER is v0.81.

- 0010 tessellation quad workloads: the hull stage could write one workload past its payload
- 0011 R32G32B32 typed buffer views read three floats, not one
- 0012 a multisample count the gpu lacks (8x) falls back instead of failing the texture
- 0013 a render target bigger than the depth buffer is drawn without depth instead of keeping the old targets
- 0020 metal view refcounted per window: recreating a swap chain on the same window no longer leaves a white screen
