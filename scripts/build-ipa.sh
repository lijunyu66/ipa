#!/bin/sh
set -e
cd "$(dirname "$0")/.."
xcodegen generate -q
if ! xcodebuild -project Awe.xcodeproj -scheme Awe -configuration Release -destination "generic/platform=iOS" \
  -derivedDataPath build/derived CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO \
  COMPILATION_CACHE_ENABLE_CACHING=YES COMPILATION_CACHE_CAS_PATH="$PWD/build/cache" build > /tmp/build.log 2>&1; then
  grep -E "error:|BUILD FAILED|The following build commands failed" /tmp/build.log | head -30 | while IFS= read -r line; do echo "::error::$line"; done
  tail -50 /tmp/build.log
  exit 1
fi
rm -rf build/Payload build/Awe.ipa
mkdir build/Payload
cp -R build/derived/Build/Products/Release-iphoneos/Awe.app build/Payload/
(cd build && zip -qry Awe.ipa Payload && rm -r Payload)
echo "build/Awe.ipa"
