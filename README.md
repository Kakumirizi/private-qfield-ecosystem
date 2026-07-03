# Private QField Ecosystem

Private QField Ecosystem is a role-based spatial data platform for field data
collection, review, infrastructure monitoring, and optional 3D visualization.

It is bigger than a QField-to-PostGIS sync script. The sync hub can be one
integration component, but this project owns the full platform design:

- QField mobile data collection.
- QGIS project and form design.
- PostGIS spatial database and workflow state.
- Backend API for users, projects, permissions, review, and monitoring.
- Dashboard for operations and field supervision.
- Future CesiumJS 3D infrastructure viewer.

## Project Layout

```text
backend/             future API service
dashboard/           future web dashboard
database/            PostGIS schema and migrations
docs/                architecture and operating notes
qfield-packages/     exported field packages and package notes
qgis-project/        QGIS project files and layer styling notes
specs/               focused implementation specifications
```

## Start Here

Read in this order:

```text
docs/one-week-delivery-plan.md        # the plan and where we are in it
docs/pilot-scope.md                   # what Week 1 proves, on which layers
docs/sync-and-review-policy.md        # how field edits become production data
docs/github-publishing-plan.md        # what is safe to push to GitHub
```

Reference:

```text
docs/platform-build-plan.md           # Weeks 2+ build plan: API, dashboard, 3D
docs/cloud-deployment-requirements.md # requirements for moving the system online
docs/self-hosted-qfieldcloud-sandbox-plan.md # sandbox plan for future self-hosted QFieldCloud PoC
docs/self-hosted-qfieldcloud-sandbox-evidence.md # evidence from the local sandbox boot
docs/live-verification-evidence.md    # what was verified live on 2026-07-03
docs/user-access-model.md             # roles, real accounts, permissions
docs/current-system-inventory.md      # existing PostGIS/QGIS/QField/sync setup
docs/data-layer-inventory.md          # tables, layers, protected columns
docs/wiki-evidence-map.md             # known-from-wiki vs live-verified
docs/expert-implementation-plan.md    # long-term phase plan (post Week 1)
docs/architecture.md                  # target architecture
docs/work-critique.md                 # strengths, weaknesses, gate results
specs/mvp-platform-spec.md            # platform spec
database/private_ecosystem_schema.sql # prototype schema (not yet adapted)
docs/current-system-inventory-template.md
```

## GitHub Publishing Policy

This repository should contain source code, architecture, specs, sanitized SQL,
runbooks, and decision records.

Do not commit Docker images, Docker volumes, `.env` files, production database
dumps, GeoPackages, QField packages, real photos, credentials, tokens, or the
cloned upstream QFieldCloud repository.

See:

```text
docs/github-publishing-plan.md
```

## Relationship To Sync Hub

`D:\Learning\qfield-postgis-sync-hub` remains a focused sync component. This
project can call, vendor, or integrate with that service later, but the larger
dashboard, role system, review workflow, and 3D roadmap live here.
