# Current System Inventory

Status: pre-filled from Obsidian wiki on 2026-07-03.

This inventory uses the wiki first so Stage 1 does not repeat work Kenneth has
already captured. Items marked "needs live verification" are the only areas that
must be checked directly in QField Cloud, QGIS, PostGIS, or the filesystem.

## Source Pages Used

- `mtn-audit-overview.md`
- `qfield-cloud-sync-tool.md`
- `mtn-qfield-label-photo-workflow.md`
- `netis-field-data-schema.md`
- `field-survey-workflow.md`
- `postgis.md`
- `qgis.md`
- `private-qfield-ecosystem.md`

## Existing System Summary

The best pilot candidate is the MTN audit / NETIS QField workflow because it
already has the strongest evidence base:

- existing PostGIS database on Cloud SQL
- existing QGIS/QField project package
- existing QField Cloud to PostGIS sync tool
- existing field users/surveyor workflow
- documented layer naming, photo evidence, and sync failure modes
- recent data consolidation and GeoPackage refresh

## Database

Known from wiki:

| Item | Value |
|---|---|
| Database type | PostgreSQL + PostGIS |
| Hosting | Google Cloud SQL |
| Host | `34.35.163.1` |
| Port | `5432` |
| Database | `postgres` |
| Main use | MTN audit operational spatial database |
| Geometry SRID | Mostly EPSG:4326 / WGS84 |
| Important warning | Raw GPS exports often contain POINT Z / LINESTRING Z; production tables are 2D, so Z must be stripped before insert |

Needs live verification:

- current PostGIS version
- full schema list
- current database user roles/privileges
- backup location and restore process
- whether a staging/development database exists for this project

## Current Production Tables

Current table row counts from the wiki's 2026-07-03 GeoPackage export snapshot:

| Table | Rows | Geometry Column / Notes |
|---|---:|---|
| `aerial_cable` | 21,034 | consolidated aerial cable table; `geom`; `cable_type_code` |
| `underground_cable` | 247 | consolidated underground table; `geom`; `cable_type_code` |
| `OSP_MTN_Pole` | 20,293 | OSP pole layer |
| `OSP_JB` | 4,591 | OSP junction box layer |
| `OSP_FAT` | 1,128 | OSP FAT layer |
| `OSP_Cassette` | 907 | OSP cassette layer |
| `OSP_Manhole` | 428 | OSP manhole layer |
| `OSP_Hub_Subhub` | 1,304 | OSP hub/subhub layer |
| `OSP_Electric_Pole` | 745 | OSP electric pole layer |
| `OSP_Non_Mtn_Elements` | 465 | non-MTN asset layer |
| `Slack_Checked` | 9,869 | slack layer |
| `network_issues` | 120 | `geom` |
| `OFC_JB` | 4,228 | `wkt_geom` text geometry convention |
| `OFC_FAT_FDT` | 1,212 | `wkt_geom` text geometry convention |
| `OFC_Hub_Subhub` | 1,274 | `wkt_geom` text geometry convention |
| `OFC_Cassette` | 549 | OFC cassette |
| `OFC_Manhole` | 118 | OFC manhole |
| `OFC_Mtn_Pole` | 3,413 | OFC pole |

Important recent changes:

- seven aerial cable tables were consolidated into `aerial_cable`
- `24C_Underground` and `48C_Underground` were consolidated into
  `underground_cable`
- old cable layer names remain as sync aliases
- 139 NULL geometry rows were deleted across six tables on 2026-07-03

Needs live verification:

- current counts after any work since the 2026-07-03 wiki snapshot
- actual table schemas and constraints
- primary key columns and sequence health
- which tables are safe for direct writes vs require staging/review

## QGIS / QField Project

Known from wiki:

| Item | Value |
|---|---|
| Active QField/QGIS package folder | `D:\NETIS\mtn_audit_as-built_1` |
| Main project file | `D:\NETIS\mtn_audit_as-built_1\Mtn_Audit_As-built_cloud.qgs` |
| QFieldSync upload copy | `.qfieldsync\upload\Mtn_Audit_As-built_cloud.qgs` |
| Main GeoPackages | `Checked_Layers.gpkg`, `OFC_Layers.gpkg` |
| Earlier package explored | `D:\NETIS\Audit_As-built` |

Known QGIS/QField lessons:

- close QGIS before patching `.qgs` or `.qgz` files
- patch both the main project and QFieldSync upload copy where needed
- photo widgets and QField attachment naming are separate settings
- field forms should be compact; old audit fields should remain in the data but
  be hidden from the form when not needed

Needs live verification:

- whether `Mtn_Audit_As-built_cloud.qgs` is still the active pilot project
- which project has been uploaded to QField Cloud most recently
- whether field devices have all re-synced after layer renames

## QField Cloud Sync

Known from wiki:

| Item | Value |
|---|---|
| Script | `D:\NETIS\qfield_changes\qfield_daily_sync.py` |
| Full reference | `D:\NETIS\qfield_changes\QFIELD_SYNC_TOOL.md` |
| Project name | `Mtn_Audit_As-built` |
| Credentials file reference | `D:\NETIS\qfield_changes\.env` |
| Log pattern | `D:\NETIS\qfield_changes\logs\sync_{date}_{timestamp}.csv` |
| Idempotency table | `qfield_sync_log` |
| Normal safety mode | `--dry-run` before real sync |

Key sync behavior:

- fetches QField Cloud API v1 deltas
- collapses multiple edits on one feature
- applies per-feature savepoints
- records applied delta IDs for idempotency
- strips protected columns before writes
- unknown layers produce `SKIP_NO_MAPPING`
- `NOT_FOUND` patches mean a field device edited a feature missing from PostGIS
- duplicate create deltas can be blocked with `SKIP_DUPLICATE` entries in
  `qfield_sync_log`

Known limitations:

- no `--layer` filter in the current daily script
- credentials were documented as hardcoded in the old script, with `.env`
  migration planned
- SRID assumed 4326
- no conflict detection for simultaneous edits by different field workers
- malformed empty `sourcePk` deletes and NULL `cable_type_code` rows require
  field-team correction

Needs live verification:

- whether the newer `qfield-postgis-sync-hub` package has fully replaced the
  older daily script
- last successful sync log and current error count
- whether the `.env` migration is complete in operational scripts

## Users And Roles

Known from wiki:

- surveyor names exist in the historical dataset: Ernest, Santos, Patrick,
  Angel, Allan, Agaba, Victor, Kule, Sigwa Emmanuel, Nyanzi, Abdul, Vicent,
  Wesigwa, Nvule Brian, plus later resurvey work by Gerald and others.
- field work is role-based in practice: OSP, OFC, and Quality teams collect
  different layers.

Needs live verification:

- current QField Cloud user list
- active vs inactive users
- who should be Admin, Supervisor, Field Worker, Viewer/client
- which users are assigned to which QField Cloud projects
- whether users share accounts or use individual accounts

## Photos And Evidence

Known from wiki:

| Item | Value |
|---|---|
| GCS bucket | `mtnauditbucket` |
| GCS URL pattern | `https://storage.googleapis.com/mtnauditbucket/archive/Photo/{filename}` |
| Drive photo index | `drive_photo_index` |
| Drive URL pattern | `https://drive.google.com/uc?export=view&id={drive_id}` |
| Main update script | `D:\NETIS\Data\Numbers\update_checked_photo_urls.sql` |

QField label-photo pattern:

```text
{item}_label_photo
{item}_general_photo
capture_date
photo_captured_by
```

Filename pattern:

```text
{asset_label}_label_{yyyyMMdd_hhmmss}.{extension}
{asset_label}_general_{yyyyMMdd_hhmmss}.{extension}
```

Important evidence rule:

- use `photo_captured_by`, not `Surveyor_name`, for the new label-photo
  workflow because historical surveyor fields already have a different meaning.

Needs live verification:

- current storage destination for new QField Cloud photos
- whether QField Cloud photo attachment filenames are working on real devices
- whether all active layers have the expected attachment widgets and naming
  expressions

## Known Data Quality And Operational Issues

Known from wiki:

- missing photo uploads from several surveyor-days
- 35 Edgar JBs with no photos or labels require re-survey
- no-geometry rows remain deferred in older tables
- cassettes without photos and some cassettes without geometry remain open
- some manholes still have NULL geometry
- duplicate FAT/FDT cleanup had pending visual-verdict pairs
- QField sync has known `NOT_FOUND`, duplicate create, skipped mapping, and
  malformed delete failure modes
- weak photo naming/storage can break evidence traceability

## Pilot Recommendation

Recommended Week 1 pilot:

```text
MTN audit / Mtn_Audit_As-built QField workflow
```

Reason:

- strongest wiki evidence
- existing QGIS/QField package
- existing PostGIS tables
- existing sync tool
- recent layer consolidation is documented
- real operational pain exists around photos, permissions, deletes, and sync

Recommended pilot scope:

- start with a small subset of layers, not all 18 layers
- prefer layers with clear labels and photo requirements
- avoid high-risk delete workflows until sync behavior is proven

## Real Gaps Remaining After Wiki Mining

These are the only Stage 1 items we should still actively collect:

1. current QField Cloud user/project permission list
2. current active QGIS project confirmation
3. latest sync logs and current error counts
4. live PostGIS schema/constraint export
5. staging/dev database availability
6. final pilot layer selection
7. current device/user account practice
