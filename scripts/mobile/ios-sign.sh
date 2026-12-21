#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Signs an iPhone app bundle for development: sets its bundle id, embeds the development profile
# IOS_PROFILE (whose team's application identifier must cover the id), signs its frameworks and then the app with
# IOS_IDENTITY (a SHA-1) and the profile's team entitlements.
#
#   scripts/mobile/ios-sign.sh <app bundle> <bundle id>
set -euo pipefail
app=$1 id=$2
: "${IOS_IDENTITY:?a signing identity SHA-1}" "${IOS_PROFILE:?a development profile}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
security cms -D -i "$IOS_PROFILE" > "$work/profile.plist"
team=$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.developer.team-identifier" "$work/profile.plist")
cat > "$work/entitlements.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>application-identifier</key><string>$team.$id</string>
<key>com.apple.developer.team-identifier</key><string>$team</string>
<key>get-task-allow</key><true/>
</dict></plist>
EOF
plutil -replace CFBundleIdentifier -string "$id" "$app/Info.plist"
cp "$IOS_PROFILE" "$app/embedded.mobileprovision"
for framework in "$app"/Frameworks/*; do
    if [ -e "$framework" ]; then codesign --force --sign "$IOS_IDENTITY" --timestamp=none "$framework" >&2; fi
done
codesign --force --sign "$IOS_IDENTITY" --entitlements "$work/entitlements.plist" --timestamp=none "$app" >&2
