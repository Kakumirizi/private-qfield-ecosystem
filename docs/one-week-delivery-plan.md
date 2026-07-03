# One-Week Delivery Plan

## Project Goal

Within one week, deliver a working V1 foundation for a private QField ecosystem
that improves the existing QGIS/QField/PostGIS workflow instead of rebuilding it
from scratch.

The week is successful if we can prove one controlled pilot workflow:

```text
known users -> known QField/QGIS project -> known PostGIS layers
-> controlled permissions plan -> dry-run/real sync evidence
-> documented review/control path -> dashboard/API scope ready for build
```

This is not the full final platform. It is the first reliable operating version
that makes the larger system possible.

## Feasibility Judgment

### Can the full private QField ecosystem be completed in one week?

No. A complete platform with production dashboard, backend API, role management,
approval workflow, analytics, and 3D visualization is not realistic in one week
without cutting corners.

### Can a serious V1 be completed in one week?

Yes, if the goal is tightly scoped:

- inventory the current system
- select one pilot project/layer set
- define the user/layer permission model
- adapt the database design to the existing database
- prove sync behavior on the pilot workflow
- define dashboard/API requirements from real operational needs
- produce runbooks and next implementation backlog

That V1 is valuable because it stops blind building and gives us a controlled
path forward.

## Two-Stage Project Structure

## Stage 1 - Discovery, Audit, And Control Design

### SMART Goal

By the end of Day 3, produce a complete current-system audit and control design
for one pilot QField workflow, covering the existing database, QGIS project,
QField Cloud users/projects, editable layers, photo evidence, sync path, and
known failure points.

Most of Stage 1 must be pre-filled from the Obsidian wiki before asking for new
information. The goal is to verify gaps, not rediscover known facts.

### Why This Stage Matters

This stage prevents the main failure: building a dashboard or schema that does
not match the real field system.

### Stage 1 Requirements

Access needed:

- database connection details or schema export
- QGIS project file or screenshot/list of layers
- QField Cloud project/user list
- existing sync tool configuration or logs
- current photo storage/naming pattern
- one chosen pilot workflow

Knowledge needed:

- which layers are actively edited
- which users are active
- which layers are reference-only
- which field edits require review
- which database tables are production-critical
- which sync errors have happened before

### Stage 1 Tasks

1. Mine the wiki and complete the first draft of the current-system inventory.
2. List existing PostGIS schemas, tables, geometry types, SRIDs, primary keys,
   and active production layers.
3. List QGIS projects and identify the pilot QGIS project.
4. List QField Cloud projects, users, roles, and project assignments.
5. Identify editable vs read-only layers.
6. Identify current photo fields, storage location, naming pattern, and feature
   linkage.
7. Inspect the current sync path and logs.
8. Choose one pilot workflow and freeze its scope for the week.
9. Draft a permission matrix for the pilot workflow.
10. Decide which pilot layers are direct-to-production and which need
    staging/review.

### Stage 1 Deliverables

- `docs/current-system-inventory.md`
- `docs/data-layer-inventory.md`
- `docs/wiki-evidence-map.md`
- `docs/user-access-model.md`
- `docs/pilot-scope.md`
- `docs/sync-and-review-policy.md`
- `docs/qfield-docs-inspection.md`
- `docs/qfield-platform-deep-dive.md`
- `docs/self-hosted-qfieldcloud-assessment.md`

Current status (2026-07-03): **Stage 1 live verification is complete** — see
`docs/live-verification-evidence.md`. QField Cloud users/permissions, active
project, latest sync logs, pilot schemas/sequences, staging availability
(none exists), and the pilot layer set are all verified. Stage 1 closes on one
pending decision: approve or reject the flag-column review recommendation in
`sync-and-review-policy.md`.

Official QField docs inspection is also complete. It adds one more Stage 1
architecture decision: keep the current personal-project model and use
`reporter`/`reader`, or move the pilot under a QFieldCloud organization so
`editor`/`manager` roles are officially available.

The downloaded QField docs repository was inspected locally as a deeper learning
pass. Result: self-hosted QFieldCloud is a valid future option, but it is a
separate infrastructure proof-of-concept. It is not part of the Week 1 V1
foundation.

### Stage 1 Acceptance Criteria

- We can name the pilot project, pilot users, pilot QGIS project, pilot QField
  project, and pilot PostGIS tables.
- We know which layers are editable and which are read-only.
- We know where photos are stored and how they link to features.
- We know the current sync route and the main known failure cases.
- We have a first permission matrix for real users.
- We have a written decision for direct-to-production vs staging/review.

### Stage 1 Critique Gate

Stop if the pilot workflow is still vague. A vague pilot means the rest of the
week becomes activity without proof.

## Stage 2 - V1 Implementation Foundation And Pilot Proof

### SMART Goal

By the end of Day 7, produce a working V1 foundation for the selected pilot
workflow: database/control schema adapted to the existing system, sync behavior
verified with dry-run evidence, review/control workflow documented, and a clear
backend/dashboard build scope ready for implementation.

### Why This Stage Matters

This stage converts the audit into a working foundation. It does not chase the
whole dream. It proves the core control loop.

### Stage 2 Requirements

Access needed:

- development or staging database access
- safe backup/export before schema changes
- sync tool or sync hub runnable in dry-run mode
- pilot QGIS/QField project available for inspection/testing
- at least one real or test field submission

Technical requirements:

- no destructive database changes without backup
- no production table rewrite during the one-week V1
- schema additions must be additive where possible
- dashboard/API work must be scoped from real operational questions

### Stage 2 Tasks

1. Compare `database/private_ecosystem_schema.sql` to the live database.
2. Decide which platform tables/views are needed for the pilot.
3. Write a safe pilot migration plan.
4. Create or adapt platform metadata tables in a development/staging database.
5. Create dashboard-ready read views for pilot projects, layers, users, and
   submissions.
6. Run sync dry-run for the pilot workflow and record evidence.
7. If safe, run one controlled real sync or use existing sync evidence.
8. Verify duplicate protection and skipped-layer behavior.
9. Document approval/rejection workflow for pilot layers.
10. Define backend/API endpoints needed for the first dashboard.
11. Produce runbooks for add user, remove user, package QField project, dry-run
    sync, real sync, and failed sync handling.

### Stage 2 Deliverables

- `docs/database-adaptation-plan.md`
- `database/pilot_migration_plan.sql`
- `docs/pilot-sync-evidence.md`
- `docs/pilot-review-workflow.md`
- `docs/backend-api-scope.md`
- `docs/dashboard-v1-scope.md`
- `docs/runbooks.md`
- updated `docs/work-critique.md`

### Stage 2 Acceptance Criteria

- Pilot platform schema/views are mapped to existing data instead of duplicating
  it blindly.
- One pilot sync path is verified by dry-run evidence.
- Known sync risks are documented: duplicate deltas, deletes, NOT_FOUND patches,
  skipped layers, protected columns.
- Permission matrix exists for pilot users and layers.
- Review/control workflow exists for pilot submissions.
- Dashboard V1 scope is limited to real operational questions.
- Remaining work after the week is clear and prioritized.

### Stage 2 Critique Gate

Stop if the work starts expanding into full dashboard, full API, or 3D before
the pilot workflow is proven. That would be impatience disguised as ambition.

## One-Week Schedule

| Day | Focus | Output |
|---|---|---|
| Day 1 | Database and QGIS inventory | `current-system-inventory.md`, draft `data-layer-inventory.md` |
| Day 2 | QField Cloud, users, photos, sync audit | user/project/layer list, photo workflow notes, sync failure notes |
| Day 3 | Pilot selection and control design | `pilot-scope.md`, `user-access-model.md`, `sync-and-review-policy.md` |
| Day 4 | Verification close-out + database adaptation design | review-mechanism decision confirmed; `database-adaptation-plan.md`, draft pilot migration/views |
| Day 5 | Sync proof and workflow verification | `pilot-sync-evidence.md`, duplicate/delete/skipped-layer checks |
| Day 6 | Backend/dashboard V1 scope and runbooks | `backend-api-scope.md`, `dashboard-v1-scope.md`, `runbooks.md` |
| Day 7 | Review, critique, and next backlog | updated critique, final V1 review, Week 2 backlog |

## What Must Be Deferred

These are important, but not Week 1 deliverables:

- full production dashboard
- full authentication system
- custom offline sync engine
- CesiumJS 3D viewer
- advanced analytics
- multi-project generalized onboarding
- production deployment automation
- self-hosted QFieldCloud production deployment

Self-hosting is deferred because it requires a full QFieldCloud stack: Django
app, REST API, application database, object storage, reverse proxy, SSL,
background jobs, headless QGIS workers, email, backups, monitoring, and upgrade
discipline.

Deferring these is not failure. It is how the first week stays achievable.

## Definition Of Done For Week 1

Week 1 is done when:

- the existing system is inventoried
- one pilot workflow is selected
- real users/layers/projects are mapped
- database adaptation is planned or safely prototyped
- sync behavior is verified by evidence
- review/control workflow is documented
- dashboard/API scope is grounded in real operational questions
- risks and deferred work are explicit

## Final One-Week Goal Statement

By July 10, 2026, complete a verified V1 foundation for the private QField
ecosystem by auditing the existing QGIS/QField/PostGIS setup, selecting one
pilot workflow, defining permissions and review rules, adapting the database
design safely, verifying the sync path with evidence, and producing the exact
backend/dashboard scope needed for the next build stage.
