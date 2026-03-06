# FitAI — iOS App Plan

## What the app does (overview)

FitAI is a meal-logging app where users can:

1. **Log meals manually** — Enter what they ate and type in the calories, protein, fat, and carbs for that meal.
2. **Log meals with a photo** — Take a photo of their plate; the app sends the image to an **AI API** (a service on the internet that “looks” at the photo) and gets back an **estimate** of calories and macronutrients (protein, fat, carbs) for that meal. The user can then save that as a log entry.

So every log entry is a **meal** with: calories, protein, fat, and carbs — either entered by hand or filled in by the AI from a photo.

---

## Simple explanations (no coding experience needed)

- **API** — A way for your app to talk to another service (e.g. an AI that analyzes food photos). Your app sends a request (e.g. a photo) and gets back a response (e.g. estimated calories and macros).
- **Backend / BaaS** — The “server side” of the app. **BaaS** = “Backend as a Service”: instead of building your own servers, you use a provider (here, **Supabase**) for database, login, and file storage.
- **Database** — Where your data lives (e.g. each user’s meal logs). We use **PostgreSQL** via Supabase.
- **Auth** — Letting users **sign up**, **sign in**, and **sign out** so each person only sees their own logs.
- **Migration** — A script that changes the database structure (e.g. adding a new table or column) in a repeatable way.

---

## Tech stack

- **App (client):** **Swift** and **SwiftUI** — the language and UI framework for building the iOS app.
- **Backend:** **Supabase** — handles database (PostgreSQL), user accounts (Auth), and optionally file storage (e.g. for photos) and realtime updates.

---

## Development phases (step-by-step)

Build in this order so each phase works before moving on.

---

### Phase 1: Project setup and “hello world”

**Goal:** Get the app running on your Mac/device and connect it to Supabase so you have a solid base.

1. **Create the Xcode project**
   - Open Xcode → Create a new iOS App project.
   - Choose SwiftUI and set the iOS deployment target (e.g. iOS 17).
   - Run the app on the simulator or your device to confirm it launches (a simple “Hello World” screen is fine).

2. **Create a Supabase project**
   - Go to [supabase.com](https://supabase.com), sign up (if needed), and create a new project.
   - Note the **Project URL** and **anon (public) key** — the app will use these to talk to Supabase.

3. **Add Supabase to the app**
   - Add the Supabase Swift client (e.g. `supabase-swift`) via **Swift Package Manager (SPM)** in Xcode.
   - Put the Supabase URL and anon key in a config file (e.g. `.xcconfig` or a plist) so they are not hardcoded in the main code — and **do not commit** secrets to git.

4. **Checkpoint:** App runs and can connect to Supabase (e.g. a simple test that reads something from Supabase or checks connection).

---

### Phase 2: Database and auth

**Goal:** Define where meal data lives and let users sign up / sign in so data is tied to each user.

1. **Design the database**
   - Define tables. At minimum: a **meals** (or **meal_logs**) table with columns such as: user id, date/time, meal name or description, calories, protein, fat, carbs, and optionally “source” (manual vs photo) and photo URL.
   - Document the schema (table and column names) so you can refer back to it.

2. **Set up Row Level Security (RLS)**
   - RLS means: “Users can only read/write their own rows.” Define policies so each user only sees and edits their own meal logs.

3. **Add authentication**
   - Enable at least one sign-in method in Supabase (e.g. Email/Password or Sign in with Apple).
   - In the app: sign up, sign in, sign out, and store/refresh the session so the Supabase client always uses the logged-in user.

4. **Checkpoint:** User can sign up, sign in, sign out; the app uses the logged-in user when talking to the database.

---

### Phase 3: Manual meal logging

**Goal:** Users can add and view meal logs by typing in the numbers (no AI yet).

1. **Meal log data model**
   - In Swift, create a model (e.g. a struct) that matches one row in your meals table: calories, protein, fat, carbs, date, etc.

2. **Screens and navigation**
   - **Main app shell:** After login, show a simple tab or list: e.g. “Today’s meals” and “Add meal.”
   - **Add meal (manual):** A form where the user enters: meal name/description (optional), calories, protein, fat, carbs, and maybe date/time. A “Save” button inserts a row into the Supabase meals table.
   - **List / history:** A list of saved meals (e.g. for today or by date) so users can see what they logged.

3. **Connect to Supabase**
   - Use the Supabase client to insert new meals and to fetch meals for the current user. Show loading and basic error messages (e.g. “Could not save; try again”).

4. **Checkpoint:** User can add a meal manually and see it in the list; data is stored in Supabase and only for that user.

---

### Phase 4: Photo + AI estimation

**Goal:** User can take (or pick) a photo of their plate; the app sends it to an AI API and gets back estimated calories and macros, then the user can save that as a meal log.

1. **Choose an AI/food API**
   - Research and pick an API that accepts an image and returns food analysis (calories, protein, fat, carbs). Examples: nutrition/food recognition APIs that support image input. You’ll need an API key from the provider.

2. **Photo in the app**
   - Add a flow: “Log with photo” → take a photo or pick from the library → show the image in the app.
   - Optionally: upload the image to Supabase Storage and store the URL in the meal row so you have a record of what was analyzed.

3. **Call the AI API**
   - When the user confirms the photo, send the image (or its URL, depending on API) to the AI API with your API key.
   - Parse the response and fill in: calories, protein, fat, carbs (and maybe meal name/description if the API returns it).

4. **Reuse the same “Save” flow**
   - Pre-fill the manual meal form with the AI estimates so the user can edit them, then save using the same “add meal” logic as in Phase 3. That way one code path handles both manual and photo-based logs.

5. **Checkpoint:** User can take/pick a photo, see AI estimates, optionally edit, and save as a meal log; manual logging still works.

---

### Phase 5: Polish and reliability

**Goal:** Make the app feel finished and handle errors and edge cases.

1. **Settings / profile**
   - Simple settings screen: sign out, maybe change password or email (if using email auth), and optionally display name or profile info.

2. **Error handling and feedback**
   - Clear messages when: login fails, save fails, or the AI API fails (e.g. “Photo could not be analyzed; try again or enter manually”).
   - Loading indicators when saving or calling the AI so the user knows something is happening.

3. **Basic validation**
   - Ensure numbers (calories, protein, fat, carbs) are valid before saving; optional: daily or per-meal limits or warnings.

4. **Checkpoint:** App is usable end-to-end with both manual and photo logging, and errors are handled in a user-friendly way.

---

### Phase 6: Testing and release (when you’re ready)

**Goal:** Test the app and prepare for TestFlight / App Store.

1. **Testing**
   - Manually test: sign up, sign in, add manual meals, add meals via photo, sign out, sign back in and see data.
   - Optionally: add unit tests for critical logic (e.g. parsing AI API response, validating numbers).

2. **Release**
   - Document steps: creating an App Store Connect app, uploading a build (e.g. via Xcode or CI), submitting for review. Use TestFlight for beta testers first if you can.

---

## Optional Supabase features (later)

- **Realtime** — If you want live updates (e.g. sync across devices instantly), Supabase Realtime can push changes to the app.
- **Storage** — Use Supabase Storage to store meal photos so they’re tied to the user and the meal log.

---

## Notes / decisions

- **AI API choice:** To be decided based on cost, accuracy, and ease of use (image in, nutrition out).
- **Photo storage:** Decide whether every photo is stored in Supabase or only when the user saves the meal (and whether to keep images for “AI only” flows).
- Add design decisions, trade-offs, and open questions here as you go.
