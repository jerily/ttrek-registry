# tcsv

[tcsv](https://github.com/jerily/tcsv) parses and encodes CSV text in Tcl 9.1 using libcsv.

```sh
ttrek install tcsv@0.1.0 -y
```

```tcl
package require tcsv 0.1.0
set rows [::tcsv::csv parse "code,city\r\n001,\"Limassol, CY\""]
puts [::tcsv::csv encode $rows -delimiter "\t"]
```
