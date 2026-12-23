# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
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
| table | 139342 | 51.432 ± 0.7% | 58.278 ± 0.5% | 1154.981 ± 1.0% | 576.665 ± 1.3% | 70.280 ± 1.6% | 579.124 ± 3.4% | 1644.228 ± 1.3% | 5770.479 ± 2.9% | 727.842 ± 2.0% | 215.472 ± 0.4% | 238.455 ± 1.3% | 3.283 ± 0.7% |
| text | 66863 | 6.243 ± 2.9% | 7.009 ± 0.1% | 424.910 ± 0.6% | 33.820 ± 4.9% | 44.920 ± 0.5% | 8.352 ± 0.2% | 114.119 ± 1.3% | 128.202 ± 3.3% | 78.294 ± 2.8% | 69.508 ± 2.4% | 100.430 ± 0.3% | 1.533 ± 1.9% |
| order | 1026 | 0.232 ± 0.3% | 0.223 ± 16.8% | 5.575 ± 2.0% | 2.720 ± 2.7% | 0.205 ± 0.7% | 2.384 ± 1.1% | 8.587 ± 1.6% | 20.795 ± 12.4% | 2.853 ± 1.5% | 0.815 ± 3.7% | 0.478 ± 0.2% | 0.024 ± 11.4% |
