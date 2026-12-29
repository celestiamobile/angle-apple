## Swift Package

This package provides the `ANGLE` library product, containing the `libEGL` and
`libGLESv2` XCFrameworks for Apple platforms. Add the package and product to your
manifest:

```swift
dependencies: [
    .package(url: "https://github.com/celestiamobile/angle-apple", from: "1.1.57"),
],
// In your target:
dependencies: [
    .product(name: "ANGLE", package: "angle-apple"),
],
```

The package downloads prebuilt binaries; it does not build ANGLE from source.
Swift package support starts with tag `1.1.57`, using the binaries from release
`1.1.56`.

When the XCFramework workflow is run with a release version prefix, it appends
the workflow run number, updates `Package.swift` with the generated archives'
URLs and checksums, and commits the manifest before tagging the release.
The manifest commit includes `[skip ci]` to avoid another build.
Runs without a release version do not update the package or create a release.

For a manual XCFramework run on `main`, select `local_mac` to build and
package on a `local-xcode-27` runner. It uses `/Applications/Xcode_27.3.app`
by default; set `LOCAL_XCODE_VERSION` to select another installed version.
Hosted builds continue to use `XCODE_VERSION`.

## Metal EGL colorspaces and HDR

`angle.metal-colorspace.patch` adds `EGL_KHR_gl_colorspace`,
`EGL_EXT_pixel_format_float`, Display P3/linear Display P3, and linear scRGB
support to the Metal backend. The Apple builds require iOS 16+ / macOS 13+.

For HDR, choose an RGBA16F window config using
`EGL_COLOR_COMPONENT_TYPE_EXT = EGL_COLOR_COMPONENT_TYPE_FLOAT_EXT` and
16-bit red, green, blue, and alpha sizes. Create the window surface with:

```c
EGLint attributes[] = {
    EGL_GL_COLORSPACE, EGL_GL_COLORSPACE_SCRGB_LINEAR_EXT,
    EGL_NONE
};
```

ANGLE selects `RGBA16Float`, extended-linear sRGB, and enables the Metal layer's
`wantsExtendedDynamicRangeContent`. Fixed-point scRGB and floating-point
nonlinear sRGB or Display P3 surfaces are rejected with `EGL_BAD_MATCH`.
Explicit sRGB/P3 surfaces use sRGB Metal formats; shaders must not
also encode their linear output. Omitting the colorspace attribute preserves the
legacy layer colorspace and EDR policy.

HDR shaders should output linear RGB, retaining values above 1.0; this is not
PQ/HLG output or HDR mastering-metadata support. Apple controls physical display
luminance. `UIScreen.currentEDRHeadroom` is a ratio to SDR white, not nits.
The AsyncGL repository includes an iOS-device HDR sample using this path.

# Introduction 
TODO: Give a short introduction of your project. Let this section explain the objectives or the motivation behind this project. 

# Getting Started
TODO: Guide users through getting your code up and running on their own system. In this section you can talk about:
1.	Installation process
2.	Software dependencies
3.	Latest releases
4.	API references

# Build and Test
TODO: Describe and show how to build your code and run the tests. 

# Contribute
TODO: Explain how other users and developers can contribute to make your code better. 

If you want to learn more about creating good readme files then refer the following [guidelines](https://docs.microsoft.com/en-us/azure/devops/repos/git/create-a-readme?view=azure-devops). You can also seek inspiration from the below readme files:
- [ASP.NET Core](https://github.com/aspnet/Home)
- [Visual Studio Code](https://github.com/Microsoft/vscode)
- [Chakra Core](https://github.com/Microsoft/ChakraCore)