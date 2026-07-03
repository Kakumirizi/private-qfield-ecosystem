# Live Verification Evidence

Verified: 2026-07-03. Method: read-only. Local file inspection, read-only SQL
against Cloud SQL PostGIS, and GET-only QField Cloud API calls. No database
writes, no QField Cloud changes, no sync runs were performed.

## 1. Sync Tool Of Record

**Answered: `qfield_daily_sync.py` is the operational tool. The sync hub has
not replaced it.**

- `D:\NETIS\qfield_changes\qfield_daily_sync.py` last modified 2026-07-03 11:25
  and produced four log files on 2026-07-03 alone (07:24 dry-run, 07:34, 11:21,
  14:47).
- `D:\Learning\qfield-postgis-sync-hub` has a single git commit ("Initial
  QField PostGIS Sync Hub"); `src/` untouched since 2026-06-27. Its
  `sync_runs`/`sync_run_items` tables exist in the database with 0 rows.
- The script supports `--dry-run`, `--date`, `--project`. Dry-run-then-real is
  already practiced (07:24 dry-run followed by 07:34 real run).

## 2. Layer Naming Resolved

The `OSP_*` names are canonical. The script's `LAYER_MAP` header documents the
rename, and the database proves the lineage: `OSP_JB`'s fid sequence is still
named `Mtn_JB_Checked_fid_seq`, and `OSP_MTN_Pole`'s is
`Mtn_Pole_Checked_fid_seq`. The `*_Checked` tables *are* today's `OSP_*`
tables. The old pre-audit tables (`Mtn_Pole` 19,666 rows, `Mtn_JB` 6,129,
`Mtn_Fat` 1,482, ...) and `*_QA_No_edits` snapshots still exist alongside.

The script keeps backward-compat aliases (`MTN_Pole`, `Mtn_JB`, `1C`...`96C`,
`OFC_FAT`, `OFC_Pole`, ...) for field devices that have not re-synced the
renamed project.

## 3. Pilot Tables (verified live)

| Table | Rows | Geometry | SRID | PK | Sequence state |
|---|---:|---|---|---|---|
| `network_issues` | 128 | **POLYGON** (`geom`) | 4326 | `fid` | `last_value`=154 = max(fid) — ok |
| `OSP_JB` | 4,590 | POINT (`geometry`) | 4326 | `fid` | `last_value`=8,933 = max(fid) — ok |
| `OSP_MTN_Pole` | 20,297 | POINT (`geometry`) | 4326 | `fid` | `last_value`=26,759 = max(fid) — ok |

Notes:

- `network_issues` is a POLYGON layer, not points. Columns: `fid`, `geom`,
  `issue`, `Status`. The existing `Status` column is a natural anchor for a
  review workflow.
- `OSP_JB` has **no** `jb_label` column (docs previously assumed it). Its photo
  columns are `JB_Photo_URL`, `Attached_Structure_Photo_URL`,
  `Issue_Photo_URL`, plus label-photo workflow fields `jb_label_photo`,
  `jb_general_photo`, `capture_date`, `photo_captured_by`.
- `OSP_MTN_Pole` carries the DB-managed analysis fields: `Pole Label`,
  `name_conflict_flag/count/dist_m`, `has_cable`, `cable_snap_dist_m`,
  `nearest_cable_table`.

## 4. Sequence Drift (live failure confirmed)

`OFC_FAT_FDT`: sequence `OFC_Mtn_Fat_fid_seq` `last_value`=2,453 but
max(fid)=2,456 — **drifted**. Today's real sync errored with
`duplicate key value violates unique constraint "OFC_Mtn_Fat_pkey" —
Key (fid)=(2453) already exists`. Fix (Stage 2, with approval): setval to
max(fid). All three pilot-table sequences are clean; `aerial_cable` is clean.

## 5. Protected Columns — implemented vs documented

The script's `PROTECTED_COLS` (the implementation of record) is larger than the
docs captured. Full implemented set:

`fid`, `fid_1`, `jb_label`, `fat_label`, `hs_label`, `mh_label`, `Pole Label`,
`On_IQGEO`, `IQGEO_ID`, `IQGEO_NAME`, `MATCH_DIST_M`, `snapped_to_pole`,
`snap_dist_m`, `snap_pole_name`, `snap_pole_fid`, `pole_expected_jbs`,
`pole_actual_jbs`, `pole_jb_status`, `jb_location_match`,
`name_conflict_flag`, `name_conflict_count`, `name_conflict_dist_m`,
`has_cable`, `cable_snap_dist_m`, `nearest_cable_table`, `source_fid`

It is a global strip-list: names are removed from every incoming delta
regardless of table. Per-table presence varies (e.g. `OSP_JB` has none of the
label/analysis columns; `jb_label` exists nowhere on the pilot tables).

## 6. Latest Sync Behavior (2026-07-03 real run, 14:47)

| Layer | Result |
|---|---|
| `OSP_MTN_Pole` | 3 CREATED; 1 delete ERROR (`WHERE fid=''` — empty pk) |
| `OFC_JB` | 5 CREATED |
| `network_issues` | 1 PATCHED, **1 DELETED** |
| `aerial_cable` | 8 PATCHED, **6 DELETED**, 6 create ERROR (`cable_type_code` NOT NULL), 1 delete ERROR (empty pk) |
| `OFC_FAT_FDT` | 1 create ERROR (duplicate key — sequence drift, §4) |
| `48C_Checked`, `Clients`, `labels_pilot` | SKIP_NO_MAPPING |

Findings:

- **Deletes are live in production**, including on a pilot layer
  (`network_issues`), with no review step.
- The `cable_type_code` NOT NULL injection exists only for underground aliases
  (`24C_Underground`, `48C_Underground`) — aerial creates from QField fail.
- Malformed deletes (empty pk) occur — the documented failure mode is current,
  not historical.
- Field devices are editing layers with no sync mapping: `48C_Checked`,
  `Clients` (22,546-row table exists in DB), `labels_pilot` (`Labels Pilot`
  table exists, 4 rows).

`qfield_sync_log`: 1,066 applied deltas; recent daily volume 95–320/day
(2026-06-26 → 2026-07-03).

## 7. QField Cloud (verified via API, GET-only)

- Account `solitontelmec` is a **personal user account**, not an organization
  (members endpoint returns 403).
- Projects: `Mtn_Audit` (stale, data last updated 2026-06-23), 
  **`Mtn_Audit_As-built` (active — data updated 2026-07-03 12:23)**,
  `Mtn_Field` (stale 2026-06-23).
- Collaborators on `Mtn_Audit_As-built`: exactly three — `solitontelmec1`,
  `solitontelmec2`, `solitontelmecuser`, all role **editor**, all added
  2026-06-23. Owner `solitontelmec` acts as admin.
- **Shared accounts confirmed.** Four logins serve the whole field team; the
  named surveyors (both the Ernest/Santos/... roster and the
  Solomon/David/Edgar/... roster) work behind them. Per-person audit trail
  exists only via in-form fields (`Surveyor_name`, `photo_captured_by`), not
  via accounts.
- **Permission granularity is project-level only** (reader/reporter/editor/
  manager/admin). No layer-level permissions exist on this plan. Layer control
  must come from QGIS project packaging, the sync tool, and the database.

## 8. Security Findings

1. **All three QField Cloud projects are `private=False` — publicly visible.**
   Should be flipped to private (owner action; not done in this read-only
   pass).
2. Credentials (QField Cloud + Cloud SQL superuser-equivalent) are hardcoded in
   `qfield_daily_sync.py` *and* duplicated in `D:\NETIS\qfield_changes\.env`;
   the script does not read the `.env`. Same password pattern across both
   systems.
3. Everything — sync, QGIS, scripts — connects as the single `postgres` user.
   Only one login role exists in the database. No limited sync role, no
   read-only role.
4. Cloud SQL instance accepts connections from this machine over the public IP
   with `sslmode=prefer` (falls back to unencrypted if SSL unavailable).

## 9. Staging Reality

- No staging schema or second database exists (schemas: `public` only;
  databases: `postgres` + system).
- The empty `sync_runs`/`sync_run_items` tables from the sync-hub scaffold are
  present in `public`.

## 10. Consequence For The Review-Mechanism Decision

Evidence points to **flag-column review** for Week 1:

- No staging environment exists (§9) and creating one is real engineering.
- The active sync path writes direct to production multiple times daily (§6);
  intercepting it mid-week is high-risk.
- `network_issues` already has a `Status` column (§3) — the flag-column
  pattern is half-implemented on the easiest pilot layer.
- Deletes are the immediate danger (§6) and are addressable by policy/config
  (disable delete path for pilot layers) without staging.

Recommendation recorded in `sync-and-review-policy.md`.
