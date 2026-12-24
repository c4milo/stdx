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
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436137589 |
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
| table | 139342 | 37.049 ± 1.7% | 38.367 ± 0.7% | 1209.279 ± 0.1% | 378.725 ± 0.3% | 38.199 ± 0.5% | 573.341 ± 0.4% | 1323.480 ± 0.5% | 3726.527 ± 3.1% | 478.992 ± 0.9% | 124.377 ± 0.4% | 143.505 ± 0.4% | 1.616 ± 0.2% |
| text | 66863 | 6.718 ± 1.0% | 9.689 ± 0.1% | 344.149 ± 0.0% | 36.267 ± 0.4% | 34.654 ± 1.2% | 27.891 ± 0.6% | 138.037 ± 3.2% | 92.109 ± 1.2% | 75.404 ± 3.9% | 51.285 ± 3.0% | 129.016 ± 0.1% | 0.728 ± 0.9% |
| order | 1026 | 0.130 ± 0.5% | 0.134 ± 1.4% | 5.454 ± 0.3% | 2.032 ± 0.7% | 0.122 ± 1.7% | 2.284 ± 1.0% | 8.376 ± 0.4% | 13.264 ± 4.6% | 1.960 ± 5.7% | 0.509 ± 2.6% | 0.391 ± 0.9% | 0.014 ± 0.1% |
