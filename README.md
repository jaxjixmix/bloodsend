# Bloodcall

**A Bruno-compatible API client written in [Blood](https://github.com/anomalyco/blood)** — a clean-room rewrite of the Bruno API client's core in Blood.

> Status: CLI MVP (`0.2.0`). Parses and sends real Bruno collections (`.bru` + `environments/*.bru`). The native GUI is next.
> Why this project: [`docs/picks.md`](docs/picks.md) · candidate research: [`docs/research/blood-rewrite-candidates.md`](docs/research/blood-rewrite-candidates.md)

## What works today

**Bruno collections (`.bru`)**
- Open a collection directory (with `bruno.json`, `collection.bru`, request `.bru` files, subfolders) or a single `.bru` request.
- Request blocks: `meta` (name/type/seq), method blocks `get`/`post`/`put`/`patch`/`delete`/`head`/`options` with `url`, `body`, `auth`.
- `headers`, `params:query` (URL-encoded after variable substitution), and `~`-disabled pairs skipped.
- Bodies: `body:json`, `body:text`, `body:xml`, `body:sparql`, `body:form-urlencoded` (auto `Content-Type` when absent).
- Auth: `auth:bearer`, `auth:basic` (only when the method block selects that auth mode, like Bruno).
- `collection.bru`: collection headers and `vars:pre-request`; request-level `vars:pre-request`.
- Environments: `environments/<Name>.bru` resolved via `--env Name` (searches the collection root when sending a single nested `.bru` file), or any env file path.
- `annotations` (`@description`, `@number`, `@boolean`, `@object`), `'''...'''` multiline values, `vars:secret` lists, scripts/tests/docs/assert blocks are parsed and safely ignored.
- Commands: `bloodcall list`, `bloodcall send`, and `bloodcall run` (runs every request in a collection).

**Simple `.http` files are still supported** — `###` separated requests, `@var = value`, `KEY=VALUE` env files, `{{var}}` substitution.

**General**
- HTTP/HTTPS over Blood `http` (`http.Client.Reactor`) and `tls.awslc` (AWS-LC); local `http://` and private IPs allowed for dev APIs.
- Pretty JSON bodies, status + elapsed time, `--verbose` shows the actual substituted request and response headers.
- `--var KEY=VALUE` overrides; precedence: collection vars → env vars → request vars → `--var`.
- 17 tests across the `.http` parser, `.bru` parser/converter, env vars, and stub-backed HTTP execution.

Not yet: scripts/tests/assertions execution, multipart/file bodies, GraphQL, OAuth2/API-key auth, path params, `folder.bru`, and the native GUI.

## Quick start

Requires Blood `0.0.30` (`export PATH="$HOME/.blood/bin:$PATH"`).

```sh
blood test
blood build -o ./bloodcall

./bloodcall list examples/bruno-demo
./bloodcall send examples/bruno-demo repo --env Public
./bloodcall send examples/bruno-demo "create thing" --env Public --verbose
./bloodcall send examples/bruno-demo/requests/auth-bearer.bru --env Public
./bloodcall run examples/bruno-demo --env Public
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
6. **Agent-native**: `bloodcall mcp` MCP server exposing collections/requests/responses to agents.

## Safety notes

- Blood is pre-alpha; crypto/TLS are marked unaudited upstream. `tls.awslc` is the AWS-LC-backed TLS layer.
- Don't commit real secrets. `examples/bruno-demo/environments/Public.bru` is a dummy value; use `--var` or an untracked env file.

## Research

- `docs/picks.md` — the selected pick and why
- `docs/research/blood-rewrite-candidates.md` — full candidate brief (with sources)
- `docs/research/blood-rewrite-candidates.provenance.md` — method + caveats
