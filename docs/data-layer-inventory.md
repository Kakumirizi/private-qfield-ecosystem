# Data Layer Inventory

Status: pilot layers verified live against PostGIS on 2026-07-03 (see
`live-verification-evidence.md`); non-pilot rows remain wiki-derived.

Source pages:

- `mtn-audit-overview.md`
- `qfield-cloud-sync-tool.md`
- `netis-field-data-schema.md`
- `mtn-qfield-label-photo-workflow.md`

## Pilot Database Layer Snapshot

| Layer / Table | Rows | Geometry | Role | Week 1 Notes |
|---|---:|---|---|---|
| `OSP_MTN_Pole` | 20,297 ✓ | POINT, SRID 4326 ✓ (`geometry`) | field/editable candidate | verified 2026-07-03; PK `fid`, sequence clean; formerly `Mtn_Pole_Checked` |
| `OSP_JB` | 4,590 ✓ | POINT, SRID 4326 ✓ (`geometry`) | field/editable candidate | verified 2026-07-03; PK `fid`, sequence clean; formerly `Mtn_JB_Checked`; has **no** `jb_label` column |
| `OSP_FAT` | 1,128 | PostGIS geometry, likely 4326 | field/editable candidate | useful but FAT/FDT classification risk exists |
| `OSP_Cassette` | 907 | PostGIS geometry, likely 4326 | field/editable candidate | cassette photo gaps exist; useful for review workflow |
| `OSP_Manhole` | 428 | PostGIS geometry, likely 4326 | field/editable candidate | some historical null geometry issues |
| `OSP_Hub_Subhub` | 1,304 | PostGIS geometry, likely 4326 | field/editable candidate | column typos and classification issues require care |
| `OSP_Electric_Pole` | 745 | PostGIS geometry, likely 4326 | field/editable candidate | likely lower-risk support layer |
| `OSP_Non_Mtn_Elements` | 465 | PostGIS geometry, likely 4326 | field/editable candidate | confirm current business use |
| `Slack_Checked` | 9,869 | PostGIS geometry, likely 4326 | field/editable candidate | large; old no-geometry issues noted |
| `network_issues` | 128 ✓ | **POLYGON**, SRID 4326 ✓ (`geom`) | issue/reporting layer | verified 2026-07-03; PK `fid`, sequence clean; columns `issue`, `Status` — `Status` is a natural review anchor |
| `aerial_cable` | 21,034 | `geom` | route layer | important but large; edits/deletes are high-risk |
| `underground_cable` | 247 | `geom` | route layer | smaller route pilot candidate |
| `OFC_JB` | 4,228 | `wkt_geom` text | OFC layer | text geometry convention complicates generic platform schema |
| `OFC_FAT_FDT` | 1,212 | `wkt_geom` text | OFC layer | FAT/FDT classification risk; sync duplicate case documented |
| `OFC_Hub_Subhub` | 1,274 | `wkt_geom` text | OFC layer | known typo columns; classification risk |
| `OFC_Cassette` | 549 | needs verification | OFC layer | useful for photo/review but verify schema |
| `OFC_Manhole` | 118 | needs verification | OFC layer | small, possible pilot candidate |
| `OFC_Mtn_Pole` | 3,413 | needs verification | OFC layer | verify relationship to OSP pole table |

## Current QField Layer Mapping

From `qfield-cloud-sync-tool.md`:

| QField Group | QField Layers | PostGIS Target |
|---|---|---|
| OSP structures | `OSP_MTN_Pole`, `OSP_JB`, `OSP_FAT`, `OSP_Cassette`, `OSP_Manhole`, `OSP_Hub_Subhub`, `OSP_Electric_Pole`, `OSP_Non_Mtn_Elements`, `Slack_Checked`, `network_issues` | same table names |
| OSP aerial cables | `aerial_cable`; aliases `1C` to `96C` | `aerial_cable` |
| OSP underground cables | `underground_cable`; aliases `24C_Underground`, `48C_Underground` | `underground_cable` |
| OFC | `OFC_JB`, `OFC_FAT_FDT`, `OFC_Hub_Subhub`, `OFC_Cassette`, `OFC_Manhole`, `OFC_Mtn_Pole` | same table names |

## Protected / DB-Managed Fields

**This is the documentation copy of the source of truth: the `PROTECTED_COLS`
set in `qfield_daily_sync.py`.** Verified identical 2026-07-03. It is a global
strip-list applied to every incoming delta; not every column exists on every
table. Other docs reference this section instead of duplicating the list.

- `fid`, `fid_1`
- `jb_label`, `fat_label`, `hs_label`, `mh_label`, `Pole Label`
- `On_IQGEO`, `IQGEO_ID`, `IQGEO_NAME`, `MATCH_DIST_M`
- `snapped_to_pole`, `snap_dist_m`, `snap_pole_name`, `snap_pole_fid`
- `pole_expected_jbs`, `pole_actual_jbs`, `pole_jb_status`, `jb_location_match`
- `name_conflict_flag`, `name_conflict_count`, `name_conflict_dist_m`
- `has_cable`, `cable_snap_dist_m`, `nearest_cable_table`
- `source_fid`

Planned Week 1 additions (pending flag-column decision): `review_status`,
`reviewed_by`, `reviewed_at`, `review_note`.

## Recommended Week 1 Pilot Layer Set

Recommended starting set:

| Layer | Why |
|---|---|
| `network_issues` | small, naturally reviewable, low row count |
| `OSP_JB` | important asset layer, current QField mapping exists |
| `OSP_MTN_Pole` | core infrastructure layer, labels/photos matter |

Avoid in first proof unless necessary:

- `aerial_cable` because it is large and route edits/deletes are high-risk
- `OFC_*` layers using `wkt_geom` until the platform handles geometry
  conventions cleanly
- any layer where delete behavior is not understood

## Live Verification Status

Done 2026-07-03 for the pilot set (see `live-verification-evidence.md`):

- ✓ pilot table schemas, PKs (`fid`), SRIDs (4326), row counts
- ✓ pilot sequences clean; `OFC_FAT_FDT` sequence **drifted** (2,453 < 2,456,
  live duplicate-key error) — Stage 2 fix
- ✓ pilot layers active on field devices — today's deltas touched
  `network_issues`, `OSP_MTN_Pole`, and `OFC_JB`/`OSP_JB` mappings
- ✓ QField Cloud has no layer-level editable/read-only control (project-level
  roles only); editability is governed by project packaging + sync `LAYER_MAP`

Still open:

- non-pilot table constraints/sequences (full sweep is Stage 2 hygiene)
- unmapped-but-active field layers: `48C_Checked`, `Clients`, `labels_pilot`
