# Website capture record

[WEB-DESIGN-SYSTEM] All six screenshots in [screens](screens) came from the Osprey apps on the ci-prep-iphone iOS 27.0 simulator on 21 December 2026. The hero flanks the live WebAssembly port with two of them. The bird outside the gallery is the [Osprey project logo](https://github.com/Nimblesite/osprey/blob/main/src/toolchain/website/src/assets/images/logo.png); `favicon.ico` and `apple-touch-icon.png` are resizes of it.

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

The four small examples use `xcrun simctl io booted screenshot`. For Wonderous, a UI test launched the verified bundle, swiped through the eight scenes and saved screenshots with XCUIScreen. The installed executable was checked again after capture.

Screenshots were resized proportionally to 600 pixels wide. No upstream app frames or standalone illustrations were inserted. The native app uses [gskinner’s MIT-licensed artwork and OFL typefaces](../osprey/examples/flosprey_wonderous/NOTICE.md).

Run `shasum -a 256 -c captures.sha256` in this directory to check the published media against this capture set.

## README animation

[wonderous.gif](../../docs/assets/wonderous.gif) (SHA-256 `de64294d397bea74eb6bb3a84b9e1e3bb63839cdc5e49faf46922a1b18da7587`) comes from the same verified Wonderous bundle. It was converted from a 7.60-second `simctl io booted recordVideo` excerpt that starts at 22.40 seconds (H.264, 600 pixels wide, SHA-256 `84965b20bf8a2f6c540a5ae659e33f9d05b335da74e7ecf6ade59a530a0bab1d`), with `ffmpeg -vf "fps=15,scale=300:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" -loop 0`. No frames were added or edited.

## Narrated film

[film/wonderous.mp4](film/wonderous.mp4), its poster and its captions were cut from one recording of the whole v0.7.0 port, made on 30 December 2026 on an iPhone 17 Pro simulator (iOS 27.0) with `simctl io recordVideo` while a UI test touched the app. The build used Osprey 0.51.2 and `BUILD_ONLY=1 make wonderous-ios`. The installed executable matched the build (SHA-256 `3b4e8324af69a17aaa17dfe34963c26cabe38adabfbf480c3b10dfa6b8901d19`). The recording's SHA-256 is `cb5ff6aa36e8d8a88fd072de07f32a675cd59f6432f03f2b4353cdb8c15006e4`. The phone frames, headings, voice and music were added in the edit; every app frame is from the recording.
