#!/bin/sh
cd "$(dirname "$0")/.."
{
xcodegen generate
ls -la
xcodebuild -project Awe.xcodeproj -scheme Awe -configuration Release -destination "generic/platform=iOS" \
  -derivedDataPath build/derived CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO \
  COMPILATION_CACHE_ENABLE_CACHING=YES COMPILATION_CACHE_CAS_PATH="$PWD/build/cache" build
} > /tmp/build.log 2>&1
code=$?
if [ $code -ne 0 ]; then
  grep -E "error|Error|failed|Failed|not found|No such" /tmp/build.log | head -20 | while IFS= read -r line; do echo "::error::$line"; done
  tail -80 /tmp/build.log
  exit 1
fi
rm -rf build/Payload build/Awe.ipa
mkdir build/Payload
cp -R build/derived/Build/Products/Release-iphoneos/Awe.app build/Payload/
(cd build && zip -qry Awe.ipa Payload && rm -r Payload)
echo "build/Awe.ipa"
