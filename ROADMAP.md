# BloodSend roadmap build (Bruno parity + Blood-native)

Working checklist for the Ralph loop. Repo: `/Users/mojics/Projects/bloodsend`.

## Ground rules

- Before each step: `cd ~/Projects/bloodsend && export PATH="$HOME/.blood/bin:$PATH"`.
- Keep `blood test && blood check` green; rebuild with `blood build -o ./bloodsend` after changes.
- Do not regress Bruno `.bru` collection compat (0.2.0) or legacy `.http` support.
- Commit + push after each coherent step; update this checklist and the loop `.ralph` file.
- Prefer reusing Blood first-party packages (`blood pkg search`, `blood map --sig`).

## Checklist

- [x] A. Native UI (`ui` + `ui.app`): `bloodsend ui <collection-dir>` — collection/request sidebar, request details, send, response viewer, env switcher; one binary. Two professional themes: **bloody (default)** and **non-bloody neutral**, switchable in-app. **(shipped 0.3.0; WASM web build deferred)**.
- [x] B1. Bruno depth: API-key auth (header/queryparams), path params, `folder.bru` (headers + vars inherited), `bruno.json` name, `seq` request ordering — shipped; config subsets beyond name still not parsed.
- [ ] B2. Bruno depth: multipart/file bodies, GraphQL bodies, OAuth2 (at least client-credentials/password token fetch or clear support).
- [ ] B3. Bruno depth: `process.env` resolution in variables.
- [ ] C. Scripts/tests: declarative `assert` runner (res.status / res.body / res.headers) with pass/fail reporting; JS pre/post scripting implemented (engine or documented compatible fallback).
- [ ] D. History + saved responses: `~/.bloodsend/history.jsonl`, `bloodsend history list/show/replay/diff`; Keychain secret storage via `ui.desktop`.
- [ ] E1. Import: curl, Postman, Insomnia, OpenAPI (JSON; YAML if yaml pkg) -> `.bru` collection.
- [x] E2. Export: `.bru` -> curl/Postman (`bloodsend export curl|postman`); `bloodsend run --reporter-json <path>` JSON report + exit codes — shipped.
- [ ] F. `bloodsend mcp`: MCP stdio server exposing collections/requests/send/history tools to agents.
- [ ] G. Update README + `docs/picks.md` + DMG release when shipped; final verification clean.

## Verification

- `blood test` → all pass (17 baseline + new tests)
- `blood check` → ok
- `blood build -o ./bloodsend` → ok
- Bruno demo (`examples/bruno-demo`): `list`, `send repo --env Public`, `run --env Public` work
- New features: CLI smoke commands documented in loop Notes

## Final Verification

- Command: `cd ~/Projects/bloodsend && export PATH="$HOME/.blood/bin:$PATH" && blood test && blood check && blood build --release -o ./bloodsend-release && ./bloodsend --help`
- Working directory: `/Users/mojics/Projects/bloodsend`
- Required preserved artifacts: `bloodsend-release`, `examples/bruno-demo`, `package.lock`
- Result: PASS — `blood test` 46 passed / 0 failed; `blood check` ok; `blood build --release -o ./bloodsend-release` ok (6,104,094 bytes, `bloodsend 0.4.0`); `./bloodsend --help` lists all commands (list/send/run/ui/history/secret/import/export/mcp).
- Env: `PATH="$HOME/.blood/bin:$PATH"` (Blood 0.0.30)
- Release: https://github.com/jaxjixmix/bloodsend/releases/tag/v0.4.0 ; DMG `dist/BloodSend-0.4.0-arm64.dmg` (3,559,681 bytes, sha256 3cc099c43b1dc45ed16a515c7465d890f38f31c5d19a3126d0b611f2e06e27bc)

## Notes
- 2027-01-02 (iter 9 / G): README, AGENTS, docs/picks, docs/size-memory updated (0.4.0, 46 tests, footprint 5.82 MiB full binary, deferred list). DMG rebuilt + verified + GitHub release v0.4.0 published. Final verification PASS (46 tests, check ok, release build ok). Loop complete; deferred: WASM, JS tests blocks, scripts in send/GUI, OAuth2 authorization_code, body:file, GUI history view, OpenAPI YAML.
- 2027-01-02 (iter 8): F shipped — mcpserver.blood using first-party mcp + mcp.stdio; 6 tools; `bloodsend mcp [--collection DIR]`; send_request resolves env/vars/process.env/oauth, records history, evaluates assertions (scripts not run). Verified via Python JSON-RPC stdio client: initialize 2025-06-18, tools/list (6), list_requests (4), list_environments (Public), send_request repo (200, 588 ms), list_history. Tests 46 pass; version 0.4.0.
- 2027-01-02 (iter 7): E2 shipped — exporting.blood (curl shell-quoted formatter; Postman v2.1 structs + roundtrip); report.blood RunReport; CLI `export curl|postman [--out]` and `run --reporter-json`; cmd_run builds per-case report (status/duration/assertions/errors, passed flag). Verified: dir curl export prepared; Postman export -> import roundtrip 4 requests; reporter JSON total 4 passed 4; 45 tests pass.
- 2027-01-02 (iter 6): E1 shipped — imports.blood: curl tokenizer/parser (flags/headers/data/basic/json/stdin), Postman v2.1 (items, nested folders, headers, raw/urlencoded/formdata body, bearer auth), Insomnia v4 (request resources), OpenAPI JSON subset (paths/methods, servers base, path params, requestBody example); Bruno writer render_bru + write_collection (bruno.json + sanitized .bru files); CLI `import`. Verified: 42 tests pass; CLI imports for all 4 formats listed/curl-import sent to httpbin 200.
- 2027-01-02: D shipped — history.blood (Entry JSONL, record cap 64K, LCS line diff) + CLI history list/show/replay/diff; every send/run/ui response records; secrets.blood via ui.desktop.CredentialHost (Keychain set/get/delete with stdin value support + KeychainSys/Live in main). Verified: history list/show/diff/replay against GitHub+httpbin, replay appends new entry; Keychain set/get/delete + stdin + not-found error. Tests 37 pass.
- 2027-01-02: C shipped — assertions.blood (parse/evaluate/checks, 3 tests) wired into `run` (checks x/y, ✗ details, exit 1); scripting.blood runs script:pre-request/post-response via local Node shim (fs/process/env), runtime vars chain across requests. Verified: demo run checks 2/2,2/2,2/2,3/3; temp fail collection exits 1 with ✗ lines; script chaining collection: pre header + post captured variable used by next request, checks 2/2 both. Tests 35 pass.
- 2027-01-02: B3 shipped — envproc.blood resolves {{process.env.NAME}} in url/headers/query/form/body/multipart/oauth2 + vars; wired into CLI + GUI via resolve_vars/resolve_request before prepare_with_auth. Verified: 31 tests pass, live httpbin request via process.env URL/header, env-file value via process.env, missing var errors clearly.
- 2027-01-02: B2 shipped — multipart form-data (text + files + content types), GraphQL JSON payloads, OAuth2 client_credentials/password token fetch (header/query). Verified: 29 tests pass, httpbin multipart upload echoes form+file, live local OAuth2 token fetch sends Bearer tok-live, GraphQL body unit-tested. Commits pushed.
- 2027-01-02: B1 shipped — apikey auth, params:path replacement, folder.bru headers+vars inheritance, bruno.json name, seq sorting. Verified: 23 tests pass, list orders demo by seq (repo, auth bearer, anything), httpbin POST shows X-Folder header + folder_var body.
- 2027-01-02: A shipped — `bloodsend ui <dir> [--env] [--theme bloody|neutral]` in `gui.blood`; themes in `look.blood` (Bloody default, Neutral light, window chrome follows, in-app switch). Verified: `blood test` 20 pass, `blood check` ok, UI process launches with demo collection. WASM deferred.

(append progress, decisions, blockers)

## Design requirement (user)
- GUI ships two professionally designed themes: a bloody theme as the default, and a non-bloody theme (clean neutral). User can switch themes in-app; choice can persist.
