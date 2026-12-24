# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436144457 |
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
| table | 139342 | 46.388 ± 0.2% | 51.105 ± 1.2% | 1321.313 ± 0.3% | 528.875 ± 0.5% | 52.137 ± 0.9% | 637.177 ± 0.7% | 1703.568 ± 0.5% | 4694.382 ± 3.5% | 684.176 ± 2.0% | 170.303 ± 0.7% | 157.497 ± 1.8% | 2.297 ± 0.4% |
| text | 66863 | 6.257 ± 1.6% | 10.196 ± 0.5% | 378.298 ± 0.3% | 47.797 ± 0.4% | 35.273 ± 5.5% | 32.205 ± 0.8% | 111.545 ± 0.9% | 118.512 ± 1.5% | 92.656 ± 0.7% | 59.877 ± 3.5% | 122.621 ± 0.5% | 0.837 ± 0.3% |
| order | 1026 | 0.154 ± 0.2% | 0.170 ± 0.3% | 6.222 ± 0.6% | 2.589 ± 0.1% | 0.170 ± 0.5% | 2.709 ± 0.9% | 9.749 ± 1.9% | 17.282 ± 3.8% | 2.593 ± 4.6% | 0.654 ± 0.4% | 0.480 ± 0.5% | 0.018 ± 0.5% |
