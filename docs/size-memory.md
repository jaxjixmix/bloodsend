# Size, storage and memory vs Bruno (v4.4.0)

*Measured 2027-01-02 on macOS arm64 (Apple Silicon) with `/usr/bin/time -l`.*

> **Not apples-to-apples yet.** BloodSend `0.2.0` is a CLI MVP. Bruno v4.4.0 ships a full Electron desktop app and a Node-based CLI with scripting, assertions, multipart, GraphQL and OAuth2. BloodSend's native GUI is on the roadmap.

## Binary / install footprint

| | BloodSend 0.2.0 | Bruno 4.4.0 |
|---|---|---|
| Main artifact | **3,388,926 B (3.23 MiB)** 0.2.0 CLI release binary; **6,104,094 B (5.82 MiB)** 0.4.0 full binary (GUI+MCP+history) | **175,153,705 B (167.0 MiB)** `bruno_4.4.0_arm64_mac.zip` → **565,316,758 B (539.1 MiB)** unzipped `Bruno.app` (653 files) |
| CLI install | included in the 3.23 MiB binary | `@usebruno/cli@4.4.0`: npm tarball contents 306,223 B (38 files), but **283 MB** `node_modules` (`du -sh`) + **121,306,800 B (115.7 MiB)** `node` binary (Node v24.19.0) |
| Tracked source | **119,193 B (~116 KiB)**, 2,111 lines of Blood (`.blood` + tests) | ~73 MiB source repository (GitHub reports `size: 74706` KB; 49.1k★) |

Savings:
- binary vs installed Bruno.app: **~167× smaller** (vs 167 MiB zip: **~52×**)
- binary vs Bruno CLI's `node_modules` + Node runtime (~399 MiB): **~123×**
- repo source: **~116 KiB** vs ~73 MiB GitHub repo size (different scope; informational)

## Memory (maximum resident set size) and wall time

| Workload | BloodSend 0.2.0 | Bruno CLI 4.4.0 | Saving |
|---|---|---|---|
| `--version` | 2,113,536 B (**2.0 MiB**), ~0.00 s | 258,146,304 B (**246.2 MiB**), 1.12 s | ~123× |
| `list`/parse only | 2,392,064 B (**2.28 MiB**), ~0.00 s | — | — |
| Local HTTP POST (`127.0.0.1:8765`) | 2,703,360 B (**2.58 MiB**), 0.00 s wall / 1 ms request | 264,814,592 B (**252.5 MiB**), 1.60 s wall / 33 ms request | **~98× memory** |
| HTTPS GET (api.github.com) | 18,923,520 B (**18.0 MiB**), ~0.20–0.28 s | 267,075,584 B (**254.7 MiB**), 1.50 s wall / 69 ms request | **~14× memory** |

- HTTPS costs BloodSend more RSS (AWS-LC TLS trust store / `tls.awslc`); still ~14× less than Bruno CLI.
- Bruno desktop memory was **not measured** (Electron/Chromium GUI); it will be well above the CLI's ~250 MiB baseline.
- BloodSend writes **no cache/history/DB** yet (zero persistent storage beyond the request/env files). Bruno desktop keeps its own app-data database.

## Method

- BloodSend: `blood build --release -o bloodsend-release`, binary 3,388,926 B, arm64 Mach-O; run with `/usr/bin/time -l`.
- Bruno CLI: `npm install @usebruno/cli@4.4.0` in a clean temp dir (283 MB `node_modules`), Node v24.19.0; run in the collection root with `/usr/bin/time -l`.
- Same local request (JSON POST + header) to `http://127.0.0.1:8765/anything` via a Python echo server; same HTTPS request `GET https://api.github.com/repos/anomalyco/blood` with `--env Public`.
- Bruno desktop: official v4.4.0 GitHub release asset `bruno_4.4.0_arm64_mac.zip` (175,153,705 B); unzipped size from `unzip -l` (565,316,758 B).
- "Savings" ratios computed from bytes above. Numbers are point-in-time snapshots and drift with releases.
