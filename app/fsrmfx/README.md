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

Runs in the game on an M5 Pro (D3DMetal 4.0b4): frames are generated, but at 3600x2338 the MetalFX step costs about as much as a real frame.

Test knobs (environment, read when the game creates frame generation):
- `FSRMFX_TIMING=1`: meant to log the GPU time of the MetalFX step, but D3DMetal returns the same timestamp at both ends, so nothing is logged; use the Metal HUD GPU times instead.
- `FSRMFX_NO_REALOUT=1`: don't ask NGX for its copy of the real frame.
- `FSRMFX_NO_HUDLESS=1`: don't pass the HUD-less color.
- `FSRMFX_ASYNC=1`: let the swapchain run the MetalFX step on its async queue, overlapping the game's rendering (about 5% more frames at the title screen, not checked in the field yet).
