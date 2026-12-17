# fsrmfx: FSR frame generation -> MetalFX

`amd_fidelityfx_framegeneration_dx12.dll` replacement that keeps AMD's frame interpolation swapchain but makes the
in-between frame with MetalFX frame interpolation (D3DMetal 4's NGX frame generation feature) instead of FSR's
compute shaders.

How it gets in: off by default. With `fsr_metalfx=1`, MetalFX on, engine D3DMetal and D3DMetal 4+, `silverctl.sh`
adds `Resources/fsrmfx` to `WINEDLLPATH` and sets `amd_fidelityfx_framegeneration_dx12=b`, so Wine loads this dll
(marked as a Wine builtin) when the game's FSR loader asks for the frame generation provider. Nothing in the game
folder is changed. The game's own signed AMD dll is just not used, which the anti-cheat might notice, hence the
warning in Settings.

What it does:
- `src/glue.cpp`: the 5 `ffx*` exports, with two providers: ours for frame generation, AMD's for the swapchain.
- `src/mfx_fg.cpp`: on prepare it copies depth and motion vectors; on dispatch it calls NGX evaluate with the
  hudless/backbuffer, depth, mvecs and camera values and writes the interpolated frame. If NGX isn't there it copies
  the real frame instead (no gain, no breakage).
- `src/ngx.cpp`: loads D3DMetal's `nvngx.dll` and calls the few NGX entry points it needs (own declarations).
- `amd/`: AMD FidelityFX SDK 2.3.0 subset, MIT. Edits are marked `[silver]`.

Build: `./build.sh <outdir>` (mingw-w64), `build-app.sh` runs it.

Not tested in the game yet.
