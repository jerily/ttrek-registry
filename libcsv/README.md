# libcsv

[libcsv](https://github.com/rgamble/libcsv) parses and writes CSV data in C.
The [pinned source](https://github.com/rgamble/libcsv/tree/b1d5212831842ee5869d99bc208a21837e4037d5)
reports version 3.0.3 in `configure.ac` and `csv.h`. Building requires a C
compiler and make.

```sh
ttrek install libcsv@3.0.3 -y
```

The default build installs a shared library, `include/csv.h` and the
`csv(3)` manual. Use `ttrek use-flags add +static` before installation or
`ttrek gen-script -static libcsv@3.0.3` for a position-independent static
archive. Include `<csv.h>` and link with `-lcsv`.
