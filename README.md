# Bolus

**A file-first, agent-native API client written in [Blood](https://github.com/anomalyco/blood)** — Yaak/Bruno-inspired.

> Status: CLI MVP (`0.1.0`). The request engine, parser and tests work; the native UI is next.
> See [`docs/picks.md`](docs/picks.md) for why this project exists and [`docs/research/blood-rewrite-candidates.md`](docs/research/blood-rewrite-candidates.md) for the candidate research that picked it.

## What works today

- **Plain-text `.http` collections** — git-friendly files with `###` named requests, headers, body, and file-level `@name = value` variables.
- **Environments** — `KEY=VALUE` env files with comments and quotes; `--var KEY=VALUE` overrides.
- **Variable substitution** — `{{name}}` in URL, headers and body; missing variables fail with a clear message.
- **CLI**
  - `bolus list <file.http>` — list requests
  - `bolus send <file.http> [name|number]` — send one request
  - `--env FILE`, `--var KEY=VALUE`, `--verbose`
  - pretty-prints JSON bodies, prints status + elapsed ms, verbose shows request/response headers
- **HTTP/HTTPS** — Blood `http` client over `http.Client.Reactor`; `tls.awslc` (AWS-LC) for HTTPS; allows `http://` and private IPs for local APIs.
- **10 tests** covering parsing, env files, substitution, preparation, and stub-backed HTTP execution.

## Quick start

Requires Blood `0.0.30` (`export PATH="$HOME/.blood/bin:$PATH"`).

```sh
blood test
blood build -o ./bolus

./bolus list examples/demo.http
./bolus send examples/demo.http repo            # real HTTPS GET to api.github.com
./bolus send examples/demo.http "create thing" --env examples/demo.env --verbose
```

Example `examples/demo.http`:

```http
@base = https://api.github.com

### repo
GET {{base}}/repos/anomalyco/blood
Accept: application/vnd.github+json
User-Agent: bolus/0.1.0

### create thing
POST http://127.0.0.1:8765/anything
Content-Type: application/json
X-Demo: {{token}}

{"name": "bolus", "kind": "api-client"}
```

## Request file format

- Requests are separated by lines starting with `###`; the rest of that line names the request.
- File variables: `@name = value` before the first request/`###`; quoted values are unquoted.
- First non-comment line of a request: `METHOD URL`, or just `URL` (defaults to `GET`).
- Headers: `Name: value` one per line, until the first blank line.
- Body: everything after that blank line (trimmed of leading/trailing blank lines).
- `#` and `//` comments are skipped before the request line and in the header section; body text is kept verbatim.
- Env files: `KEY=VALUE`, `#`/`//` comments, optional single/double quotes.
- Precedence: file `@vars` → `--env` file → `--var` flags.

Limitations of the MVP format: a body line starting with `###` splits requests; header values cannot use variables in the header *name*; no per-request `@name` directive yet.

## Architecture

```
request.blood   pure parser: .http files, env files, variables, substitution, prepare
client.blood    HTTP execution via pkg/http Client; maps prepared requests + response
main.blood      CLI (list/send/help/version), arg parsing, output formatting
```

Dependencies (`package.blood`): `http` and `tls.awslc` (FFI, AWS-LC). Cleartext `http://` and private IPs are enabled in the reactor config for local development.

## Roadmap (toward Yaak/Bruno parity)

1. **Native UI** (`ui` + `ui.app`): collection sidebar, request editor, response viewer, env switcher — one binary, plus a WASM web build later.
2. **History + saved responses** locally (SQLite or JSONL), replay and diff.
3. **Auth helpers**: bearer/basic/API key, secret storage via `ui.desktop` Keychain; `.env` excluded from git.
4. **More protocols**: GraphQL, WebSocket/SSE, gRPC.
5. **Import**: curl, OpenAPI, Bruno/Postman collections.
6. **Agent-native**: `bolus mcp` MCP server exposing collections/requests/responses to agents.
7. **Assertions/scripts**: response checks and request chaining (`{{response.body.$.id}}`-style).

## Safety notes

- Blood is pre-alpha; crypto/TLS are marked unaudited upstream. `tls.awslc` is the AWS-LC-backed TLS layer.
- Don't commit real secrets. `examples/demo.env` is a dummy value; use `--var` or an untracked env file.
- The CLI allows `http://` and private-IP requests because local/dev APIs need them; a hosted/remote mode should tighten this later.

## Research

- `docs/picks.md` — the selected pick and why
- `docs/research/blood-rewrite-candidates.md` — full candidate brief (with sources)
- `docs/research/blood-rewrite-candidates.provenance.md` — method + caveats
