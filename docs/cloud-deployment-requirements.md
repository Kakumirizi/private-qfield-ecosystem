# Cloud Deployment Requirements

Status: initial requirements list, 2026-07-04.

Purpose: define exactly what is required to move the private QField ecosystem
from local development into an online company-hosted system.

## 1. Deployment Decision

There are two different cloud targets. They must not be confused.

### Option A - Company Platform Online, Hosted QFieldCloud

This means:

```text
QField mobile
  -> hosted QFieldCloud
  -> sync/review process
  -> company PostGIS
  -> company API/dashboard online
```

This is the recommended first cloud deployment because QFieldCloud remains
managed by QField, while we host only our company control layer.

We must host:

- backend API
- dashboard
- review/status tables
- sync monitor
- operational logs
- secrets/configuration
- database access roles

We do not host:

- QFieldCloud application stack
- QFieldCloud QGIS worker containers
- QFieldCloud object storage
- QFieldCloud accounts infrastructure

### Option B - Full Self-Hosted QFieldCloud

This means:

```text
QField mobile
  -> company-hosted QFieldCloud
  -> company-hosted QFieldCloud workers/storage
  -> company PostGIS
  -> company API/dashboard
```

This gives more control but adds serious operational responsibility. It should
only happen after the hosted workflow is proven.

We must host and maintain:

- QFieldCloud Django app
- QFieldCloud application PostgreSQL database
- QFieldCloud worker queue
- dynamic headless QGIS worker containers
- object storage for projects and attachments
- nginx/reverse proxy
- TLS certificates
- SMTP
- cache
- scheduled jobs
- backups
- logs and monitoring
- upgrades and migrations

## 2. Recommended Path

Recommended company cloud path:

1. Put the API/dashboard online first while continuing to use hosted
   QFieldCloud.
2. Keep PostGIS as the operational source of truth.
3. Add security, backups, monitoring, and review workflow.
4. Resume self-hosted QFieldCloud only after the hosted pilot is stable.

Reason: this gets the company value online without making us responsible for
the full QFieldCloud infrastructure before the workflow is mature.

## 3. Minimum Production Architecture

### Required Services

| Requirement | Recommended choice | Notes |
|---|---|---|
| Domain | company-owned domain/subdomain | Example: `field.company.com` |
| TLS | trusted public certificate | Avoid self-signed certs for mobile QField production |
| Backend API hosting | container app, VM, or managed service | FastAPI can run in Docker |
| Dashboard hosting | same platform as API or static hosting | React build served behind HTTPS |
| Operational PostGIS | managed PostgreSQL/PostGIS or existing Cloud SQL | Must support backups and roles |
| Object/photo storage | cloud bucket or controlled file storage | Store URIs in DB, not blobs |
| Secrets | cloud secret manager or encrypted env vars | No credentials in GitHub |
| Email/SMTP | transactional SMTP provider | Needed for accounts/alerts if self-hosting |
| Monitoring | uptime checks, logs, error alerts | Required before calling it production |
| Backups | automated DB and storage backups | Must include restore test |
| DNS | managed DNS records | Points users/devices to stable URL |

### Required Network Ports

For Option A:

- `443` HTTPS for dashboard/API
- database port locked down to trusted services/users only
- no public database access unless explicitly controlled

For Option B:

- `443` HTTPS for QFieldCloud and dashboard/API
- internal-only ports for database, cache, storage, workers, and admin tools
- no public MinIO/PostgreSQL/memcached ports

## 4. Database Requirements

We need two database concepts:

### Operational PostGIS

This is the business GIS database.

Required:

- PostGIS enabled
- automated daily backup
- tested restore path
- least-privilege roles:
  - `sync_writer`
  - `api_reader`
  - `api_reviewer`
  - admin role kept separate
- review/status columns or staging tables
- audit table for review events
- sync log table
- migration process with rollback plan
- no schema changes while devices hold unsubmitted QField deltas

### QFieldCloud Application Database

Only required for Option B self-hosting.

Required:

- separate PostgreSQL database from operational PostGIS
- migration procedure for QFieldCloud upgrades
- backups independent from operational GIS data
- admin access restricted
- no direct manual edits unless recovering with a documented plan

## 5. Storage Requirements

### Project And Attachment Storage

Required:

- durable object storage or controlled file storage
- lifecycle/retention policy
- backup or versioning
- access logs
- clear folder/project structure
- private-by-default access
- signed URLs or authenticated access for sensitive photos

Do not store:

- production photos in GitHub
- GeoPackages in GitHub
- QField packages in GitHub
- database dumps in GitHub
- Docker volumes/images in GitHub

## 6. Security Requirements

Minimum before cloud launch:

- all QFieldCloud production projects private
- no shared admin account for normal field work
- individual users where accountability matters
- least-privilege database roles
- secrets moved out of scripts into secret storage
- rotate any password that has appeared in chat, logs, screenshots, or docs
- API authentication enabled
- dashboard only accessible to authorized users
- HTTPS only
- backups encrypted or stored in controlled access storage
- GitHub repository kept free of data and credentials
- clear admin recovery process

Recommended for company scale:

- organization-owned QFieldCloud projects
- separate roles for field user, reviewer, admin, and sync service
- audit trail for review decisions
- row-level or user-level audit path if per-user accountability becomes
  necessary
- device/account offboarding checklist

## 7. QField And QGIS Requirements

Before going online:

- exactly one `.qgs` or `.qgz` project file in each QFieldCloud project root
- project package preflight checklist completed
- no embedded production credentials in QGIS project files
- `pg_service` or secrets used where QFieldCloud-managed PostGIS access is
  needed
- attachment/photo paths tested on mobile
- offline package download tested on real Android device
- one field edit submitted and verified end-to-end
- one failed sync/job scenario documented
- no schema changes while devices have pending edits

For self-hosted QFieldCloud:

- mobile QField must trust the server TLS certificate
- custom server URL must work from real field networks
- upload, package, download, delta apply, and attachment sync must all pass
  against a non-production project before migration

## 8. Backend API Requirements

Required for company online deployment:

- FastAPI or equivalent backend
- health endpoint:
  - API health
  - database reachability
  - last sync time
  - pending review count
- authentication
- review queue endpoints
- review decision endpoints
- sync history endpoints
- map/GeoJSON endpoints with bbox or pagination
- structured logs
- environment-based configuration
- no secrets in responses or logs
- API writes limited by database role permissions

Acceptance:

- unauthorized request is rejected
- reviewer can approve/reject a real pending feature
- decision is visible in PostGIS/QGIS
- API cannot modify unrestricted production columns
- failure is logged clearly

## 9. Dashboard Requirements

Required first screens:

- overview:
  - last sync age
  - pending review count
  - error count
- review queue:
  - map
  - attributes
  - photos
  - approve/reject/request-correction
- sync history:
  - run time
  - inserted/updated/deleted/skipped counts
  - errors
- map view:
  - pilot layers styled by review status

Acceptance:

- Kenneth can review one real submission from dashboard to database
- dashboard remains usable on the largest pilot layer through bbox/pagination
- no sensitive values appear in the browser

## 10. Operations Requirements

Before production:

- deployment runbook
- backup runbook
- restore runbook
- incident checklist
- user onboarding/offboarding checklist
- QGIS/QField package release checklist
- migration checklist
- rollback plan for every database write
- monitoring dashboard or at least uptime/error alerts
- monthly review of costs, backups, users, and failed syncs

Minimum alerts:

- API down
- dashboard down
- database unreachable
- last sync too old
- sync errors above threshold
- backup failed
- storage access failure
- disk/storage nearing limit

## 11. People And Access Requirements

Named owners are required.

| Responsibility | Owner needed |
|---|---|
| Business/product decision | approves scope and priorities |
| QGIS project owner | controls project structure, forms, layers, styles |
| Database owner | approves migrations, backups, roles |
| Field operations owner | manages users/devices and field process |
| System administrator | manages server, DNS, TLS, deployments, monitoring |
| Reviewer/supervisor | approves or rejects submitted data |

If one person holds several roles, that is acceptable for V1, but the roles
must still be explicit.

## 12. Cost And Capacity Requirements

We need estimate and monitor:

- number of field users
- number of reviewers/admins
- number of projects
- daily photos/attachments
- expected database size
- expected monthly storage growth
- expected sync frequency
- required uptime
- server CPU/RAM/storage
- backup retention period
- mobile data reliability in field areas

For self-hosted QFieldCloud, capacity must also include:

- QGIS worker CPU/RAM
- project packaging time
- concurrent jobs
- object storage throughput
- container image storage

## 13. Go/No-Go Checklist

Do not put the company system online until:

- production projects are private
- secrets are removed from scripts and rotated
- database roles are least privilege
- backup and restore are tested
- dashboard/API are HTTPS-only
- one field edit completes end-to-end
- one review decision completes end-to-end
- one sync failure is visible in logs/dashboard
- real mobile device testing passes
- GitHub contains no operational data or secrets
- deployment and rollback steps are documented

## 14. SMART Cloud Goal

Within one week after the local pilot gate passes, deploy a secure company
cloud V1 that allows Kenneth to log in online, see sync health, review pilot
field submissions, approve/reject them, and verify the result in PostGIS/QGIS,
without exposing production data, credentials, or uncontrolled database writes.

Measurable outcome:

- one HTTPS dashboard URL
- one HTTPS API URL
- one production-like PostGIS connection using least-privilege roles
- one real QField submission reviewed through the dashboard
- documented backup/restore evidence
- documented deployment and rollback runbook

## 15. Critical Critique

The biggest mistake would be to treat "cloud" as simply renting a server. The
server is the easy part. The hard parts are permissions, backups, TLS, mobile
trust, data-loss prevention, migration discipline, and visible failure
evidence.

For the company, the best first cloud move is not full self-hosted QFieldCloud.
It is putting our own API/dashboard/review layer online while hosted
QFieldCloud continues to handle the field sync platform. Full self-hosting
should become a later decision backed by sandbox evidence, cost evidence, and
an operations owner.
