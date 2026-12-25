#!/bin/zsh
set -e
cd "${0:a:h}"

for name in libEGL libGLESv2; do
  echo "Building XCFramework for $name"
  args=()
  for platform in iOS VisionOS TVOS; do
    framework="$PWD/$platform/arm64/$name.framework"
    if [[ $name == libEGL && $platform != TVOS ]]; then
      cp PrivacyInfo.xcprivacy "$framework/"
    fi
    args+=(-framework "$framework")
  done

  for platform in VisionOSSimulator TVOSSimulator Catalyst Simulator Mac; do
    universal="$PWD/$platform/Universal"
    framework="$universal/$name.framework"
    mkdir -p "$universal"
    rm -rf "$framework" "$universal/$name.dSYM"
    cp -a "$platform/x64/$name.framework" "$platform/x64/$name.dSYM" "$universal/"
    binary="$framework/$name"
    if [[ $platform == Mac || $platform == Catalyst ]]; then
      binary="$framework/Versions/A/$name"
    fi
    lipo -create "$platform/arm64/$name.framework/$name" \
      "$platform/x64/$name.framework/$name" -output "$binary"
    dwarf="$name.dSYM/Contents/Resources/DWARF/$name"
    lipo -create "$platform/arm64/$dwarf" "$platform/x64/$dwarf" -output "$universal/$dwarf"
    args+=(-framework "$framework")
  done
  xcodebuild -create-xcframework "${args[@]}" -output "$name.xcframework"
done
