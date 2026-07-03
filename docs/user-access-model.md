# User Access Model

Status: verified against QField Cloud and PostGIS on 2026-07-03. Evidence in
`live-verification-evidence.md`.

## Goal

Define practical user roles and layer access for the Week 1 pilot without
pretending the dashboard controls everything. Real control must align across:

- QField Cloud project access
- QGIS/QField project configuration
- PostGIS/database write permissions
- sync tool behavior
- future dashboard/API authorization

## Verified Live Accounts (2026-07-03)

The QField Cloud reality is four accounts on project `Mtn_Audit_As-built`:

| Account | QField Cloud Role | Added | Notes |
|---|---|---|---|
| `solitontelmec` | owner (admin) | — | Kenneth / project owner; also used by the sync tool |
| `solitontelmec1` | editor | 2026-06-23 | shared field login |
| `solitontelmec2` | editor | 2026-06-23 | shared field login |
| `solitontelmecuser` | editor | 2026-06-23 | shared field login |

**All field access is through shared generic accounts.** Individual surveyor
accounts do not exist. Per-person attribution lives only in form fields
(`Surveyor_name`, `photo_captured_by`), which field workers fill themselves.

The wiki holds two disjoint surveyor rosters — the OSP/OFC-era list (Ernest,
Santos, Patrick, Angel, Allan, Agaba, Victor, Kule, Sigwa Emmanuel, Nyanzi,
Abdul, Vicent, Wesigwa, Nvule Brian, Gerald) and the photo-followup list
(Solomon, David, Edgar, Brian, Amanya, Dan). Neither maps to QField Cloud
accounts; both are people working behind the shared logins, likely from
different project phases. Building the real person→account mapping is a Stage 2
onboarding task, not a lookup.

The OSP/OFC/Quality work-type split still describes how people work in the
field, but nothing in QField Cloud enforces it — everyone is an editor on the
same project.

## Official QFieldCloud Role Correction (2026-07-03)

Official QFieldCloud documentation adds an important constraint:

- `reader` can read data.
- `reporter` can insert new data only; no update or delete.
- `editor` can edit data.
- `manager` can add/remove collaborators.
- `admin` has owner-like rights except ownership transfer.

Critical point: on a normal user-owned project, collaborators can only be
`reporter` or `reader`. `editor` and `manager` are only available for
organization-owned projects.

Source: https://docs.qfield.org/reference/qfieldcloud/permissions/

This means our current personal-account setup and the verified "editor" labels
need a direct follow-up check in the QFieldCloud UI/API. If the active project
is truly user-owned, the long-term model should not depend on organization-only
roles unless we first move the project under an organization.

Architecture decision now required:

- keep personal-project ownership and use `reporter`/`reader` plus sync/database
  controls; or
- create/use a QFieldCloud organization so `editor`/`manager` roles can be used
  cleanly.

## Platform Roles

| Role | Meaning | Week 1 Capability |
|---|---|---|
| Admin | owns system setup and permissions | manage project/layer/user rules; run or approve sync; change configuration |
| Supervisor | reviews field submissions and quality | view project data, review sync results, approve/reject pilot submissions |
| Field Worker | captures or edits assigned field data | edit assigned QField layers only |
| Viewer / Client | reads outputs only | view approved data and reports, no edit rights |

## Permission Principles

- Individual accounts are preferred. Shared field accounts weaken audit trails.
- Field workers should not have broad project access by default.
- Layer edit access should follow the work role, not personal convenience.
- Direct database access should be restricted to admin/automation only.
- Dashboard permissions are not enough unless QField Cloud and database access
  are also aligned.
- Delete rights should be disabled for the pilot unless the workflow is proven.
- Prefer QFieldCloud `reporter` for field users who only create new
  observations; use `editor` only where updates are truly required and the
  ownership model supports it.

## Pilot Permission Matrix (Week 1)

Pilot project: `Mtn_Audit_As-built` (confirmed active 2026-07-03)

Pilot layers: `network_issues`, `OSP_JB`, `OSP_MTN_Pole`

Decision 2026-07-03: **one Field Worker role for the pilot.** QField Cloud
permissions are project-level only; layer control must come from QGIS project
packaging, sync-tool rules, and database permissions. Differentiating OSP/OFC
access would require separate project packages per role, which contradicts the
one-project pilot. Role-differentiated packaging is deferred until after the
control loop is proven.

Official-doc correction: if field workers only need to create new
`network_issues` or new observations, `reporter` is safer than `editor` because
it blocks update/delete at QFieldCloud level. If field workers must update
existing poles/JBs, then `editor` may be needed, but only if the ownership model
supports it and deletes are controlled elsewhere.

| Role | Project Access | Pilot Layers (`network_issues`, `OSP_JB`, `OSP_MTN_Pole`) | Delete Rights | Notes |
|---|---|---|---|---|
| Admin (`solitontelmec`) | owner | view/edit/review | controlled only | Kenneth; config owner and Week 1 approver |
| Supervisor | — | view/review | no | **collapsed into Admin for Week 1** — Kenneth approves; separate supervisor account is a post-pilot step |
| Field Worker (`solitontelmec1/2/user`) | verify: current UI says editor; official personal-project docs allow reporter/reader only | prefer create-only as `reporter`; use update only where proven necessary | **no — disable delete path for pilot layers** | shared accounts for now; individual accounts and org ownership are Stage 2 decisions |
| Viewer / Client | none yet | view approved only | no | **design-only for Week 1** — no dashboard exists to enforce it |

## QField Cloud Checks — Answered 2026-07-03

- Organization: none — `solitontelmec` is a personal account (org membership
  endpoint returns permission denied).
- Projects: `Mtn_Audit_As-built` active (data updated 2026-07-03);
  `Mtn_Audit` and `Mtn_Field` stale since 2026-06-23 — candidates for
  archival.
- Users: the four accounts in the table above. No inactive collaborators.
- Shared accounts: **yes** — all three field logins are shared.
- Layer-level edit controls: **not available as a QFieldCloud project role
  feature** — project-level roles govern synced feature operations. Layer
  control must be enforced by QGIS project packaging (read-only layer flags),
  the sync tool's `LAYER_MAP`, and database permissions.
- **All three projects are `private=False` (publicly visible). Flip to private
  — owner action, deliberately not done during read-only verification.**

## Database Access Rules For V1

Verified current state (2026-07-03): the database has exactly one login role,
`postgres`, used by the sync tool, QGIS, and all scripts. None of the rules
below are currently enforced — they are the V1 target.

Recommended:

- field users should not connect directly to PostGIS
- sync service should use a limited database user, not a broad admin account
- where QFieldCloud-managed PostGIS access is needed, use `pg_service` secrets
  rather than storing database credentials inside QGIS project files
- dashboard/API should use separate read/write permissions
- production tables should be written only by approved sync or admin process
- review/staging tables should hold unapproved submissions where review is
  required

## Onboarding Checklist

For a new pilot user:

1. Confirm role: Admin, Supervisor, Field Worker, Viewer.
2. Confirm work type: OSP, OFC, Quality, or Viewer.
3. Add to QField Cloud project only if needed.
4. Confirm assigned layers.
5. Confirm device/account naming.
6. Test login on one device.
7. Test one harmless capture/update if field role.
8. Record user in the permission matrix.

## Offboarding Checklist

For removed or inactive users:

1. Remove from QField Cloud project.
2. Disable dashboard/API access.
3. Rotate shared credentials if any shared account was used.
4. Confirm no direct database credentials are held.
5. Record removal date and reason.

## Resolved Decisions (2026-07-03)

- Shared vs individual accounts → **shared, verified.** Migration to individual
  accounts is a Stage 2+ decision (QField Cloud seat cost vs audit value).
- OSP/OFC layer differentiation → **deferred; single Field Worker role for the
  pilot** (see matrix rationale above).
- Layer-level permissions in QField Cloud → **not available; enforce via
  packaging + sync `LAYER_MAP` + database.**
- Week 1 supervisor/approver → **Kenneth (`solitontelmec`).**

## Remaining Open Decisions

- Whether to keep the personal QFieldCloud project model or move the pilot to a
  QFieldCloud organization so `editor`/`manager` roles are officially available.
- Whether the field workflow can use `reporter` insert-only access for Week 1
  instead of broad edit access.
- When (not whether) to move field workers to individual QField Cloud accounts,
  and who pays for seats.
- Whether stale projects `Mtn_Audit` and `Mtn_Field` should be archived or
  deleted from QField Cloud.
- Whether a dedicated supervisor account should exist before the dashboard
  (currently supervisor = admin).
