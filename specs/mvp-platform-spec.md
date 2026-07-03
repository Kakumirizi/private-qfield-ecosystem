# MVP Platform Specification

## Goal

By July 10, 2026, complete a verified V1 foundation for a controlled geospatial
field data acquisition platform that uses QField for mobile collection, PostGIS
as the spatial source of truth, QGIS for project design, and a web dashboard
scope for access control, review, monitoring, and later 3D visualization.

The one-week goal is not the full final platform. The one-week goal is to prove
one controlled pilot workflow and prepare the next build stage with evidence.

## User Value

- Field workers collect reliable GIS data offline with QField.
- Supervisors see submissions, sync status, and data quality issues quickly.
- Admins control which users can access projects and edit layers.
- Infrastructure teams can inspect telecom assets, photos, and optional 3D
  attributes from one dashboard.

## Current Context

The first working prototype should not attempt to replace QField Cloud. Use
QField/QField Cloud for field collection and sync, then use this platform to
control users, projects, layer permissions, review queues, and published spatial
data.

The existing `qfield-postgis-sync-hub` project can be reused later as a sync
component, but this folder is the home for the full product.

## In Scope For The MVP

- PostGIS schema for organizations, users, roles, projects, layers, assignments,
  field submissions, approval review, photos, device check-ins, and optional 3D
  attributes.
- Admin/supervisor dashboard model for project access and layer permissions.
- QGIS/QField workflow documentation.
- Clear boundaries between QField Cloud sync, internal dashboard permissions,
  and final published GIS data.

## Out Of Scope For The MVP

- Replacing QField Cloud with a fully custom offline sync engine.
- Conflict merge UI for simultaneous field edits.
- Native mobile app development.
- Full CesiumJS 3D dashboard implementation.
- Production identity provider integration such as Keycloak.

## Architecture Decisions

- Use QField/QField Cloud first, then add custom sync only if the product needs
  capabilities QField Cloud cannot provide.
- Keep PostGIS as the system of record for accepted operational GIS data.
- Keep QGIS as the project and layer design environment.
- Treat the dashboard permission model as a control layer. It should not pretend
  to secure QField Cloud by itself unless access is also enforced at the QField
  project, API, database, or deployment boundary.
- Store flexible field attributes in `jsonb`, but keep important workflow and
  audit fields as typed columns.
- Store photos as object paths/URLs and metadata, not database blobs.
- Add 3D readiness through typed `height_m`, `elevation_m`, `z_source`, and
  `object_type` fields before building CesiumJS.

## Invariants

- A user can edit a layer only when project membership and layer permission both
  allow it.
- Raw field submissions are never silently promoted to final published data.
- Approval, rejection, and sync actions must leave auditable records.
- Dry-run syncs must not write field features or approval state.
- Photos must remain linked to the source feature/submission and uploader.
- Geometry SRID must be explicit. The default prototype SRID is `4326`.
- Unknown QField layers are logged and reviewed before being mapped.

## Inputs

- QField Cloud project deltas.
- QGIS project/layer configuration.
- Field attributes and geometries.
- Photo attachments from field teams.
- Admin dashboard user, project, and permission changes.
- Supervisor approval decisions.

## Outputs

- Accepted PostGIS features.
- Review queue entries.
- User/project/layer permission state.
- Sync and device activity history.
- Dashboard-ready 2D map data.
- Optional 3D visualization data.

## Permission And Security Risks

- QField Cloud permissions and dashboard permissions can drift. The production
  process must reconcile them before real field rollout.
- Database credentials must remain in environment variables, Secret Manager, or
  another approved secret store.
- Object storage paths for photos must not expose private buckets publicly.
- Admin actions such as disabling users, changing layer edit access, or approving
  submissions should be recorded in audit tables.
- Direct database edits outside the service can bypass workflow state.

## Implementation Outline

1. Apply the prototype schema in `database/private_ecosystem_schema.sql` to a
   development PostGIS database.
2. Register one organization, admin user, pilot project, and pilot layers.
3. Connect QGIS to the PostGIS layers and configure QField forms.
4. Use a sync component to ingest QField Cloud deltas into staging/review
   records.
5. Build dashboard APIs for users, projects, layer permissions, device activity,
   sync runs, and review decisions.
6. Add a supervisor review workflow that promotes approved submissions to final
   operational layers.
7. Add CesiumJS only after the 2D workflow, permissions, and approval path are
   reliable.

## Acceptance Criteria

- A pilot project can be represented by rows in organizations, projects, layers,
  memberships, and layer permissions.
- A field submission can store geometry, attributes, source QField metadata, and
  a review status.
- A supervisor can approve or reject a submission with an auditable decision.
- A device check-in can record last known user/device/project activity.
- A 3D-capable asset can store height and elevation attributes without schema
  changes.
- Sync runs remain traceable to source deltas and target layers.

## Verification Method

- Run the schema against a local or development PostGIS database.
- Confirm `postgis` and `pgcrypto` extensions are enabled.
- Insert one organization, user, project, layer, project membership, permission,
  and submission.
- Query the review queue view and confirm pending submissions appear.
- Approve one submission and confirm the status, reviewer, and timestamp update.

## Rollback And Recovery

- Apply this schema only to a development database until reviewed.
- Before production use, create a database backup and write forward-only
  migrations.
- If a pilot import is wrong, mark affected submissions as rejected or superseded
  instead of deleting audit history.
- If layer mapping is wrong, stop sync, fix the mapping, and rerun from the
  last known clean dry-run result.
