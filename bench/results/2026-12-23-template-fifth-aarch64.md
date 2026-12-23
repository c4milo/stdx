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
| table | 139342 | 46.417 ± 0.3% | 50.998 ± 1.2% | 1282.075 ± 0.4% | 530.309 ± 0.5% | 52.107 ± 1.3% | 637.825 ± 0.9% | 1708.018 ± 0.9% | 4663.167 ± 4.1% | 660.416 ± 3.4% | 169.005 ± 1.1% | 157.095 ± 3.2% | 2.295 ± 0.6% |
| text | 66863 | 6.292 ± 1.3% | 10.188 ± 0.8% | 383.209 ± 0.1% | 47.604 ± 0.3% | 35.255 ± 5.6% | 31.963 ± 0.5% | 112.227 ± 0.8% | 116.860 ± 1.5% | 91.665 ± 1.2% | 60.109 ± 3.5% | 123.519 ± 2.9% | 0.836 ± 0.4% |
| order | 1026 | 0.155 ± 0.4% | 0.171 ± 0.2% | 6.167 ± 0.7% | 2.590 ± 0.2% | 0.170 ± 0.4% | 2.674 ± 0.1% | 9.683 ± 1.1% | 16.674 ± 3.1% | 2.578 ± 4.5% | 0.654 ± 0.4% | 0.479 ± 0.3% | 0.018 ± 0.5% |
