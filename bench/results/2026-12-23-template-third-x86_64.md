# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1021-aws |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436140855 |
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
| table | 139342 | 30.821 ± 2.1% | 41.422 ± 1.2% | 1118.102 ± 0.4% | 404.998 ± 1.5% | 48.972 ± 4.9% | 474.046 ± 0.7% | 1192.045 ± 0.9% | 3562.489 ± 0.9% | 507.589 ± 1.5% | 146.676 ± 1.8% | 182.383 ± 6.2% | 3.617 ± 0.3% |
| text | 66863 | 6.332 ± 0.2% | 5.997 ± 0.9% | 252.729 ± 0.3% | 27.023 ± 1.8% | 23.966 ± 0.9% | 6.606 ± 1.1% | 64.777 ± 0.6% | 102.434 ± 0.5% | 63.131 ± 1.2% | 56.899 ± 1.5% | 57.198 ± 0.8% | 1.745 ± 0.3% |
| order | 1026 | 0.099 ± 1.3% | 0.139 ± 0.7% | 5.242 ± 0.8% | 1.998 ± 0.4% | 0.155 ± 0.6% | 1.908 ± 0.4% | 6.808 ± 0.4% | 12.537 ± 1.0% | 2.025 ± 1.9% | 0.539 ± 3.7% | 0.415 ± 0.9% | 0.020 ± 0.8% |
