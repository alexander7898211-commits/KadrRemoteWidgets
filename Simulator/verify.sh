#!/bin/bash
set -euo pipefail
device=$(xcrun simctl list devices available -j | python3 -c '
import sys, json
d=json.load(sys.stdin)["devices"]
for k in sorted(d,reverse=True):
    if "iOS-27-" not in k: continue
    candidates=[v for v in d[k] if "iPhone" in v["name"] and "Duo" not in v["name"]]
    if candidates:
        print(max(candidates,key=lambda v:"Pro Max" in v["name"])["udid"])
        break')
test -n "$device"
echo "CHECK: $device"
xcrun simctl boot "$device" || true
xcrun simctl list devices booted
SIM_TEST=1 ruby project.rb
mkdir -p proof
trap 'xcrun simctl io "$device" screenshot proof/screen.png || true; if test -d Results.xcresult; then xcrun xcresulttool export attachments --path Results.xcresult --output-path proof/attachments || true; fi' EXIT
xcodebuild -project Widgets.xcodeproj -scheme Home -sdk iphonesimulator \
  -destination "id=$device" -parallel-testing-enabled NO -resultBundlePath Results.xcresult \
  -derivedDataPath SimDerived CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- test
