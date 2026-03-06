# Phase 2: Database and auth — step-by-step

Phase 2 does three things: (1) create the **meals** table in Supabase, (2) lock it down so each user only sees their own data (RLS), and (3) add **sign up / sign in / sign out** so the app knows who is using it.

Do the steps in order. By the end, you’ll have a meals table and the app will show a login screen when the user isn’t signed in.

---

## Part A: Database (Supabase dashboard)

### Step 1: Create the meals table and RLS

1. Open your **Supabase** project in the browser and sign in.
2. In the left sidebar, click **SQL Editor**.
3. Click **New query**.
4. Copy the entire SQL block below and paste it into the editor, then click **Run** (or press ⌘↵).

```sql
-- FitAI Phase 2: meals table and Row Level Security
-- Each row is one meal log; user_id ties it to the signed-in user.

create table if not exists public.meals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  logged_at timestamptz not null default now(),
  name text,
  calories int not null default 0,
  protein decimal(10,2) not null default 0,
  fat decimal(10,2) not null default 0,
  carbs decimal(10,2) not null default 0,
  source text default 'manual',
  photo_url text
);

-- Index so "my meals" queries are fast
create index if not exists meals_user_id_idx on public.meals (user_id);
create index if not exists meals_logged_at_idx on public.meals (logged_at desc);

-- Row Level Security: users only see and change their own rows
alter table public.meals enable row level security;

drop policy if exists "Users can read own meals" on public.meals;
create policy "Users can read own meals" on public.meals
  for select to authenticated using (auth.uid() = user_id);

drop policy if exists "Users can insert own meals" on public.meals;
create policy "Users can insert own meals" on public.meals
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "Users can update own meals" on public.meals;
create policy "Users can update own meals" on public.meals
  for update to authenticated using (auth.uid() = user_id);

drop policy if exists "Users can delete own meals" on public.meals;
create policy "Users can delete own meals" on public.meals
  for delete to authenticated using (auth.uid() = user_id);
```

5. You should see “Success” (or no errors). The **meals** table now exists and RLS is on.

**What this does (simple version):**
- **meals** table: one row per meal log, with `user_id`, date/time, name, calories, protein, fat, carbs, and optional `source` (manual vs photo) and `photo_url`.
- **RLS**: Supabase will only return or change rows where `user_id` equals the signed-in user. So each user only sees their own meals.

---

### Step 2: Document the schema (for later)

You now have this schema. You can refer back to it when building Phase 3 (manual meal logging).

| Table   | Column     | Type        | Notes                                  |
|--------|------------|-------------|----------------------------------------|
| meals  | id         | uuid        | Primary key, auto-generated            |
| meals  | user_id    | uuid        | Who logged this meal (auth.users.id)   |
| meals  | logged_at  | timestamptz | When the meal was logged (default now) |
| meals  | name       | text        | Optional meal name/description         |
| meals  | calories   | int         | Calories                                |
| meals  | protein    | decimal     | Protein (g)                            |
| meals  | fat        | decimal    | Fat (g)                                 |
| meals  | carbs      | decimal    | Carbs (g)                               |
| meals  | source     | text        | e.g. 'manual' or 'photo'                |
| meals  | photo_url  | text        | Optional Supabase Storage URL          |

---

## Part B: Authentication (Supabase dashboard)

### Step 3: Turn on Email/Password sign-in in Supabase

1. In the Supabase left sidebar, click **Authentication** (person icon).
2. Click **Providers**.
3. Find **Email** and make sure it is **enabled** (toggle on).
4. **Turn off “Confirm email” for now:** Under **Email**, disable **“Confirm email”**. Otherwise Supabase sends a confirmation link that points to **localhost** by default, so when you tap it in your email you get “This site cannot be reached.” With confirmation off, new users can sign in right after signing up. You can turn it back on later when you set up a proper redirect URL for the app.
5. Click **Save** if you changed anything.

You now allow users to sign up and sign in with **email + password**.

---

## Part C: App (Xcode)

The next steps add login/sign-up/sign-out to the app and make the app use the signed-in user when talking to Supabase. You’ll add new Swift files and change the app so it shows a login screen when no one is signed in, and the main screen (with “Supabase: Connected” or later the meal list) when someone is signed in.

### Step 4: Add the auth and app-shell files to the project

Three new Swift files were added next to your existing app code: **AuthViewModel.swift**, **LoginView.swift**, and **MainAppView.swift**. Add them in Xcode:

1. In the Project Navigator, right-click the **FitAI** group (the one that contains `ContentView.swift` and `FitAIApp.swift`).
2. Choose **Add Files to "FitAI"…**.
3. In the file picker, go to the folder that contains `ContentView.swift` and select:
   - `AuthViewModel.swift`
   - `LoginView.swift`
   - `MainAppView.swift`  
   (Hold ⌘ to select more than one.)
4. Leave **Copy items if needed** unchecked. Click **Add**.
5. Ensure the **FitAI** target is checked for all three files.

### Step 5: Update the app entry point (FitAIApp.swift)

1. Open **FitAIApp.swift** in Xcode.
2. Replace its **entire** contents with the code below. This makes the app show the login screen when no one is signed in, and the main screen when someone is signed in.

```swift
//
//  FitAIApp.swift
//  FitAI
//

import SwiftUI

@main
struct FitAIApp: App {
    @State private var auth = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isSignedIn {
                    MainAppView(auth: auth)
                } else {
                    LoginView(auth: auth)
                }
            }
            .task {
                await auth.refreshSession()
            }
        }
    }
}
```

After this, when you run the app:
- If **no one is signed in** → you see the login/sign-up screen.
- If **someone is signed in** → you see the main content (for now, the Supabase connection status and a Sign out button).

### Step 6: Test the checkpoint

1. Run the app (⌘R).
2. You should see a **Sign in / Sign up** screen. Create an account (email + password) and tap Sign up.
3. After sign-up you should see the main screen (e.g. “Supabase: Connected” and a Sign out button).
4. Tap **Sign out**; you should return to the login screen.
5. Sign in again with the same email and password; you should see the main screen again.

**Checkpoint:** User can sign up, sign in, and sign out; the app uses the signed-in user when talking to the database (Phase 3 will use this to load and save meals).

---

## If something goes wrong

- **Confirmation email link goes to localhost / “This site cannot be reached”** — Supabase’s default confirmation link uses localhost, which doesn’t work when you open the email. **Fix:** In Supabase go to **Authentication** → **Providers** → **Email** and turn **off** “Confirm email.” Then new users can sign in right after signing up without clicking a link. You can re-enable it later when you configure a proper redirect URL.

- **Sign-up or sign-in feels slow / unclear if the app is doing anything** — The login screen now shows a clear “Signing up…” or “Signing in…” overlay with a spinner while the request is in progress. The simulator can be slower than a real device; if it’s very slow, try closing other apps or using a smaller simulator (e.g. iPhone 15).

- **“Invalid login credentials”** — Wrong email or password, or the user doesn’t exist yet (use Sign up first).
- **“Email not confirmed”** — You have “Confirm email” on but the link didn’t work. Turn off “Confirm email” in Supabase (see above) and sign up again, or use a different email to test.
- **App stays on “Checking…”** — The app might be waiting on auth. Make sure `SupabaseClient.shared` is created with the normal init (no custom `accessToken`) so `client.auth` works. The Phase 2 code uses the same client as Phase 1; only the connection test uses a direct HTTP request.
- **RLS errors when loading meals later** — Ensure the SQL in Step 1 ran without errors and that the policies exist (Table Editor → meals → view RLS policies).

---

## What’s next

After Phase 2 is done, **Phase 3** will add the “Add meal” form and the list of meals, using the same **meals** table and the signed-in user.
