# iOS port plan

The initial target is an iPhone XR (A12, arm64) on iOS 17. Set the first build’s deployment target to iOS 17.0 and use the test device’s existing AppSync Unified setup to install the IPA. Use an Apple Silicon GitHub-hosted macOS runner with a pinned Xcode version to build the disc-free test packages.

## Baseline

Start from [TFA Recomp 1.0.7](https://github.com/kayliox/transformers-armada-recomp/tree/7005ef92d220006dedd46f2ec1013d2756fa2b58). Keep the pinned PS2Recomp submodule and TFA patch series together. Reuse the ARM portability patches and the SDL3 platform code where they fit. Keep desktop behavior available as a reference while the iOS path develops.

## Milestones

| Milestone | Test on the iPhone XR |
| --- | --- |
| 1. Device IPA | Build an arm64 device IPA in GitHub Actions. Cold-start it twice, draw a Metal-backed test pattern with SDL3, receive touch input, and read the startup log. |
| 2. Runtime | Run a synthetic guest fixture with the patched PS2Recomp runtime. Use the ARM VU interpreter and present the CPU GS framebuffer through SDL3 and Metal. Verify the expected frame and background/resume. |
| 3. First playable build | Boot the US release (SLUS-20668) from the user’s data, reach the menu, start a mission, check gamepad input and audio, and save and reload. |
| 4. Mobile controls and performance | Map movement, camera, menus and actions to touch through the PS2 pad path. Verify lifecycle and audio interruptions, and measure frame time, memory and heat. Start at original internal resolution and use 30 fps as an initial performance goal. |

## Build inputs

Public CI can compile port source and synthetic fixtures. Keep disc images, extracted files, generated game C++, game-containing binaries, and personal saves off GitHub, including repository history, issues, logs, caches, and artifacts.

The owner can run the analyzer and recompiler on Windows. Before the full-game milestone, establish an iOS build environment where the owner can use the generated inputs. The device build will also need a game data import path and writable app storage for saves and logs.
