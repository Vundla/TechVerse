
/* ---------- 1) Extensions ---------- */
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pg_trgm; -- optional, helpful for fuzzy search

/* ---------- 2) Enums ---------- */
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'job_type') THEN
    CREATE TYPE job_type AS ENUM ('Full-Time','Part-Time','Contract','Internship','Remote','Freelance','Temporary');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'application_status') THEN
    -- TechVerse / JobPostingSystem - Supabase SQL (first half)
    -- This file contains the first half of the idempotent schema: extensions, enums,
    -- basic lookup tables and core entities up through assessments. I'll provide
    -- the second half (applications, files, submissions, indexes/triggers/views/helper fn,
    -- app_role and seeds) when you ask.

    /* ---------- 1) Extensions ---------- */
    CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS pg_trgm; -- optional, helpful for fuzzy search

    /* ---------- 2) Enums ---------- */
    DO $$
    BEGIN
      IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'job_type') THEN
        CREATE TYPE job_type AS ENUM ('Full-Time','Part-Time','Contract','Internship','Remote','Freelance','Temporary');
      END IF;
      IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'application_status') THEN
        CREATE TYPE application_status AS ENUM ('applied','screening','assessment','interview','offered','rejected','hired');
      END IF;
      IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'assessment_status') THEN
        CREATE TYPE assessment_status AS ENUM ('assigned','in_progress','submitted','graded');
      END IF;
    END$$;

    /* ---------- 3) Lookup tables ---------- */
    -- roles (lookup)
    CREATE TABLE IF NOT EXISTS roles (
      id serial PRIMARY KEY,
      name text NOT NULL UNIQUE,
      description text
    );

    /* ---------- 4) Core user/company/org/job tables ---------- */
    -- users
    CREATE TABLE IF NOT EXISTS users (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      jmail text UNIQUE,
      first_name text NOT NULL,
      last_name text NOT NULL,
      email text UNIQUE,
      role text NOT NULL DEFAULT 'seeker',
      phone text,
      password_hash text,
      profile_url text,
      metadata jsonb,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz
    );
    CREATE UNIQUE INDEX IF NOT EXISTS idx_users_jmail ON users (jmail);
    CREATE INDEX IF NOT EXISTS idx_users_email ON users (email);

    -- companies
    CREATE TABLE IF NOT EXISTS companies (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      name text NOT NULL UNIQUE,
      slug text UNIQUE,
      website text,
      contact_email text,
      logo_url text,
      description text,
      created_by uuid REFERENCES users(id) ON DELETE SET NULL,
      metadata jsonb,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz
    );

    -- organizations
    CREATE TABLE IF NOT EXISTS organizations (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      name text NOT NULL UNIQUE,
      slug text UNIQUE,
      website text,
      metadata jsonb,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz
    );

    -- jobs
    CREATE TABLE IF NOT EXISTS jobs (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      company_id uuid REFERENCES companies(id) ON DELETE SET NULL,
      org_id uuid REFERENCES organizations(id) ON DELETE SET NULL,
      posted_by uuid REFERENCES users(id) ON DELETE SET NULL,
      title text NOT NULL,
      slug text UNIQUE,
      type job_type DEFAULT 'Full-Time',
      location text,
      is_remote boolean DEFAULT false,
      experience_level text,
      salary_from numeric,
      salary_to numeric,
      salary_currency text DEFAULT 'USD',
      description text,
      responsibilities text,
      requirements text,
      qualifications text[],
      perks text,
      is_active boolean DEFAULT true,
      closing_date date,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz,
      tsv tsvector
    );
    CREATE INDEX IF NOT EXISTS idx_jobs_company ON jobs(company_id);
    CREATE INDEX IF NOT EXISTS idx_jobs_type ON jobs(type);
    CREATE INDEX IF NOT EXISTS idx_jobs_location ON jobs(location);

    -- job_requirements
    CREATE TABLE IF NOT EXISTS job_requirements (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
      requirement_text text NOT NULL,
      min_years integer,
      is_preferred boolean DEFAULT false
    );

    -- tags and job_tags
    CREATE TABLE IF NOT EXISTS tags (
      id serial PRIMARY KEY,
      name text NOT NULL UNIQUE
    );
    CREATE TABLE IF NOT EXISTS job_tags (
      job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
      tag_id integer REFERENCES tags(id) ON DELETE CASCADE,
      PRIMARY KEY (job_id, tag_id)
    );

    -- assessments
    CREATE TABLE IF NOT EXISTS assessments (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
      title text NOT NULL,
      description text,
      file_url text,
      status assessment_status DEFAULT 'assigned',
      assigned_at timestamptz,
      due_at timestamptz,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz
    );

    -- end of first half
    -- NOTE: I will provide the second half (applications, files, submissions,
    -- indexes/triggers/views/helper functions/app_role/seeds) when you request it.

-- tags & job_tags
CREATE TABLE IF NOT EXISTS tags (
  id serial PRIMARY KEY,
  name text NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS job_tags (
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  tag_id integer REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (job_id, tag_id)
);

-- applications (depends on jobs, users, assessments)
CREATE TABLE IF NOT EXISTS applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  resume_url text,
  id_doc_url text,
  certifications_url text[],
  portfolio_url text,
  github_url text,
  cover_letter text,
  status application_status DEFAULT 'applied',
  applied_at timestamptz NOT NULL DEFAULT now(),
  assessment_assigned_id uuid REFERENCES assessments(id) ON DELETE SET NULL,
  assessment_downloaded_at timestamptz,
  assessment_due_date timestamptz,
  assessment_submitted_at timestamptz,
  score numeric,
  notes text
);

-- files
CREATE TABLE IF NOT EXISTS files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  file_type text,
  url text NOT NULL,
  filename text,
  uploaded_at timestamptz NOT NULL DEFAULT now()
);

-- assessment_submissions
CREATE TABLE IF NOT EXISTS assessment_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_id uuid REFERENCES assessments(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  file_url text,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  score numeric,
  feedback text
);

-- audit logs
CREATE TABLE IF NOT EXISTS audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 4) Indexes and full-text
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_jobs_company ON jobs(company_id);
CREATE INDEX IF NOT EXISTS idx_jobs_type ON jobs(type);
CREATE INDEX IF NOT EXISTS idx_applications_user ON applications(user_id);
CREATE INDEX IF NOT EXISTS idx_jobs_tsv ON jobs USING GIN(tsv);

CREATE FUNCTION IF NOT EXISTS jobs_tsv_trigger() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.tsv := to_tsvector('english', coalesce(NEW.title,'') || ' ' || coalesce(NEW.company_name,'') || ' ' || coalesce(NEW.description,''));
  RETURN NEW;
END$$;

DROP TRIGGER IF EXISTS trg_jobs_tsv ON jobs;
CREATE TRIGGER trg_jobs_tsv BEFORE INSERT OR UPDATE ON jobs FOR EACH ROW EXECUTE PROCEDURE jobs_tsv_trigger();

-- 5) Views
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_job_counts AS
SELECT c.id AS company_id, c.name AS company_name, COUNT(j.*) AS job_count
FROM companies c
LEFT JOIN jobs j ON j.company_id = c.id AND j.is_active = true
GROUP BY c.id, c.name;

CREATE OR REPLACE VIEW v_jobs_search AS
SELECT j.id,
       j.title,
       j.company_name,
       j.type,
       j.location,
       j.experience_level,
       j.closing_date,
       substring(j.description from 1 for 300) as excerpt,
       j.is_active,
       j.created_at
FROM jobs j WHERE j.is_active = true;

-- 6) Sample data (safe, idempotent)
INSERT INTO users (id, first_name, last_name, email, role)
SELECT gen_random_uuid(), 'Admin', 'User', 'admin@local', 'admin'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'admin@local');

INSERT INTO companies (id, name, website, contact_email)
SELECT gen_random_uuid(), 'TechVerse Ltd', 'https://techverse.example', 'hr@techverse.example'
WHERE NOT EXISTS (SELECT 1 FROM companies WHERE name = 'TechVerse Ltd');

-- sample job
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM jobs WHERE title = 'Software Developer' AND company_name = 'TechVerse Ltd') THEN
    INSERT INTO jobs (id, title, company_name, type, location, description, created_at, is_active)
    VALUES (gen_random_uuid(), 'Software Developer', 'TechVerse Ltd', 'Full-Time', 'Remote', 'Build modern web applications', now(), true);
  END IF;
END$$;

-- End of schema
-- Supabase/Postgres schema for TechVerse
-- Users
-- Supabase/Postgres schema for TechVerse
-- Enable extension for UUID generation
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Roles (optional table for easier role management)
CREATE TABLE IF NOT EXISTS roles (
  id serial PRIMARY KEY,
  name text NOT NULL UNIQUE
);

INSERT INTO roles (name) SELECT v FROM (VALUES
  ('seeker'), ('employer'), ('recruiter'), ('admin')
) AS t(v)
ON CONFLICT (name) DO NOTHING;

-- Job types enum
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'job_type') THEN
    CREATE TYPE job_type AS ENUM ('Full-Time','Part-Time','Contract','Remote','Internship','Freelance');
  END IF;
END$$;

-- Application status enum
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'application_status') THEN
    CREATE TYPE application_status AS ENUM ('applied','screening','assessment','interview','offered','rejected','hired');
  END IF;
END$$;

-- Users table (jobseekers, employers, recruiters, admins)
CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  first_name text NOT NULL,
  last_name text NOT NULL,
  email text NOT NULL UNIQUE,
  role text NOT NULL,
  phone text,
  password_hash text,
  profile_url text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Companies table (employers)
CREATE TABLE IF NOT EXISTS companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  website text,
  contact_email text,
  logo_url text,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Jobs table
CREATE TABLE IF NOT EXISTS jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  company_id uuid REFERENCES companies(id) ON DELETE SET NULL,
  company_name text,
  type job_type,
  location text,
  is_remote boolean DEFAULT false,
  experience_level text,
  salary_from numeric,
  salary_to numeric,
  description text,
  requirements text,
  qualifications text[],
  certifications text[],
  requires_portfolio boolean DEFAULT false,
  closing_date date,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  is_active boolean DEFAULT true,
  tsv tsvector
);

-- Job requirements as separate rows (optional detailed requirements)
CREATE TABLE IF NOT EXISTS job_requirements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  requirement_text text NOT NULL,
  min_years integer,
  is_preferred boolean DEFAULT false
);

-- Tags table and join table
CREATE TABLE IF NOT EXISTS tags (
  id serial PRIMARY KEY,
  name text NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS job_tags (
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  tag_id integer REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (job_id, tag_id)
);

-- Applications table (job applications)
CREATE TABLE IF NOT EXISTS applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  resume_url text,
  id_doc_url text,
  certifications_url text[],
  portfolio_url text,
  github_url text,
  cover_letter text,
  status application_status DEFAULT 'applied',
  applied_at timestamptz NOT NULL DEFAULT now(),
  assessment_assigned_id uuid REFERENCES assessments(id) ON DELETE SET NULL,
  assessment_downloaded_at timestamptz,
  assessment_due_date timestamptz,
  assessment_submitted_at timestamptz,
  score numeric,
  notes text
);

-- Files table for generic file metadata (resumes, IDs, certificates)
CREATE TABLE IF NOT EXISTS files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  file_type text,
  url text NOT NULL,
  filename text,
  uploaded_at timestamptz NOT NULL DEFAULT now()
);

-- Assessments table (downloadable assessments tied to fields)
CREATE TABLE IF NOT EXISTS assessments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  job_field text,
  title text NOT NULL,
  description text,
  file_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  valid_for_days integer DEFAULT 3
);

-- Assessment submissions
CREATE TABLE IF NOT EXISTS assessment_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_id uuid REFERENCES assessments(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  file_url text,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  score numeric,
  feedback text
);

-- Audit / activity log (optional)
CREATE TABLE IF NOT EXISTS audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Indexes to speed up queries
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_jobs_company ON jobs(company_id);
CREATE INDEX IF NOT EXISTS idx_jobs_type ON jobs(type);
CREATE INDEX IF NOT EXISTS idx_applications_user ON applications(user_id);

-- Full-text search: create tsvector and trigger to update it when title/description/company_name change
CREATE INDEX IF NOT EXISTS idx_jobs_tsv ON jobs USING GIN(tsv);

CREATE FUNCTION jobs_tsv_trigger() RETURNS trigger AS $$
BEGIN
  NEW.tsv :=
    setweight(to_tsvector('english', coalesce(NEW.title, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(NEW.company_name, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(NEW.description, '')), 'C');
  RETURN NEW;
END
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tsvectorupdate ON jobs;
CREATE TRIGGER tsvectorupdate BEFORE INSERT OR UPDATE
  ON jobs FOR EACH ROW EXECUTE FUNCTION jobs_tsv_trigger();

-- Optional materialized view to show quick job counts per company
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_job_counts AS
SELECT c.id AS company_id, c.name AS company_name, COUNT(j.*) AS job_count
FROM companies c
LEFT JOIN jobs j ON j.company_id = c.id AND j.is_active = true
GROUP BY c.id, c.name;

-- Convenience view for job search (title + excerpt)
CREATE OR REPLACE VIEW v_jobs_search AS
SELECT j.id,
       j.title,
       j.company_name,
       j.type,
       j.location,
       j.experience_level,
       j.closing_date,
       substring(j.description from 1 for 300) as excerpt,
       j.is_active,
       j.created_at
FROM jobs j WHERE j.is_active = true;

-- Add sample admin user (optional)
INSERT INTO users (id, first_name, last_name, email, role, password_hash)
SELECT gen_random_uuid(), 'Admin', 'User', 'admin@local', 'admin', NULL
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'admin@local');

-- End of schema

-- ---------------------------------------------------------------------------
-- Add `jmail` for universal login and helper function
-- `jmail` is an alternate identifier (username-style) that can be used to login
-- ---------------------------------------------------------------------------

-- Add jmail column if it doesn't exist
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'users' AND column_name = 'jmail'
  ) THEN
    ALTER TABLE users ADD COLUMN jmail text;
    CREATE UNIQUE INDEX IF NOT EXISTS idx_users_jmail ON users (jmail);
  END IF;
END$$;

-- Helper: find user by jmail or email (returns first match)
CREATE OR REPLACE FUNCTION public.find_user_by_jmail_or_email(identifier text)
RETURNS SETOF users
LANGUAGE sql STABLE AS $$
  SELECT * FROM users WHERE email = identifier OR jmail = identifier LIMIT 1;
$$;

-- ---------------------------------------------------------------------------
-- Create application role and grant global privileges (use with care)
-- This creates a role `app_role` and grants it rights on existing and future objects
-- ---------------------------------------------------------------------------

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_role') THEN
    CREATE ROLE app_role NOINHERIT;
  END IF;
END$$;

-- Grant schema usage
GRANT USAGE ON SCHEMA public TO app_role;

-- Grant privileges on all current tables and sequences in public schema
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO app_role;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO app_role;

-- Ensure future objects in public schema also grant these privileges to app_role
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO app_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT EXECUTE ON FUNCTIONS TO app_role;

-- Optional: add the role to a user for quick testing (uncomment and adapt)
-- GRANT app_role TO some_postgres_role;

