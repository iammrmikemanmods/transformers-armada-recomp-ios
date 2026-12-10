# Transformers Armada Recomp for iOS

An iOS port of the Transformers (PS2, 2004) static recompilation. The first test target is an iPhone XR running iOS 17.

## Status

Work is at the repository setup stage. The first milestone is a GitHub Actions build of a small arm64 IPA that installs on the test phone, draws through Metal, handles touch, and writes a launch log. A playable build comes after the runtime can boot a synthetic test on the device.

- [iOS port plan](docs/IOS_PORT_PLAN.md)
- [GitHub Actions](https://github.com/iammrmikemanmods/transformers-armada-recomp-ios/actions)

## Game data

The port uses a disc image from your own copy. The initial game target is the US release (SLUS-20668). Keep disc images, extracted game files, generated game code, and game-containing IPAs out of the repository, issues, and hosted CI artifacts.

## Credits

Based on [kayliox’s TFA Recomp](https://github.com/kayliox/transformers-armada-recomp) and [ran-j’s PS2Recomp](https://github.com/ran-j/PS2Recomp). The port source uses the [GNU GPL v3](LICENSE).
