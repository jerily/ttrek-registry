# Recipe authoring

Add each version in its own `<package>/<version>/` directory, keeping existing
versions available. Put `ttrek.json`, patches, and example scripts together.
Use a short, single-line `description` and a top-level `url` pointing to the
project homepage or source repository (not a release archive). Pin source
downloads or Git checkouts to a release or commit. Dependency-test fixtures
link to their directory in this registry.

Every `"cmd": "download"` step pins the bytes served by its URL with a
lowercase, 64-digit `sha256`. Compute it with `ttrek checksum FILE` and check
the upstream release digest when available. Named files, additional archives
and conditional downloads follow the same rule.

Set the top-level `recipeChecksum` to the output of
`ttrek checksum -recipe PACKAGE/VERSION/ttrek.json`. This is the SHA-256 of
the lowercase archive digests, each followed by one ASCII LF, including the
last. Traverse build variant names in ASCII sort order and download steps in
their declared order. Keep duplicates. Recipes without downloads omit the
field. Changes confined to patches or build commands leave the aggregate
unchanged. Run `python3 bin/check-recipe-checksums.py` to validate the catalog.

Add a top-level `license` string using the upstream project's
[SPDX identifier](https://spdx.org/licenses/), for example `"license": "MIT"`.
Use SPDX expressions for alternatives or exceptions, such as
`FTL OR GPL-2.0-or-later` or `GPL-2.0-only WITH GCC-exception-2.0`.
Check the upstream license notice for the packaged version; this field describes
the package's license, not the licenses of its dependencies.

`LicenseRef-Proprietary` identifies the notice used by older releases of
`web-forum` (through 0.1.9) and `web-user` (through 0.2.1):
"Copyright (c) 2026 Jerily LTD. All rights reserved. Private software.
Redistribution requires permission." These releases do not declare a license
from the SPDX License List. `web-forum` 0.1.10 and `web-user` 0.2.2 adopt MIT;
keep the original license metadata on the older packaged versions.

All registered versions of `example-community` use MIT.

Add a `tags` array with concise topics, formats, and relevant technologies,
for example `"tags": ["tcl", "xml", "json", "parsing"]`. Prefer lowercase tags
and consistent spelling across versions. Tags are optional; each tag must be a
nonempty, single-line string of at most 255 UTF-8 bytes.

`dependencies` maps package names to version constraints, for example:

```json
"dependencies": { "tcl": ">=8.6.14", "zlib": "^1.3.2" }
```

Declare everything the package needs to build and run here. `devDependencies`
is used for a root project's development tools; it is ignored when a registry
package is installed as a dependency.

`externalDependencies` describes requirements supplied by the host rather than
another registry package. This metadata is currently informational; checking it
in `ttrek` will be implemented separately. For example:

```json
"externalDependencies": {
  "xquartz": {
    "platforms": ["darwin"],
    "check": {
      "files": [
        "/opt/X11/include/X11/Xlib.h",
        "/opt/X11/lib/libX11.dylib"
      ]
    },
    "installHint": "brew install --cask xquartz",
    "url": "https://www.xquartz.org/"
  }
}
```

Use lowercase operating system names in `platforms`. All paths in `check.files`
are required. `installHint` is guidance for the user, not an automatic install
command. Declare XQuartz on packages that directly use the X11 development
files; pure Tcl/Tk packages inherit that requirement through their Tk dependency.
The file checks describe build prerequisites and do not require a running display.

`build.default` is an array of command objects executed in order. Common commands
include `download`, `unpack`, `cd`, `configure`, `cmake_config`, `make`, and
`make_install`. Build steps can refer to `$SOURCE_DIR` and `$INSTALL_DIR`.
Start from a [similar recipe](tjson/1.0.26/ttrek.json).

`download` accepts an optional `filename` relative to the download directory.
`unpack` accepts the same `filename` and an optional `destination` relative to
the package source directory. Both default to the package's main archive/source.

```json
[
  {"cmd": "download", "url": "https://example.com/crt-v1.0.tar.gz", "filename": "crt-v1.0.tar.gz"},
  {"cmd": "unpack", "filename": "crt-v1.0.tar.gz", "destination": "crt/library"}
]
```

Paths are literal; absolute paths and `..` components are rejected. Extraction
strips the archive's top-level directory. Neither operation changes build
environment variables. `cmake_config.source` can select another CMake project
path, including `$DOWNLOAD_DIR` or `$SOURCE_DIR` expressions.


A step or option can be conditional. For example, this CMake option applies
when the `+static` flag is enabled:

```json
{ "name": "BUILD_SHARED_LIBS", "value": "OFF", "if": "+static" }
```

Store named shell scripts as UTF-8 files beside the recipe:

```json
"scripts": {
  "demo-csv": { "file": "run-demo.sh", "args": ["csv"] },
  "demo-json": { "file": "run-demo.sh", "args": ["json"] }
}
```

File references must be plain filenames of regular files in that directory,
not paths or symbolic links. Optional `args` must be an array of strings;
presets are passed literally before user arguments supplied after `--`.
Inline script strings are also supported. After
installation, run a script with `ttrek run -package PACKAGE -script demo-csv`.

To check a recipe, run this from a project initialized with `ttrek init`, using
the path to your registry checkout:

```sh
ttrek gen-script -registry /path/to/ttrek-registry tjson@1.0.26 > build.sh
bash -n build.sh
```

Replace `tjson@1.0.26` with the package and version you are editing. Generation
resolves dependencies and emits the build commands; it does not build packages.
Run `bash build.sh` to test the build, which installs into `build/install` beside
the script. Add `-static` to `gen-script` to check conditional static builds.

## Conditional dependencies and USE flags

Declare unsigned feature names with `"iuse": ["local"]`. Registries also infer
these names from signed `if` conditions, including whitespace-separated lists.
Installations store requested settings in `ttrek-manifest.json`, not `ttrek.json`.
An absent flag is disabled: `-local` matches by default, and `+local` must be enabled
explicitly. Multiple conditions are ANDed. Dependency entries may be version
strings or objects such as `{"version": "^1.0.0", "if": "+local"}`. Root project
dependencies and devDependencies use the same syntax.

The Tcl 9.1 recipe excludes bundled SQLite and PostgreSQL drivers so that explicit
`sqlite3`, `tdbcsqlite3` and `tdbcpostgres` recipes own those files and conditional
resolution controls whether they are built. `tpersist` loads drivers lazily;
consumers declare the drivers they need. The `web-user` recipe selects SQLite
and its session adapter with `+local`, PostgreSQL and its adapter with `-local`.
