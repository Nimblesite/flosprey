# Website capture record

[WEB-DESIGN-SYSTEM] All 13 screenshots and both silent videos in [screens](screens) came from the Osprey apps on the ci-prep-iphone iOS 27.0 simulator on 21 December 2026. The hero, gallery and posters reuse these screenshots. The bird outside the gallery is the [Osprey project logo](https://github.com/Nimblesite/osprey/blob/main/src/toolchain/website/src/assets/images/logo.png).

## How to verify the source

1. Use the repository’s pinned compiler and [iOS build script](../../scripts/mobile/flutter-ios.sh). These captures used Osprey 0.49.0 (f14ff5a3), the native FerroUI host and the calculator-ios, counter-ios, stopwatch-ios, todo-ios and wonderous-ios Make targets.
2. Compare the installed executable with the build. Verify the symbols and dependencies before capturing. For example, after running `make wonderous-ios` on a Mac with a single booted simulator, run the following from the repository root.

```sh
app=flutter_wonderous
bundle=$(xcrun simctl get_app_container booted org.ospreylang.flutterwonderous app)
cmp "target/ios/$app/$app.app/$app" "$bundle/$app"
nm -gU "$bundle/$app" | grep -E ' T _osprey_(main|flutter_ferroui_(start|attach))$'
otool -L "$bundle/$app"
shasum -a 256 "$bundle/$app"
```

All five installed binaries matched their build outputs. Each exported all three symbols. None linked a Dart runtime or Flutter engine. The SHA-256 values below identify these specific simulator builds. A fresh build can have a different hash.

```text
org.ospreylang.fluttercalculator 1c2908aa3a401c243cf3f8ab98c6232c0aceb794f6a98a7808be93b875dc7172
org.ospreylang.fluttercounter 421d6521789d63d1bcc030f1aa5dffbe508248518a2138e114d7b33b3dce1502
org.ospreylang.flutterstopwatch ba8da1576e06513ea6d2363ab5f33a64daa4682f0a3ce199e96135abb1ebe55d
org.ospreylang.fluttertodo 3da2b13c7c5c695a821caaf00dc05392614279c22b7017685823dc9dec2efd98
org.ospreylang.flutterwonderous 13f340bcf6394e91fb56795518c9ef147187bfaa9f00181f47d14253c3c1ef76
```

## Capture and processing

The four small examples use `xcrun simctl io booted screenshot`. For Wonderous, a UI test launched the verified bundle, swiped through the eight scenes and saved screenshots with XCUIScreen. It opened the Taj Mahal cover, returned to the carousel, opened Rio and scrolled its Timeline. The installed executable was checked again after recording.

Screenshots were resized proportionally to 600 pixels wide. Two contiguous excerpts from the same `simctl io booted recordVideo` session were trimmed and encoded as H.264, 600 pixels wide at 30 fps. The first starts at 23.20 seconds and runs for 8.52 seconds. The second starts at 32.15 seconds and runs for 11.45 seconds. No upstream app frames or standalone illustrations were inserted. The native app uses [gskinner’s MIT-licensed artwork and OFL typefaces](../osprey/examples/flutter_wonderous/NOTICE.md).

Run `shasum -a 256 -c captures.sha256` in this directory to check the published media against this capture set.
