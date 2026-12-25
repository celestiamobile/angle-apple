#!/bin/zsh
set -e
cd "${0:a:h}/angle"

if [[ $# != 2 || ! -f "../$1.$2.args.gn" ]]; then
  echo "Usage: $0 PLATFORM ARCH" >&2
  exit 1
fi

platform=$1
out="out/$platform/$2"
frameworks=(libEGL libGLESv2)
mkdir -p "$out"
cp "../$platform.$2.args.gn" "$out/args.gn"

buildtools/mac/gn gen "$out"
third_party/ninja/ninja -j${JOBS:-4} -C "$out" "${frameworks[@]}"

if [[ $platform == Mac ]]; then
  cp ../bundle_in_framework.sh "$out/"
  zsh "$out/bundle_in_framework.sh"
fi

artifacts=()
for name in "${frameworks[@]}"; do
  framework="$out/$name.framework"
  if [[ $platform == Mac || $platform == Catalyst ]]; then
    contents="$framework/Versions/A"
    plist="$contents/Resources/Info.plist"
    ln -sfn Versions/Current/Headers "$framework/Headers"
    ln -sfn Versions/Current/Modules "$framework/Modules"
  else
    contents="$framework"
    plist="$contents/Info.plist"
  fi
  if [[ $platform == Mac ]]; then
    zsh -e ../generate_info_plist.sh "$PWD/../Info.plist" "$PWD/$plist" \
      "org.chromium.ost.$name" "$name" 13.0
  fi
  plutil -replace CFBundleShortVersionString -string 1.0 "$plist"
  rm -rf "$contents/Headers" "$contents/Modules"
  mkdir -p "$contents/Headers"
  cp "../resources/$name/Headers/$name.h" "$contents/Headers/"
  case $name in
    libEGL) zsh -e ../create_egl_headers.sh . "$contents/Headers" ;;
    libGLESv2) zsh -e ../create_glesv2_headers.sh . "$contents/Headers" ;;
  esac
  cp -R "../resources/$name/Modules" "$contents/"
  artifacts+=("$framework" "$out/$name.dSYM")
done

xcrun --sdk macosx clang -fsyntax-only -x c -F"$out" - <<'EOF'
#include <libEGL/libEGL.h>
#include <libGLESv2/libGLESv2.h>
EOF

tar -czf angle.tar.gz "${artifacts[@]}"
