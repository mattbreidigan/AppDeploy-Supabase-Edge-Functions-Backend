# AppDeploy — Supabase Edge Functions Backend

A production-grade backend for a mobile app live-update platform, built entirely on **Supabase Edge Functions** with Deno and TypeScript. This project demonstrates real-world patterns for building scalable, event-driven APIs on the Supabase stack.

---

## Overview

AppDeploy enables over-the-air (OTA) updates for mobile apps. Developers upload versioned bundles, organize them into deployment channels, and devices automatically pull the correct update at runtime. The backend handles the full lifecycle: upload → bundle management → channel assignment → device resolution → update delivery.

---

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                  Supabase Edge Functions                 │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Public API  │  │  Plugin API  │  │  Private API  │  │
│  │  (REST CRUD)  │  │  (OTA SDK)   │  │  (dashboard)  │  │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │
│         │                 │                  │           │
│  ┌──────▼─────────────────▼──────────────────▼───────┐  │
│  │              Shared Utilities Layer                │  │
│  │  RBAC · Rate Limiting · Auth · Drizzle ORM · S3   │  │
│  └──────────────────────────┬────────────────────────┘  │
│                             │                           │
│  ┌──────────────────────────▼────────────────────────┐  │
│  │              Database Triggers (Webhooks)          │  │
│  │  on_app_create · on_version_create · cron jobs    │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
         │                                    │
  ┌──────▼──────┐                    ┌────────▼───────┐
  │  PostgreSQL  │                    │  S3-Compatible  │
  │  (Supabase)  │                    │    Storage      │
  └─────────────┘                    └────────────────┘
```

Each Supabase Edge Function is a **Hono** application that delegates to route handlers organized under `_backend/`. All functions share a single `deno.json` import map.

---

## Key Features

### OTA Update Engine
- Devices POST their current version info; the engine resolves the correct bundle per channel and version constraints
- Manifest-based delta updates with size pre-computation
- Rate limiting per `app_id` to protect against abusive polling

### Bundle & Channel Management
- Full CRUD for apps, bundles, and deployment channels
- Channel self-assignment control (devices can opt-in or be admin-assigned)
- Semver-aware version resolution

### Organization & RBAC
- Multi-tenant organization model with member invitations (new and existing users)
- Role-based access control enforced at the API layer via `checkPermission()`
- SSO/SAML support with DNS verification and SP metadata generation

### File Uploads
- Resumable uploads via the **TUS protocol** proxied through Supabase Storage
- S3-compatible storage for bundle artifacts with digest verification

### Database Event Triggers
- Postgres webhooks fire Supabase Edge Functions on table mutations
- Handles app creation, version lifecycle, manifest processing, and org events
- Queue consumer for reliable async processing

### Scheduled Jobs (Cron)
- Subscription sync, orphan cleanup, app statistics aggregation, email digests

### Webhooks
- Outbound webhook delivery with retry logic and delivery history

### Billing
- Stripe Checkout and Customer Portal integration
- Usage-based credit tracking with alert notifications

---

## Tech Stack

| Layer | Technology |
|---|---|
| Runtime | Deno |
| Framework | [Hono](https://hono.dev) (lightweight, edge-native) |
| Language | TypeScript |
| ORM | Drizzle ORM |
| Database | PostgreSQL via Supabase |
| Storage | S3-compatible (via `@bradenmacdonald/s3-lite-client`) |
| Auth | Supabase Auth + SSO/SAML |
| Billing | Stripe |
| Validation | ArkType + `@hono/standard-validator` |
| Email | Bento (transactional + marketing) |
| Scheduling | `cron-schedule` |

---

## Project Structure

```
supabase/
├── config.toml                   # Supabase local dev configuration
├── migrations/                   # SQL migrations (single base migration)
├── schemas/                      # Full production schema reference
├── templates/                    # Auth email templates (HTML)
└── functions/
    ├── deno.json                  # Shared import map
    ├── <function-name>/
    │   └── index.ts               # Entry point — mounts the Hono app
    └── _backend/
        ├── public/                # Public REST endpoints (JWT or API key)
        │   ├── app/               # App management (CRUD)
        │   ├── bundle/            # Bundle management
        │   ├── channel/           # Deployment channels
        │   ├── device/            # Device management
        │   ├── organization/      # Org + member management
        │   ├── apikey/            # API key management
        │   ├── build/             # Build system (start, status, logs, upload)
        │   └── webhooks/          # Outbound webhook management
        ├── plugins/               # Plugin (SDK) endpoints — public, no auth
        │   ├── updates.ts         # OTA update resolution
        │   ├── channel_self.ts    # Device channel self-assignment
        │   └── stats.ts           # SDK usage statistics
        ├── private/               # Dashboard/internal endpoints
        │   ├── stripe_checkout.ts
        │   ├── stripe_portal.ts
        │   ├── sso/               # SSO/SAML flow
        │   └── ...
        ├── triggers/              # Database webhook handlers + cron jobs
        │   ├── on_app_create.ts
        │   ├── on_version_create.ts
        │   ├── cron_stat_app.ts
        │   ├── queue_consumer.ts
        │   └── ...
        ├── files/                 # TUS resumable upload proxy + S3 handling
        ├── utils/                 # Shared utilities
        │   ├── hono.ts            # Middleware, error helpers, rate limiting
        │   ├── supabase.ts        # Supabase client factory
        │   ├── pg.ts              # Drizzle + raw pg client
        │   ├── rbac.ts            # Permission checking
        │   ├── update.ts          # Core OTA update logic
        │   ├── stripe.ts          # Stripe helpers
        │   ├── cloudflare.ts      # Hyperdrive, cache purge
        │   └── ...
        └── emails/                # Email template documentation
```

---

## Local Development

### Prerequisites
- [Supabase CLI](https://supabase.com/docs/guides/cli)
- [Deno](https://deno.land/) v1.x

### Setup

```bash
# Start Supabase stack (PostgreSQL, Auth, Storage, Edge Runtime)
supabase start

# Apply migrations
supabase db reset

# Copy and configure environment variables
cp functions/.env.example functions/.env

# Serve all edge functions with hot reload
supabase functions serve
```

### Environment Variables

| Variable | Description |
|---|---|
| `S3_ENDPOINT` | S3-compatible storage endpoint |
| `S3_BUCKET` | Storage bucket name |
| `API_SECRET` | Shared secret for internal trigger-to-function calls |
| `WEBAPP_URL` | Frontend URL (for redirects) |
| `STRIPE_SECRET_KEY` | Stripe API key |
| `STRIPE_WEBHOOK_SECRET` | Stripe webhook signing secret |
| `BENTO_*` | Transactional email service credentials |
| `SB_MANAGEMENT_API_TOKEN` | Supabase Management API token (SSO provisioning) |
| `APP_PREVENT_BACKGROUND_FUNCTIONS` | Set `true` in tests to avoid background task side-effects |

---

## Notable Patterns

**Hono on Deno** — Each edge function exports a Hono app. The entry `index.ts` imports the app and hands it to Deno's `serve()`. This keeps route handlers small, composable, and independently testable.

**Trigger-based event sourcing** — Database changes emit webhooks consumed by edge functions. This decouples side-effects (cache purge, analytics, notifications) from the write path.

**RBAC at the API layer** — `checkPermission(supabase, userId, appId, action)` is called in every mutating handler before any database write, using the organization's role-binding tables.

**Resumable uploads** — The TUS proxy streams large bundle uploads directly to S3-compatible storage without buffering in the edge function, keeping memory usage flat regardless of file size.

**Drizzle ORM + raw `pg`** — Drizzle handles typed queries for application logic. Raw `pg` is used for Cloudflare Hyperdrive connections in geo-distributed read replicas.
