# Self-Hosted QFieldCloud Sandbox Plan

Status: active sandbox boot started 2026-07-03; parked after Phase 1 checkpoint.

Purpose: define the first safe proof-of-concept for self-hosted QFieldCloud
without touching production QFieldCloud projects, production PostGIS tables, or
the live MTN audit sync path.

## Goal

Prove whether a self-hosted QFieldCloud instance can support our core private
ecosystem workflow in a sandbox:

```text
QGIS project -> self-hosted QFieldCloud -> QField device/app
-> field edit delta -> self-hosted QFieldCloud job
-> dev PostGIS table -> evidence captured
```

This is not a production deployment. It is a controlled infrastructure learning
unit.

## Current Local Readiness

Checked on 2026-07-03:

| Item | Result | Meaning |
|---|---|---|
| Git | installed: `git version 2.53.0.windows.2` | source clone is possible |
| Docker CLI | installed: Docker `29.5.3` | Docker is present |
| Docker daemon | running after Docker Desktop start | local containers can run |
| QField docs repo | present at `C:\Users\user\Downloads\QField-docs-master\QField-docs-master` | docs available locally |
| QFieldCloud backend repo | cloned to `D:\Learning\qfieldcloud-sandbox\QFieldCloud` | backend source available |
| QFieldCloud core stack | app, db, storage, worker, nginx, smtp, memcached started, then stopped | Phase 1 core boot checkpoint captured and parked |
| Direct app health | `http://localhost:8011/api/v1/status/` returned `database=ok`, `storage=ok` | app, DB, and storage are healthy |

Detailed evidence:

`docs/self-hosted-qfieldcloud-sandbox-evidence.md`

## Non-Negotiable Boundaries

- Do not connect the sandbox to production Cloud SQL/PostGIS.
- Do not use live MTN audit tables.
- Do not migrate live QFieldCloud projects into the sandbox.
- Do not expose the sandbox publicly.
- Do not store real production credentials in the sandbox.
- Do not treat a successful local run as production readiness.
- Do not continue sandbox Phase 2 while Week 1 hosted-pilot security items are
  still exposed.

## Inputs Needed

Software:

- Docker Desktop running
- Git
- QGIS/QFieldSync available on the workstation
- QField mobile app or emulator/device available for testing

Source:

- `opengisch/QFieldCloud` backend repository cloned with submodules
- QField docs repository for reference

Sandbox data:

- one tiny QGIS test project
- one dev PostGIS database/table, local or disposable
- one test point layer with UUID primary key
- one attachment/photo field if we want to test media sync
- one `pg_service` entry with non-production credentials

## Sandbox Architecture

```text
Windows workstation
  -> Docker Desktop
     -> QFieldCloud stack
        -> app / Django admin / REST API
        -> QFieldCloud app database
        -> object storage
        -> queue/worker services
        -> dynamic QGIS worker containers
  -> QGIS + QFieldSync
  -> QField device/app
  -> dev PostGIS database
```

## Proof Steps

### Phase 0 - Source Inspection

1. Clone `https://github.com/opengisch/QFieldCloud`.
2. Read the upstream `README`, Docker Compose files, `.env.example`, and docs.
3. Record required ports, services, environment variables, and storage volumes.
4. Identify the official local-development command sequence.

Acceptance:

- source is available locally - complete
- startup requirements are understood - complete
- no command has been run blindly - complete

### Phase 1 - Local Stack Boot

1. Start Docker Desktop.
2. Create a local `.env` from the upstream example.
3. Start the development stack.
4. Confirm containers are healthy enough to open the app.
5. Create admin/superuser if required.
6. Open Django admin.

Acceptance:

- QFieldCloud web/admin interface is reachable locally at `http://localhost:8011/admin/` - complete
- app database exists - complete
- job worker service is present - complete
- object storage is healthy - complete
- no production credentials are used - complete
- nginx HTTPS on `https://localhost:8443` still needs browser/manual TLS verification - open follow-up

### Phase 2 - Organization And User Model

Status: parked until the Week 1 hosted-pilot gate is back under control.

1. Rotate the temporary sandbox admin password.
2. Create one user-owned test project.
3. Create a test organization.
4. Create one organization-owned test project.
5. Create test users:
   - admin/owner
   - manager
   - editor
   - reporter
   - reader
6. Create one test team.
7. Assign organization membership.
8. Attempt to assign `editor` to both the user-owned and organization-owned
   project.
9. Confirm collaborator role behavior against the running code.

Acceptance:

- both user-owned and organization-owned role behavior is tested
- the hosted-vs-docs contradiction on `editor` collaborators is resolved with
  code-level evidence
- `reporter` insert-only behavior has a sandbox place to be verified
- Django admin operations are documented

### Phase 3 - Test Project Upload

1. Create a tiny QGIS project with one point layer.
2. Use UUID primary key, not fragile `fid` as business key.
3. Configure a basic form:
   - required text field
   - default `now()`
   - default `@cloud_username` if available
   - optional attachment field
4. Set QFieldSync action to offline editing.
5. Upload with QFieldSync to the self-hosted server.
6. Confirm `process_projectfile` job status and logs.

Acceptance:

- project file is processed successfully
- job logs are visible
- project files appear in QFieldCloud
- no hidden/stale files are present

### Phase 4 - Package And Download

1. Decide the TLS path before device testing:
   - install the mkcert root CA on the test Android device, or
   - use a real hostname and trusted certificate.
2. Connect QField or QFieldSync to the custom server URL.
3. Download the test project.
4. Confirm the `package` job runs.
5. Open the project in QField.

Acceptance:

- QField device trusts the server certificate
- QField can authenticate to the self-hosted server
- project downloads and opens
- offline package is created

### Phase 5 - Delta Apply To Dev PostGIS

1. Add or edit one feature in QField.
2. Push/synchronize changes.
3. Confirm `delta_apply` job runs.
4. Verify the feature reaches the dev PostGIS table.
5. Capture row count and changed attributes.

Acceptance:

- one QField delta is applied successfully
- dev PostGIS reflects the change
- job logs and database read-back agree

### Phase 6 - Secrets And `pg_service`

1. Create a test `pg_service` connection.
2. Store it as a QFieldCloud secret.
3. Remove database credentials from the QGIS project file.
4. Re-run processing/package/delta flow.

Acceptance:

- project works using QFieldCloud secret
- database password is not embedded in the QGIS project
- failure mode is documented if secrets do not work

### Phase 7 - Failure Drill

Test at least three controlled failures:

- bad database credential
- removed layer or changed schema
- stopped worker or unavailable PostGIS

Acceptance:

- failure appears in job logs
- failure is understandable enough for an operator
- recovery action is documented

## Evidence To Capture

For each phase:

- date/time
- command or UI action
- service/container status
- screenshots where useful
- job ID and status
- job log excerpt summary
- PostGIS row counts/read-back
- blocker or decision

Recommended evidence file:

`docs/self-hosted-qfieldcloud-sandbox-evidence.md`

Current evidence file:

`docs/self-hosted-qfieldcloud-sandbox-evidence.md`

## Production Decision Gates

Do not consider production self-hosting until the sandbox proves:

- project upload works
- package/download works
- delta apply works
- `pg_service` secrets work
- roles behave as expected
- failures are diagnosable
- backup/restore path is documented
- upgrade path is understood
- an owner exists for maintenance

## Open Questions

- Where should a future production instance run: local server, VPS, Google
  Cloud, or another controlled host?
- Who owns uptime and maintenance?
- What storage backend is acceptable for project files and attachments?
- What backup frequency is required?
- Can QField mobile devices reliably reach the chosen server?
- How will QField mobile devices trust the self-hosted TLS certificate:
  installed mkcert root CA, managed device profile, or real public hostname and
  certificate?
- Does self-hosting solve a real constraint that hosted QFieldCloud cannot?

## Immediate Next Action

Current next action after the 2026-07-03 boot and critique:

1. Keep the sandbox parked.
2. Return to Unit A / Stage 2 hosted-pilot critical path:
   - private production QFieldCloud projects
   - `.env` credential move and rotation
   - disable/guard production deletes
   - flag-column migration planning
   - sync dry-run evidence
3. Resume sandbox Phase 2 only after the Week 1 gate is back under control.

Self-hosting remains a sandbox track, not a production migration.

To park the sandbox when not actively testing:

```text
docker compose --env-file .env stop
```
