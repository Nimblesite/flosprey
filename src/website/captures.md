# Website capture record

[WEB-DESIGN-SYSTEM] All 13 screenshots and both silent videos in [screens](screens) came from the Osprey apps on the ci-prep-iphone iOS 27.0 simulator on 21 December 2026. The hero, gallery and posters reuse these screenshots. The bird outside the gallery is the [Osprey project logo](https://github.com/Nimblesite/osprey/blob/main/src/toolchain/website/src/assets/images/logo.png).

## How to verify the source

1. Use the repository’s pinned compiler and [iOS build script](../../scripts/mobile/flosprey-ios.sh). These captures used Osprey 0.49.0 (f14ff5a3), the native FerroUI host and the calculator-ios, counter-ios, stopwatch-ios, todo-ios and wonderous-ios Make targets.
2. Compare the installed executable with the build. Verify the symbols and dependencies before capturing. For example, after running `make wonderous-ios` on a Mac with a single booted simulator, run the following from the repository root.

```sh
app=flosprey_wonderous
bundle=$(xcrun simctl get_app_container booted org.ospreylang.examples.wonderous app)
cmp "target/ios/$app/$app.app/$app" "$bundle/$app"
nm -gU "$bundle/$app" | grep -E ' T _osprey_(main|flutter_ferroui_(start|attach))$'
otool -L "$bundle/$app"
shasum -a 256 "$bundle/$app"
```

All five installed binaries matched their build outputs. Each exported all three symbols. None linked a Dart runtime or the Flutter engine. The SHA-256 values below identify these specific simulator builds. A fresh build can have a different hash.

```text
org.ospreylang.examples.calculator 6da5ecf0c73b092e6260685e8e295813a734c8596a143ba229c44acafc23cc4c
org.ospreylang.examples.counter a5cc15f263dd563302fd98167102add73cfb8448a4732eaed68a44070f3f2281
org.ospreylang.examples.stopwatch d48eb6bdda39b23f6f84959b1041eaafc361cbf90fd65c0b5f847c1eb53affb7
org.ospreylang.examples.todo 49f9f90543c719773a1b159273e6d483fa58094f427c602b2cf36e55a1c051d5
org.ospreylang.examples.wonderous 1f42e5f4f17a390bb48d7cbc1a3a05e285a3c96814d69afbbd28afa1e3353b9d
```

## Capture and processing

The four small examples use `xcrun simctl io booted screenshot`. For Wonderous, a UI test launched the verified bundle, swiped through the eight scenes and saved screenshots with XCUIScreen. It opened the Taj Mahal cover, returned to the carousel, opened Rio and scrolled its Timeline. The installed executable was checked again after recording.

Screenshots were resized proportionally to 600 pixels wide. Two contiguous excerpts from the same `simctl io booted recordVideo` session were trimmed and encoded as H.264, 600 pixels wide at 30 fps. The first starts at 22.40 seconds and runs for 7.60 seconds. The second starts at 34.95 seconds and runs for 7.55 seconds. No upstream app frames or standalone illustrations were inserted. The native app uses [gskinner’s MIT-licensed artwork and OFL typefaces](../osprey/examples/flosprey_wonderous/NOTICE.md).

Run `shasum -a 256 -c captures.sha256` in this directory to check the published media against this capture set.
