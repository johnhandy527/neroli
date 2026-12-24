#!/bin/bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
"$repo_root/.ci/ios.sh" verify-toolchain

probe_root=$(mktemp -d)
trap 'rm -rf "$probe_root"' EXIT

# Run packaging in a temporary directory: ios.sh removes artifacts and Payload
# in its current directory. The probe must never touch a real Neroli IPA.
cd "$probe_root"
export BUILD_DIR="$probe_root/build"
export CONFIG=Release

cmake -S "$repo_root/.ci/ios-packaging-probe" -B "$BUILD_DIR" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_SYSROOT=iphoneos \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED=NO \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY=""

"$repo_root/.ci/ios.sh" build
"$repo_root/.ci/ios.sh" package
"$repo_root/.ci/ios.sh" verify-ipa 1.2.1
echo "Xcode and IPA packaging probe passed; no Neroli app was built."
