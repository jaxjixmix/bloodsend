# BloodSend

**A Bruno-compatible API client written in [Blood](https://github.com/anomalyco/blood)** — a clean-room rewrite of the Bruno API client's core in Blood.

> Status: `0.4.0` — CLI + native desktop GUI + MCP server. Parses and sends real Bruno collections (`.bru` + `environments/*.bru`).
> Why this project: [`docs/picks.md`](docs/picks.md) · candidate research: [`docs/research/blood-rewrite-candidates.md`](docs/research/blood-rewrite-candidates.md)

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

```sh
blood test
blood build -o ./bloodsend

./bloodsend list examples/bruno-demo
./bloodsend send examples/bruno-demo repo --env Public
./bloodsend send examples/bruno-demo "create thing" --env Public --verbose
./bloodsend send examples/bruno-demo/requests/auth-bearer.bru --env Public
./bloodsend run examples/bruno-demo --env Public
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
- GraphQL bodies, multipart/file bodies fail with a clear "not supported yet" message.
- `bruno.json` is currently only recognized as a directory marker (collection name comes from the folder path); request order follows filesystem listing.
- Environment values containing `{{process.env.X}}` are passed through literally (no `process.env` resolution yet).

## Footprint vs Bruno

Measured 2027-01-02 on macOS arm64 — full method and caveats in [`docs/size-memory.md`](docs/size-memory.md).

| | BloodSend 0.2.0 (CLI) | Bruno 4.4.0 |
|---|---|---|
| Binary / app | **3.23 MiB** | **167 MiB** zip → **539 MiB** installed `.app` |
| CLI install | same binary | **283 MB** `node_modules` + **116 MiB** Node |
| Max RSS: local POST | **2.58 MiB** | 252.5 MiB |
| Max RSS: HTTPS GET | **18.0 MiB** | 254.7 MiB |
| Wall time: local POST | ~0.00 s | 1.60 s |

Caveat: BloodSend is a CLI MVP; Bruno ships GUI, scripting, assertions, multipart, GraphQL and OAuth2. The native GUI is on the roadmap.

## Architecture

```
request.blood   pure parser + variables + prepared request (query/form/body substitution & encoding)
bru.blood       Bruno `.bru` parser, request converter, collection/env loaders, collection walker
client.blood    HTTP execution via pkg/http Client (prepared requests + stub tests)
main.blood      CLI: list/send/run/help/version, option parsing, env/base lookup, output
```

Dependencies (`package.blood`): `http` and `tls.awslc` (FFI, AWS-LC). Cleartext `http://` and private IPs are enabled in the reactor config for local development.

## Roadmap (toward Bruno parity + Blood-native)

1. **Native UI** (`ui` + `ui.app`): collection sidebar, request editor, response viewer, env switcher — one binary, plus a WASM web build later.
2. **Bruno feature depth**: OAuth2 / API-key auth, path params, multipart/file bodies, GraphQL, `folder.bru`, `bruno.json` name/config, `process.env`, request ordering by `seq`.
3. **Scripts + tests**: JS pre-request/post-response scripting and assertion runner compatibility (Bruno uses a JS sandbox; Blood's `lua` package or community JS runtimes are options).
4. **History + saved responses**, replay/diff; secret storage via `ui.desktop` Keychain.
5. **Import/export** (Postman/Insomnia/OpenAPI/curl), CLI output formats for CI (`--reporter-json`).
6. **Agent-native**: `bloodsend mcp` MCP server exposing collections/requests/responses to agents.

## Safety notes

- Blood is pre-alpha; crypto/TLS are marked unaudited upstream. `tls.awslc` is the AWS-LC-backed TLS layer.
- Don't commit real secrets. `examples/bruno-demo/environments/Public.bru` is a dummy value; use `--var` or an untracked env file.

## Research

- `docs/picks.md` — the selected pick and why
- `docs/research/blood-rewrite-candidates.md` — full candidate brief (with sources)
- `docs/research/blood-rewrite-candidates.provenance.md` — method + caveats
