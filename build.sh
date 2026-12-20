#!/bin/bash
set -euxo pipefail
export DEVELOPER_DIR="$(ls -d /Applications/Xcode_*.app | grep -E 'Xcode_[0-9]+(\.[0-9]+)*\.app' | sort -V | tail -1)/Contents/Developer"
xcodebuild -version
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
if grep -q 'struct IntentExecutionTargets' "$SDK"/System/Library/Frameworks/AppIntents.framework/Modules/AppIntents.swiftmodule/arm64-apple-ios.swiftinterface; then export TARGETS=1; fi
mkdir -p link
xcrun --sdk iphoneos clang -arch arm64 -miphoneos-version-min=17.0 -dynamiclib Stub/Stub.m \
  -install_name '@rpath/RemoteCore.framework/RemoteCore' -o link/libRemoteCore.dylib
ruby -e "require 'xcodeproj'" || gem install --user-install xcodeproj -v 1.27.0 --no-document
ruby project.rb
xcodebuild -project Widgets.xcodeproj -alltargets -configuration Release -sdk iphoneos \
    ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CONFIGURATION_BUILD_DIR="$PWD/out" CODE_SIGNING_ALLOWED=NO build
mkdir -p package
ls -R out/*.app out/*.appex
for bundle in KadrRemoteTV.app KadrWidgets.appex; do
  test -s "out/$bundle/Metadata.appintents/extract.actionsdata"
  plutil -p "out/$bundle/Info.plist"
  cp -R "out/$bundle" package/
done
otool -L package/KadrRemoteTV.app/KadrRemoteTV | grep '@rpath/RemoteCore.framework/RemoteCore'
(cd package && zip -qr ../Widgets.zip .)
