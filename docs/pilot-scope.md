# Pilot Scope

Status: confirmed by live verification 2026-07-03 (see
`live-verification-evidence.md`). Pilot layer set stands: `network_issues`,
`OSP_JB`, `OSP_MTN_Pole`.

## Pilot Name

MTN Audit Controlled QField Workflow V1

## Why This Pilot

This pilot has the strongest existing knowledge base. The wiki already documents:

- Cloud SQL/PostGIS database details
- current production tables and row counts
- QGIS/QField package location
- QField Cloud sync project
- sync logic, protected columns, idempotency, and known errors
- photo evidence workflow
- current data-quality issues

This makes it the fastest route to a one-week V1 foundation.

## In Scope For Week 1

- one QGIS/QField project: `Mtn_Audit_As-built`
- one database: Cloud SQL PostGIS `postgres`
- one controlled pilot layer set
- one permission matrix
- one sync evidence path
- one review/control workflow
- dashboard/API scope only, not full dashboard build

## Proposed Pilot Layers

| Layer | Include? | Reason |
|---|---|---|
| `network_issues` | Yes | small table; naturally reviewable; good for approval/rejection workflow |
| `OSP_JB` | Yes | important field asset; current sync mapping exists |
| `OSP_MTN_Pole` | Yes | core asset layer; labels/photos matter |
| `aerial_cable` | No for Week 1 | too large and route edits/deletes are higher-risk |
| `underground_cable` | Maybe | smaller route layer, but still line-edit risk |
| `OFC_*` layers | No for first proof | `wkt_geom` convention and classification history add complexity |

## Success Condition

By the end of Week 1, we should be able to say:

- these users can access this pilot project
- these layers are editable/read-only
- these fields are protected from QField edits
- these photo fields and naming rules apply
- this sync path has been dry-run or verified with existing evidence
- this is how a supervisor reviews or rejects a pilot submission
- these are the first dashboard screens/endpoints needed

## Out Of Scope For Week 1

- full production dashboard
- full multi-project user administration
- CesiumJS / 3D
- custom offline sync
- advanced analytics
- large cable-route edit workflows
- OFC geometry model unification

## Critical Live Checks — Completed 2026-07-03

- ✓ `Mtn_Audit_As-built` is the active QField Cloud project (data updated
  2026-07-03 12:23; `Mtn_Audit` and `Mtn_Field` stale since 2026-06-23)
- ✓ QField Cloud users: owner `solitontelmec` + three shared editor accounts
  (`solitontelmec1/2/user`) — see `user-access-model.md`
- ✓ pilot layers are live on field devices — 2026-07-03 deltas included
  `network_issues` (patch + **delete**) and `OSP_MTN_Pole` (creates)
- ✓ latest sync logs inspected — live errors: empty-pk deletes, `aerial_cable`
  `cable_type_code` NOT NULL failures, `OFC_FAT_FDT` sequence-drift duplicate
  key; unmapped active layers `48C_Checked`, `Clients`, `labels_pilot`
- ✗ **no staging environment exists** (public schema only) — this drives the
  flag-column recommendation in `sync-and-review-policy.md`; backup plan
  required before any Stage 2 schema change
