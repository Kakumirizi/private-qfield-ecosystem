# Work Critique

## Stage 1 Gate Assessment (2026-07-03)

Evidence: `live-verification-evidence.md`. Verdict per acceptance criterion:

| # | Stage 1 Acceptance Criterion | Verdict | Evidence |
|---|---|---|---|
| 1 | Name the pilot project, users, QGIS project, QField project, PostGIS tables | **PASS** | Project `Mtn_Audit_As-built` (active, verified via API); accounts `solitontelmec` + 3 shared editors; tables `network_issues` (128), `OSP_JB` (4,590), `OSP_MTN_Pole` (20,297) verified live |
| 2 | Know which layers are editable and which are read-only | **PASS (with caveat)** | Editability is governed by sync `LAYER_MAP` + project packaging — QField Cloud has no layer-level control (verified). Live deltas confirm pilot layers active. Caveat: devices also submit unmapped layers (`48C_Checked`, `Clients`, `labels_pilot`) |
| 3 | Know where photos are stored and how they link to features | **PASS** | Photo URL columns verified on pilot tables (`JB_Photo_URL`, `Site_Photo_URL`, ..., `jb_label_photo`/`pole_label_photo` + `capture_date`, `photo_captured_by`); Drive index table `drive_photo_index` (77,454 rows) present |
| 4 | Know the current sync route and main failure cases | **PASS** | `qfield_daily_sync.py` confirmed as tool of record; all six documented failure modes observed live in 2026-07-03 logs, including sequence drift on `OFC_FAT_FDT` |
| 5 | First permission matrix for real users | **PASS** | Matrix rebuilt around the four verified accounts; single Field Worker role decision recorded with rationale |
| 6 | Written decision for direct-to-production vs staging/review | **PASS** | Flag-column review approved by Kenneth 2026-07-03; recorded in `sync-and-review-policy.md` |

**Gate result: PASS — Stage 1 closed 2026-07-03.** Stage 2 may proceed.

New findings the original critique did not anticipate:

- All three QField Cloud projects are **publicly visible** (`private=False`).
- Credentials hardcoded in the sync script and duplicated in an unused `.env`.
- Single `postgres` login role serves every consumer of the database.
- Deletes flow to production unreviewed, and malformed (empty-pk) deletes
  error daily.
- Two stale QField Cloud projects (`Mtn_Audit`, `Mtn_Field`) still exposed.
- Self-hosted QFieldCloud is not a small sync replacement. It is a full
  application stack with Django, object storage, app database, SSL, queue
  workers, dynamic headless QGIS workers, email, backups, and monitoring.

## What Is Strong

- The idea is practical because it is built around tools already used in GIS
  work: QGIS, QField, PostGIS, and web dashboards.
- The existing assets reduce setup cost. We do not need to spend energy proving
  that QGIS, QField, or PostGIS can work.
- The project has real operational value for telecom, utilities, field audits,
  infrastructure mapping, and data-quality control.
- The separation between field collection, database, review, and dashboard is
  the right architectural direction.
- Starting with QField Cloud is wise because custom offline sync is expensive
  and risky.

## What Is Weak In The Current Plan

- The plan previously had no hard SMART goal, deadline, or stage gates. That
  made it too easy to keep planning without proving progress.
- The current spec is still too generic. It does not yet name the real database,
  schemas, QField projects, users, or operational layers.
- The schema is a good prototype, but it may duplicate things that already exist
  in the live database.
- The review workflow is described, but not yet tied to exact field layers and
  business rules.
- The dashboard is still conceptual. It must be driven by real supervisor/admin
  questions, not by a generic list of features.
- The relationship between QField Cloud permissions, dashboard permissions, and
  database permissions still needs a hard security decision.
- Photo handling is not yet detailed enough. Field evidence is often where GIS
  systems become messy.
- 3D is exciting but currently premature unless we identify a real inspection or
  reporting use case.

## Main Risks

- Building new tables without understanding the existing database could create
  two conflicting sources of truth.
- Assuming users are controlled by the dashboard while they still have QField or
  database access elsewhere could create a false security model.
- Syncing directly into production tables without review could preserve bad
  field submissions too quickly.
- Over-designing the platform before testing one pilot workflow could slow the
  project.
- Weak QGIS forms could push too much cleanup work downstream.
- Poor photo naming/storage rules could break evidence traceability.
- Self-hosting QFieldCloud too early could turn field workflow problems into
  infrastructure problems before the pilot workflow is proven.

## Corrections We Should Make

- Use the two-stage one-week plan as the controlling project frame.
- Begin with inventory and critique, not coding.
- Treat existing database tables as the first-class reality.
- Make the platform schema adaptive: use it to fill missing control/review gaps,
  not to replace working data structures.
- Define one pilot workflow before building a general platform.
- Build dashboard APIs only for real operational questions.
- Delay 3D until data quality and review workflows are stable.
- Create runbooks early, because field systems fail in ordinary operational
  ways: wrong user, wrong layer, bad sync, missing photo, duplicate feature.
- Treat self-hosting as a separate proof-of-concept after the hosted
  QFieldCloud pilot works.
- Add a QGIS/QField package preflight: single project file, private project,
  relative paths, no hidden files, restricted project file edits, offline
  editing mode, pg_service secrets, constraints, defaults, and attachment paths.

## Questions We Must Answer During Audit

- Which database is the operational source of truth today?
- Which layers are actively edited from QField?
- Which layers should be read-only reference layers?
- Which field edits require supervisor approval?
- Who are the actual user groups and what should each group be allowed to do?
- Where are photos stored today?
- How are photos linked to features today?
- What is the current sync method and what errors have already happened?
- Which data quality problems occur most often?
- What does Kenneth need to see first in the dashboard to save time?

## Quality Bar

This project is good only if it makes field operations more controlled,
traceable, and easier to manage. It is not successful merely because it has a
database schema, an API, or a dashboard.

The best version of this system should feel like a professional GIS operations
desk: fewer unclear edits, fewer missing photos, fewer permission mistakes,
faster review, and better evidence for project delivery.
