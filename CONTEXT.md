# Equilibrium — Context

## Current state

_Last updated 2026-12-10 23:08 IST by Claude Code (Opus 5.5) · Shivank's Mac mini_

**What it is.** A local-only reflection app for noticing and handling
triggered moments. An "I'm triggered" SOS entry (scripts, one-minute
breathing, five-step grounding, a ten-minute step-away timer, visible
emergency guidance), voice-or-type capture where conservative local rules
propose fields that the user must confirm, short follow-ups on goal and
pause, a story timeline, progress metrics that count missing data openly,
and JSON export/import. No account, no API key, no remote AI.

Two front ends:
- **Web** (`dist/`, hand-written, no build step), served by `server.mjs` on
  loopback at http://127.0.0.1:4173 (`npm start`). Data lives in the browser's
  localStorage (`equilibrium.local.v1`, schema version 2), unencrypted.
- **Native iOS** (`ios/`, SwiftUI, iOS 17+), built on 2026-10-17 while the repo was in `~/Codex`.
  Simulator tests pass; physical device and TestFlight untested. Committed
  on `away/2026-12-equilibrium` (draft PR, not merged; see below).

GitHub: `tandava-1/equilibrium-v1` (private). Built in
`~/Codex/equilibrium-v1`; moved to `~/Claude/equilibrium-v1` on 2026-10-31.
`~/Claude/_archive/equilibrium` is an older no-remote copy (1 local commit,
"Update Site source", 2026-10-15).

**Branches.** Local is on `feat/equilibrium-mobile-mvp` at the MVP commit.
That branch was merged as PR #1, and the nightly review's PR #2 then removed
some dead code on `main`. So `origin/main` is 4 commits ahead of this branch,
and local `main` is stale at the initial commit.

**Away run (8–11 Dec 2026).** Branch `away/2026-12-equilibrium`, cut from
local `feat/equilibrium-mobile-mvp` (which includes the unpushed CONTEXT.md
commit), with a draft PR into that branch. It holds the iOS app and README
pointer, a fix for two flaky UI tests, the web import dedupe fix, and UI
tests that start from empty sandboxed data, a competitor pass, and a fix
for the web step-away timer. All pushed (the 10 Dec 07:58 push that was
blocked went through at 22:45). Nothing uncommitted remains.

**Folder map.**

```
equilibrium-v1/
├── CONTEXT.md, AGENTS.md, CLAUDE.md, README.md
├── dist/          the web app source: app.js (UI), model.js (data, routes),
│                  ai.js (local rule-based extractor, not AI), styles.css
├── server.mjs     loopback static server with strict CSP
├── tests/         node:test suites (27 cases)
├── ios/           SwiftUI app + XcodeGen project.yml (on the away branch)
├── docs/
│   ├── engineering/IMPLEMENTATION.md   schema v2 and the UX decisions applied
│   ├── product/research/2026-12-competitors.md   competitor pass
│   └── design/    empty
└── .github/workflows/test.yml   npm test + syntax check on PRs and main
```

**Done.** Web MVP from the UX handoff and three concept mockups (capture,
SOS, progress), schema v2 with provenance and confirmation, 23 tests, CI.
Backup import dedupes IDs within one file (web, 9 Dec; iOS already did).
Native iOS first version: 8 model tests + 2 UI tests, all green on the
iPhone 17 Pro simulator (3 consecutive runs, 10 Dec). UI tests run in a
data sandbox (`--ui-test-sandbox`, `--ui-test-reset`; see `ios/README.md`)
and never touch the simulator's real app data.

**Deliberately out.** Remote extraction or model choice, automated safety
classification, region-specific crisis numbers and call actions, four-week
trend thresholds, reminders, role-play, formal accessibility and usability
audits. The app must not be relied on to detect or manage emergencies.

**Open questions.**
- The away PR targets `feat/equilibrium-mobile-mvp`, which is already merged
  into `main`. To land it, retarget the PR to `main` (it will also carry the
  CONTEXT.md commit `ee00f51`).
- Nightly review flagged, not fixed: `app.js` (about 1,340 lines) has no tests beyond a syntax check.
- What "Partly" should mean for goal alignment (left out until defined).
- Which region's crisis resources to show.
- The UX handoff and mockups the build was based on aren't in the repo; they
  would belong in `docs/design/`.

**Next.** Review the away PR. Decide on the four ideas in
`docs/product/research/2026-12-competitors.md` (therapist printout, SOS by
named state, iOS step-away timer, pattern view).
The simulator still holds 27 old test moments in its real app data; delete
the app from the simulator to clear them if wanted.

## Log

### 2026-10-15 — reconstructed
**Changed:** Repo initialised; Codex's mobile-first web MVP added on
`feat/equilibrium-mobile-mvp` and merged as PR #1.
**Decided:** Local-only. Local suggestions are labelled "Local suggestion",
never "AI". Voice consent is asked every time. Unanswered is never coerced to
false.

### 2026-10-17 — reconstructed
**Changed:** Native SwiftUI companion built in `ios/` (left uncommitted).
Nightly review PR #2 removed unused helpers and a dead metric on `main`
(merged 2026-10-19).

### 2026-10-31 — reconstructed
**Changed:** Moved from `~/Codex/equilibrium-v1` to `~/Claude/equilibrium-v1`.
The older no-remote copy went to `~/Claude/_archive/equilibrium`.

### 2026-11-01 06:53 IST — Claude Code (Opus 5.5) · Shivank's Mac mini
**Changed:** Added CONTEXT.md, AGENTS.md and a one-line CLAUDE.md. Moved
`IMPLEMENTATION.md` to `docs/engineering/` (nothing referenced its path) and
created empty `docs/product/` and `docs/design/`. Fetched `origin` to see the
branch state. The uncommitted `ios/` folder and README change were left
alone.
**Decided:** Committed on the current branch as asked, even though it is
already merged; these files will need to reach `main` with the iOS work.
**Next:** See "Next" above.

### 2026-12-09 02:11 IST — Claude Code (Opus 5.5) · Shivank's Mac mini
**Changed:** Away-run slice. On new branch `away/2026-12-equilibrium`:
committed `ios/` and the README pointer after checking every file for
secrets, signing team and personal data (none; bundle ID
`com.shivank.equilibrium` only) and for network calls (none). Regenerated the
Xcode project with XcodeGen: no diff. Fixed two flaky UI tests in
`ios/UITests/FlowTests.swift` (dropped tab tap after launch; typing before
the reflection field had focus) with retries and bounded waits. Test-only.
**Decided:** Branched from `feat/equilibrium-mobile-mvp` because the away-run
backlog names it as base; the PR notes it should be retargeted to `main` to
land. Two commits: the app as built on 17 Oct, then the test fix, so the
original work stays reviewable on its own.
**Next:** Import dedupe (web) on the same branch; then UI tests should start
from empty data.

### 2026-12-09 17:05 IST — Claude Code (Opus 5.5) · Shivank's Mac mini
**Changed:** Away-run slice, on `away/2026-12-equilibrium` (68f11f8). Web
backup import now dedupes IDs repeated within one file. Validation and merge
moved from `dist/app.js` into `dist/model.js` (`validateBackup`,
`newBackupRecords`, `mergeBackup`); new `tests/backup.test.mjs` (7 cases,
23 total, all pass; `node --check` passes).
**Decided:** First copy of a repeated ID wins, the same rule as for IDs
already saved and as the iOS store. The confirm dialog now says how many
new moments will be added and how many are skipped, instead of the file's
raw count (a correctness fix to the existing sentence, not new UX). Empty
IDs are now rejected, matching iOS. Not checked in a browser: the preview
tool only reads the shared `~/.claude/launch.json`, which the unattended run
did not edit.
**Next:** UI tests start from empty data (launch argument).

### 2026-12-10 07:58 IST — Claude Code (Opus 5.5) · Shivank's Mac mini
**Changed:** Away-run slice, on `away/2026-12-equilibrium` (79a6160). New
`DataLocation` in `ios/Equilibrium/Model.swift`: with `--ui-test-sandbox`
the moments file goes to `tmp/equilibrium-ui-test.json` and `@AppStorage`
(draft, intention) to the `equilibrium.ui-test` defaults suite; with
`--ui-test-reset` both are emptied at launch. `App.swift` uses it for the
Store, `.defaultAppStorage`, and Delete all. `FlowTests` launch fresh; the
draft test relaunches without reset. SOS test now asserts exactly 1 moment
on Progress, and the draft test asserts no leftover draft. 3 new unit
tests. iOS 8 + 2 green, 3 consecutive full runs; npm test 23/23.
**Decided:** Launch arguments rather than a separate test build or wiping
the real container, so normal launches are untouched and nothing needs
the simulator reset. A fixed sandbox name plus a reset flag (not a fresh
name per run) so no files pile up. Real data checked before and after:
27 moments both times. Old test moments were left alone, not deleted.
**Next:** Competitor pass on emotion-regulation apps (backlog item 3).

### 2026-12-10 23:08 IST — Claude Code (Opus 5.5) · Shivank's Mac mini
**Changed:** Away-run slice on `away/2026-12-equilibrium`. Pushed the two
commits that were blocked on 10 Dec morning. Competitor pass in
`docs/product/research/2026-12-competitors.md` (Headspace SOS, Calm, Finch,
Bearable, DBT Coach and diary-card apps, How We Feel; sourced). Fixed the web
SOS step-away timer: changing the script mid-exercise redrew the page, which
moved "You can return around" later each tap and briefly reset the
countdown. End time now kept in state; `exerciseStatus()` in `model.js`
drives render and tick; 4 tests (`tests/sos-exercise.test.mjs`), npm test
27/27, syntax check passes.
**Decided:** Every idea from the pass needs a product call, so all four went
to the away-run questions instead of being built. No browser check: the
preview tool only reads the shared launch config, which isn't edited
unattended. iOS step-away has no timer at all; parity left as a question.
**Next:** Shivank picks from the four ideas.
