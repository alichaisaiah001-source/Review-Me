# REVIEW ME — MVP starter

A mobile-first PWA starter for a Nigerian skilled-worker discovery and reputation platform.

## Included in this starter

- Premium responsive discovery interface
- Search by skill/name and location (sample data only)
- Sample worker cards and profile modal
- Customer / skilled-worker onboarding entry point (UI preview only)
- PWA web manifest
- Supabase client helper and PostgreSQL schema with Row Level Security policies
- Verified-review data model tied to a unique completed service job

## Important status disclosure

This repository is a **front-end MVP preview plus backend schema starter**. It is not yet a production marketplace. Sample professionals and ratings are demonstration data, account creation is not connected, and no review is actually submitted or verified. Do not represent the sample ratings as real customer feedback.

## Requirements

- Node.js 20+
- npm
- A Supabase project

## Run locally

```bash
npm install
cp .env.example .env.local
# Add your Supabase Project URL and anon key to .env.local
npm run dev
```

Open http://localhost:3000.

The front-end preview can be viewed without Supabase credentials. Supabase is only required when backend features are connected.

## Connect Supabase

1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Copy Project URL and anon/public key into `.env.local`.
4. Enable the desired authentication providers in Supabase Auth.
5. Implement profile creation after sign-up and add server-side authorization.

## Critical trust and safety rules before launch

1. Never accept a review merely because a QR code was scanned.
2. Generate a high-entropy, one-time review token for a service job after the worker marks it completed and the customer confirms completion.
3. Store only a hash of the token; expire it; consume it atomically when a review is submitted.
4. Enforce one review per job with the unique `reviews.job_id` constraint.
5. Validate customer/job/worker matching on the server or in a secure database function. Do not allow public direct inserts into `reviews`.
6. Do not expose Supabase service-role credentials in browser code.
7. Add reporting, moderation, appeal and dispute workflows before opening public reviews.

## Suggested next build sequence

1. Authentication and profile onboarding
2. Worker profile editing and image uploads
3. Work feed backed by Supabase
4. Service request / completion flow
5. Secure one-time QR review links and review submission
6. Search filters backed by PostgreSQL
7. Admin moderation and abuse reporting

## Product decisions still required

- Whether phone number verification (OTP) is mandatory
- Whether workers can choose multiple professions
- Whether customers can review only jobs booked through REVIEW ME, or also externally completed jobs verified with a worker-issued receipt/code
- Whether exact addresses are hidden and only city/area is shown publicly
- Worker verification requirements and review dispute policy

## PWA notes

The starter includes a web manifest, 192px/512px app icons, and a basic service worker for an app-shell offline fallback. Test installation over HTTPS (or localhost). The first release should add a proper offline page and carefully versioned caching for static assets after the live build is deployed.
