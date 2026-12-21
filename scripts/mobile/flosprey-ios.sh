#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for the iOS simulator, links it with the native
# host (src/osprey/hosts/ferroui/native, scripts/ferroui-native-host.sh) and FerroUI's C ABI library, bundles it with the Material fonts, then
# installs and launches it on a booted iPhone simulator.
# OSPREY_IOS_SMOKE_TAPS=<n> taps the FAB n times and prints each frame's texts from the app's console.
# IOS_DEVICE=<udid> builds for that iPhone instead, signed with IOS_IDENTITY (a SHA-1) and the development profile
# IOS_PROFILE, whose team's application identifier must cover the bundle id; devicectl installs and launches it.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
name=$(basename "${FLOSPREY_APP:-flosprey_counter}")
short=${name#flosprey_}
# Our app name, never the Flutter mark: https://docs.flutter.dev/brand [BRAND-FLUTTER].
title=${OSPREY_IOS_TITLE:-$(printf %s "${short:0:1}" | tr "[:lower:]" "[:upper:]")${short:1}}
bundle_id="org.ospreylang.examples.$short"
platform=ios-sim out="$repo/target/ios/$name"
[ -z "${IOS_DEVICE:-}" ] || platform=ios out="$repo/target/ios-device/$name"
fonts=$("$repo/scripts/flosprey-ferroui-app.sh" "$platform" "$out")
[ -n "$fonts" ] || { echo "no Material fonts: set OSPREY_FLUTTER_FONTS or put flutter on PATH" >&2; exit 1; }
bundle="$out/$name.app"
# Wonderous draws under the status bar, as the original does: the host gives it the whole screen.
edge=""
[ "$name" != flosprey_wonderous ] || edge="<key>FlospreyEdgeToEdge</key><true/>"
rm -rf "$bundle" && mkdir -p "$bundle"
"$repo/scripts/ferroui-native-host.sh" "$platform" "$out" "$name.app/$name"
# A device build ships without its symbol table, as the SDK's release bundle does (its frameworks export symbols only).
[ "$platform" = ios-sim ] || xcrun strip "$bundle/$name"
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
$edge
<key>UIApplicationSceneManifest</key><dict>
  <key>UIApplicationSupportsMultipleScenes</key><false/>
  <key>UISceneConfigurations</key><dict><key>UIWindowSceneSessionRoleApplication</key><array><dict>
    <key>UISceneConfigurationName</key><string>Default</string>
    <key>UISceneDelegateClassName</key><string>FlospreySceneDelegate</string>
  </dict></array></dict>
</dict>
</dict></plist>
EOF
cp "$fonts"/Roboto-*.ttf "$fonts"/MaterialIcons-Regular.otf "$bundle/"
# The app's asset bundle, when it has one, beside the Material fonts as Flutter's asset keys name its files.
[ ! -d "$fonts/assets" ] || cp -R "$fonts/assets" "$bundle/assets"
if [ "$platform" = ios-sim ]; then
    codesign --force --sign - --timestamp=none "$bundle" >&2
else
    "$repo/scripts/mobile/ios-sign.sh" "$bundle" "$bundle_id"
fi
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0
if [ "$platform" = ios ]; then
    xcrun devicectl device install app --device "$IOS_DEVICE" "$bundle" >&2
    exec xcrun devicectl device process launch --device "$IOS_DEVICE" --terminate-existing "$bundle_id" "$@"
fi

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
