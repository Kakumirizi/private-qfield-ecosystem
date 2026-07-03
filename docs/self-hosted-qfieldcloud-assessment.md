# Self-Hosted QFieldCloud Assessment

Status: first assessment from QField docs and QFieldCloud repository inspection,
2026-07-03.

Primary local docs:

- `documentation/reference/qfieldcloud/self_hosted/index.en.md`
- `documentation/reference/qfieldcloud/self_hosted/django_interface.en.md`
- `documentation/reference/qfieldcloud/architecture.en.md`

Upstream backend repository: https://github.com/opengisch/QFieldCloud

## Short Verdict

Self-hosting QFieldCloud is a serious future option, but it should not be the
Week 1 build target.

Use hosted QFieldCloud for the pilot. Build our review/dashboard/control layer
around the current workflow first. After the pilot proves the control loop,
evaluate self-hosting with a separate proof-of-concept.

## What Self-Hosting Gives Us

- full control over data residency
- direct control over users, organizations, teams, projects, and secrets
- ability to build our own frontend or integrate via REST API
- no dependency on public hosted project visibility or hosted account limits
- stronger path to private organizational field operations

## What We Must Own If We Self-Host

Self-hosted QFieldCloud is not a single sync script. It is an application stack:

| Component | Role |
|---|---|
| `nginx` | reverse proxy, SSL, file serving |
| `app` | Django app, auth, permissions, REST API, admin interface |
| `db` | QFieldCloud application PostgreSQL database |
| `worker_wrapper` | job queue consumer |
| dynamic `qgis` workers | headless QGIS jobs for project processing, packaging, and delta apply |
| object storage | project files and attachments; development uses MinIO/WebDAV |
| memcached | cache |
| cron/ofelia | scheduled work |
| SMTP | account, reset, and notification emails |
| certificates | local/self-signed or Let's Encrypt |

Operationally, we must own:

- server deployment
- SSL and DNS
- object storage durability
- database backup and restore
- worker scaling and timeouts
- QGIS worker image compatibility
- email delivery
- logs and monitoring
- user support
- upgrades and migrations
- security patching

## Why It Is Not Week 1

Our Week 1 goal is a verified V1 foundation for one pilot workflow. Self-hosting
would add a second platform migration before we have finished proving:

- pilot sync safety
- review workflow
- database adaptation
- user permissions
- QGIS package quality
- dashboard/API scope

That would increase risk without solving the immediate field-control problem.

## Recommended Path

The executable sandbox plan now lives in:

`D:\Learning\private-qfield-ecosystem\docs\self-hosted-qfieldcloud-sandbox-plan.md`

### Stage A - Hosted QFieldCloud Pilot

Use the hosted platform while we harden our workflow:

- make `Mtn_Audit_As-built` private
- choose `reporter` or organization-owned roles intentionally
- disable risky deletes in the sync path
- add review/status controls
- create QGIS/QField preflight runbook
- use SDK/API for verification where possible

### Stage B - Self-Hosting Feasibility Proof

Create a separate sandbox, not connected to production data:

1. Clone `opengisch/QFieldCloud` with submodules.
2. Run local Docker Compose stack.
3. Create superuser and organization.
4. Add test users and teams.
5. Upload a small QGIS project.
6. Run `process_projectfile`, `package`, and `delta_apply`.
7. Add `pg_service` secret.
8. Connect to a local/dev PostGIS table.
9. Verify file storage, job logs, and API status endpoint.
10. Document backup/restore and upgrade effort.

Acceptance criteria:

- QField and QFieldSync can connect to the custom server URL.
- One test project packages and downloads to QField.
- One QField delta applies to PostGIS.
- Secrets work without embedding DB credentials in project files.
- Admin can manage users, organizations, teams, projects, collaborators, and
  secrets through Django admin.
- Failure logs are visible and understandable.

### Stage C - Production Decision

Only consider production self-hosting after answering:

- Who hosts and maintains it?
- Where are backups stored?
- What uptime is required?
- How are upgrades tested?
- How are users supported?
- What is the disaster recovery plan?
- Does self-hosting reduce cost/risk enough to justify owning the stack?

## Architecture Decision For Now

Hosted QFieldCloud remains the operational platform for Week 1. Our private
ecosystem should be designed so it can later point QField/QFieldSync to a
self-hosted server, but we should not depend on that migration for V1.

## Critique

Self-hosting is attractive because it sounds like control. But control without
operations discipline becomes fragility. If we self-host too early, every sync
problem becomes our infrastructure problem before we have even proven the field
workflow.

The smart move is to learn QFieldCloud deeply, use hosted infrastructure while
we prove the pilot, then self-host only if the business case is strong.
