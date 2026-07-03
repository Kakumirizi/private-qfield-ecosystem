# Platform Build Plan — Backend API, Dashboard, 3D

Status: planned 2026-07-03. Covers the genuinely-new build (expert plan Phases
4–6) that starts **after** the Week 1 gate (July 10). Nothing here runs during
Week 1; Stage 2 deliverables (`backend-api-scope.md`, `dashboard-v1-scope.md`,
`runbooks.md`) are this plan's direct inputs.

Correction on 2026-07-03: Unit F was started early. The self-hosted
QFieldCloud sandbox reached a useful Phase 1 checkpoint, then was parked. This
does not change the Week 1 priority: hosted-pilot security and Stage 2 proof
remain the critical path.

## Locked Decisions (do not re-litigate)

| Decision | Value | Source |
|---|---|---|
| Review mechanism | flag-column (`review_status`, `reviewed_by`, `reviewed_at`, `review_note`) — approved 2026-07-03 | `sync-and-review-policy.md` |
| Build start | after Week 1 gate; Weeks 2+ | Kenneth 2026-07-03 |
| Deployment | local Windows machine (API + dashboard run locally; database stays Cloud SQL PostGIS) | Kenneth 2026-07-03 |
| V1 users | Kenneth only — single admin account, no role UI in V1 | Kenneth 2026-07-03 |
| Stack | FastAPI · React + Leaflet · CesiumJS last | `architecture.md` |
| QFieldCloud | hosted is the baseline; self-hosted is a separate PoC track, never a V1 dependency | `self-hosted-qfieldcloud-assessment.md` |
| Field capture | offline editing is the default layer action; direct DB access from QField is not a safe default | `qfield-platform-deep-dive.md` |
| Field role | `reporter` preferred for insert-only work; `editor`/`manager` require organization-owned projects | `qfield-docs-inspection.md` |
| Secrets | `pg_service` + least-privilege DB roles; no credentials in QGIS project files or scripts | `qfield-docs-inspection.md` |
| Hard rule | **no schema changes while field devices may hold unsubmitted deltas** — pull/push all devices cleanly first | `qfield-platform-deep-dive.md` |
| Verification | QFieldCloud SDK/CLI for scripted checks; jobs/deltas are first-class evidence | `qfield-platform-deep-dive.md` |

## Build Order And Gates

```text
Week 1 (done/underway)   Stage 1 ✓ + Stage 2 (migration, sync proof, scope docs)
Week 2                   Unit A: pre-build hardening  →  Unit B: Backend API V1
Week 3                   Unit C: Dashboard V1
Week 4                   Unit D: pilot operation + hardening
Week 5+                  Unit E: 3D pilot   |   Unit F: self-hosted PoC resumes only if Week 1 gate is under control
```

Gate between every unit: the previous unit's acceptance criteria met with
evidence, per the Definition of Done in global standards. No unit starts early
because an earlier one "feels done."

Deviation record:

- Unit F sandbox boot started early on 2026-07-03.
- Evidence: `self-hosted-qfieldcloud-sandbox-evidence.md`.
- Problem: Week 1 hosted-pilot risks were still live: public production
  projects, unguarded deletes, hardcoded credentials, and Stage 2 not started.
- Current decision: park Unit F and return to Unit A / Stage 2 security work.

## Unit A — Pre-Build Hardening (Week 2, days 1–2)

Security debt that must not be built on top of. All items already tracked in
`open-action-items.md`.

1. Flip all three QFieldCloud projects private (after confirming no device
   depends on public access). Archive or delete stale `Mtn_Audit` and
   `Mtn_Field`.
2. Move sync credentials from `qfield_daily_sync.py` into the `.env` it
   currently ignores (script reads env at startup); rotate the QFieldCloud and
   database passwords afterward.
3. Create least-privilege database roles:
   - `sync_writer` — INSERT/UPDATE on mapped field tables + `qfield_sync_log`;
     no DELETE, no DDL
   - `api_reader` — SELECT on pilot tables and views
   - `api_reviewer` — UPDATE limited to the four review columns on pilot tables
   `postgres` remains admin-only. The sync script and API never use it again.
4. Fix `OFC_FAT_FDT` sequence drift (setval to max fid) — after backup, with
   approval.
5. Run the QGIS/QField package preflight runbook (from Stage 2 `runbooks.md`):
   exactly one root `.qgs`/`.qgz`, no stale project files, no hidden files,
   project private, "Restrict project files" where the role model supports it,
   `pg_service` instead of embedded credentials, attachment paths relative.

Acceptance: projects private; script runs from `.env` with rotated secrets;
three roles exist and are used; sequence clean; preflight checklist passes and
is saved as evidence.

## Unit B — Backend API V1 (Week 2)

FastAPI, running locally, connecting to Cloud SQL as `api_reader`/`api_reviewer`.
Single admin login (Kenneth) — token auth, no registration endpoint, no role
system in V1. Build only these modules, in order:

1. **Health** — DB reachability, last sync-log entry age, pending-delta count
   via QFieldCloud SDK.
2. **Auth** — login/refresh/logout for one admin account; password hash in a
   platform table, secrets in `.env`.
3. **Review queue** — list pilot-layer features where `review_status='pending'`,
   with attributes and photo URLs; feature detail endpoint.
4. **Review decisions** — approve / reject / request-correction / supersede.
   Writes the review columns via `api_reviewer` AND appends to a
   `review_events` audit table (reviewer, timestamp, feature ref, decision,
   note) — the review-event log Stage 1 left open.
5. **Sync monitor** — read `qfield_sync_log` + parse the CSV logs; per-run
   counts, errors, skipped layers. QFieldCloud job/delta status via the SDK so
   the dashboard shows cloud-side evidence, not only DB row counts.
6. **Map data** — GeoJSON per pilot layer with review status, paged/bbox-limited.

Explicitly not in V1: user management, layer-permission editing, project CRUD,
device check-ins, analytics. They arrive with V2 when a second real user exists.

Acceptance: every endpoint exercised end-to-end against real pilot data; a
review decision made through the API is visible in QGIS; unauthorized requests
rejected; no secrets in code or responses; API cannot write outside the four
review columns.

## Unit C — Dashboard V1 (Week 3)

React + Leaflet, served locally alongside the API. Four screens, each answering
a real operational question:

1. **Review queue** — map + attribute panel + photos, approve/reject/correct
   buttons. *Replaces: manual QGIS inspection of new submissions.*
2. **Sync history** — runs, counts, errors, skipped layers, job/delta status.
   *Replaces: reading CSV logs by hand.*
3. **Map view** — pilot layers colored by review status (pending/approved/
   rejected). *Replaces: no current way to see review state spatially.*
4. **Overview** — last sync age, pending count, error count, QFieldCloud job
   health. *Replaces: "is everything OK?" requiring three tools.*

Acceptance: Kenneth reviews one real field submission start-to-finish from the
dashboard (see photos → decide → verify in QGIS); a sync failure is diagnosable
from screen 2 without opening a CSV; screens load usably against the 20k-row
pole table (bbox/pagination proven).

## Unit D — Pilot Operation And Hardening (Week 4)

Run the pilot loop for real: field capture → sync → review in dashboard →
approved data visible. Fix what operation exposes. Decide from evidence:

- move field collaborators to `reporter` (insert-only) or to an
  organization-owned project for controlled `editor` access
- individual accounts vs shared (cost vs audit); evaluate
  `QFC_PG_EFFECTIVE_USER` + row-level security as the V2 per-user audit path
- map or remove the unmapped field layers (`48C_Checked`, `Clients`,
  `labels_pilot`)

Acceptance: two weeks of field submissions processed through the dashboard;
review-event audit trail complete; decision recorded on roles/ownership.

## Unit E — 3D Pilot (Week 5+, only after Unit D)

Per expert plan Phase 8: add/validate `height_m`, `elevation_m`, `z_source` on
a small pilot area (poles first — height is the proven use case); one CesiumJS
page fed by the existing API; click-through to attributes. Performance tested
before any expansion. 3D must improve inspection or communication or it stops
here.

## Unit F — Self-Hosted QFieldCloud PoC (parallel track, sandboxed)

Status: Phase 1 checkpoint reached early on 2026-07-03, then parked.

Evidence:

`self-hosted-qfieldcloud-sandbox-evidence.md`

Current rule:

- do not resume Phase 2 until Unit A / Stage 2 hosted-pilot risks are under
  control
- keep sandbox containers stopped when not actively testing
- never connect this sandbox to production PostGIS or live MTN audit data

When resumed, the PoC runs Stage B of
`self-hosted-qfieldcloud-assessment.md`: Docker Compose sandbox, never touching
production data, with its acceptance criteria. Outcome is a go/no-go input to
the Stage C production decision — it does not block Units B–E.

Additional Phase 2 test from the 2026-07-03 critique:

- create both a user-owned project and an organization-owned project
- attempt to assign `editor` collaborators in both
- use the running code to resolve the contradiction between official docs and
  hosted API observations

## Risks

- **Schema-change vs pending-deltas collision**: the Stage 2 flag-column
  migration itself must respect the hard rule — pull/push all devices before
  applying it. This is the likeliest way to break the pilot.
- **Local-machine availability**: dashboard exists only when the PC is on; fine
  for single-user V1, revisit at V2 (documented migration path: same stack to
  Cloud Run).
- **QFieldCloud plan limits**: role changes (reporter/org) may interact with
  hosted-plan constraints; verify in UI before committing (API showed `editor`
  collaborators on a user-owned project, which contradicts the official docs —
  reconcile during Unit A).
- **Scope creep**: V2 features (roles UI, analytics, multi-project) have a
  named home — this file's V2 section — so they don't leak into V1.
- **Self-hosted TLS on mobile**: Windows/browser certificate testing is not
  enough. QField on Android must trust the self-hosted server certificate.
  Before Phase 4 package/download testing, either install the mkcert root CA on
  the test device or use a real hostname with a trusted certificate.
- **Sandbox resource load**: QFieldCloud plus QGIS worker images are heavy on a
  Windows workstation that also runs QGIS and the hosted-pilot work. Keep
  `docker compose --env-file .env stop` as the default parked state.
