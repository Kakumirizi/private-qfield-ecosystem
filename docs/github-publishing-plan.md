# GitHub Publishing Plan

Target repository:

`https://github.com/Kakumirizi/private-qfield-ecosystem`

Status: planned. Do not push until the pre-push checklist passes.

## Goal

Publish the reusable engineering knowledge, architecture, plans, sanitized
schema drafts, and future app source for the Private QField Ecosystem without
uploading Docker images, Docker volumes, production data, photos, credentials,
or cloned upstream repositories.

The GitHub repo should explain the system and hold the code we own. It should
not become a storage bucket for operational data.

## Repository Decision

Use `D:\Learning\private-qfield-ecosystem` as the GitHub repository root.

Do not use these folders as the GitHub root:

| Folder | Decision | Reason |
|---|---|---|
| `D:\Learning\qfieldcloud-sandbox` | do not push as repo root | contains local sandbox wrapper and cloned upstream backend |
| `D:\Learning\qfieldcloud-sandbox\QFieldCloud` | do not push | this is upstream `opengisch/QFieldCloud`, not our project |
| Docker Desktop data folders | never push | images/volumes are machine state, not source |

## What Goes To GitHub

Safe and useful:

| Type | Include | Notes |
|---|---|---|
| project README | yes | explains project purpose and layout |
| planning docs | yes | architecture, one-week plan, platform plan, critique, sandbox plan |
| specs | yes | implementation specs and decision records |
| sanitized SQL/schema drafts | yes | no real credentials, no live data dumps |
| backend source we write | yes | future FastAPI app, tests, config examples |
| dashboard source we write | yes | future React/Leaflet/Cesium app |
| `.env.example` | yes, when created | placeholders only |
| runbooks | yes | operational steps without secrets |
| small sample data | only if synthetic | must be clearly fake and tiny |

Current folder size is small: about 150 KB of project-owned files before Git.
That is appropriate for GitHub.

## What Must Not Go To GitHub

Never push:

| Type | Reason |
|---|---|
| Docker images | binary build output, huge, reproducible |
| Docker volumes | may contain database/object-storage state |
| Docker Desktop `docker_data.vhdx` | local engine disk image, tens of GB |
| `D:\Learning\qfieldcloud-sandbox\QFieldCloud` | cloned upstream repo, not ours |
| `.env` files | credentials and local paths |
| real `pg_service.conf` | database credentials |
| QFieldCloud auth tokens | account access |
| Cloud SQL credentials | production access risk |
| service account JSON files | production/cloud access risk |
| production database dumps | data exposure and size |
| real GeoPackages / QGIS packages | may contain client/field data |
| photos / attachments / DCIM | client infrastructure evidence and huge files |
| logs with credentials | possible secret leakage |
| generated build folders | reproducible and noisy |

## Docker Decision

Docker artifacts stay local.

We can publish:

- commands to build/run containers
- Docker-related notes
- local Windows caveats
- sanitized compose override examples if needed later

We do not publish:

- images
- volumes
- container runtime state
- Docker Desktop WSL disk image
- local `.env`

If a future service in this repo needs Docker, publish a small source
`Dockerfile` and `compose.example.yml`, not the built image.

## QFieldCloud Sandbox Decision

The sandbox is documentation/evidence for now, not part of the pushed repo.

Publish in this repo:

- `docs/self-hosted-qfieldcloud-sandbox-plan.md`
- `docs/self-hosted-qfieldcloud-sandbox-evidence.md`
- `docs/self-hosted-qfieldcloud-assessment.md`

Do not publish:

- cloned upstream `QFieldCloud`
- sandbox `.env`
- sandbox Docker volumes
- sandbox generated certificates
- sandbox database/object-storage state

If we want the sandbox guide in GitHub later, copy a sanitized version into
`docs/`, not the whole sandbox folder.

## Data Decision

Do not push real backend data.

Allowed:

- schema definitions
- migration plans
- synthetic examples
- table inventories with counts
- decision records
- pseudonymized/sanitized examples

Not allowed:

- production row exports
- real survey submissions
- real photos
- real customer/client data
- database dumps
- direct connection files

## Security Review Before First Push

Run these checks from the repository root:

```powershell
cd D:\Learning\private-qfield-ecosystem
rg -n -i "password|secret|token|apikey|api_key|postgres://|credential|private key|BEGIN .*PRIVATE"
git status --short
git diff --cached --stat
```

Before pushing:

1. Confirm `.gitignore` is present.
2. Confirm no `.env` or credential file is staged.
3. Confirm no `*.gpkg`, `*.qgz`, photos, ZIPs, dumps, or large binaries are staged.
4. Confirm no Docker images/volumes are in the repo.
5. Confirm docs do not contain real passwords or access tokens.
6. Confirm the repo is private if any operational detail remains sensitive.

## First Push Sequence

Only after review:

```powershell
cd D:\Learning\private-qfield-ecosystem
git init
git branch -M main
git remote add origin https://github.com/Kakumirizi/private-qfield-ecosystem.git
git status --short
git add README.md .gitignore docs specs database
git status --short
git commit -m "Initial private QField ecosystem planning docs"
git push -u origin main
```

If `git status --short` shows anything unexpected, stop and review before
committing.

## Recommended Initial Commit Contents

Initial commit should include:

- `README.md`
- `.gitignore`
- `docs/architecture.md`
- `docs/one-week-delivery-plan.md`
- `docs/platform-build-plan.md`
- `docs/pilot-scope.md`
- `docs/sync-and-review-policy.md`
- `docs/user-access-model.md`
- `docs/current-system-inventory.md`
- `docs/data-layer-inventory.md`
- `docs/live-verification-evidence.md`
- `docs/qfield-docs-inspection.md`
- `docs/qfield-platform-deep-dive.md`
- `docs/self-hosted-qfieldcloud-assessment.md`
- `docs/self-hosted-qfieldcloud-sandbox-plan.md`
- `docs/self-hosted-qfieldcloud-sandbox-evidence.md`
- `docs/github-publishing-plan.md`
- `specs/mvp-platform-spec.md`
- `database/private_ecosystem_schema.sql`

Leave `backend/`, `dashboard/`, `qfield-packages/`, and `qgis-project/` empty
unless we add `.gitkeep` placeholders or real sanitized source later.

## Future Large Files

If we ever need to share large but non-sensitive artifacts:

- prefer release assets, cloud storage, or Google Drive
- use Git LFS only for deliberate versioned artifacts
- never use Git LFS for secrets or production data

For now, Git LFS is not needed.

## Current Recommendation

Push the project as a documentation and source-code repository, not a data
repository.

The GitHub repo should become the public/private engineering memory of the
system. Docker data, field photos, QField packages, and live database content
remain local or in controlled operational storage.

## Publication Evidence

Status: initial repository baseline pushed on 2026-07-04.

Remote:

```text
https://github.com/Kakumirizi/private-qfield-ecosystem.git
```

Branch:

```text
main
```

Baseline commit:

```text
dc31e15 Initial private QField ecosystem planning docs
```

Published scope:

- repository README
- publishing policy and ignore rules
- planning, architecture, QField/QFieldCloud, sandbox, verification, and critique docs
- sanitized schema/specification files
- empty placeholder folders for future backend, dashboard, QGIS project, and QField package source

Confirmed exclusions:

- Docker images, containers, volumes, and Docker Desktop VHDX data
- upstream `QFieldCloud` clone
- `.env` files, certificates, tokens, and credentials
- real project photos, GeoPackages, QGIS/QField packages, ZIPs, and production database dumps
- MinIO/PostgreSQL runtime data

Pre-push evidence:

- curated project folder size was approximately `156 KB`
- risky file-type scan returned no staged GeoPackages, QGIS/QField packages, photos, ZIPs, dumps, VHDX files, `.env` files, or upstream `QFieldCloud` source
- credential-pattern scan found only the audit command documented in this file, not an actual secret assignment
