# QField Platform Deep Dive

Status: local QField docs repository inspected on 2026-07-03.

Local source:
`C:\Users\user\Downloads\QField-docs-master\QField-docs-master`

Purpose: capture what the QField/QGIS/QFieldCloud docs mean for our private
QField ecosystem. This is not a general summary of QField. It is the design
knowledge we must respect so the platform works in the real field workflow.

## Docs Inspected

| Area | Local doc |
|---|---|
| Self-hosting | `documentation/reference/qfieldcloud/self_hosted/index.en.md` |
| Django admin | `documentation/reference/qfieldcloud/self_hosted/django_interface.en.md` |
| Architecture | `documentation/reference/qfieldcloud/architecture.en.md` |
| System concepts | `documentation/reference/qfieldcloud/system.en.md` |
| Projects | `documentation/reference/qfieldcloud/projects.en.md` |
| Workflow | `documentation/reference/qfieldcloud/workflow.en.md` |
| Jobs | `documentation/reference/qfieldcloud/jobs.en.md` |
| Permissions | `documentation/reference/qfieldcloud/permissions.en.md` |
| Secrets | `documentation/reference/qfieldcloud/secrets.en.md` |
| Technical specs | `documentation/reference/qfieldcloud/specs.en.md` |
| SDK/API | `documentation/reference/qfieldcloud/sdk.en.md`, `api.en.md` |
| Advanced setup | `documentation/get-started/tutorials/advanced-setup-qfc.en.md` |
| PostgreSQL service | `documentation/how-to/project-setup/pg-service.en.md` |
| Forms | `documentation/how-to/project-setup/attributes-form.en.md` |
| Attachments/photos | `documentation/how-to/project-setup/pictures.en.md` |

## Core Operating Model

QFieldCloud is not a simple file sync folder. The official model is:

```text
QGIS + QFieldSync prepares project
QFieldCloud stores project files and metadata
QField downloads packaged project
QField creates local deltas for offline-edited layers
QFieldCloud jobs apply deltas back to the source
QGIS/QFieldSync downloads synchronized project data
```

For PostGIS layers, the chosen QFieldSync layer action is decisive:

| Cloud action | Meaning | Risk/Use |
|---|---|---|
| Offline editing | QFieldCloud creates a local GeoPackage copy; QField pushes deltas later | best for unreliable field internet; sync conflicts must be handled |
| Directly access data source | QField edits the online PostGIS layer directly | useful only with reliable internet and carefully restricted DB permissions |
| Remove from project | layer is not packaged to QField | good for admin-only or unsafe layers |

Week 1 implication: use **offline editing** for field capture unless a layer has
a strong reason for live online editing. Direct database editing from QField is
not a safe default for Ugandan field conditions.

## Project Packaging Rules

- A QFieldCloud project must contain exactly one `.qgs` or `.qgz` file.
- All geospatial files and attachments must use the same relative paths as the
  local QGIS project.
- QGIS projects stored inside GeoPackages are not supported.
- Individual file recommendation is below 2 GB; 10 GB is the hard processing
  limit.
- Hidden files and directories can break jobs.
- Public projects are visible and downloadable by any QFieldCloud user.
- The "Restrict project files" setting prevents non-admin/non-manager users
  from modifying core project files while still allowing data and attachment
  sync.

Design rule: before any field deployment, run a package preflight:

- exactly one root `.qgs`/`.qgz`
- no stale duplicate project files
- no hidden folders/files in the upload set
- project is private
- "Restrict project files" enabled where the role model supports it
- all attachment and symbology folders are listed as relative paths
- all PostGIS layers use `pg_service`, not embedded credentials

## Jobs And Sync Failure Model

QFieldCloud uses three job workflows:

| Job | Trigger | What It Does |
|---|---|---|
| `process_projectfile` | file upload | opens/validates the QGIS project and extracts metadata |
| `package` | QField download/synchronize | creates the field package, including offline GeoPackage layers |
| `delta_apply` | QField push/synchronize or re-apply changes | applies QField deltas permanently |

Important limits and failure modes:

- one job runs per project at a time; other jobs queue
- jobs have a 10-minute timeout
- logs are retained for 90 days
- job success means the project was processed, not necessarily that the project
  is professionally configured
- deltas can fail when the database is unavailable, a feature is missing, a
  layer is removed, the source schema changes, the project is too large, hidden
  files exist, or a primary key collision occurs
- default conflict policy is "last wins"; manual conflict handling can be
  enabled

Design rule: do not change table structure while field devices may still hold
unsubmitted deltas. First pull/push all devices cleanly, then migrate.

## Permissions

The permission model confirms our earlier correction:

- `reader`: read data
- `reporter`: insert only; no update/delete
- `editor`: edit data
- `manager`: manage collaborators
- `admin`: owner-like role except ownership transfer

Important constraint: normal user-owned projects can only have `reporter` and
`reader` collaborators. `editor` and `manager` require organization-owned
projects.

Design rule: if our pilot can be insert-only, use `reporter`. If the pilot
requires updates to existing assets, then either accept the higher risk
temporarily with sync/database controls or move to an organization-owned project.

## Secrets And Database Access

The docs strongly support our move away from hardcoded broad credentials:

- do not store database credentials directly in QGIS project files
- use `pg_service` where possible
- store `pg_service` as QFieldCloud secrets for jobs
- apply least-privilege database roles
- use organization/project/user secret precedence carefully

The docs also expose a serious future option: `QFC_PG_EFFECTIVE_USER`. This lets
QFieldCloud connect through a generic database role, then `SET ROLE` to a
user-specific PostgreSQL role during packaging or delta jobs. Combined with
database triggers and row-level security, this can give real per-user audit and
data isolation.

V1 direction:

- keep the existing sync script stable while we prove the pilot
- remove hardcoded credentials
- create a limited sync DB role
- keep review/admin columns protected from QField writes

V2 direction:

- evaluate `QFC_PG_EFFECTIVE_USER`
- use Postgres roles and row-level security for per-user accountability
- stop relying on shared field accounts

## Forms And Field Data Quality

QField supports the QGIS form system well enough to move quality control closer
to the field worker:

- Attachment, Date/Time, Checkbox, Range, Relation, Text, Value Map, Value
  Relation, UUID Generator, hidden fields, HTML/QML widgets, and containers are
  supported.
- Hard constraints can block invalid saves.
- Default values can use QGIS/QField/QFieldCloud expressions.
- `@cloud_username` and `@cloud_useremail` can populate user attribution fields.
- Wizard mode can guide complex forms tab by tab.
- Value maps and value relations can reduce free-text mistakes.
- Conditional visibility can hide irrelevant fields.
- Expressions should use layer names rather than layer IDs.

Design rule: the dashboard should not compensate for weak forms. Required
fields, constraints, dropdowns, default values, and hidden protected fields must
be set in QGIS first.

## Photos And Attachments

The attachment docs support several patterns we need:

- attachment fields store relative file paths
- QField can capture photos, audio, video, documents, and sketches
- attachment paths and file names can be configured in QFieldSync
- extra attachment directories must be added under QField project settings
- QField can geotag photos
- image stamping can force visible metadata onto photos
- EXIF values can be extracted into attributes
- 1-to-many photo relations can be used when one feature needs many photos

Design rule for the MTN pilot:

- keep photo fields as relative attachments where QField expects them
- keep label-based naming expressions
- capture `photo_captured_by`, `capture_date`, and asset label in the form
- consider image stamping for future client-facing evidence
- consider 1-to-many photo tables where two fixed photo fields are not enough

## API And SDK

QFieldCloud exposes a REST API and has an official Python SDK/CLI
(`qfieldcloud-sdk`).

Design rule: Stage 2 verification should use the SDK/CLI where possible for:

- project list
- collaborator list
- project file list
- job status
- change/delta status
- scripted preflight checks

Do not build a fragile browser-clicking workflow for checks that the API/SDK can
answer.

## Self-Hosting Lesson

The docs repository does not contain the QFieldCloud server source. It points to
`opengisch/QFieldCloud`, which is the actual self-hostable backend.

Self-hosting is real and supported, but it is infrastructure, not a small
feature. The architecture includes Django, REST API, app database, object
storage, reverse proxy, SSL, cache, email, cron, queue consumer, and dynamic
headless QGIS worker containers.

Design rule: keep hosted QFieldCloud for Week 1. Create a separate self-hosting
proof-of-concept plan after the pilot workflow is proven.

## Immediate Changes To Our Project Direction

- Add QGIS/QField package preflight as a required runbook.
- Treat QFieldCloud jobs and deltas as first-class evidence.
- Add "no schema change while devices have pending deltas" as a hard rule.
- Use `reporter` for insert-only field work where possible.
- Prefer offline editing over direct database access for field conditions.
- Move toward `pg_service` secrets and least-privilege database roles.
- Defer self-hosting to a separate proof-of-concept track.
