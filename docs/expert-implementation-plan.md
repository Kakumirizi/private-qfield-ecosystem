# Expert Implementation Plan

## One-Week Objective

By July 10, 2026, complete a verified V1 foundation for the private QField
ecosystem by auditing the existing QGIS/QField/PostGIS setup, selecting one
pilot workflow, defining permissions and review rules, adapting the database
design safely, verifying the sync path with evidence, and producing the exact
backend/dashboard scope needed for the next build stage.

The official delivery plan for the week is `docs/one-week-delivery-plan.md`.

## Planning Principle

This is not a fresh build from zero. We already have important assets:

- an existing PostGIS/database environment
- QGIS installed and usable
- a QField account
- existing users/field people
- an existing QField/PostGIS sync hub that can remain a focused integration
  component

The correct strategy is therefore:

```text
inventory what exists -> strengthen weak points -> add missing control layers
-> test with one pilot workflow -> expand only after evidence
```

The goal is to become more professional without creating unnecessary work.

## Target Outcome

Create a controlled private QField ecosystem where Kenneth can:

- manage projects and users with clear permissions
- control which layers field users can see and edit
- use QGIS as the design and administration workstation
- use QField/QField Cloud for field collection
- store final operational GIS data in PostGIS
- track submissions, photos, devices, syncs, approvals, and errors
- later expose a dashboard with 2D maps, review queues, analytics, and optional
  3D visualization

## Guiding Decisions

- Keep QField and QGIS as core tools. Do not rebuild what they already do well.
- Keep PostGIS as the authoritative spatial database.
- Treat the dashboard as a control and monitoring layer, not as a replacement
  for QGIS or QField.
- Separate raw field submissions from approved production data.
- Start with one real pilot project and one real field workflow.
- Add 3D only after collection, sync, review, and permissions are reliable.
- Document every operational rule that affects field teams.

## Two-Stage Delivery Model

Stage 1 is discovery, audit, and control design. It must be complete by Day 3.
Stage 2 is V1 implementation foundation and pilot proof. It must be complete by
Day 7.

The project should not expand beyond one pilot workflow during Week 1.

## Phase 0 - Existing System Audit

### Goal

Understand the current system before changing it.

### What We Already Expect To Have

- Database already exists.
- QGIS already installed.
- QField account exists.
- Users already exist.
- Some field collection workflow may already be running.

### Tasks

1. Identify the database host, database name, schemas, and PostGIS version.
2. List existing spatial tables, geometry columns, SRIDs, and primary keys.
3. Identify which tables are production layers, staging layers, lookup tables,
   logs, or experiments.
4. Export or document the current QGIS project structure.
5. List QField Cloud projects, users, groups, and permissions.
6. Identify current field layers and the forms used by field workers.
7. Identify where photos are stored and how they are named.
8. Inspect the current sync path from QField Cloud to PostGIS.
9. Document current pain points: missing data, duplicate features, unclear
   permissions, sync failures, photo mismatch, weak forms, or manual steps.

### Deliverables

- `docs/current-system-inventory.md`
- `docs/data-layer-inventory.md`
- `docs/current-pain-points.md`

### Acceptance Criteria

- We know which database tables are safe to modify and which are not.
- We know which layers are actively used by field teams.
- We know who currently has access to QField projects.
- We know the current failure points before designing the fix.

### Critique Gate

Do not proceed if the database is treated as a mystery box. A dashboard built on
unclear tables will become a beautiful source of confusion.

## Phase 1 - Data Model Hardening

### Goal

Improve the existing database without breaking production data.

### Tasks

1. Compare the existing database against `database/private_ecosystem_schema.sql`.
2. Decide whether to create new platform schemas, for example:
   - `platform` for users, roles, projects, permissions, review state
   - `field` for raw submissions and photos
   - `gis` or existing schemas for approved operational layers
3. Add missing metadata tables only after confirming they do not duplicate
   existing production tables.
4. Standardize primary keys, geometry columns, SRIDs, timestamps, and user audit
   fields.
5. Add lookup tables for controlled field values such as status, pole type,
   cable type, route type, issue type, and approval status.
6. Add data-quality constraints where safe:
   - required attributes
   - valid status values
   - valid geometry types
   - non-null project/layer references
7. Create database views for dashboard reads instead of exposing raw production
   tables directly.

### Deliverables

- reviewed schema migration plan
- platform metadata tables
- read-only dashboard views
- data-quality notes

### Acceptance Criteria

- Existing production data remains untouched or backed up before changes.
- New metadata tables can represent real users, projects, layers, and
  permissions.
- Dashboard views can answer basic questions:
  - which projects exist?
  - which users belong to which projects?
  - which layers are editable?
  - what submissions are pending review?

### Critique Gate

The schema must not become a second disconnected database beside the real one.
If platform tables do not map cleanly to real QGIS/QField layers, pause and fix
the mapping.

## Phase 2 - QGIS Project Standardization

### Goal

Make QGIS the clean control room for designing field-ready projects.

### Tasks

1. Identify the master QGIS project file for the pilot workflow.
2. Remove abandoned test layers from the field-facing project.
3. Group layers by operational meaning:
   - reference layers
   - editable field layers
   - review/staging layers
   - approved production layers
4. Configure forms carefully:
   - dropdowns for controlled values
   - required fields
   - default timestamps
   - default user/project values where possible
   - photo attachment fields
5. Simplify styles for QField performance.
6. Make layer names consistent with database and QField Cloud names.
7. Create a repeatable project packaging checklist.

### Deliverables

- `qgis-project/README.md`
- pilot QGIS project notes
- QField packaging checklist
- layer naming standard

### Acceptance Criteria

- A field worker can open the project and understand what to collect.
- Required fields reduce bad submissions before they reach the database.
- Layer names are consistent across QGIS, QField Cloud, and PostGIS.

### Critique Gate

A weak QGIS form creates database cleanup work later. If forms allow vague or
incomplete entries, fix forms before building dashboard features.

## Phase 3 - QField Cloud And User Control

### Goal

Use the existing QField account and users professionally.

### Tasks

1. List existing QField Cloud users, roles, and project assignments.
2. Define practical roles:
   - Admin
   - Supervisor
   - Field worker
   - Viewer/client
3. Map QField Cloud access to the platform permission model.
4. Decide which controls are enforced in QField Cloud and which are enforced in
   the dashboard/database.
5. Create user onboarding/offboarding steps.
6. Create a device/user naming convention.
7. Test one normal field worker account, not only the admin account.

### Deliverables

- `docs/user-access-model.md`
- QField Cloud permission matrix
- onboarding/offboarding checklist

### Acceptance Criteria

- Each field user has only the projects/layers they need.
- There is a documented process for removing access.
- We can explain the difference between QField permissions and dashboard
  permissions.

### Critique Gate

Do not assume dashboard permissions are enough. If a user can still edit through
QField Cloud or direct database access, the system is not truly controlled.

## Phase 4 - Sync And Review Workflow

### Goal

Turn field edits into controlled, reviewable, auditable database changes.

### Tasks

1. Decide the sync policy:
   - direct-to-production for low-risk layers
   - staging-and-review for high-risk layers
2. Reuse the existing sync hub where it fits.
3. Map QField layer names to PostGIS tables or staging tables.
4. Track every sync run with:
   - date/time
   - project
   - layer
   - user
   - success/error counts
   - skipped layers
   - not-found features
5. Define supervisor review decisions:
   - approve
   - reject
   - request correction
   - supersede
6. Record rejection reasons and correction notes.
7. Test duplicate sync protection.
8. Test delete operations separately and carefully.

### Deliverables

- sync policy
- review workflow
- layer mapping table
- dry-run checklist
- real-sync checklist

### Acceptance Criteria

- One pilot field submission can move from QField to PostGIS.
- One pending submission can be approved or rejected.
- A repeated sync does not duplicate the same feature.
- Sync errors are visible instead of buried.

### Critique Gate

Deletes and updates are where systems quietly damage data. If deletes are not
fully understood, disable delete sync for the pilot.

## Phase 5 - Backend API

### Goal

Create the control API only after the database and workflow are clear.

### Recommended Stack

- FastAPI
- PostgreSQL/PostGIS
- SQLAlchemy or SQLModel if the data model stabilizes
- Pydantic models for API contracts
- JWT or session auth for prototype

### First API Modules

1. Health and database status
2. Authentication: login, token refresh, logout (user creation is admin-only —
   no open registration; field accounts are provisioned, not self-signed-up)
3. Projects
4. Users and memberships
5. Layer permissions
6. Submissions and review queue
7. Sync run history
8. Device check-ins
9. Dashboard map data

### Acceptance Criteria

- API can list projects, users, layers, and pending submissions.
- API can approve/reject a submission with audit evidence.
- API never exposes secrets.
- API does not allow users to act outside assigned projects.

### Critique Gate

Do not build a large API before the permission model is tested. A broad API with
weak authorization is worse than no dashboard.

## Phase 6 - Dashboard

### Goal

Build a practical operations dashboard, not a marketing page.

### Recommended Stack

- React frontend
- Leaflet for the 2D map (CesiumJS arrives only in Phase 8)
- served by the Phase 5 FastAPI backend; no separate dashboard backend

### First Dashboard Screens

1. Project overview
   - active projects
   - field progress
   - last sync
   - error count
2. User control
   - users
   - roles
   - project assignments
   - active/inactive status
3. Layer control
   - visible/editable layers
   - permission matrix
4. Review queue
   - pending submissions
   - map preview
   - attributes
   - photos
   - approve/reject actions
5. Field activity
   - last device check-in
   - last upload
   - submissions per user
6. Map view
   - approved features
   - pending features
   - rejected/correction items

### Acceptance Criteria

- A supervisor can review real field submissions from the dashboard.
- An admin can understand who has access to what.
- The map clearly separates pending and approved data.
- The dashboard helps operations, not just presentation.

### Critique Gate

If the dashboard does not reduce a real manual task, it is decoration. Every
screen must answer an operational question.

## Phase 7 - Analytics And Quality Control

### Goal

Use the system to improve field performance and data quality.

### Metrics

- submissions per user per day
- rejected submissions by reason
- missing photos
- duplicate geometries
- invalid attributes
- sync failures by layer
- stale users/devices
- project completion percentage

### Deliverables

- quality-control SQL views
- dashboard analytics cards
- weekly project report template

### Critique Gate

Analytics must not shame field teams with bad data. First confirm that the
system captures fair, accurate evidence.

## Phase 8 - 3D Visualization

### Goal

Add 3D only after the 2D operational system works.

### Candidate 3D Use Cases

- pole height visualization
- building/infrastructure context
- terrain-aware route inspection
- fiber routes aboveground/underground
- tower/site visibility review

### Tasks

1. Confirm which assets actually need height/elevation.
2. Add or validate 3D attributes:
   - `height_m`
   - `elevation_m`
   - `z_source`
   - `object_type`
3. Decide whether to start with QGIS 3D or CesiumJS.
4. Prepare a small 3D pilot area.
5. Test performance before expanding.

### Critique Gate

3D is powerful, but it can become theatre. Use it only where it improves
inspection, planning, or communication.

## Phase 9 - Deployment And Operations

### Goal

Make the system repeatable and safe to operate.

### Tasks

1. Define local, staging, and production environments.
2. Back up the database before migrations.
3. Store secrets outside code.
4. Write runbooks:
   - add user
   - remove user
   - package QField project
   - run dry sync
   - run real sync
   - handle failed sync
   - restore from backup
5. Add logs and alerts for sync failures.
6. Define who is allowed to approve data and change permissions.

### Acceptance Criteria

- A new project can be set up using documented steps.
- A failed sync can be diagnosed without guessing.
- A user can be removed from access quickly.
- Database recovery steps are known before a serious mistake happens.

## Practical First 10 Work Sessions

1. Inventory existing database schemas, tables, layers, SRIDs, and primary keys.
2. Inventory QField Cloud projects, users, and permissions.
3. Inventory current QGIS projects and field forms.
4. Choose one pilot project/layer set.
5. Create `docs/current-system-inventory.md`.
6. Create the first permission matrix for real users.
7. Decide direct-to-production versus staging-review for each pilot layer.
8. Adapt the platform schema to existing tables without duplicating them.
9. Run one dry sync and inspect outputs.
10. Define the first dashboard API endpoints from real operational questions.

## Current Best Recommendation

Start with Phase 0 and Phase 1. They will reveal exactly what we can reuse and
what we must build. The system becomes strong when we respect the existing
database and workflows instead of forcing a clean-room architecture onto them.
