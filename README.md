# BloodSend

[![release](https://github.com/jaxjixmix/bloodsend/actions/workflows/release.yml/badge.svg)](https://github.com/jaxjixmix/bloodsend/actions/workflows/release.yml)

**A Bruno-compatible API client written in [Blood](https://github.com/anomalyco/blood)** — a clean-room rewrite of the Bruno API client's core in Blood.

> Status: `0.4.0` — CLI + native desktop GUI + MCP server. Parses and sends real Bruno collections (`.bru` + `environments/*.bru`).
> Why this project: [`docs/picks.md`](docs/picks.md) · candidate research: [`docs/research/blood-rewrite-candidates.md`](docs/research/blood-rewrite-candidates.md)

## GUI

| Bloody (default) | Neutral |
|---|---|
| ![BloodSend GUI — Bloody theme](docs/screenshots/gui-bloody.png) | ![BloodSend GUI — Neutral theme](docs/screenshots/gui-neutral.png) |

Native window (`gui.blood`, `look.blood`): request sidebar, editable URL, Send (`⌘↩`), response viewer (status, timing, pretty JSON), environment switcher, live theme switch. Both themes ship in the same binary; window chrome follows (`Dark`/`Light`).

## What works today

**Native GUI (`bloodsend ui`)**
- One binary (`ui` + `ui.app`): request sidebar, editable request URL, Send (`Cmd+Enter`), response viewer (status, timing, pretty JSON, truncation), environment switcher, theme switcher.
- **Two themes:** **Bloody** (default — deep oxblood/charcoal with crimson accent) and **Neutral** (clean light theme, no red). Switch in the header; window chrome follows (`Dark`/`Light`).
- `bloodsend ui examples/bruno-demo --env Public` (default Bloody) · add `--theme neutral` to start in the non-bloody theme.
- WASM web build is still deferred (native first); see Roadmap.

**Bruno collections (`.bru`)**
- Open a collection directory (with `bruno.json`, `collection.bru`, request `.bru` files, subfolders) or a single `.bru` request.
- Request blocks: `meta` (name/type/seq), method blocks `get`/`post`/`put`/`patch`/`delete`/`head`/`options` with `url`, `body`, `auth`.
- `headers`, `params:query` (URL-encoded after variable substitution), `params:path` (`:id` replacement), and `~`-disabled pairs skipped.
- Bodies: `body:json`, `body:text`, `body:xml`, `body:sparql`, `body:form-urlencoded`, `body:graphql` + `body:graphql:vars` (JSON payload), `body:multipart-form` with `@file(path)` and `@contentType(...)` (auto `Content-Type` when absent).
- Auth: `auth:bearer`, `auth:basic`, `auth:apikey` (header or `queryparams`), `auth:oauth2` (`client_credentials` / `password` token fetch; access token applied as header or query), only when the method block selects that auth mode, like Bruno.
- `collection.bru`: collection headers and `vars:pre-request`; `folder.bru` per subfolder (inherited headers + vars); request-level `vars:pre-request`.
- `bruno.json` collection name; requests loaded in `meta.seq` order.
- `{{process.env.NAME}}` placeholders resolved from the host environment (request strings and variable values; missing request env vars fail clearly).
- `assert` blocks evaluated by `bloodsend run`: `res.status`, `res.body`, `res.body.<json.path>`, `res.headers.<name>` with `eq/neq/gt/gte/lt/lte/contains/notContains/startsWith/endsWith/matches/isDefined/…`; prints `checks passed/total` and exits 1 on failure.
- **Exports:** `bloodsend export curl <collection-dir|file.bru> [--env NAME|FILE] [--var K=V]... [--out FILE]` (shell-quoted runnable curl; variables resolved when available, raw fallback), `bloodsend export postman <collection-dir|file.bru> [--out FILE]` (Postman v2.1 JSON; round-trips through `import postman`).
- **MCP server:** `bloodsend mcp [--collection DIR]` runs an MCP stdio server with tools `list_requests`, `get_request`, `list_environments`, `send_request` (env + vars, records history, evaluates assertions), `list_history`, `show_history` — for agents (scripts are not run by `send_request`).
- **CI reporter:** `bloodsend run <dir> --reporter-json FILE` writes a JSON report (`collection`, `env`, `total`, `passed`, `failed`, per-case status/duration/assertions/errors); exit code 0 pass / 1 failures / 2 usage.
- **Imports** (`bloodsend import <format> <source> [--out DIR] [--name NAME]`): `curl` commands (flags `-X -H -d -u -A -b --url --json`, stdin `-`), Postman v2.1 JSON, Insomnia v4 JSON, OpenAPI JSON (`paths` methods, `servers[0].url`, `{param}`→`:param`, JSON requestBody example) → writes a Bruno collection (`bruno.json` + `.bru`).
- History: every sent request (`send`/`run`/`ui`) appends to `~/.bloodsend/history.jsonl` (response bodies capped at 64 KiB). `bloodsend history list [count]`, `show <index|id>`, `replay <index|id>`, `diff <a> <b>` (LCS line diff).
- Secrets: `bloodsend secret set <name> [value|stdin]`, `get`, `delete` via the macOS Keychain (`ui.desktop.CredentialHost`, service `bloodsend`).
- `script:pre-request` / `script:post-response` executed by `bloodsend run` through an optional local **Node.js** fallback (`bru.getVar/setVar`, `req.getUrl/setHeader/setBody`, `res.getBody/setBody`, runtime vars persist across a run; requires `node` in PATH). `send` and the GUI do not run scripts yet; JS `tests { test(...) }` blocks are not executed — use `assert` blocks.
- Environments: `environments/<Name>.bru` resolved via `--env Name` (searches the collection root when sending a single nested `.bru` file), or any env file path.
- `annotations` (`@description`, `@number`, `@boolean`, `@object`), `'''...'''` multiline values, `vars:secret` lists, scripts/tests/docs/assert blocks are parsed and safely ignored.
- Commands: `bloodsend list`, `bloodsend send`, and `bloodsend run` (runs every request in a collection).

**Simple `.http` files are still supported** — `###` separated requests, `@var = value`, `KEY=VALUE` env files, `{{var}}` substitution.

**General**
- HTTP/HTTPS over Blood `http` (`http.Client.Reactor`) and `tls.awslc` (AWS-LC); local `http://` and private IPs allowed for dev APIs.
- Pretty JSON bodies, status + elapsed time, `--verbose` shows the actual substituted request and response headers.
- `--var KEY=VALUE` overrides; precedence: collection vars → env vars → request vars → `--var`.
- 46 tests across the `.http` parser, `.bru` parser/converter, assertions, history JSON/diff, importers/exporters, run report, MCP schemas, themes, multipart, GraphQL, OAuth2, process.env, env vars, and stub-backed HTTP execution.

Not yet: JS `tests { test(...) }` blocks, scripts in `send`/GUI, OAuth2 `authorization_code` browser flow, `body:file`, history in the GUI, OpenAPI YAML (JSON only), and WASM.

## Quick start

Requires Blood `0.0.30` (`export PATH="$HOME/.blood/bin:$PATH"`).  
Prebuilt downloads (releases attach automatically via GitHub Actions): https://github.com/jaxjixmix/bloodsend/releases

| Platform | Asset |
|---|---|
| macOS arm64 | `BloodSend-<version>-arm64.dmg` — contains **BloodSend.app** (drag to Applications) + CLI installer + examples |
| Linux x86_64 | `BloodSend-<version>-linux-x86_64.tar.gz` |
| Linux arm64 | `BloodSend-<version>-linux-arm64.tar.gz` |

**macOS app install:** open the DMG, drag **BloodSend.app** to Applications, then right-click → Open the first time (ad-hoc signed, not notarized). The app opens the bundled bruno-demo collection from `~/Library/Application Support/BloodSend/collection`; set `BLOODSEND_COLLECTION=/path/to/collection` to open your own. Double-click `Install BloodSend CLI.command` if you also want the `bloodsend` CLI in `/usr/local/bin`.

Windows is not packaged yet (Blood's Windows target is experimental). Tag a release (`git tag vX.Y.Z && git push --tags`) or run the **release** workflow manually (`gh workflow run release.yml -f tag=vX.Y.Z`) to build + attach everything automatically.

```sh
blood test
blood build -o ./bloodsend

./bloodsend list examples/bruno-demo
./bloodsend send examples/bruno-demo repo --env Public
./bloodsend send examples/bruno-demo "create thing" --env Public --verbose
./bloodsend send examples/bruno-demo/requests/auth-bearer.bru --env Public
./bloodsend run examples/bruno-demo --env Public
./bloodsend ui examples/bruno-demo --env Public          # native GUI (Bloody theme default)
./bloodsend ui examples/bruno-demo --env Public --theme neutral
./bloodsend history list
./bloodsend mcp --collection examples/bruno-demo           # MCP stdio server for agents
```

`examples/bruno-demo/` is a Bruno-format collection:

```
examples/bruno-demo/
  bruno.json
  collection.bru              # X-Collection header + collection_var
  environments/Public.bru     # base, echo, token
  repo.bru                    # GET {{base}}/repos/anomalyco/blood
  requests/anything.bru       # POST {{echo}}/anything?page=2&q=hello world (json body)
  requests/auth-bearer.bru    # GET {{echo}}/headers with auth: bearer
```

The old `.http` demo is at `examples/demo.http`.

## `.bru` coverage details

- Blocks are `name { ... }` (dictionary or raw text) or `name [ ... ]` (list, e.g. `vars:secret`). Closing delimiters must sit in column 0, matching Bruno's own grammar.
- Dictionary pairs parse `key: value`; quoted keys, `~` disabled pairs, annotations, and `'''` multiline values are supported.
- Text bodies (`body:json`, `body:text`, `body:xml`, `body:sparql`, `body:graphql`) are outdented by their common indentation.
- GraphQL (`body:graphql` + `body:graphql:vars` → JSON payload) and multipart (`body:multipart-form`, `@file(...)`, `@contentType(...)`) are supported; `body:file` and OAuth2 `authorization_code` remain unsupported.
- `bruno.json` name is parsed; requests are ordered by `meta.seq`; collection/folder vars and headers are inherited.
- `{{process.env.NAME}}` is resolved in request fields and variable values (envproc.blood); missing request env vars fail clearly.

## Footprint vs Bruno

Measured 2027-01-02 on macOS arm64 — full method and caveats in [`docs/size-memory.md`](docs/size-memory.md).

| | BloodSend 0.2.0 (CLI) — 0.4.0 full binary is 5.82 MiB | Bruno 4.4.0 |
|---|---|---|
| Binary / app | **3.23 MiB** | **167 MiB** zip → **539 MiB** installed `.app` |
| CLI install | same binary | **283 MB** `node_modules` + **116 MiB** Node |
| Max RSS: local POST | **2.58 MiB** | 252.5 MiB |
| Max RSS: HTTPS GET | **18.0 MiB** | 254.7 MiB |
| Wall time: local POST | ~0.00 s | 1.60 s |

Caveat: the 0.2.0 CLI numbers are the lightest build; 0.4.0 (native GUI + MCP + history + importers, 6.10 MB / 5.82 MiB) is still ~88× smaller than the installed Bruno app. Bruno remains ahead in JS scripting/tests, OAuth2 authorization_code, body:file, OpenAPI YAML and WASM.

## Architecture

```
request.blood     .http parser, vars/env, prepare (query/form/body encoding)
bru.blood         Bruno .bru parser, request converter, collection walker, env loader
client.blood      HTTP execution via pkg/http (+ OAuth2 token fetch / prepare_with_auth)
assertions.blood  Bruno assert blocks: res.status/body/json path/headers, operators
scripting.blood   JS pre/post scripts via optional Node.js fallback shim
envproc.blood     {{process.env.NAME}} resolution
history.blood     ~/.bloodsend/history.jsonl, replay request rebuild, LCS diff
report.blood      RunReport JSON for run --reporter-json
imports.blood     curl / Postman / Insomnia / OpenAPI JSON -> Bruno writer
exporting.blood   curl commands + Postman v2.1 export
look.blood        Bloody (default) + Neutral palettes, window chrome themes
gui.blood         Native GUI (ui + ui.app): sidebar, URL editor, send, response, env/theme switch
mcpserver.blood   MCP stdio server (mcp + mcp.stdio): 6 tools
main.blood        CLI: list/send/run/ui/history/secret/import/export/mcp, dispatch, output
```

Dependencies (`package.blood`): `http`, `tls.awslc`, `regex`, `mcp`, `mcp.stdio`, `ui`, `ui.app`, `ui.tokens`, `ui.desktop`. Cleartext `http://` and private IPs are enabled in the reactor config for local development.

## Roadmap status (0.4.0)

**Shipped**
1. **Native UI** (`ui` + `ui.app`): request sidebar, editable URL, Send (`⌘↩`), response viewer, env switcher, theme switcher — Bloody (default) + Neutral, window chrome follows. One binary.
2. **Bruno depth**: API-key/ bearer/basic auth, OAuth2 `client_credentials`/`password`, path params, query params, multipart/file bodies, GraphQL, form/text/xml/sparql bodies, `folder.bru`, `collection.bru`, `bruno.json` name, `seq` ordering, `process.env`.
3. **Scripts + assertions**: `assert` blocks (`run`) and JS `script:pre-request`/`post-response` via Node.js fallback (runtime vars chain across requests).
4. **History + secrets**: `~/.bloodsend/history.jsonl`, `history list/show/replay/diff`, macOS Keychain `secret set/get/delete`.
5. **Import/export + CI**: curl/Postman/Insomnia/OpenAPI JSON → Bruno collection; `.bru` → curl/Postman; `run --reporter-json`.
6. **Agent-native**: `bloodsend mcp` MCP stdio server (list/get requests, envs, send_request, history).

**Deferred / not yet**
- WASM web build (native first); JS `tests { test(...) }` blocks; scripts in `send`/GUI; OAuth2 `authorization_code`; `body:file`; history view in GUI; OpenAPI YAML; OpenAPI export beyond Postman/curl.

## Safety notes

- Blood is pre-alpha; crypto/TLS are marked unaudited upstream. `tls.awslc` is the AWS-LC-backed TLS layer.
- Don't commit real secrets. `examples/bruno-demo/environments/Public.bru` is a dummy value; use `--var` or an untracked env file.

## Research

- `docs/picks.md` — the selected pick and why
- `docs/research/blood-rewrite-candidates.md` — full candidate brief (with sources)
- `docs/research/blood-rewrite-candidates.provenance.md` — method + caveats
