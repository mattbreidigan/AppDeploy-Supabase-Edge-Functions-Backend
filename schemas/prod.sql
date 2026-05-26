


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE SCHEMA IF NOT EXISTS "app_private";


ALTER SCHEMA "app_private" OWNER TO "postgres";


CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "pg_catalog";






CREATE EXTENSION IF NOT EXISTS "pg_net" WITH SCHEMA "extensions";








ALTER SCHEMA "public" OWNER TO "postgres";


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "http" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "hypopg" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "index_advisor" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "moddatetime" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pg_tle";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgmq";






CREATE EXTENSION IF NOT EXISTS "plpgsql_check" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE TYPE "public"."action_type" AS ENUM (
    'mau',
    'storage',
    'bandwidth',
    'build_time'
);


ALTER TYPE "public"."action_type" OWNER TO "postgres";


CREATE TYPE "public"."credit_metric_type" AS ENUM (
    'mau',
    'bandwidth',
    'storage',
    'build_time'
);


ALTER TYPE "public"."credit_metric_type" OWNER TO "postgres";


CREATE TYPE "public"."credit_transaction_type" AS ENUM (
    'grant',
    'purchase',
    'manual_grant',
    'deduction',
    'expiry',
    'refund'
);


ALTER TYPE "public"."credit_transaction_type" OWNER TO "postgres";


CREATE TYPE "public"."cron_task_type" AS ENUM (
    'function',
    'queue',
    'function_queue'
);


ALTER TYPE "public"."cron_task_type" OWNER TO "postgres";


CREATE TYPE "public"."disable_update" AS ENUM (
    'major',
    'minor',
    'patch',
    'version_number',
    'none'
);


ALTER TYPE "public"."disable_update" OWNER TO "postgres";


CREATE TYPE "public"."key_mode" AS ENUM (
    'read',
    'write',
    'all',
    'upload'
);


ALTER TYPE "public"."key_mode" OWNER TO "postgres";


CREATE TYPE "public"."manifest_entry" AS (
	"file_name" character varying,
	"s3_path" character varying,
	"file_hash" character varying
);


ALTER TYPE "public"."manifest_entry" OWNER TO "postgres";


CREATE TYPE "public"."message_update" AS (
	"msg_id" bigint,
	"cf_id" character varying,
	"queue" character varying
);


ALTER TYPE "public"."message_update" OWNER TO "postgres";


CREATE TYPE "public"."orgs_table" AS (
	"id" "uuid",
	"created_by" "uuid",
	"created_at" timestamp with time zone,
	"updated_at" timestamp with time zone,
	"logo" "text",
	"name" "text"
);


ALTER TYPE "public"."orgs_table" OWNER TO "postgres";


CREATE TYPE "public"."owned_orgs" AS (
	"id" "uuid",
	"created_by" "uuid",
	"logo" "text",
	"name" "text",
	"role" character varying
);


ALTER TYPE "public"."owned_orgs" OWNER TO "postgres";


CREATE TYPE "public"."platform_os" AS ENUM (
    'ios',
    'android',
    'electron'
);


ALTER TYPE "public"."platform_os" OWNER TO "postgres";

