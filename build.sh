#!/bin/zsh
set -e
cd "${0:a:h}"

if [[ $# != 2 || ! -f "$1.$2.args.gn" ]]; then
  echo "Usage: $0 PLATFORM ARCH" >&2
  exit 1
fi

git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$PWD/depot_tools:$PATH"
# ANGLE uses the branch's commit count as its revision number.
git clone --single-branch --filter=blob:none --branch chromium/8195 https://chromium.googlesource.com/angle/angle
cd angle
python3 scripts/bootstrap.py

sed -i.bak -e "/'third_party\/catapult'\: /,+3d" -e "/'third_party\/dawn'\: /,+3d" -e "/'third_party\/llvm\/src'\: /,+3d" -e "/'third_party\/SwiftShader'\: /,+3d" -e "/'third_party\/VK-GL-CTS\/src'\: /,+3d" DEPS
gclient sync --no-history -f -D -R

git -C build apply --ignore-whitespace --whitespace=nowarn ../../chromium.build.apple.patch
git -C build apply --ignore-whitespace --whitespace=nowarn ../../chromium.build.visionos.patch

for patch in angle.apple variable_rasterization_rate_map angle.visionos \
  angle.metal angle.metal-rendering angle.buffer-bounds angle.resource-map \
  angle.shader-derivatives angle.texture-usage angle.srgb-write-control \
  angle.shadow-reference-clamp angle.metal-colorspace angle.shader-barycentric \
  angle.texture-staging angle.msaa-sample-mask; do
  echo "Applying $patch.patch"
  git apply --ignore-whitespace --whitespace=nowarn "../$patch.patch"
done

exec zsh ../build_slice.sh "$1" "$2"
