# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436147972 |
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
| table | 139342 | 37.553 ± 2.2% | 50.813 ± 1.0% | 1412.130 ± 0.7% | 505.491 ± 0.4% | 62.969 ± 2.4% | 619.940 ± 0.7% | 1601.323 ± 2.1% | 4683.116 ± 2.8% | 655.863 ± 1.3% | 196.253 ± 1.4% | 228.585 ± 5.7% | 4.512 ± 0.5% |
| text | 66863 | 8.032 ± 0.7% | 7.445 ± 2.6% | 346.207 ± 0.7% | 53.216 ± 0.2% | 48.048 ± 68.0% | 8.076 ± 60.0% | 156.497 ± 39.6% | 128.180 ± 78.7% | 84.307 ± 19.6% | 69.776 ± 1.3% | 106.343 ± 2.7% | 2.186 ± 1.5% |
| order | 1026 | 0.127 ± 1.5% | 0.189 ± 2.2% | 6.770 ± 1.8% | 2.469 ± 0.8% | 0.206 ± 1.5% | 2.487 ± 1.1% | 8.847 ± 1.6% | 16.416 ± 3.1% | 2.626 ± 2.7% | 0.730 ± 1.4% | 0.537 ± 2.4% | 0.025 ± 1.1% |
