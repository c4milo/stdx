# bench-template

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| table | 139342 | 21.787 ± 5.1% | 28.099 ± 8.5% | 815.530 ± 1.9% | 306.154 ± 6.7% | 28.235 ± 5.2% | 393.742 ± 3.0% | 987.474 ± 32.1% | 3206.432 ± 2.2% | 375.736 ± 1.9% | 115.554 ± 2.8% | 96.315 ± 6.9% | 1.532 ± 1.1% |
| text | 66863 | 4.187 ± 4.2% | 3.609 ± 2.1% | 185.033 ± 6.3% | 20.171 ± 3.7% | 23.816 ± 11.3% | 4.204 ± 0.7% | 51.839 ± 0.9% | 72.715 ± 1.4% | 43.969 ± 5.2% | 39.064 ± 9.2% | 48.484 ± 8.1% | 0.767 ± 6.3% |
| order | 1026 | 0.081 ± 0.9% | 0.104 ± 3.5% | 4.135 ± 7.4% | 1.551 ± 8.3% | 0.101 ± 1.5% | 1.558 ± 2.8% | 5.822 ± 4.2% | 11.321 ± 2.5% | 1.475 ± 2.0% | 0.423 ± 4.6% | 0.248 ± 3.1% | 0.012 ± 1.0% |
