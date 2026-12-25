# bench-template

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
| askama | 0.16.1, rustc 1.100.0 |
| MiniJinja | 3.1.0, rustc 1.100.0 |
| Handlebars | 6.4.4, rustc 1.100.0 |
| Go html/template | 1.27.4 |
| templ | 0.3.1118, Go 1.27.4 |
| quicktemplate | 1.8.0, Go 1.27.4 |
| zt | 061e59d |
| zmpl | 0cb5ef8 |
| ztl | ab5782e |

## One page, µs

| Page | Bytes | stdx | zt | zmpl | ztl | askama | MiniJinja | Handlebars | Go html/template | templ | quicktemplate | std print | one copy |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| table | 139342 | 46.491 ± 0.5% | 51.160 ± 0.4% | 1283.109 ± 2.7% | 530.993 ± 1.2% | 52.997 ± 1.5% | 637.806 ± 0.9% | 1729.872 ± 0.6% | 4856.201 ± 6.3% | 680.078 ± 5.6% | 169.240 ± 1.6% | 157.167 ± 0.7% | 2.296 ± 0.3% |
| text | 66863 | 6.245 ± 2.1% | 10.188 ± 0.6% | 383.710 ± 0.5% | 47.609 ± 0.1% | 35.274 ± 5.6% | 31.980 ± 0.8% | 112.139 ± 1.1% | 117.059 ± 0.8% | 92.039 ± 0.2% | 60.092 ± 3.3% | 122.681 ± 0.5% | 0.838 ± 0.3% |
| order | 1026 | 0.155 ± 0.2% | 0.170 ± 0.5% | 6.185 ± 0.8% | 2.595 ± 0.1% | 0.169 ± 0.4% | 2.699 ± 0.2% | 9.724 ± 1.0% | 16.983 ± 2.9% | 2.652 ± 2.4% | 0.659 ± 1.5% | 0.481 ± 0.6% | 0.019 ± 0.4% |
