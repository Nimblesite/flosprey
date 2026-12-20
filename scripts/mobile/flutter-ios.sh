#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for the iOS simulator, links it with the native
# host (src/osprey/hosts/ferroui/native/ios.m) and FerroUI's C ABI library, bundles it with the Material fonts, then
# installs and launches it on a booted iPhone simulator.
# OSPREY_IOS_SMOKE_TAPS=<n> taps the FAB n times and prints each frame's texts from the app's console.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
name=$(basename "${OSPREY_FLUTTER_APP:-flutter_counter}")
title=${OSPREY_IOS_TITLE:-"Flutter ${name#flutter_}"}
bundle_id="org.ospreylang.flutter${name#flutter_}"
out="$repo/target/ios/$name"
fonts=$("$repo/scripts/flutter-ferroui-app.sh" ios-sim "$out")
[ -n "$fonts" ] || { echo "no Material fonts: set OSPREY_FLUTTER_FONTS or put flutter on PATH" >&2; exit 1; }
capi=$("$repo/scripts/fetch-ferroui-capi.sh" --ios-sim)

bundle="$out/$name.app"
rm -rf "$bundle" && mkdir -p "$bundle"
xcrun --sdk iphonesimulator clang -fobjc-arc -O2 -target arm64-apple-ios16.0-simulator \
    -I "$capi/include" "$repo/src/osprey/hosts/ferroui/native/ios.m" "$out/app.a" "$capi/lib/libferroui_capi.a" \
    -framework UIKit -framework Foundation -framework QuartzCore -framework Metal -framework CoreText \
    -framework CoreGraphics -framework CoreFoundation -framework Security -framework SystemConfiguration \
    -framework IOSurface -framework UniformTypeIdentifiers -framework OpenGLES -framework AudioToolbox -lcompression -lc++ -lz -o "$bundle/$name"
cat > "$bundle/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>$name</string>
<key>CFBundleIdentifier</key><string>$bundle_id</string>
<key>CFBundleName</key><string>$title</string>
<key>CFBundleDisplayName</key><string>$title</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSRequiresIPhoneOS</key><true/>
<key>MinimumOSVersion</key><string>16.0</string>
<key>UIDeviceFamily</key><array><integer>1</integer></array>
<key>UILaunchScreen</key><dict/>
<key>UIApplicationSceneManifest</key><dict>
  <key>UIApplicationSupportsMultipleScenes</key><false/>
  <key>UISceneConfigurations</key><dict><key>UIWindowSceneSessionRoleApplication</key><array><dict>
    <key>UISceneConfigurationName</key><string>Default</string>
    <key>UISceneDelegateClassName</key><string>FlutterSceneDelegate</string>
  </dict></array></dict>
</dict>
</dict></plist>
EOF
cp "$fonts"/Roboto-*.ttf "$fonts"/MaterialIcons-Regular.otf "$bundle/"
codesign --force --sign - --timestamp=none "$bundle" >&2
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0

device=$("$repo/scripts/mobile/ios-simulator.sh" --app)
xcrun simctl install "$device" "$bundle"
taps=${OSPREY_IOS_SMOKE_TAPS:-}
if [ -z "$taps" ]; then
    exec xcrun simctl launch --terminate-running-process "$device" "$bundle_id" "$@"
fi
# The app reports a step 0.7 s after the last one's frame (the first after 1.5 s) and keeps running; the console closes after.
SIMCTL_CHILD_OSPREY_IOS_SMOKE_TAPS="$taps" \
    timeout "$((6 + 2 * taps))" xcrun simctl launch --console-pty --terminate-running-process "$device" "$bundle_id" "$@" ||
    [ $? -eq 124 ]
