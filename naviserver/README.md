# NaviServer and OpenACS modules

The recipes use the [NaviServer release archives on SourceForge](https://sourceforge.net/projects/naviserver/files/naviserver/).

| NaviServer | Tcl | Matching `nsdbpg`, `nssmtpd`, and `nsstats` recipes |
| --- | --- | --- |
| 5.2.0 | 8.6 or 9 | 5.2.0 |
| 5.1.1, 5.1.2, 5.1.3 | 8.6 or 9 | 5.1.1, 5.1.2, 5.1.3 |
| 5.0.7, 5.0.8 | 8.6 or 9 | 5.0.8 |
| 4.99.35, 4.99.36 | 8.6 | 4.99.36 |

## Run the example

In a new project directory:

```sh
ttrek init -y
ttrek install naviserver@5.2.0
ttrek run -package naviserver -script start-example
```

Open <http://127.0.0.1:8000/> to see `Hello from NaviServer!`. Press Ctrl-C to
stop the foreground server. The script writes its configuration and example page
under `naviserver-example/` in the project. All listed releases except 5.1.1
include the example.

## Rebuild an existing installation

All listed recipes remove empty entries from the Linux runtime library search
path. The archive checksums are unchanged. If you installed NaviServer before
the fix, force a rebuild using your installed version in place of `5.2.0`.

```sh
ttrek install -force naviserver@5.2.0
```

This also rebuilds installed modules that depend on NaviServer. Restart
any running instances to load the rebuilt binaries.

On Linux, run this check from the project directory.

```sh
readelf -d ttrek-venv/local/bin/nsd | grep -E 'RUNPATH|RPATH'
```

The path should contain only the absolute path to the installation's `lib`
directory. A leading colon, a trailing colon or `::` indicates an empty entry.

## External modules

Each module recipe uses the modules archive for its exact NaviServer version.
The 4.99.36, 5.0.8, 5.1.3, and 5.2.0 archives bundle nsdbpg 2.11,
nssmtpd 2.8, and nsstats 1.16. To add all three to the 5.2.0 example, run

```sh
ttrek install nsdbpg@5.2.0 nssmtpd@5.2.0 nsstats@5.2.0
```

- `nsdbpg` supplies the PostgreSQL driver required by OpenACS with PostgreSQL.
  It depends on `libpq` 16.15.0 (upstream PostgreSQL 16.15), which installs the
  client library, headers, and `pg_config`. It does not install a database server,
  `psql`, or `pg_dump`.
- `nssmtpd` supplies optional SMTP delivery/receipt support. Ordinary outgoing
  mail can also use NaviServer's built-in `ns_sendmail` with an external relay.
- `nsstats` supplies optional diagnostics. Its Tcl/ADP files are installed in
  `share/nsstats`, outside the public document root. For OpenACS, copy them into
  the application's `packages/acs-subsite/www/admin/` directory and configure
  the module using NaviServer's supplied OpenACS configuration.

OpenACS 5.10.1 pins NaviServer 5.1.1, which is affected by the
[outbound TLS verification advisory](https://github.com/naviserver-project/naviserver/security/advisories/GHSA-wjxw-c57g-rmpq).
The library search path fix leaves that issue unchanged. For this OpenACS
release, select Tcl 8.6 explicitly.

```sh
ttrek gen-script \
  naviserver@5.1.1 nsdbpg@5.1.1 nssmtpd@5.1.1 nsstats@5.1.1 \
  'tcl@^8.6.15' > build.sh
bash build.sh
```

These recipes target shared builds; do not use `-static` for this stack. TLS uses
OpenSSL 3.5. HTTP/3 is not enabled; it would additionally require OpenSSL 4.0.2+
and an nghttp3 recipe. Installing the modules does not enable listeners or create
an OpenACS instance.

For the complete application stack, see the [OpenACS recipe](../openacs/README.md)
and [PostgreSQL server recipe](../postgresql/README.md). Database and instance
initialization are separate from package installation.

Upstream references: [OpenACS releases](https://openacs.org/projects/openacs/download/),
[NaviServer/OpenACS installer](https://github.com/gustafn/install-ns), and
[PostgreSQL source installation](https://www.postgresql.org/docs/16/install-make.html).
