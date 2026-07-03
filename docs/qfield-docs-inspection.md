# QField Docs Inspection

Status: inspected against official QField ecosystem documentation on 2026-07-03.

Source repository: https://github.com/opengisch/QField-docs

Published docs: https://docs.qfield.org/

Local deep-dive follow-ups:

- `docs/qfield-platform-deep-dive.md`
- `docs/self-hosted-qfieldcloud-assessment.md`

## Why This Matters

The private QField ecosystem must follow QFieldCloud's actual operating model,
not assumptions from our current project. The official docs change three parts
of the plan immediately: collaborator roles, project ownership, and credential
handling.

## Findings That Affect The Plan

### 1. Collaborator Roles Are Useful, But Ownership Matters

Official QFieldCloud roles:

| Role | Official Meaning | Impact For Us |
|---|---|---|
| `admin` | project-owner-level rights except ownership transfer | system/project owner only |
| `manager` | can add/remove collaborators | supervisor/admin role, not field role |
| `editor` | can edit data | too broad for ordinary field users if deletes are risky |
| `reporter` | can only insert data, no update nor delete | best candidate for field users who only submit new observations |
| `reader` | can read data | viewer/client role |

Critical official constraint: a normal user-owned project can only have
`reporter` or `reader` collaborators. `editor` and `manager` are only available
on organization-owned projects.

Impact: because the verified live setup has no organization and uses the
personal account `solitontelmec`, the Stage 2 plan must either:

1. keep the personal-project model and use `reporter`/`reader` plus sync-tool
   controls, or
2. move the active project under an organization if `editor`, `manager`, and
   cleaner operational separation are required.

Official reference: https://docs.qfield.org/reference/qfieldcloud/permissions/

### 2. Public vs Private Projects Is Not Cosmetic

Official docs say private projects are accessible only to collaborators; public
projects are visible and downloadable by any QFieldCloud user.

Impact: the verified live projects being `private=False` is a real security
issue, not a minor preference. Flip `Mtn_Audit_As-built` private after
confirming no field device depends on public access.

Official reference: https://docs.qfield.org/reference/qfieldcloud/projects/

### 3. Project Package Structure Must Be Clean

QFieldCloud projects must contain a single `.qgs` or `.qgz` project file. Other
geospatial files and assets may be included, but paths must match the QGIS
project's relative paths. QFieldCloud does not support storing the QGIS project
itself inside a GeoPackage.

Impact: the pilot package should have one clear master project file and no
stale duplicate `.qgs`/`.qgz` project files in the project root.

Official reference: https://docs.qfield.org/reference/qfieldcloud/projects/

### 4. QFieldCloud Sync Is Delta/Job Based

The official workflow is:

```text
QGIS/QFieldSync upload -> process_projectfile job
QField download/package -> package job
QField push changes -> apply_deltas job
Manager/QGIS download -> synchronize changed files
```

Impact: our sync tool should continue treating QFieldCloud deltas and job
states as first-class evidence. The dashboard should eventually show job/delta
status, not only database row counts.

Official reference: https://docs.qfield.org/reference/qfieldcloud/workflow/

### 5. PostGIS Credentials Should Move Toward `pg_service` Secrets

QFieldCloud supports encrypted secrets, including `pg_service`, at
organization, project, and user-assigned levels. The official docs also show
using separate PostgreSQL roles and least-privilege grants for read-only,
read/write, and admin-style access.

Impact: credentials should not live in QGIS project files or in broad admin
roles. For V1, keep the current sync script operational, but the migration path
is:

1. remove hardcoded credentials from the sync script
2. use a limited sync database role
3. use `pg_service` and QFieldCloud secrets for project/database connection
   material where QFieldCloud-managed PostGIS access is needed
4. use separate database roles for read-only, insert/update, and admin/delete

Official reference: https://docs.qfield.org/reference/qfieldcloud/secrets/

### 6. The Official SDK/CLI Should Be Used For Verification

QFieldCloud has an official SDK/CLI. This should be used for repeatable checks
where possible: list projects, collaborators, files, jobs, and possibly deltas.

Official reference: https://docs.qfield.org/reference/qfieldcloud/sdk/

## Critique Of Our Previous Plan

The plan was directionally right but too generic around QFieldCloud. It said
"project-level roles" without fully separating personal-project limits from
organization-project capabilities. That matters because it changes what can be
enforced in QFieldCloud this week.

The better architecture is:

- Week 1: keep the current system stable, make the project private, disable
  risky delete handling in the sync path, and use `reporter` where the workflow
  permits insert-only field work.
- Stage 2+: decide whether to create/use a QFieldCloud organization so manager
  and editor roles are available cleanly.
- Longer term: move secrets and database permissions toward least privilege,
  with QFieldCloud `pg_service` secrets and database roles aligned to workflow
  roles.

## Decisions Added To The Plan

- Organization ownership is now a formal decision, not a detail.
- `reporter` is the preferred field role for insert-only workflows.
- `editor` is not the default field role; use it only when update rights are
  truly required and the project ownership model supports it.
- `reader` maps cleanly to viewer/client access.
- The QField package preflight must confirm exactly one root `.qgs`/`.qgz`.
- QFieldCloud SDK/CLI should be evaluated for Stage 2 verification scripts.
