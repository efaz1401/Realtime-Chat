# Ping — Supabase 1:1 Chat App

A minimal real-time 1:1 chat app built with React + Vite + Supabase.

---

## Setup (5 steps)

### 1. Create a Supabase project
Go to [supabase.com](https://supabase.com) → New project.

### 2. Run the schema
In your Supabase dashboard → **SQL Editor**, paste and run the contents of `schema.sql`.

This creates:
- `profiles` table (synced from `auth.users` via trigger)
- `messages` table with RLS policies
- Realtime enabled on `messages`

### 3. Add your env vars
```bash
cp .env.example .env.local
```
Open `.env.local` and fill in:
- `VITE_SUPABASE_URL` — from Supabase Dashboard → Project Settings → API → Project URL
- `VITE_SUPABASE_ANON_KEY` — same page → anon public key

### 4. Install and run
```bash
npm install
npm run dev
```

### 5. Test with two accounts
Open two browser tabs (or use incognito), sign up with two different emails, and chat between them.

---

## Project structure

```
src/
  supabase.js     — Supabase client init
  App.jsx         — Auth state + layout shell
  Login.jsx       — Sign up / sign in form
  UserList.jsx    — Sidebar: list of other users
  Chat.jsx        — Message thread with Realtime
  index.css       — All styles
schema.sql        — Run once in Supabase SQL Editor
```

## Notes

- Email confirmation is **off by default** in Supabase for new projects (dev mode). Users can log in immediately after sign-up. To require email confirmation, go to Auth → Providers → Email → toggle "Confirm email".
- The `profiles` trigger fires on every new signup and inserts a row. If you need to add users retroactively, run: `INSERT INTO profiles (id, email) SELECT id, email FROM auth.users;`
- Realtime filters on the client side by conversation pair — no extra Supabase filter needed beyond enabling the publication.
