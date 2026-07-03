-- Private QField ecosystem prototype schema.
-- Target database: PostgreSQL with PostGIS.
-- Default SRID: 4326.

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'platform_role') THEN
    CREATE TYPE platform_role AS ENUM ('admin', 'supervisor', 'field_worker', 'viewer');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'geometry_kind') THEN
    CREATE TYPE geometry_kind AS ENUM ('POINT', 'LINESTRING', 'POLYGON', 'MULTIPOINT', 'MULTILINESTRING', 'MULTIPOLYGON');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'submission_status') THEN
    CREATE TYPE submission_status AS ENUM ('pending', 'approved', 'rejected', 'superseded');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'sync_source') THEN
    CREATE TYPE sync_source AS ENUM ('qfield_cloud', 'manual_import', 'api');
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS organizations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS platform_users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  full_name text NOT NULL,
  email text NOT NULL UNIQUE,
  role platform_role NOT NULL DEFAULT 'field_worker',
  is_active boolean NOT NULL DEFAULT true,
  qfield_username text,
  password_hash text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS field_devices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  assigned_user_id uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  device_label text NOT NULL,
  device_identifier text,
  platform text,
  is_active boolean NOT NULL DEFAULT true,
  last_seen_at timestamptz,
  last_seen_geom geometry(Point, 4326),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, device_label)
);

CREATE TABLE IF NOT EXISTS projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  name text NOT NULL,
  description text,
  qfield_cloud_project text,
  default_srid integer NOT NULL DEFAULT 4326,
  is_active boolean NOT NULL DEFAULT true,
  created_by uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, name)
);

CREATE TABLE IF NOT EXISTS project_memberships (
  project_id uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES platform_users(id) ON DELETE CASCADE,
  role platform_role NOT NULL,
  can_review boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (project_id, user_id)
);

CREATE TABLE IF NOT EXISTS project_layers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  layer_name text NOT NULL,
  display_name text NOT NULL,
  target_table text,
  geometry_type geometry_kind NOT NULL,
  geom_column text NOT NULL DEFAULT 'geom',
  srid integer NOT NULL DEFAULT 4326,
  is_visible boolean NOT NULL DEFAULT true,
  is_collectable boolean NOT NULL DEFAULT true,
  requires_review boolean NOT NULL DEFAULT true,
  qfield_layer_name text,
  style_ref text,
  form_schema jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (project_id, layer_name)
);

CREATE TABLE IF NOT EXISTS layer_permissions (
  layer_id uuid NOT NULL REFERENCES project_layers(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES platform_users(id) ON DELETE CASCADE,
  can_view boolean NOT NULL DEFAULT true,
  can_create boolean NOT NULL DEFAULT false,
  can_update boolean NOT NULL DEFAULT false,
  can_delete boolean NOT NULL DEFAULT false,
  can_download boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (layer_id, user_id)
);

CREATE TABLE IF NOT EXISTS field_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES projects(id) ON DELETE RESTRICT,
  layer_id uuid NOT NULL REFERENCES project_layers(id) ON DELETE RESTRICT,
  submitted_by uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  device_id uuid REFERENCES field_devices(id) ON DELETE SET NULL,
  source sync_source NOT NULL DEFAULT 'qfield_cloud',
  source_delta_id text,
  source_feature_id text,
  source_created_at timestamptz,
  operation text NOT NULL CHECK (operation IN ('create', 'update', 'delete')),
  status submission_status NOT NULL DEFAULT 'pending',
  geom geometry(Geometry, 4326),
  attributes jsonb NOT NULL DEFAULT '{}'::jsonb,
  height_m numeric,
  elevation_m numeric,
  z_source text,
  object_type text,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  reviewed_by uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  review_note text,
  published_at timestamptz,
  CONSTRAINT source_delta_once UNIQUE (source, source_delta_id)
);

CREATE INDEX IF NOT EXISTS field_submissions_geom_gix ON field_submissions USING gist (geom);
CREATE INDEX IF NOT EXISTS field_submissions_project_status_idx ON field_submissions (project_id, status);
CREATE INDEX IF NOT EXISTS field_submissions_layer_status_idx ON field_submissions (layer_id, status);
CREATE INDEX IF NOT EXISTS field_submissions_source_feature_idx ON field_submissions (source_feature_id);

CREATE TABLE IF NOT EXISTS submission_photos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES field_submissions(id) ON DELETE CASCADE,
  uploaded_by uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  storage_uri text NOT NULL,
  original_filename text,
  content_type text,
  taken_at timestamptz,
  camera_geom geometry(Point, 4326),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS submission_photos_submission_idx ON submission_photos (submission_id);
CREATE INDEX IF NOT EXISTS submission_photos_camera_geom_gix ON submission_photos USING gist (camera_geom);

CREATE TABLE IF NOT EXISTS approval_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES field_submissions(id) ON DELETE CASCADE,
  reviewer_id uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  from_status submission_status NOT NULL,
  to_status submission_status NOT NULL,
  note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS device_checkins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  device_id uuid NOT NULL REFERENCES field_devices(id) ON DELETE CASCADE,
  user_id uuid REFERENCES platform_users(id) ON DELETE SET NULL,
  project_id uuid REFERENCES projects(id) ON DELETE SET NULL,
  checkin_at timestamptz NOT NULL DEFAULT now(),
  geom geometry(Point, 4326),
  battery_percent integer CHECK (battery_percent IS NULL OR battery_percent BETWEEN 0 AND 100),
  app_version text,
  sync_status text,
  details jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS device_checkins_geom_gix ON device_checkins USING gist (geom);
CREATE INDEX IF NOT EXISTS device_checkins_device_time_idx ON device_checkins (device_id, checkin_at DESC);

CREATE OR REPLACE VIEW review_queue AS
SELECT
  fs.id,
  p.name AS project_name,
  pl.layer_name,
  pl.display_name,
  u.full_name AS submitted_by,
  fs.operation,
  fs.status,
  fs.submitted_at,
  fs.source_delta_id,
  fs.source_feature_id,
  fs.attributes,
  fs.height_m,
  fs.elevation_m,
  fs.object_type
FROM field_submissions fs
JOIN projects p ON p.id = fs.project_id
JOIN project_layers pl ON pl.id = fs.layer_id
LEFT JOIN platform_users u ON u.id = fs.submitted_by
WHERE fs.status = 'pending';

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS organizations_set_updated_at ON organizations;
CREATE TRIGGER organizations_set_updated_at
BEFORE UPDATE ON organizations
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS platform_users_set_updated_at ON platform_users;
CREATE TRIGGER platform_users_set_updated_at
BEFORE UPDATE ON platform_users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS projects_set_updated_at ON projects;
CREATE TRIGGER projects_set_updated_at
BEFORE UPDATE ON projects
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS project_layers_set_updated_at ON project_layers;
CREATE TRIGGER project_layers_set_updated_at
BEFORE UPDATE ON project_layers
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS layer_permissions_set_updated_at ON layer_permissions;
CREATE TRIGGER layer_permissions_set_updated_at
BEFORE UPDATE ON layer_permissions
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE OR REPLACE FUNCTION record_submission_review()
RETURNS trigger AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status
     AND NEW.status IN ('approved', 'rejected', 'superseded') THEN
    INSERT INTO approval_events (
      submission_id,
      reviewer_id,
      from_status,
      to_status,
      note
    )
    VALUES (
      NEW.id,
      COALESCE(NEW.reviewed_by, OLD.reviewed_by),
      OLD.status,
      NEW.status,
      NEW.review_note
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS field_submissions_record_review ON field_submissions;
CREATE TRIGGER field_submissions_record_review
AFTER UPDATE OF status ON field_submissions
FOR EACH ROW EXECUTE FUNCTION record_submission_review();
