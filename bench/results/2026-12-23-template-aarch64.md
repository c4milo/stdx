# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436134117 |
| Date | 2026-12-23 |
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
| table | 139342 | 36.084 ± 0.0% | 38.423 ± 1.3% | 1165.647 ± 0.4% | 374.102 ± 0.3% | 38.231 ± 1.8% | 571.224 ± 0.3% | 1310.448 ± 1.1% | 3587.376 ± 1.8% | 467.090 ± 1.7% | 124.724 ± 2.3% | 143.412 ± 0.2% | 1.605 ± 0.1% |
| text | 66863 | 6.709 ± 0.4% | 9.663 ± 0.3% | 374.463 ± 0.3% | 36.210 ± 8.2% | 34.605 ± 14.3% | 27.864 ± 14.0% | 142.193 ± 0.2% | 91.928 ± 0.7% | 75.422 ± 9.0% | 51.191 ± 2.3% | 126.608 ± 0.4% | 0.725 ± 0.5% |
| order | 1026 | 0.127 ± 0.3% | 0.134 ± 4.7% | 5.524 ± 0.1% | 2.019 ± 0.1% | 0.122 ± 0.5% | 2.292 ± 1.0% | 8.425 ± 0.4% | 12.756 ± 4.9% | 1.897 ± 0.8% | 0.509 ± 3.7% | 0.393 ± 0.3% | 0.014 ± 0.0% |
