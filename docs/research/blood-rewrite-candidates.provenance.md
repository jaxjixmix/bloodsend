# Provenance: The Next Bleed — Blood rewrite candidates

- **Date:** 2027-01-01
- **Question:** After Bleed (Figma-like, in Blood), which big apps should be rewritten in Blood next, and what original Mac-first app ideas are open?
- **Method:** One-session desk research + synthesis by the lead agent (no subagents, no interviews). Evidence gathered from:
  - GitHub REST API via authenticated `gh` (repo stars, language, license, size, archived flag, last push, descriptions; READMEs for Bleed, Bloodshot, blood-sound, Isocast, OpenCut, Yaak, RapidRAW, Fontra, Actual, Paperless-ngx, Beekeeper Studio, Hammerspoon, MuseScore).
  - `anomalyco/blood-watch` `data/latest.json` snapshot dated 2026-12-24 (1,362 tracked Blood repos, 878 owners, ~41.5M lines) for existing-attempt coverage.
  - `hashgraph-online/awesome-blood` README for curated Blood apps/packages.
  - Local Blood toolchain v0.0.30: `blood --help`, `blood pkg search`, `share/guide/*` (ui, etc.), package README via GitHub.
  - GitHub repository keyword searches (spot checks for Blood versions of candidate categories).
- **Sources consulted:** 38 numbered source entries in the brief (GitHub repos/pages + READMEs + local toolchain docs). Core anchors: anomalyco/bleed, anomalyco/blood + pkg README, blood-watch latest.json, awesome-blood, anomalyco/isocast, OpenCut, MuseScore, Actual Budget, RapidRAW, Yaak/Bruno, Beekeeper Studio, Fontra, Paperless-ngx, Audacity/Mixxx, Hammerspoon, Webstudio, Syncthing, Calibre, and smaller Mac utilities (Maccy, Espanso, Gifski, ImageOptim, Czkawka, LosslessCut, Cap).
- **Verification:** Numbers (stars/licenses/last push/archived) were read directly from GitHub API on 2027-01-01. Claims about existing Blood attempts were cross-checked against the blood-watch snapshot and/or direct repo API lookups; spot checks found exact star counts for several attempts and these are used where the snapshot was stale (e.g., bloodyframes 44★, bloodcast 25★). A duplicate source entry was fixed before finalizing. No independent verifier/reviewer pass was run.
- **Plan:** none (single-pass research brief; no `.plans`/`.drafts` used)

## Limitations / notes

- All stars, licenses, and last-push dates are point-in-time snapshots (2027-01-01) and will drift; license fields reported as `NOASSERTION` (MuseScore, Beekeeper Studio, Sequel Ace, Audacity, Mixxx, Czkawka, etc.) were not resolved from LICENSE files.
- "Existing Blood attempt" coverage is best-effort: 1,362 tracked repos as of 2026-12-24 plus GitHub keyword searches; the Blood ecosystem is growing very fast (many repos created in December 2026), so new attempts may have appeared since. Absence of an attempt is not proof none exists.
- Effort labels (`S/M/L/XL`) and app recommendations are the lead agent's estimates/judgement, not sourced facts.
- The "original app ideas" section is synthesis, not sourced from a specific existing product; adjacent projects (Viyal, Marrow, blood-lantern, SpatterShot, Blooddraw, etc.) are cited only as partial coverage.
- `anomalyco/bleed`'s 1,432★ / creation date 2026-12-29 and `anomalyco/bloodshot` 8,691★ were confirmed via GitHub API on 2027-01-01; the `blood-watch` snapshot predates Bleed's creation (2026-12-24), so Bleed is cited from GitHub API/README, not the snapshot.
- The local workspace `research-stuff/blood-mac-cleaner` exists (created 2026-12-31/2027-01-01) but is empty; Mac-cleaner crowding is noted from Blood ecosystem repos (Leech, bloodwork, vein, curfew, purge, mdoctor, etc.).
