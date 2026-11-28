# tclgd

The `tclgd@1.4.1-ttrek.1` recipe adds WebP bytearray commands to FlightAware's
`tcl.gd` 1.4.0. It uses GD 2.3.3 with JPEG, PNG, GIF, FreeType and WebP
support. Tcl continues to report `package require tclgd` as 1.4.0.
The build requires a C/C++ compiler, Make, CMake, Autoconf, and pkg-config.

Both Tcl 8.6 and Tcl 9 are supported. The upstream release contains the Tcl 9
API changes but still requests Tcl 8.1 during initialization. The recipe patches
those two version checks to use the Tcl version against which it was compiled.
Explicit Tcl header and GD configuration paths keep builds within the selected
installation prefix. Build a separate extension for each Tcl major version.

On macOS, the shared extension uses `@loader_path/..` to find GD's libraries
in the parent `lib` directory. Rebuild an existing installation after updating
the recipe with `ttrek install -y -force tclgd`.

From an initialized project using this registry:

```sh
ttrek install tclgd@1.4.1-ttrek.1
ttrek run -package tclgd -script demo
# Choose an output filename:
ttrek run -package tclgd -script demo -- drawing.png
# Encode and decode PNG, JPEG, GIF and WebP images:
ttrek run -package tclgd -script demo-formats -- images
```

The scripts use the recipe's `file` references. They write images in the current
working directory (or the supplied destination) and refuse to overwrite files.
`demo` draws shapes and writes a PNG through a Tcl channel. `demo-formats` uses
byte arrays to encode and decode all four formats and checks image dimensions.

Use `GD create_from_webp_data #auto $bytes` to decode an in-memory WebP. The
`webp_data` method takes a truecolor image and a quality from 0 to 100, or -1
for GD's default of 80. It returns a Tcl bytearray. `GD features` lists
`webp` when the codec is available.

```tcl
set image [GD create_from_webp_data #auto $bytes]
try {
    set encoded [$image webp_data 85]
} finally {
    rename $image {}
}
```

The `libgd@2.3.4-ttrek.1` recipe uses GD 2.3.3 and the `libwebp@1.6.0`
CMake libraries, including SharpYUV. The original `tclgd@1.4.0` and
`libgd@2.3.3` recipes are available for projects pinned to them.

Shared libraries are the default. With `+static`, the libraries and Tcl
extension are archives for embedding; the application must register
`Tclgd_Init` and link GD and its dependencies. The example scripts require the
shared extension.
