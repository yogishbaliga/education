# /music1 Supabase setup

This is an isolated test copy. The existing /music app is not changed.
The test app stores its own browser draft under a separate local-storage key.

## 1. Create a Supabase project

Create a project at https://supabase.com/dashboard. The free tier is sufficient
for an initial test.

In Project Settings -> API (or the project's API keys page), copy:
- Project URL
- Publishable key (preferred), or legacy anon/public key

Do not use a secret key, service-role key, or any key described as server-only.

## 2. Create the score table and access rules

Open SQL Editor -> New query, paste the contents of
supabase/music_scores.sql from this repository, and run it.

The table uses Row Level Security. Every read/write policy checks that
user_id = auth.uid(), so a signed-in user can access only their own rows.

## 3. Configure Google sign-in in Supabase

In Authentication -> Sign In / Providers -> Google, enable Google and enter
the OAuth Client ID and Client Secret from Google Cloud.

In Google Cloud, create an OAuth client of type Web application:
- Add your deployed site origin to Authorized JavaScript origins.
- Add the callback URL shown on the Supabase Google provider page to
  Authorized redirect URIs. This is the Supabase callback URL, not /music1/.

In Supabase Authentication -> URL Configuration:
- Set the Site URL to your deployed site origin.
- Add the full /music1/ URL to the Redirect URLs allow list.
- For local testing, also add the exact local /music1/ URL you use.

## 4. Add the public project settings to the test page

Edit the two constants near the top of the main script in
public/music1/index.html:

    const SUPABASE_URL = 'https://YOUR_PROJECT_REF.supabase.co';
    const SUPABASE_ANON_KEY = 'YOUR_PUBLISHABLE_OR_ANON_KEY';

These values are intended to be used in browser code. Never paste a Supabase
secret/service-role key here or commit one to GitHub.

## 5. Test

Open /music1/ (not /music/):
1. Choose Sign in with Google.
2. Confirm the signed-in email appears.
3. Create a score and choose Save to cloud.
4. Use Open cloud score to load it again.
5. Sign out, then sign in with a different Google account. That account should
   see an empty library and must not be able to read the first account's rows.

The local Save score file export and Import saved file remain available.
The /music1/ test app has a separate local draft key, so it won't overwrite
the existing /music/ browser draft.

## Current test scope

- Google OAuth sign-in/sign-out
- Per-user cloud score insert and list/open
- Row-level ownership enforced by Supabase RLS
- Existing JSON file export/import retained

Apple sign-in and cloud rename/update/delete controls are not included in this
first test pass.
