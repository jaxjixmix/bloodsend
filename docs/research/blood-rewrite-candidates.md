# The Next Bleed: big apps to rewrite in Blood (and Mac apps worth building)

*Research brief, prepared 2027-01-01. All star counts are GitHub point-in-time snapshots taken 2027-01-01 unless noted; Blood-ecosystem coverage is a 2026-12-24 snapshot plus 2027-01-01 spot checks. Inline `[N]` citations map to Sources.*

---

## TL;DR — the shortlist

**Big, Bleed-like rewrite bets**
1. **MuseScore → music notation in Blood** (15.7k★ source, C++; no Blood notation app beyond tiny text-score experiments). Complements Bleed (design), Bloodshot (film), blood-sound (audio). Highest creative-flagship fit.
2. **OpenCut → CapCut-class video editor** (101.5k★, MIT; official Rust rewrite started, public repo stale since 2026-09-24; Blood only has small video pieces). Highest ceiling, highest risk. Bounded fallback: **LosslessCut** (47.9k★) or **Cap** (27.4k★).
3. **RapidRAW → RAW photo editor** (11.8k★, Rust/React/Tauri, AGPL-3.0). Bleed does photo edits, but no Blood RAW developer exists.
4. **Isocast-style OBS alternative** (Anomaly's own Rust app, 479★; **no Blood equivalent** — only small screen recorders exist). The clearest open lane among Anomaly's Rust apps.

**High-value, strongly fitting rewrites**
5. **Actual Budget → local-first personal finance** (31.2k★, MIT). No Blood finance flagship at all.
6. **Yaak (19.7k★, MIT) or Bruno (49.1k★, MIT) → API client.** Zero Blood API client; `http`, `grpc`, `mcp` make this a fast win.
7. **Beekeeper Studio (24.0k★) or Sequel Ace (7.6k★) → database GUI.** Blood has the SQL drivers; only a 1★ SQL browser exists.
8. **Fontra (887★, GPL-3.0) or FontForge (8.2k★) → font editor.** Typography is the one design-tool category Bleed does not cover.
9. **Paperless-ngx → document archive** (50.2k★, GPL-3.0). Blood has `pdf`, `image`, sqlite, folder watching and a Vision/Speech bridge; no document manager.
10. **Hammerspoon → Mac automation** (16.6k★, MIT, archived; v1 declared unmaintained). Blood has a Lua interpreter package, ObjC interop and menu-bar packages.
11. **Audacity (19.5k★) or Mixxx (7.6k★) → audio GUI.** blood-sound already supplies the audio engine and DAW plugins; only tiny Blood editors exist.
12. **Webstudio → visual website builder** (9.3k★, AGPL-3.0). "Framer/Webflow in Blood"; Blood-web exists as framework, not builder.

**Mac quick wins (small, shippable)**
- **Maccy** (22.8k★, MIT) clipboard manager — one 1★ Blood attempt
- **Espanso** (15.1k★) text expander — one 1★ Blood attempt
- **Gifski** (8.6k★) / **ImageOptim** (10.1k★) / **Czkawka** (37.0k★) — no Blood flagship
- **LosslessCut** (47.9k★) native lossless trimmer — no Blood flagship
- **Calibre-lite** (26.9k★ ebook manager; Blood has `epub`/`pdf` but only a 0★ reader)

**Original Mac app ideas (not rewrites)**
- **Fleet** — menu-bar mission control for coding agents (Orca/Pi/Claude/Codex/OpenCode): status, needs-input alerts, spend, jump-to-window, quick dispatch.
- **Minutes** — on-device meeting recorder + transcript + actions (system audio, Whisper/Apple Speech, local LLM, Markdown export).
- **Vault** — searchable archive of every coding-agent session across harnesses; per-repo timeline, resume links, MCP.
- **Lens** — native content search + command palette for PDF/Markdown/HTML/code (BM25 + FTS + embeddings, preview, actions).
- **Motion** — Rive/Lottie-style interactive animation editor ("Figma for motion") with timeline, state machine, agent/MCP and a WASM runtime.
- **Design Bridge** — icon/SVG/DTCG-token library that round-trips into Bleed, Figma and Xcode.
- **Tick** — OCR/vision quick-action palette (screenshot region → text/copy/translate/summarize).
- **Tidy** — safe batch renamer + folder watcher with preview/undo.
- **Ports** — menu-bar dev-service dashboard (listening ports, processes, containers, kill/restart).

**Skip (crowded in Blood):** launchers (Switchblade, Muoi, blood-launcher, …), notes/Markdown, PDF readers, terminals, Git clients, disk analyzers/cleaners, dictation, local-LLM chat, game engines, web frameworks, browsers, video-from-code tools. There are dozens of tiny attempts in each; a new one has no narrative advantage.

---

## 1. Why this moment

- **Blood** is at ~33.6k GitHub stars, version 0.0.30, pre-alpha (no backward compatibility before 1.0; ownership checker has known gaps; crypto/TLS are unaudited) [2][36]. It compiles to native code and WebAssembly, and ships a wide first-party package set: native `ui` (desktop/iOS/WASM), `audio`, `image`, `pdf`, `svg`, `shader`, `gpu`, `timeline`, `motion`, `color`, `sql`/`bsqlite`/`pg`, `http`, `grpc`, `mcp`, `lua`, `objc`, `watch`, `pty`, `terminal`, `verify` [2][3][4].
- **Bleed** shows what lands: a Figma-like browser/native design tool, ~88% Blood, ~285k lines, 5.00 MiB core editor WASM, local-first files, MCP + CLI, 1,432★ within three days of its 2026-12-29 creation [1].
- **Other flagships hit quickly too:** Bloodshot (code-first film studio) 8,691★ [7], Switchblade (launcher) 1,223★ [9], Crypt (local-first mail) 357★ [10], Blood-Office 174★ [11], blood-web 534★ [2].
- **The ecosystem is huge but shallow where it counts.** blood-watch tracked 1,362 public Blood repos and ~41.5M lines on 2026-12-24 [5]; many categories have 5–20 tiny, 0–5★ attempts and no complete, polished app. That is the opening: **pick a beloved category with a real spec, and ship the complete flagship version**.
- **The winning Bleed pattern:** one codebase for web(WASM)+native; local-first files; no account; CLI + MCP for agents; distinctive brand; big source project's feature set as the spec.

**Anomaly's own Rust apps are an obvious fast lane.** Several already have Blood attempts: hex (12.8k★ dictation) → Drip/Keshi/Murmur/tinyflow/pocket-blood; spaceman (1.3k★ tiling WM) → carapace/vena/gary-wm; darkline (2.4k★ PDF) → Hyssop/pdfeditor-macos; browse → blood-computer-use; graft → Bloodline; opencode → bloodborne/omb/oh-my-blood [6][13][14]. **Isocast** (479★, OBS alternative for Mac) is the notable one with **no Blood counterpart beyond small screen recorders** [12][34].

---

## 2. How candidates were scored

| Criterion | What I looked for |
|---|---|
| Audience | GitHub stars + active maintenance of the source app; proven demand |
| Open lane in Blood | No flagship; small/early attempts only (checked against blood-watch [5] + GitHub keyword searches + awesome-blood [6]) |
| Blood fit | Do `ui`/WASM/native, `http`, `sqlite`, `audio`, `image`, `shader`/`gpu`, `pdf`, `mcp`, `lua`, `objc` packages remove the hardest plumbing? |
| Rewrite tractability | Reference implementation + tests + file formats; bounded core; not mostly platform drivers |
| Risk | Codec/FFI/platform surface, crypto/TLS (unaudited [36]), sync/distributed state, license (GPL/AGPL targets need matching license or clean-room), official competition |

Effort labels (`S` < 2 weeks, `M` 2–6 weeks, `L` 1–3 months, `XL` 3+ months, solo dev + agents) are my estimates, not measured.

---

## 3. Rewrite candidates

### 3.1 Scorecard

| # | Candidate (source) | Source stats (2027-01-01) | Existing Blood attempt | Blood fit | Effort |
|---|---|---|---|---|---|
| 1 | **MuseScore** (notation) | 15,733★ · C++ · GPL · active | `blood-soundloom` 1★ (text score), `overvoice` 0★ (score renderer) | `ui` canvas, layout, `audio`/blood-sound, `pdf`, `svg`, MCP, WASM | XL |
| 2 | **OpenCut** (video editor) | 101,474★ · TS · MIT · README says ground-up Rust rewrite; last push 2026-09-24; classic archived (318★) | `bloodyframes` 44★, `meshframe` 6★, `bloodcast` 25★, `bloodshot` 2★ (recorders/code-video) | `timeline`, `ffv1`, `image`, `color`, `shader`/`gpu`, `audio`, FFmpeg FFI, MCP | XL |
| 3 | **RapidRAW** (RAW editor) | 11,834★ · Rust+React/Tauri · AGPL-3.0 · active | none; Bleed's photo mode; `blood-optic` 0★ | `image`, `color` (+LUTs), `shader`/`gpu`/Metal, LibRaw FFI, `ui` | XL |
| 4 | **Isocast** (OBS alternative) | 479★ · Rust · MIT/Apache · active | `bloodcast` 25★, `bloodshot` 2★ (recorders), `Vial` 8★ | `objc`, screen/audio capture FFI, `timeline`, `audio`, RTMP, `mcp`, `ui` | XL |
| 5 | **Actual Budget** (finance) | 31,160★ · TypeScript · MIT · active | none; `gaiap` 1★ (unrelated), `better-invoice` 1★ | `sqlite`, `decimal`, `http`, sync, `ui`/web, MCP | L–XL |
| 6 | **Yaak** API client (or **Bruno**) | Yaak 19,721★ · Rust+Tauri · MIT; Bruno 49,132★ · JS · MIT | none | `http`, `grpc`, `tls.awslc`, `mcp`, files-as-collections | M–L |
| 7 | **Beekeeper Studio** (or **Sequel Ace**) | 24,026★ · TS/Electron; Sequel Ace 7,572★ · Obj-C macOS | `bloodhound` 1★ SQL browser; ClickHouse clients | `bsqlite`/`pg`/`sql` drivers, `ui` virtual grid, SSH later, MCP | M–L |
| 8 | **Fontra** (or FontForge) | Fontra 887★ · JS+Python · GPL-3.0; FontForge 8,174★ · C | rasterizers only (`blood-font-raster`, `blood-woff`) | `text.font`, `svg`, `ui` canvas, WASM + native | M–L (Forge: XL) |
| 9 | **Paperless-ngx** (docs) | 50,192★ · Python · GPL-3.0 | none; readers only (`Hyssop`, `blood-pdf`) | `pdf`, `image`, OCR via `macml-blood` (Vision) 5★, `watch`, sqlite FTS, MCP | L |
| 10 | **Audacity / Mixxx** (audio GUI) | 19,529★ / 7,634★ · C++ | `marrow` 0★ audio editor, `stem` 0★ DAW; blood-sound is engine/CLI | `audio`, `audio.sfx`, blood-sound plugins, waveform canvas, FFI | XL (MVP: L) |
| 11 | **Hammerspoon** (Mac automation) | 16,638★ · Obj-C · MIT · **archived; v1 unmaintained** | no automation runtime; `clot` 1★ text expander only | `lua` package, `objc`, `ui.desktop`/menubar, `blood-computer-use`, MCP | L–XL |
| 12 | **Webstudio** (site builder) | 9,275★ · TS · AGPL-3.0 | `blood-web` framework 534★; no visual builder | `ui` canvas, html/CSS packages, `blood-web` SSG/WASM | L–XL |
| 13 | **LosslessCut** (media trim) | 47,872★ · TS · GPL-2.0 | `bloodmpeg` 0★, `remux.blood` 0★, `file-converter` 0★ | FFmpeg FFI/remux, `timeline`, `ui`; small scope | M |
| 14 | **Cap** (screen recorder) | 27,390★ · Rust · active | `bloodcast` 25★, `bloodshot` 2★ | capture FFI, encoder FFI, timeline editor | L |
| 15 | **Maccy** (clipboard) | 22,846★ · Swift · MIT | `vlad` 1★ (macOS clipboard history) | `ui.desktop` clipboard, menu bar, sqlite, OCR optional | S |
| 16 | **Espanso** (text expander) | 15,056★ · Rust · GPL-3.0 | `clot` 1★ | global hotkey/event tap via `objc`, YAML config, menubar | S–M |
| 17 | **Gifski / ImageOptim / Czkawka** | 8,641★ / 10,072★ / 36,964★ | none | `image`, `watch`, FFI to gifsave/oxipng; UI | S / S / M |
| 18 | **Calibre** (ebooks) | 26,929★ · Python · GPL-3.0 | `epub` pkg; `read-read` 0★ reader; KindleDrop | `epub`, `pdf`, sqlite, `ui`; conversion via FFI/tools | XL (lite: L) |
| 19 | **Syncthing** (file sync) | 92,420★ · Go · MPL-2.0 | `blood-transfusion` 23★ (file transfer), blood-p2p | p2p, `watch`, `http`, `crypto.awslc` (crypto caveat [36]) | XL |
| 20 | **OpenSCAD** (code CAD) | 11,092★ · C++ | `bloodcad` 0★, `blood-rivet` 1★, `hainbuch-cad-blood` 0★, `TypeO` 1★ | `math`, `graph`, `gpu`, `ui`, CSG geometry | L–XL |

### 3.2 Top candidates in detail

**1) MuseScore — the "Bleed for music notation"**
- *What it is:* the leading open-source music notation editor: note entry, full engraving/layout (beams, ties, slurs, dynamics, parts), playback with instrument sounds, MusicXML import/export, PDF/print [16].
- *Why now:* There is no Blood notation app — only `blood-soundloom` (1★; "write sheet music as plain text", synth, MusicXML) and `overvoice` (0★; macOS score renderer/synth/mixer) [34]. Meanwhile Bloodshot covers film, Bleed covers design, **blood-sound** covers synthesis/samples and even ships 40 CLAP/VST3/AU/LV2 plugins [8], so a notation editor completes Blood's creative suite and can reuse the sound engine.
- *What it exercises:* native/WASM `ui` canvas, text/font layout (SMuFL music fonts), `audio`, `pdf`, `svg`, MCP/CLI; deterministic tests of layout.
- *MVP:* grand-staff piano editor; keyboard + MIDI input; rhythmic entry; layout of notes/beams/ties/accidentals; playback + tempo; MusicXML round-trip; PDF; `.score` native format; CLI/MCP for agent edits.
- *Risks:* engraving layout is the hard part (spacing, collisions, slurs); sound fonts/sample assets; MIDI I/O via FFI. Parity is months; an excellent "two-staff + piano" subset is a strong v1.
- *Verdict:* The strongest creative flagship candidate: loved category, clear spec, no Blood competition, strong synergy with existing Blood audio assets.

**2) OpenCut — the CapCut alternative**
- *What it is:* 101.5k★ MIT CapCut alternative for web/desktop/mobile. The repo README says it is being rewritten from the ground up with a Rust core, plugin architecture, MCP server, headless rendering and a scripting tab; the old code is archived at `opencut-classic` (318★) and the main repo's last push is 2026-09-24 [15].
- *Why now:* no Blood video editor flagship; Blood attempts are code-to-video (`bloodyframes` 44★, `meshframe` 6★) or screen recorders (`bloodcast` 25★, `bloodshot` 2★), plus `bloodmpeg` (0★), `remux.blood` (0★) [34]. Blood has `timeline`, `ffv1`, `image`, `color`, `shader`, `gpu`, `audio`, `mcp` [3].
- *MVP:* import/transcode via FFmpeg; multi-track timeline (trim/split/ripple/razor); preview canvas; layers with transforms/keyframes; text/captions; audio gain/mix; project file; export; MCP + CLI. Browser WASM build optional after native.
- *Risks:* video codecs are FFmpeg FFI (licensing & build weight); realtime preview/compositing architecture; large UI surface; an official Rust rewrite could steal the narrative. Full editor is an XL+ project.
- *Verdict:* biggest audience and most Bleed-like headline. Only pick it if you want the hardest, most visible target. Otherwise take LosslessCut (47.9k★, GPL-2.0) as a bounded native trimmer [28].

**3) RapidRAW — Lightroom-class RAW developer**
- *What it is:* 11.8k★ AGPL-3.0, Rust + wgpu + React + Tauri; "non-destructive, GPU-accelerated RAW image editor", alternative to Adobe Lightroom [18].
- *Why now:* Bleed's Photo mode does layer/photo edits, but there is no RAW developer in Blood (only `blood-optic` 0★ / `Phos` 0★ / `hemog` 1★) [34]. Blood's `color` package (color spaces, `.cube` LUTs), `shader`/`gpu` (WGSL fragment shaders run on CPU too), `image`, `ui`, and Metal path give a real foundation [3].
- *MVP:* folder/library culling; RAW decode (LibRaw FFI); non-destructive edit stack (exposure, WB, curves, HSL, contrast, sharpening, denoise); masks; LUTs; batch export; XMP sidecars. Full parity is XL.
- *Risks:* RAW decode needs FFI + camera support; color accuracy; GPU pipeline/perf; AGPL makes derived code AGPL (clean-room or same license). 

**4) Isocast — OBS alternative / recorder-streamer**
- *What it is:* Anomaly's own 479★ Rust app: scenes, sources, transitions, audio mixer, per-source ISO recording on one clock, OBS scene import, obs-websocket v5, MCP/CLI, virtual camera, RTMP multistream; MIT/Apache [12]. README claims ~25–29% of a core vs OBS's 58–71% on Mac.
- *Why now:* No Blood OBS-class recorder. Blood has only small screen recorders (`bloodcast` 25★, `bloodshot` 2★, `Vial` 8★) and `blood-menubar`/`objc`/`ui`/`audio`/`timeline`/`mcp` packages [3][6][34]. It is the clearest Anomaly-app-to-Blood rewrites lane.
- *MVP:* display/window/camera capture + per-source files; scene/source list + drag layout; audio mixer (mic/system); record/pause/stop; CLI + MCP; preview. Streaming (RTMP), OBS import, virtual camera later.
- *Risks:* ScreenCaptureKit/CGDisplayStream/AudioToolbox/AVFoundation via ObjC FFI; encoder selection/VideoToolbox; perf; large surface.

**5) Actual Budget — local-first personal finance**
- *What it is:* 31.2k★ MIT local-first envelope-budgeting app: accounts, transactions, rules, categories/envelopes, reports, multi-device sync, end-to-end encryption, bank import integrations [17].
- *Why now:* zero flagship finance app in Blood. Closest items are `gaiap` (1★ space-game accounting) and `better-invoice` (1★) [34].
- *Why Blood fits:* `bsqlite`/`sql` for the file DB, `decimal` for money, `http` for import/bank APIs, `ui` or WASM `blood-web` for the UI, structured effects for testable import/rules, MCP for "ask my budget" agent queries, and `crypto.awslc` for sync encryption (note: Blood crypto is unaudited; stay local-only first [36]).
- *MVP:* local budget file; accounts/transactions; CSV/OFX/QIF import; rules engine; envelope budgeting; reports; undo. Sync (CRDT + E2E) and bank aggregators later.
- *Risks:* sync conflict resolution + encryption; bank integration APIs (GoCardless/SimpleFIN) need network/terms; large test matrix. Effort L–XL.

**6) Yaak or Bruno — API client**
- *What it is:* Yaak: 19.7k★ MIT, Tauri/Rust+React, REST/GraphQL/SSE/WebSocket/gRPC, imports Postman/Insomnia/OpenAPI/curl, offline-first, no telemetry (README). Bruno: 49.1k★ MIT, Git-friendly file-based collections [19][20].
- *Why now:* No Blood API client at all. The entire job is Blood's sweet spot: `http`, `grpc`, `jsonrpc`, TLS through `tls.awslc`, file-based collections, `ui`, plus MCP so agents can send and inspect requests [3].
- *MVP:* collections as files on disk; REST + GraphQL + WebSocket/SSE; environments/variables/secrets; auth headers/OAuth; response viewer (JSON/HTML/image); import curl/OpenAPI/Postman; CLI; MCP server. Target 4–6 weeks for a daily-usable v1.
- *Risks:* TLS backend choice + certificate UX; GraphQL/gRPC UI; OAuth flows. License MIT, good for reuse/porting.

**7) Beekeeper Studio / Sequel Ace — database GUI**
- *What it is:* Beekeeper Studio 24.0k★ cross-platform GUI for Postgres/MySQL/SQLite/SQL Server/ClickHouse etc.; Sequel Ace 7.6k★ native macOS MySQL/MariaDB client [21].
- *Why now:* `bloodhound` (1★) is a GPU SQL/data browser for SQLite/PostgreSQL/Parquet/CSV; there are ClickHouse clients (`slaughterhouse` 5★, `bloodhouse`), Mongo/Redis libraries, but no flagship Mac DB client [34]. Blood has `bsqlite`, `pg`, `sql` and typed derives for rows [3].
- *MVP:* connection manager (Postgres + SQLite), schema tree, virtualized table grid, SQL editor with completion, query history, CSV/JSON export, safe read-only mode; then SSH tunnels, MySQL/SQL Server, MCP ("agent queries with approval").
- *Risks:* driver completeness/parameter quirks; huge grids/streaming; TLS/SSH. Effort M–L.

**8) Fontra / FontForge — font editor**
- *What it is:* Fontra 887★ GPL-3.0: browser-based font editor (JS client + Python server; Fontra Pak desktop); FontForge 8.2k★: classic C font editor [22].
- *Why now:* Typography is the design-tool gap next to Bleed. Blood only has font rasterizers/parsers (`text.font`, `adonm/blood-font-raster`, `blood-woff`) and no editor [3][34].
- *MVP (Fontra path):* open UFO/`.designspace`/OTF; glyph grid + canvas editing (points, handles, contours); metrics/kerning; variable axes/masters; export OTF/TTF; undo. Fontra's web+local-server model maps directly to Blood WASM + native.
- *Risks:* complex editor UX, shaping/preview, file format breadth; niche audience (though design-savvy). FontForge is far larger.

**9) Paperless-ngx — local-first document archive**
- *What it is:* 50.2k★ GPL-3.0: scan, index, archive documents; OCR, tags, correspondents, full-text search, rules/workflows, email intake, REST API [23].
- *Why now:* No Blood document manager; Blood has `pdf`, `image`, `md`/`html`, `watch`, `bsqlite`, `ui`, MCP, and community `macml-blood` (5★) exposes Apple Vision/Speech/NL — a native OCR pipeline without bundled Tesseract [3][34][35].
- *MVP:* watched folders + drag-drop PDFs/images; OCR + text extraction; searchable index (FTS5 or Blood FTS); tags/correspondents; preview; rule-based auto-tagging; CLI/MCP; local-only library dir. Email intake and advanced workflows later.
- *Risks:* OCR quality; PDF edge cases; large libraries; GPL target. Effort L. Very practical "I use this every day" app.

**10) Audacity / Mixxx — audio GUI**
- Audacity 19.5k★ C++ waveform editor; Mixxx 7.6k★ C++ DJ app [24]. Blood already has **blood-sound** (124 instruments, 59 FX chains, voice repair, 40 CLAP/VST3/AUv2/LV2 plugins) [8] and `audio` packages, but only tiny GUI attempts (`marrow` 0★ audio editor, `stem` 0★ DAW) [34].
- *MVP:* multitrack waveform editor: import/record, cut/copy/paste, fades/gain/normalize, ~8 essential effects, WAV/FLAC/MP3 export, undo; later VST/AU hosting via blood-sound's plugin layer. Could become "the GUI for blood-sound".
- *Risks:* realtime audio I/O (CoreAudio/PortAudio FFI), plugin hosting, large waveform data.

**11) Hammerspoon — Mac automation runtime**
- 16.6k★ MIT, **archived** on GitHub; README states "Hammerspoon v1 is currently unmaintained" [26]. It exposes macOS system APIs (windows, hotkeys, accessibility, screens, wifi, etc.) to Lua scripts.
- *Why now:* No Blood automation runtime; only `clot` (text expander) [34]. Blood has `lua` (sandboxed Lua 5.1 package), `objc` interop, `ui.desktop` (notifications, dock badges, clipboard, keychain), community `blood-menubar`/`stark-blood` macOS services, and `blood-computer-use` [3][6][35]. An obvious "Blood is for your Mac too" flagship with an embedded scripting language and an agent bridge.
- *MVP:* config file (Lua) with hotkeys, window management, app launch/quit, clipboard, notifications, shell commands; menu-bar status item + console; extension API subset; MCP/agent control. Later: full API compat/porting.
- *Risks:* macOS Accessibility/Screen Recording/Input Monitoring permissions; Swift/ObjC bridges; sandboxing of scripts.

**12) Webstudio — visual website builder**
- 9.3k★ AGPL-3.0, open-source Webflow alternative [33]. Blood has `blood-web` (534★ unified SSG/SSR/islands/live/SPA framework [2]), `html`, CSS/format packages, `ui` canvas, WASM. A "Framer/Webflow in Blood" is the sibling of Bleed (canvas → code → publish). MVP: canvas layout with auto-layout/CSS grid, breakpoints, components/tokens, HTML/CSS export, static publish, agent MCP. Risk: browser-engine preview rendering; big scope; AGPL.

---

## 4. Mac quick wins (small rewrites / utilities)

| Candidate | Source | Blood state | Note |
|---|---|---|---|
| **Maccy-style clipboard** | Maccy 22.8k★ MIT; CopyQ 12.9k★ [29] | `vlad` 1★ macOS clipboard history; `BuddyClip` 1★ (Rust) [34] | Natural fit with a future launcher; differentiate with agent actions (transform copied JSON/curl/logs, OCR, pinboards). S effort. |
| **Espanso-style text expander** | Espanso 15.1k★ Rust GPL-3.0 [30] | `clot` 1★ | Global hotkeys/event taps via `objc`; YAML config (Blood has `yaml`); tray UI. S–M. |
| **Gifski** | 8.6k★ MIT [31] | none | Video→high-quality GIF with ffmpeg/FFI + `image`; single window + drag-drop. S. |
| **ImageOptim** | 10.1k★ GPL-2.0 [31] | none | Drag-drop image optimization using oxipng/pngquant via FFI; trivial UI, Mac love. S. |
| **Czkawka** | 37.0k★ Rust [31] | `bclones` 0★ (project node_modules dedupe) [34] | Duplicates/similar images/empty folders; `walk`/`image` + UI. M. Note the user's `blood-mac-cleaner` workspace exists — but cleaning is already crowded (Leech, bloodwork, vein, curfew, purge, mdc, etc.) [6][34]. |
| **LosslessCut** | 47.9k★ GPL-2.0 [28] | `bloodmpeg` 0★, `remux.blood` 0★ | Native ffmpeg-based lossless cut/merge; MCD if you want a "small" video win. M. |
| **Calibre-lite** | 26.9k★ GPL-3.0 [27] | `epub` pkg; `read-read` 0★ reader | Library manager + metadata + send-to-Kindle + format convert; skip full editor/Qt parity. L for a solid subset. |
| **OpenSCAD-style code CAD** | 11.1k★ C++ [32] | `bloodcad` 0★, `blood-rivet` 1★, `hainbuch-cad-blood` 0★ | Wildcard: code-first CAD fits Blood's "code-first" identity; geometry kernel is the hard part. |

---

## 5. Original app ideas (Mac-first, not rewrites)

These lean into what Blood already makes easy — native `ui` + menu bar, local files, single binary, MCP/CLI, Apple frameworks via ObjC/FFI — and into workflows around coding agents.

1. **Fleet — menu-bar mission control for coding agents.**
   *For:* anyone running Orca/Pi/Claude Code/Codex/OpenCode workers. *Features:* live status per worker/workspace (running, waiting-for-question, done), failed/exited badges, token/cost if logs allow, notifications, click to jump to terminal/window, quick "ask/dispatch" box, per-repo grouping. *Blood fit:* `blood-menubar`/`ui.desktop` notifications, process/PTY watching, local sockets/HTTP, MCP. *MVP:* watcher daemon + menubar item + notification + jump-to-app via Accessibility; 1 week. *Why it wins:* your own daily pain, small enough to finish, obvious MCP surface.
2. **Minutes — on-device meeting recorder & notetaker.**
   *For:* calls/meetings where you don't want a bot joining. *Features:* record mic+system audio, live transcript, speaker labels, summary/action items via local LLM (or Apple Foundation Models via `macml-blood`), Markdown export, searchable history, MCP so agents can read notes. *Blood fit:* capture FFI, whisper.cpp/Apple Speech FFI, sqlite archive, native UI, menubar. *MVP:* record → transcribe → Markdown; summary later. *Gap:* Blood has dictation apps and a voice recorder, but no meeting notetaker [6][34].
3. **Vault — session memory for coding agents.**
   *For:* people who generate dozens of agent sessions across tools. *Features:* index Pi/Claude/Codex/OpenCode/Orca transcripts on disk; full-text + semantic search; per-repo timeline; "what did I ask about X"; one-click resume; auto-summaries; MCP for agents. *Blood fit:* `walk`, `sqlite` FTS, BM25 (`adonm/blood-bm25`), embeddings, native UI + CLI + MCP. *Adjacent:* Marrow (5k lines, sees Claude Code memory), Feynman's session-search skill — none are cross-agent Mac apps at scale.
4. **Lens — content search + command palette.**
   *For:* developers/designers drowning in local docs. *Features:* index Markdown/PDF/HTML/source files (and optionally Mail/Notes exports), BM25 + fuzzy + embeddings, instant preview, actions (copy path, open in app, summarize), agent MCP. *Blood fit:* `pdf`, `md`, `html`, `syntax`, `walk`, sqlite FTS, `fuzzy`; Spotlight alternative. *Gap:* `blood-lantern` (0★) is a CLI/browser full-text search; no Mac menubar content search app [34].
5. **Motion — Rive/Lottie-style interactive animation editor ("Figma for motion").**
   *For:* designers + agents making app/UI micro-interactions and hero animations. *Features:* vector canvas, timeline/keyframes, easing (`motion` package), state machine, preview, export Lottie/JSON + a small Blood/WASM runtime, MCP/agent editing. *Blood fit:* `timeline`, `motion`, `shader`, `svg`, `ui` (native+WASM), MCP. *Gap:* Blood has code-first video (bloodyframes, bloodshot, bloodmotion 511★) but no interactive motion design tool. High creative upside; M–L.
6. **Design Bridge — icon/SVG/DTCG-token library for Mac.**
   *Features:* import SVG/icon sets/fonts, tags/search, variants/modes, token editor (DTCG) with contrast checks, drag to Bleed/Figma/Xcode/any app, export CSS/Tailwind/SwiftUI/Blood (`six-tech/BDtcg` exists), MCP for agents. *Blood fit:* `svg`, image, DTCG package, `ui`, clipboard drag. *Gap:* Viyal (1★, icon manager) and small Blood token packages exist; no polished Bleed companion.
7. **Tick — OCR/vision quick-action palette.**
   *Features:* global hotkey → screenshot region → OCR → copy / translate / summarize / search; screen text history; QR/barcode; on-device via Vision & Translation (`macml-blood`). *Blood fit:* ObjC bindings, Vision FFI, menubar, clipboard. *Gap:* SpatterShot (sensitive-text redaction) exists, but no general TextSniper-like utility at scale [6].
8. **Tidy — safe batch renamer + folder watcher.**
   *Features:* rule builder (regex/date/EXIF/template), live preview, dry-run, undo history, folder watchers; CLI + MCP. *Blood fit:* `walk`, `watch`, fs, regex, UI. *Gap:* no flagship Blood renamer; classic Mac utility (A Better Finder Rename/Hazel-lite). S–M.
9. **Ports — dev-service menu-bar dashboard.**
   *Features:* show listening ports + owning process (lsof/ps), Docker/Compose stacks, kill/restart/open in browser, health probes, per-project grouping; MCP. *Blood fit:* `http`, process/PTY, menubar, sqlite memo. *Gap:* small scattered tools; easy win for developers. S–M.
10. **Orbit — agent-aware window/workspace manager.**
    *Features:* bind Orca workspaces/worktrees to window layouts/spaces; "jump to agent needing input"; status badges; hotkeys for spawning Terminal/editor panes. *Blood fit:* Accessibility/ObjC, menubar, UI. *Note:* tiling-WM attempts already exist (`carapace`, `vena`, `gary-wm`, plus Anomaly's Rust `spaceman`) [14][34], so only worth it if the agent-aware angle is the product.

**Avoid re-treading:** launchers, note apps, PDF readers, terminals, Git clients, disk analyzers/cleaners, dictation, local-LLM chat, games, game engines, web frameworks, browsers. Blood already has many small attempts and a few strong leaders (Bloodmark, Hyssop, hemopty, Bloodline, BloodBar, Leech, etc.) [6][34].

---

## 6. What I'd actually pick

**If the goal is "next Bleed" (flagship, creative, high wow):**
- **MuseScore-style notation editor in Blood.** Completes the Bleed / Bloodshot / blood-sound family; clean spec (MusicXML + engraving); no Blood competition; pairs with existing sound engines. Call it *Scorebound* or *Bloodnote*; ship a two-staff piano editor with playback + MusicXML + PDF + MCP first.
- **Second choice:** OpenCut-style video editor if you want maximum audience/tension; accept XL and FFmpeg FFI. Or **Isocast-style recorder** if you want a Mac creator tool in Anomaly's own lineage.

**If the goal is traction in 2–4 weeks with a dev audience:**
- **Native API client (Yaak/Bruno style) in Blood.** Smallest surface that still feels like a real product; file-based collections; REST+GraphQL+WS; CLI+MCP; native Mac + WASM. It can hit 1k★ quickly because the audience is technical and the source licenses are MIT.
- **Database GUI (Postgres+SQLite first)** as the follow-up; same audience, stronger lock-in.

**If the goal is a Mac app you'd personally use every day:**
- **Fleet** (agent fleet menu bar) for an original app, or **Minutes** (local meeting notetaker) for broader appeal. Both are small enough to ship in days–weeks and have no Blood equivalent.

**If the goal is a data-heavy "real app" rewrite that agents can port reliably:**
- **Actual Budget** — no finance flagship, MIT, structured logic, sqlite + decimal; add MCP and local-only sync.

**Do not start with:** Mac cleaners, launchers, notes, PDF readers, terminal emulators, local LLM/chat, or anything where crypto/TLS is the core (password manager, VPN, encrypted backup) while Blood's crypto/TLS remain unaudited [36].

---

## 7. Caveats

- Star counts, last-push dates, and licenses are GitHub API snapshots from 2027-01-01 and drift daily. Source license fields reported as `NOASSERTION` (e.g., MuseScore, Beekeeper Studio, Sequel Ace) were not resolved; check the LICENSE file before reusing code. AGPL/GPL source projects require a compatible license or clean-room rewrite.
- The "existing Blood attempt" check used the blood-watch JSON snapshot of 1,362 repos (2026-12-24) [5], awesome-blood [6], and GitHub keyword searches on 2027-01-01. The Blood ecosystem is growing extremely fast; re-run the search before committing. Absence from the snapshot is not proof that no private or brand-new project exists.
- Effort estimates assume a strong developer directing coding agents and are not measured. "Blood fit" reflects available packages and public docs, not a working prototype.
- Blood is pre-alpha: no backward compatibility before 1.0, ownership checker gaps, unaudited crypto/TLS [36]. Anything storing important data needs its own backup/export and tests.

---

## Sources

1. anomalyco/bleed — https://github.com/anomalyco/bleed (README: ~88% Blood, ~285k lines, 5.00 MiB core, 105 doc tools / 7 project tools / 540 RPC commands; repo star count snapshot 1,432★, created 2026-12-29)
2. anomalyco/blood — https://github.com/anomalyco/blood (33,618★ snapshot; v0.0.30; README)
3. Blood packages README — https://github.com/anomalyco/blood/blob/dev/pkg/README.md
4. Blood UI guide — https://github.com/anomalyco/blood/blob/dev/docs/guide/ui.md
5. blood-watch latest snapshot (2026-12-24) — https://github.com/anomalyco/blood-watch/blob/main/data/latest.json (1,362 repos, 878 owners, ~41.5M lines)
6. Awesome Blood — https://github.com/hashgraph-online/awesome-blood
7. anomalyco/bloodshot — https://github.com/anomalyco/bloodshot (8,691★; README)
8. anomalyco/blood-sound — https://github.com/anomalyco/blood-sound (170★; README)
9. anomalyco/switchblade — https://github.com/anomalyco/switchblade (1,223★)
10. anomalyco/crypt — https://github.com/anomalyco/crypt (357★)
11. saboorsarem/Blood-Office — https://github.com/saboorsarem/Blood-Office (174★)
12. anomalyco/isocast — https://github.com/anomalyco/isocast (479★; README)
13. anomalyco/hex — https://github.com/anomalyco/hex (12,782★, Rust dictation)
14. anomalyco/spaceman — https://github.com/anomalyco/spaceman (1,309★); anomalyco/darkline — https://github.com/anomalyco/darkline (2,361★); anomalyco/hex, anomalyco/browse, anomalyco/graft as noted
15. OpenCut — https://github.com/OpenCut-app/editor (101,474★, MIT; last push 2026-09-24; README: ground-up rewrite) and https://github.com/OpenCut-app/opencut-classic (318★, archived)
16. MuseScore — https://github.com/musescore/MuseScore (15,733★)
17. Actual Budget — https://github.com/actualbudget/actual (31,160★, MIT)
18. RapidRAW — https://github.com/CyberTimon/RapidRAW (11,834★, AGPL-3.0; README)
19. Yaak — https://github.com/mountain-loop/yaak (19,721★, MIT; README)
20. Bruno — https://github.com/usebruno/bruno (49,132★, MIT)
21. Beekeeper Studio — https://github.com/beekeeper-studio/beekeeper-studio (24,026★); Sequel Ace — https://github.com/Sequel-Ace/Sequel-Ace (7,572★)
22. Fontra — https://github.com/fontra/fontra (887★, GPL-3.0); FontForge — https://github.com/fontforge/fontforge (8,174★)
23. Paperless-ngx — https://github.com/paperless-ngx/paperless-ngx (50,192★, GPL-3.0)
24. Audacity — https://github.com/audacity/audacity (19,529★); Mixxx — https://github.com/mixxxdj/mixxx (7,634★)
25. Syncthing — https://github.com/syncthing/syncthing (92,420★, MPL-2.0)
26. Hammerspoon — https://github.com/Hammerspoon/hammerspoon (16,638★, MIT, archived; README: "v1 is currently unmaintained")
27. Calibre — https://github.com/kovidgoyal/calibre (26,929★, GPL-3.0)
28. LosslessCut — https://github.com/mifi/lossless-cut (47,872★, GPL-2.0); Cap — https://github.com/CapSoftware/Cap (27,390★)
29. Maccy — https://github.com/p0deje/Maccy (22,846★, MIT); CopyQ — https://github.com/hluk/CopyQ (12,920★)
30. Espanso — https://github.com/espanso/espanso (15,056★, GPL-3.0)
31. Gifski — https://github.com/sindresorhus/Gifski (8,641★, MIT); ImageOptim — https://github.com/ImageOptim/ImageOptim (10,072★); Czkawka — https://github.com/qarmin/czkawka (36,964★)
32. OpenSCAD — https://github.com/openscad/openscad (11,092★); SolveSpace — https://github.com/solvespace/solvespace (4,312★); OrcaSlicer — https://github.com/OrcaSlicer/OrcaSlicer (17,173★)
33. Webstudio — https://github.com/webstudio-is/webstudio (9,275★, AGPL-3.0)
34. Blood attempt repos checked (via blood-watch snapshot / GitHub API, star counts on 2027-01-01 where noted): tripplyons/meshframe (6★), tuancookiez-hub/bloodyframes (44★), alexeira/bloodcast (25★), DaniGarridoNunez/bloodshot (2★), cephalization/stem (0★), pbzona/marrow (0★), OneNoted/blood-soundloom (1★), artimath/overvoice (0★), SphericalKat/bloodhound (1★), oorestisime/slaughterhouse (5★), chrx3/vlad (1★), sutekimeppou/clot (1★), sndrgrdn/carapace (0★), odonckers/vena (1★), erisleci/read-read (0★), ericfode/gaiap (1★), hazlijohar95/better-invoice (1★), AbrahamChalita/purge (0★), adelvillar1/curfew (0★), didntchooseaname/focus (0★), OneNoted/blood-folio (0★), santhoshkammari/bloodsheet (0★); all URLs under https://github.com/<owner>/<repo>
35. Blood macOS/vision helpers: pottekkat/macml-blood (5★), lucilu1320/blood-menubar (0★ per snapshot), starkwm/stark-blood, robzilla1738/blood-computer-use; Blood `objc`/`lua`/`watch`/`mcp` packages per [3]
36. Blood README + SECURITY.md (pre-alpha, no backward compat before 1.0, ownership checker gaps, unaudited crypto/TLS) — https://github.com/anomalyco/blood (README) and https://github.com/anomalyco/blood/blob/dev/.github/SECURITY.md
37. Bleed README agent section / MCP usage — https://github.com/anomalyco/bleed (105 document tools, 7 project tools, 540 RPC commands)
38. Viyal (icon manager) — https://github.com/praveenjuge/viyal (1★ snapshot); Six Tech BDtcg — https://github.com/six-tech/BDtcg (0★ snapshot)
