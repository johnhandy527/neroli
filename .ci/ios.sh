#!/bin/bash -ex

# Builds the native iOS app (SwiftUI frontend + Metal renderer) and packages an unsigned IPA
# that can be signed by a sideloading tool (AltStore, SideStore, Sideloadly...).

BUILD_DIR=${BUILD_DIR:-build/ios}
CONFIG=${CONFIG:-Release}

case "${1:-}" in
verify-toolchain)
    host_version=$(sw_vers -productVersion)
    host_arch=$(uname -m)
    if [[ ! "$host_version" =~ ^15\.([0-9]+)(\.|$) ]] ||
       (( BASH_REMATCH[1] < 6 )) || [[ "$host_arch" != x86_64 ]]; then
        echo "Expected macOS 15.6 or later in the 15.x series on Intel; found $host_version ($host_arch)." >&2
        exit 1
    fi
    xcode_version=$(xcodebuild -version)
    if [[ "${xcode_version%%$'\n'*}" != "Xcode 26.3" ]]; then
        echo "Expected Xcode 26.3; found $xcode_version." >&2
        exit 1
    fi
    sdk_version=$(xcrun --sdk iphoneos --show-sdk-version)
    if [[ "$sdk_version" != 26.2 ]]; then
        echo "Expected the iOS 26.2 device SDK; found $sdk_version." >&2
        exit 1
    fi
    printf 'macOS %s (%s)\n%s\niPhoneOS SDK %s\n' "$host_version" "$host_arch" "$xcode_version" "$sdk_version"
    ;;
configure)
    shift
    cmake -S . -B "$BUILD_DIR" -G Xcode \
        -DCMAKE_SYSTEM_NAME=iOS \
        -DCMAKE_OSX_SYSROOT=iphoneos \
        -DCMAKE_OSX_ARCHITECTURES=arm64 \
        -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
        -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
        -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED=NO \
        -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY="" \
        -DENABLE_QT=OFF \
        -DENABLE_SDL2=OFF \
        -DENABLE_WEB_SERVICE=OFF \
        -DENABLE_ROOM=OFF \
        -DENABLE_LTO=OFF \
        -DAZAHAR_IOS_THIN_LTO=ON \
        -DCITRA_USE_PRECOMPILED_HEADERS=OFF \
        -DCITRA_WARNINGS_AS_ERRORS=OFF \
        -DENABLE_IOS_APP=ON "$@"
    ;;
build)
    if [ ! -d "$BUILD_DIR/citra.xcodeproj" ]; then
        echo "Xcode project not found in $BUILD_DIR." >&2
        echo "Run ./.ci/ios.sh configure with the same BUILD_DIR first." >&2
        exit 1
    fi

    # Keep going after errors so a single CI run reports every failing file.
    set +e
    cmake --build "$BUILD_DIR" --config "$CONFIG" --target azahar_ios -- \
        -sdk iphoneos -quiet -IDEBuildingContinueBuildingAfterErrors=YES \
        CODE_SIGNING_ALLOWED=NO 2>&1 | tee build.log
    status=${PIPESTATUS[0]}
    set -e
    if [ "$status" -ne 0 ]; then
        echo "::group::Error summary"
        grep -E "(error|fatal error):" build.log | sort -u | head -n 100
        echo "::endgroup::"
    fi
    exit "$status"
    ;;
package)
    APP=$(find "$BUILD_DIR" -name "Neroli.app" -type d -path "*$CONFIG*" | head -n 1)
    if [ -z "$APP" ]; then
        echo "Neroli.app not found"
        exit 1
    fi
    rm -rf artifacts Payload
    mkdir -p artifacts Payload
    cp -R "$APP" Payload/
    zip -qry artifacts/Neroli-unsigned.ipa Payload
    rm -rf Payload
    ls -la artifacts
    ;;
verify-ipa)
    expected_version=${2:-}
    ipa=artifacts/Neroli-unsigned.ipa
    unpacked=$(mktemp -d)
    trap 'rm -rf "$unpacked"' EXIT
    unzip -q "$ipa" -d "$unpacked"
    app="$unpacked/Payload/Neroli.app"
    plist="$app/Info.plist"
    executable=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")
    binary="$app/$executable"
    version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")
    build=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")
    if [[ -n "$expected_version" && ( "$version" != "$expected_version" || "$build" != "$expected_version" ) ]]; then
        echo "Expected IPA version and build $expected_version; found $version ($build)." >&2
        exit 1
    fi
    arch=$(xcrun lipo -archs "$binary")
    if [[ "$arch" != arm64 ]]; then
        echo "Expected an arm64 device binary; found $arch." >&2
        exit 1
    fi
    # An arm64 simulator binary has the same architecture; check the Mach-O platform as well.
    build_info=$(xcrun vtool -show-build "$binary")
    if ! awk '$1 == "platform" && $2 == "IOS" { ios=1 }
             $1 == "minos" && $2 == "16.0" { minos=1 }
             END { exit !(ios && minos) }' <<< "$build_info"; then
        echo "Expected a device binary targeting iOS 16.0; found: $build_info" >&2
        exit 1
    fi
    printf 'Verified %s: version %s (%s), %s, iOS device\n' "$ipa" "$version" "$build" "$arch"
    ;;
*)
    echo "usage: $0 verify-toolchain|configure [CMake options]|build|package|verify-ipa [expected version]"
    exit 1
    ;;
esac
