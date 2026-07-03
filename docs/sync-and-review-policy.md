# Sync And Review Policy

Status: verified against the live sync tool, logs, and database on 2026-07-03.
Evidence in `live-verification-evidence.md`.

## Goal

Define how QField edits move into PostGIS during the Week 1 pilot without
damaging production data or hiding failures.

## Verified Current Sync Path (2026-07-03)

```text
QField Cloud (Mtn_Audit_As-built)
  -> qfield_daily_sync.py            # tool of record, runs daily, --dry-run supported
     -> PostGIS on Cloud SQL (public schema, direct to production)
        -> qfield_sync_log           # 1,066 applied deltas; 95-320/day recently
        -> CSV sync logs             # D:\NETIS\qfield_changes\logs\
```

- `D:\NETIS\qfield_changes\qfield_daily_sync.py` — operational tool.
  `qfield-postgis-sync-hub` has **not** replaced it (scaffold only; its
  `sync_runs`/`sync_run_items` tables exist in the DB, empty).
- Reference: `D:\NETIS\qfield_changes\QFIELD_SYNC_TOOL.md`
- Dry-run-before-real is already practiced (2026-07-03: 07:24 dry-run, then
  real runs).
- **Deletes are currently applied to production with no review**, including on
  pilot layer `network_issues` (1 delete applied 2026-07-03).

## Official QFieldCloud Workflow Alignment

Official QFieldCloud documentation describes field sync as a job/delta workflow:

```text
QGIS/QFieldSync upload -> process_projectfile job
QField package/download -> package job
QField push changes -> apply_deltas job
QGIS/manager download -> synchronize changed files
```

Source: https://docs.qfield.org/reference/qfieldcloud/workflow/

Implication for our system: the dashboard and runbooks should eventually track
QFieldCloud job/delta status, not only PostGIS row counts. The current
`qfield_daily_sync.py` remains the tool of record for Week 1, but Stage 2 should
evaluate the official QFieldCloud SDK/CLI for repeatable verification of
projects, collaborators, files, jobs, and deltas:

https://docs.qfield.org/reference/qfieldcloud/sdk/

## Sync Safety Rules

- Run dry-run before real sync.
- Do not run destructive production changes without backup/recovery path.
- Keep protected columns out of QField writes.
- Log unknown layers as `SKIP_NO_MAPPING`; do not silently discard them.
- Treat `NOT_FOUND` patches as evidence that field device state is stale.
- Treat deletes as high-risk until proven.
- Do not hide malformed device deltas; log and resolve field-side where needed.
- Prefer QFieldCloud `reporter` access for field users who only need to insert
  new data; do not grant update/delete capability just because it is convenient.

## Protected Columns

**Source of truth: the `PROTECTED_COLS` set in `qfield_daily_sync.py`** — that
is what actually executes. The documented copy lives in
`data-layer-inventory.md`; this policy references it rather than duplicating
it. Verified 2026-07-03: the implemented set is a global strip-list applied to
every incoming delta regardless of table; per-table presence varies (e.g.
`OSP_JB` has no `jb_label` column at all). Any change to the protected set is a
sync-tool code change and must be logged.

## Pilot Layer Policy

| Layer | Proposed Policy | Reason |
|---|---|---|
| `network_issues` | staging/review preferred | low row count; naturally reviewable; good approval proof |
| `OSP_JB` | staging/review for creates/updates; no deletes in pilot | important asset layer; labels/photos matter |
| `OSP_MTN_Pole` | staging/review or controlled direct update; no deletes in pilot | core asset layer; high operational impact |

## Direct-To-Production vs Staging

### Direct-to-production is acceptable when:

- the layer is low risk
- field forms are tight
- protected columns are enforced
- rollback is simple
- dry-run output is clean
- deletes are disabled or separately approved

### Staging-and-review is required when:

- feature identity matters
- labels/photos are critical evidence
- edits can affect reports or client deliverables
- users may be working from stale project data
- deletes or reclassification are possible
- business rules are still being tested

### Week 1 Decision (2026-07-03): flag-column review — **APPROVED by Kenneth**

Use **direct sync + review-status flag column**, not staging tables, for the
Week 1 pilot:

1. No staging schema or database exists (verified — `public` only). Creating
   one and rerouting the sync is real engineering inside a one-week window.
2. The sync path writes direct to production several times daily; intercepting
   a live path mid-week is higher-risk than annotating it.
3. `network_issues` already has a `Status` column — the pattern is
   half-implemented on the easiest pilot layer.
4. The immediate danger is deletes, not creates/updates — and deletes are
   addressable by disabling the delete path for pilot layers, which requires no
   staging.

Concretely: add an additive `review_status` column (default `pending`) plus
`reviewed_by`/`reviewed_at`/`review_note` to the three pilot tables (Stage 2,
additive migration, with backup), add those columns to `PROTECTED_COLS` so
QField can never write them, and disable delete application for pilot layers.
Staging tables remain the right long-term model once the platform schema and
dashboard exist.

Official-doc correction: before changing database schema, first reduce risk at
the QFieldCloud boundary where possible. If the field workflow can be insert
only, move field collaborators toward `reporter`; then use the sync tool to
block deletes and protect review columns. If field users must update existing
assets, the review-status controls become more important and organization-owned
QFieldCloud project roles should be considered.

## Credential And Secret Policy

Official QFieldCloud docs support encrypted secrets, including `pg_service`, at
organization, project, and user-assigned levels:

https://docs.qfield.org/reference/qfieldcloud/secrets/

Week 1 rule:

- keep the working sync script stable
- do not put database credentials inside QGIS project files
- do not broaden database privileges to make QFieldCloud easier

Stage 2 direction:

- move hardcoded sync credentials into environment variables or a secret store
- create a limited database role for the sync service
- use separate database roles for read-only, insert/update, and admin/delete
- use QFieldCloud `pg_service` secrets where QFieldCloud-managed PostGIS access
  is needed

## Review Decisions

Supervisors should have four decisions:

| Decision | Meaning |
|---|---|
| Approve | accept the submission into production or mark it valid |
| Reject | do not use the submission; record reason |
| Request correction | field user must fix missing/unclear data |
| Supersede | newer/better submission replaces older one |

Each decision must record:

- reviewer
- timestamp
- submission/layer/feature reference
- reason or note
- evidence checked, especially photos where relevant

## Known Failure Modes To Test

All of these were confirmed live in the 2026-07-03 logs — they are current
behavior, not history:

| Failure Mode | Verified 2026-07-03 | Week 1 Action |
|---|---|---|
| duplicate delta | `qfield_sync_log` filtering works (1,066 tracked) | none — working |
| unknown layer | `48C_Checked`, `Clients`, `labels_pilot` skipping daily | decide: map, remove from field packages, or accept skip |
| stale device patch | `NOT_FOUND` handling present | document device re-sync procedure |
| malformed delete | 2 empty-pk delete errors in today's run (`WHERE fid=''`) | disable delete path for pilot layers |
| NULL required value | 6 `aerial_cable` creates failed on `cable_type_code` NOT NULL — script injects it only for underground aliases | extend injection to aerial aliases or fix QField form (not a pilot layer, but fix soon) |
| sequence drift | **live on `OFC_FAT_FDT`**: seq=2,453 < max fid=2,456, duplicate-key error today; pilot-table sequences clean | fix `OFC_FAT_FDT` setval in Stage 2 with approval |

## Dry-Run Checklist

Before any real sync:

- [ ] confirm target database
- [ ] confirm target QField project
- [ ] confirm pilot layers are mapped
- [ ] confirm protected columns list
- [ ] run dry-run
- [ ] inspect creates/patches/deletes count
- [ ] inspect `SKIP_NO_MAPPING`
- [ ] inspect `NOT_FOUND`
- [ ] inspect errors
- [ ] confirm no unexpected deletes

## Real Sync Checklist

Only after clean dry-run:

- [ ] backup or confirm recovery path
- [ ] confirm the date/range/layer scope
- [ ] confirm reviewer/owner approval
- [ ] run real sync
- [ ] save log
- [ ] record counts by layer and result
- [ ] verify affected table counts
- [ ] spot-check changed features in QGIS/PostGIS
- [ ] record issues in `pilot-sync-evidence.md`

## Evidence To Capture

For Week 1:

- dry-run command
- dry-run timestamp
- target project
- target date/range
- total deltas
- creates/patches/deletes
- skipped layers
- errors
- known duplicate or NOT_FOUND cases
- final decision: safe/unsafe for real sync

## Resolved (2026-07-03)

- Sync hub vs daily script → **daily script is the tool of record**; hub is a
  scaffold with empty tables.
- Who signs off before a real sync → **Kenneth (`solitontelmec`)**.
- Deletes for Week 1 → **disable the delete path for pilot layers** (empty-pk
  delete errors and unreviewed production deletes both observed live today).

## Open Decisions

- **Approve or reject the flag-column recommendation above** (Kenneth). This is
  the gate between Stage 1 and Stage 2 design work.
- Decide whether field workers can operate as `reporter` users for insert-only
  pilot workflows, or whether they truly require update rights.
- Decide whether to move the project to QFieldCloud organization ownership so
  `editor` and `manager` roles are officially available.
- Where review decisions are recorded: the pilot tables' new
  `reviewed_by`/`reviewed_at`/`review_note` columns cover per-feature state,
  but a review *event* log (audit history of approve/reject/supersede) needs a
  home — likely a platform table in Stage 2.
- How "Supersede" interacts with `qfield_sync_log` idempotency: a superseding
  submission is a new delta, so no conflict, but the superseded feature's
  history must stay traceable. Define in Stage 2 review workflow.
- What date/range the Stage 2 dry-run evidence should cover (suggest: all
  unprocessed at time of run, matching current daily practice).
- What to do with the recurring unmapped layers (`48C_Checked`, `Clients`,
  `labels_pilot`) — map them, remove them from field packages, or accept the
  skips.
