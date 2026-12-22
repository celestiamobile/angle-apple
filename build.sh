#!/bin/zsh

cd `dirname $0`

check_success()
{
  if [ $? -eq 0 ]; then
    echo "Succeeded"
  else
    echo "Failed"
    exit
  fi
}

echo "Fecthing depot tools"
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git
check_success

export PATH=`pwd`/depot_tools:$PATH

echo "Fetching source code"
git clone https://chromium.googlesource.com/angle/angle
check_success

cd angle

git checkout chromium/8195
check_success

python3 scripts/bootstrap.py
check_success

sed -i.bak -e "/'third_party\/catapult'\: /,+3d" -e "/'third_party\/dawn'\: /,+3d" -e "/'third_party\/llvm\/src'\: /,+3d" -e "/'third_party\/SwiftShader'\: /,+3d" -e "/'third_party\/VK-GL-CTS\/src'\: /,+3d" DEPS
check_success

gclient sync -f -D -R
check_success

echo "Apply Apple ANGLE patch"
git apply ../angle.apple.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Variable Rasterization Rate Map ANGLE patch"
git apply ../variable_rasterization_rate_map.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply visionOS ANGLE patch"
git apply ../angle.visionos.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal compiler patch"
git apply ../angle.metal.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal rendering fixes"
git apply ../angle.metal-rendering.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply buffer bounds fixes"
git apply ../angle.buffer-bounds.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply resource map iteration fix"
git apply ../angle.resource-map.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply shader derivative fix"
git apply ../angle.shader-derivatives.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal texture usage optimization"
git apply ../angle.texture-usage.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal sRGB write control"
git apply ../angle.srgb-write-control.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal shadow reference clamp"
git apply ../angle.shadow-reference-clamp.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal EGL colorspace and floating-point surface support"
git apply ../angle.metal-colorspace.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal barycentric derivative helper workaround"
git apply ../angle.shader-barycentric.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal staging buffer pool for small texture uploads"
git apply ../angle.texture-staging.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply Metal MSAA sample mask optimization"
git apply ../angle.msaa-sample-mask.patch --ignore-whitespace --whitespace=nowarn
check_success

cd build
echo "Apply Apple chromium build patch"
git apply ../../chromium.build.apple.patch --ignore-whitespace --whitespace=nowarn
check_success

echo "Apply visionOS chromium build patch"
git apply ../../chromium.build.visionos.patch --ignore-whitespace --whitespace=nowarn
check_success

cd ..

build_angle()
{
  echo "Building for $1 $2"
  mkdir -p out/$1/$2/
  check_success

  cp ../$1.$2.args.gn out/$1/$2/args.gn
  check_success

  gn gen out/$1/$2/
  check_success

  autoninja --offline -j4 -C out/$1/$2/
  check_success

  if [ "$1" = "Mac" ]; then
    cp ../bundle_in_framework.sh out/$1/$2/
    check_success
    out/$1/$2/bundle_in_framework.sh
    check_success
    MIN_MAC_VERSION=13.0
    ../generate_info_plist.sh `pwd`/../Info.plist `pwd`/out/$1/$2/libEGL.framework/Versions/A/Resources/Info.plist org.chromium.ost.libEGL libEGL $MIN_MAC_VERSION
    ../generate_info_plist.sh `pwd`/../Info.plist `pwd`/out/$1/$2/libGLESv2.framework/Versions/A/Resources/Info.plist org.chromium.ost.libGLESv2 libGLESv2 $MIN_MAC_VERSION

    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libGLESv2.framework/Versions/A/Resources/Info.plist
    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libEGL.framework/Versions/A/Resources/Info.plist
  elif [ "$1" = "Catalyst" ]; then
    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libGLESv2.framework/Versions/A/Resources/Info.plist
    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libEGL.framework/Versions/A/Resources/Info.plist
  else
    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libGLESv2.framework/Info.plist
    plutil -insert CFBundleShortVersionString -string 1.0 `pwd`/out/$1/$2/libEGL.framework/Info.plist
  fi
}

complete_framework()
{
  ../create_egl_headers.sh . ../resources/libEGL/Headers
  ../create_glesv2_headers.sh . ../resources/libGLESv2/Headers
  for FRAMEWORK in 'libEGL' 'libGLESv2';
  do
    if [ "$1" = "Mac" ] || [ "$1" = "Catalyst" ]; then
      cp -r ../resources/$FRAMEWORK/Headers out/$1/$2/$FRAMEWORK.framework/Versions/A
      cp -r ../resources/$FRAMEWORK/Modules out/$1/$2/$FRAMEWORK.framework/Versions/A
      cd out/$1/$2/$FRAMEWORK.framework
      ln -s Versions/Current/Headers Headers
      ln -s Versions/Current/Modules Modules
      cd ../../../..
    else
      cp -r ../resources/$FRAMEWORK/Headers out/$1/$2/$FRAMEWORK.framework
      cp -r ../resources/$FRAMEWORK/Modules out/$1/$2/$FRAMEWORK.framework
    fi
  done
}

build_angle $1 $2
complete_framework $1 $2
check_success

rm -rf out/$1/$2/obj
tar -czvf angle.tar.gz out/
