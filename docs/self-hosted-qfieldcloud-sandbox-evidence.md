# Self-Hosted QFieldCloud Sandbox Evidence

Status: Phase 0 complete; Phase 1 core boot mostly complete; sandbox parked.

Date: 2026-07-03

Sandbox root:

`D:\Learning\qfieldcloud-sandbox`

Backend repository:

`D:\Learning\qfieldcloud-sandbox\QFieldCloud`

## Confirmed Environment

| Item | Evidence |
|---|---|
| Docker daemon | reachable after Docker Desktop was started |
| Docker server version | `29.5.3` |
| QFieldCloud backend repo | cloned from `https://github.com/opengisch/QFieldCloud` |
| Official startup path | README says copy `.env.example` to `.env`, run Docker Compose, migrate, collect static, create superuser |
| Compose services rendered | app, nginx, db, rustfs, createbuckets, worker_wrapper, qgis3, qgis4, memcached, smtp4dev, webdav, mkcert, certbot, mirror_transformation_grids |

## Local Sandbox Configuration Changes

Created local `.env` from upstream `.env.example`.

Changed for Windows/local safety:

| Setting | Sandbox value | Reason |
|---|---|---|
| `STORAGES` endpoint URL | `http://host.docker.internal:8009` | upstream note says Windows/Mac should not use `172.17.0.1` |
| `WEB_HTTP_PORT` | `8080` | avoid privileged/default port 80 |
| `WEB_HTTPS_PORT` | `8443` | avoid privileged/default port 443 |
| `SMTP4DEV_SMTP_PORT` | `8025` | avoid local SMTP port 25 |
| `SMTP4DEV_IMAP_PORT` | `8143` | avoid local IMAP port 143 |
| `TMP_DIRECTORY` | `D:/Learning/qfieldcloud-sandbox/tmp` | explicit Windows-accessible sandbox temp path |

Added local Windows compose override:

`D:\Learning\qfieldcloud-sandbox\QFieldCloud\docker-compose.override.windows.yml`

Purpose:

- replace the failing Linux-style named custom CA volume with direct Windows bind mounts for `app` and `worker_wrapper`
- keep the fix isolated from the upstream compose files as much as possible

Line-ending fix:

`D:\Learning\qfieldcloud-sandbox\QFieldCloud\docker-createbuckets\Dockerfile`

Initial symptom:

- `createbuckets.py` failed because the Windows checkout gave the Python file
  a CRLF shebang, causing Linux to read `python3\r`.

Corrected approach after critique:

- reverted the Dockerfile entrypoint patch so the upstream tracked file remains
  content-equivalent
- normalized `docker-createbuckets/createbuckets.py` to LF in the working tree
- added local sandbox repo config `core.autocrlf=false` by editing
  `.git/config`, because `git config` was blocked by stale lock/permission
  behavior in this clone
- hash checks showed both `docker-createbuckets/Dockerfile` and
  `docker-createbuckets/createbuckets.py` match `HEAD` content after the
  correction

Remaining local sandbox artifact:

- `docker-compose.override.windows.yml` remains intentionally untracked as the
  Windows-specific compose override

## Build Evidence

Successful builds:

| Image | Result |
|---|---|
| `qfieldcloud-app` | built successfully |
| `qfieldcloud-worker_wrapper` | built successfully |
| `qfieldcloud-qgis3` | built successfully |
| `qfieldcloud-createbuckets` | rebuilt successfully during boot; future rebuild should use LF-normalized script, not Dockerfile drift |

Not built yet:

| Image | Reason |
|---|---|
| `qfieldcloud-qgis4` | not required for the current QGIS 3/QField pilot; deferred to reduce scope |

## Startup Evidence

Core containers running after Phase 1 boot:

| Service | Status |
|---|---|
| `app` | up on `http://localhost:8011` |
| `db` | up on host port `5433` |
| `rustfs` | up and healthy on ports `8009` and `8010` |
| `worker_wrapper` | up |
| `nginx` | up on ports `8080` and `8443` |
| `smtp4dev` | up on web port `8012`, SMTP `8025`, IMAP `8143` |
| `memcached` | up |
| `webdav` | up on port `8020` |
| `mkcert` | up and generated local cert files |
| `createbuckets` | completed bucket creation |

`createbuckets` log evidence:

```text
Creating bucket for: default
Alias 'default' configured successfully.
Bucket 'default/qfieldcloud-local' created successfully.
Set anonymous permission for 'default/qfieldcloud-local/users' to 'public'
Versioning enabled for bucket 'qfieldcloud-local'
```

## Django Setup Evidence

Commands completed:

```text
python manage.py check
python manage.py migrate
python manage.py collectstatic --noinput
python manage.py createsuperuser --username sandbox_admin --email sandbox_admin@example.local --noinput
```

Results:

| Check | Result |
|---|---|
| Django system check | passed: no issues |
| Migrations | all migrations applied |
| Static files | 512 static files copied and post-processed |
| Local superuser | created successfully |

## Smoke Tests

Direct Django development server:

| URL | Result |
|---|---|
| `http://localhost:8011/api/v1/status/` | returned `database=ok`, `storage=ok` |
| `http://localhost:8011/admin/` | returned HTTP 200 after redirect to login |

Status response:

```json
{
  "database": "ok",
  "storage": "ok",
  "status_page_url": "https://status.qfield.cloud/",
  "incident_message": null,
  "incident_timestamp_utc": null,
  "maintenance_message": null,
  "maintenance_start_timestamp_utc": null,
  "maintenance_end_timestamp_utc": null
}
```

Nginx:

| URL | Result |
|---|---|
| `http://localhost:8080/...` | redirects to HTTPS on `8443` |
| `https://localhost:8443/...` | nginx config valid and cert files exist, but Windows `curl.exe` failed the Schannel handshake in this session |

Interpretation:

- the QFieldCloud app, database, and storage are healthy
- nginx HTTPS still needs browser/manual trust verification
- the TLS/mobile trust issue is not small: QField on Android will also need to
  trust the self-signed/mkcert root CA, or the sandbox needs a real hostname and
  certificate before device package/download tests
- this is not blocking direct sandbox admin access through `http://localhost:8011`

## Local Admin Access

Direct app URL:

`http://localhost:8011/admin/`

Username:

`sandbox_admin`

Password:

temporary local sandbox password communicated in the session; rotate before any shared use.

## Issues Encountered And Fixes

| Issue | Cause | Fix |
|---|---|---|
| Initial full `docker compose up -d --build` timed out | full stack build was too broad and included heavy QGIS images | built app, worker, and QGIS 3 in isolated chunks |
| custom CA named volume failed on Windows | upstream Linux local-volume bind used a Windows path that Docker Desktop could not mount | added Windows compose override using direct bind mounts |
| createbuckets failed with `python3\r` | CRLF shebang from Windows checkout | reverted Dockerfile patch; normalized helper script to LF and added local `core.autocrlf=false` override |
| worker initially logged missing `core_job.triggered_by_id` | worker started before migrations completed | migrations completed; worker restarted and remained up |
| nginx HTTP redirected to HTTPS | expected local reverse-proxy behavior | direct app port used for confirmed smoke test; nginx TLS follow-up remains |

## Parked State

After critique, the sandbox was parked so Week 1 production-risk work can
resume.

Action taken:

```text
docker compose --env-file .env stop
```

Result:

- sandbox containers stopped
- images, volumes, database state, RustFS state, and local source remain for
  later resumption
- no production data was connected

## Current Boundary

Still sandbox only:

- no production PostGIS connection
- no MTN audit live tables
- no hosted QFieldCloud project migration
- no real field users
- no real credentials
- no public exposure

## Next Phase

Do not continue Phase 2 until the Week 1 hosted-pilot gate is back under
control.

When resumed, Phase 2 should create both ownership models:

1. verify admin login in browser
2. rotate the temporary sandbox admin password
3. create one user-owned test project
4. create one organization-owned test project
5. create test users for owner/manager/editor/reporter/reader behavior
6. attempt to assign `editor` under both ownership models
7. document whether the running code matches or contradicts the docs on
   user-owned project roles
8. confirm package jobs route to the built QGIS 3 worker image before uploads
9. create a tiny QGIS/PostGIS test project for Phase 3 upload

Open technical follow-up:

- verify `https://localhost:8443` through a browser or non-Schannel TLS client
- decide whether the test device will trust mkcert root CA or whether the
  sandbox needs a real hostname/certificate
- keep the sandbox Windows compose override as the repeatable Windows setup
  step; avoid tracked upstream Dockerfile drift
