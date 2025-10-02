-- Supabase / PostgreSQL core tables for JobPostingSystem
-- Run this in Supabase SQL editor or via psql against your database.
-- This file creates extensions, enums, tables and indexes in dependency order.

-- 1) Extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2) Enum types
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'job_type') THEN
    CREATE TYPE job_type AS ENUM ('Full-Time','Part-Time','Contract','Internship','Remote','Temporary');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
    CREATE TYPE user_role AS ENUM ('seeker','employer','recruiter','admin');
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'application_status') THEN
    CREATE TYPE application_status AS ENUM ('submitted','reviewing','invited','rejected','hired');
  END IF;
END$$;

-- 3) Core tables (order matters because of foreign keys)

-- Companies: organizations posting jobs
CREATE TABLE IF NOT EXISTS companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE,
  website text,
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz
);

-- Users
CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  first_name text,
  last_name text,
  email text NOT NULL UNIQUE,
  password_hash text, -- store hashed password if responsible for auth
  role user_role NOT NULL DEFAULT 'seeker',
  phone text,
  company_id uuid REFERENCES companies(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz
);

-- Jobs
CREATE TABLE IF NOT EXISTS jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid REFERENCES companies(id) ON DELETE CASCADE,
  posted_by uuid REFERENCES users(id) ON DELETE SET NULL,
  title text NOT NULL,
  slug text UNIQUE,
  description text,
  location text,
  type job_type DEFAULT 'Full-Time',
  is_remote boolean DEFAULT false,
  salary_range text,
  requirements text,
  perks text,
  closing_date date,
  is_active boolean DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz
);

-- Applications: a user applies to a job
CREATE TABLE IF NOT EXISTS applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id uuid REFERENCES jobs(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  cover_letter text,
  status application_status DEFAULT 'submitted',
  applied_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz
);

-- Assessments: optional tests given to an applicant (linked to application)
CREATE TABLE IF NOT EXISTS assessments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  title text NOT NULL,
  instructions text,
  assigned_at timestamptz DEFAULT now(),
  due_at timestamptz,
  submitted_at timestamptz,
  score numeric,
  result jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz
);

-- Files: resumes, identifiers, attachments. Can be linked to applications or users.
CREATE TABLE IF NOT EXISTS files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  application_id uuid REFERENCES applications(id) ON DELETE CASCADE,
  storage_key text, -- path/key in Supabase Storage
  url text, -- cached public URL (if public)
  file_name text,
  content_type text,
  size bigint,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Audit logs (optional)
CREATE TABLE IF NOT EXISTS audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  object_type text,
  object_id uuid,
  meta jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 4) Indexes and helpful views
-- Full text search vector for jobs (title + description)
ALTER TABLE jobs
  ADD COLUMN IF NOT EXISTS tsv tsvector;

CREATE INDEX IF NOT EXISTS idx_jobs_tsv ON jobs USING GIN(tsv);

-- Trigger to keep tsv up-to-date
CREATE FUNCTION IF NOT EXISTS jobs_tsv_trigger() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.tsv := to_tsvector('english', coalesce(NEW.title,'') || ' ' || coalesce(NEW.description,''));
  RETURN NEW;
END$$;

DROP TRIGGER IF EXISTS trg_jobs_tsv ON jobs;
CREATE TRIGGER trg_jobs_tsv BEFORE INSERT OR UPDATE ON jobs FOR EACH ROW EXECUTE PROCEDURE jobs_tsv_trigger();

-- Indexes for common lookups
CREATE INDEX IF NOT EXISTS idx_jobs_company_id ON jobs(company_id);
CREATE INDEX IF NOT EXISTS idx_jobs_type ON jobs(type);
CREATE INDEX IF NOT EXISTS idx_jobs_location ON jobs(location);
CREATE INDEX IF NOT EXISTS idx_applications_job_id ON applications(job_id);
CREATE INDEX IF NOT EXISTS idx_applications_user_id ON applications(user_id);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

-- 5) Sample data (optional) - uncomment if you want seed data
-- INSERT INTO companies (name, slug, website, description) VALUES
-- ('TechVerse Ltd','techverse','https://techverse.example','Connecting African tech talent');

-- INSERT INTO users (first_name,last_name,email,role) VALUES
-- ('Test','User','test@example.com','seeker');

-- 6) Notes
-- - This script uses gen_random_uuid() provided by pgcrypto. If you prefer uuid_generate_v4(), create the uuid-ossp extension instead.
-- - Customize enum values and constraints to match your front-end validation.
-- - To run locally with psql:
--     psql -h <host> -U <user> -d <db> -f supabase_core_tables.sql
-- - To run in Supabase: open the SQL editor and paste/run this file.

-- End of file
