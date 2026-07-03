# Architecture

## System Shape

```text
QGIS project design
  -> QField / QField Cloud
     -> QFieldCloud jobs/deltas
        -> sync component
           -> PostGIS staging/review tables or reviewed production tables
              -> supervisor approval/status
                 -> dashboard 2D map
                 -> optional CesiumJS 3D viewer
```

## Components

- QField: mobile capture, offline edits, photos, and field forms.
- QGIS: project design, layer styling, form configuration, and package
  preparation.
- PostGIS: platform users, projects, permissions, submissions, review state,
  accepted spatial data, and 3D-ready attributes.
- Backend API: authentication, project access, layer permissions, review
  decisions, device check-ins, sync monitoring, and dashboard data endpoints.
- Dashboard: admin control, supervisor review, map view, activity monitoring,
  and later 3D visualization.
- Sync component: imports QField Cloud changes into platform staging/review
  tables or accepted operational tables depending on project policy.

## QFieldCloud Deployment Choice

Week 1 uses hosted QFieldCloud. Self-hosted QFieldCloud is a future
infrastructure option, not the pilot dependency.

Hosted baseline:

- faster to prove the field workflow
- less operational surface during Week 1
- already integrated with QField and QFieldSync

Self-hosted future option:

- Django app and REST API
- QFieldCloud application PostgreSQL database
- object storage for project files and attachments
- nginx reverse proxy and SSL
- worker queue plus dynamic headless QGIS worker containers
- cache, cron, email, backups, logs, upgrades, and monitoring

Decision: design the platform so QField/QFieldSync can later point to a custom
QFieldCloud server, but do not make self-hosting a V1 requirement.

## Official QFieldCloud Constraints

- A QFieldCloud project must contain exactly one `.qgs` or `.qgz` QGIS project
  file in the project root.
- Public projects are visible/downloadable by any QFieldCloud user; pilot
  production projects should be private unless there is a deliberate reason.
- `reporter` is insert-only, `reader` is read-only, and `editor`/`manager`
  require organization-owned projects.
- QFieldCloud sync operates through jobs and deltas; the platform should record
  that evidence when it starts monitoring sync health.
- Use QFieldCloud `pg_service` secrets and least-privilege database roles where
  QFieldCloud-managed PostGIS access is needed.
- Prefer offline editing for field capture unless direct database access has a
  proven network and permission model.
- Do not change layer schemas while field devices may still hold unsubmitted
  deltas.

## Source Of Truth

- Field collection source: QField/QField Cloud.
- Accepted operational GIS source: PostGIS published tables.
- Workflow source: PostGIS platform tables.
- Project design source: QGIS project files and layer configuration.
- Secrets source: environment variables, Secret Manager, or another approved
  secret store; QFieldCloud `pg_service` secrets where appropriate.
- Photos source: object storage or controlled file storage, referenced by URI.

## Boundaries

- Dashboard permissions control platform actions. QField Cloud and database
  access still need their own enforcement.
- Raw submissions and approved features are separate concepts.
- Photos are referenced by storage URI; they are not stored as database blobs.
- 3D attributes are stored in PostGIS first. CesiumJS rendering comes later.

## Prototype Deployment Direction

- Local or development PostgreSQL/PostGIS database.
- QGIS desktop connected to PostGIS.
- QField Cloud for field sync.
- FastAPI backend once the schema is validated.
- React dashboard with Leaflet for 2D maps.
- CesiumJS after the 2D review workflow is stable.
- Separate later proof-of-concept for self-hosted QFieldCloud.
