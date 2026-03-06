# Phase 1: Step-by-step setup

Follow these steps in order. By the end, you’ll have the FitAI app running and talking to Supabase.

---

## Step 1: Create the Xcode project

1. Open **Xcode** (install from the Mac App Store if you don’t have it).
2. Choose **File → New → Project** (or click “Create a new Xcode project” on the welcome screen).
3. Select **iOS** at the top, then the **App** template. Click **Next**.
4. Fill in:
   - **Product Name:** `FitAI`
   - **Team:** your Apple ID team (or “None” for now).
   - **Organization Identifier:** e.g. `com.yourname` (use something unique).
   - **Interface:** **SwiftUI**
   - **Language:** **Swift**
   - Leave **Storage** and **Include Tests** as you like. Click **Next**.
5. **Save the project inside your FitAI folder** (the same folder that contains `Plan.MD` and `Supabase.xcconfig.example`). So the path should be something like: `…/FitAI/` and Xcode will create `FitAI.xcodeproj` and a `FitAI` folder with the app code. Click **Create**.
6. In the left sidebar (Project Navigator), select the blue **FitAI** project. Under **TARGETS → FitAI**, set **Minimum Deployments** to **iOS 17.0** (or whatever your plan says).
7. Press **⌘R** to build and run. Pick the **iPhone** simulator and confirm you see the default “Hello World”–style screen.  
   **Checkpoint:** The app runs.

---

## Step 2: Create a Supabase project and get your keys

1. Go to **[supabase.com](https://supabase.com)** and sign in (or sign up).
2. Click **New Project**. Pick your organization (or create one), choose a **Name** (e.g. `FitAI`), a **Database Password** (save it somewhere safe), and a **Region**. Click **Create new project** and wait until it’s ready.
3. In the left sidebar, open **Project Settings** (gear icon), then **API**.
4. Copy and save:
   - **Project URL** (e.g. `https://xxxxx.supabase.co`)
   - **anon public** key (under “Project API keys” — this is safe to use in the app; never put the `service_role` key in the app).
5. *(Optional but useful for the checkpoint below)* In the left sidebar, open **SQL Editor**, click **New query**, paste the following, then click **Run**:

```sql
create table if not exists public.connection_test (
  id int primary key default 1,
  message text default 'ok'
);

insert into public.connection_test (id, message) values (1, 'ok')
on conflict (id) do nothing;

alter table public.connection_test enable row level security;

create policy "Allow anon read" on public.connection_test
  for select to anon using (true);
```

This creates a tiny table so the app can do a real “connection test” in Step 6.

**Checkpoint:** You have the Project URL and anon key, and (optionally) the `connection_test` table.

---

## Step 3: Store your Supabase keys safely (no secrets in code)

1. In your **FitAI** folder (in Finder or in Cursor), **duplicate** `Supabase.xcconfig.example` and name the copy **`Supabase.xcconfig`**.
2. Open **`Supabase.xcconfig`** and replace the placeholders:
   - `SUPABASE_URL` = your Project URL (e.g. `https://xxxxx.supabase.co`)
   - `SUPABASE_ANON_KEY` = your anon key
3. Save the file. **Do not commit `Supabase.xcconfig` to git** — it’s already in `.gitignore`.

**Checkpoint:** You have a `Supabase.xcconfig` with real values, and it’s ignored by git.

---

## Step 4: Add Supabase to the app in Xcode

1. In Xcode, go to **File → Add Package Dependencies…**.
2. In the search field (top right), paste:  
   `https://github.com/supabase/supabase-swift`
3. When the package appears, select it and click **Add Package**. Choose version **Up to Next Major** starting at **2.0.0** (or leave the default). Click **Add Package** again.
4. When asked which products to add, ensure **Supabase** is checked for your **FitAI** target. Click **Add Package**.
5. Wait for Xcode to fetch the package (you’ll see a progress indicator). When it’s done, you should see **Package Dependencies** in the Project Navigator with **supabase-swift** under it.

**Checkpoint:** The Supabase package is listed under Package Dependencies.

---

## Step 5: Use your config file in Xcode and pass keys to the app

1. **Add the config file to the project**  
   In the Project Navigator, right‑click the **FitAI** group (the one that contains your app files) → **Add Files to "FitAI"…** → select **Supabase.xcconfig** (from your FitAI folder) → leave “Copy items if needed” unchecked if the file is already in the project folder → **Add**.

2. **Tell the project to use this config**  
   - In the **left sidebar**, under the **PROJECT** section (not TARGETS), click the blue **FitAI** project icon.
   - In the **main editor area**, click the **Info** tab and scroll to the **Configurations** section.
   - You’ll see **Debug** and **Release**. Under each, there are **two** rows named **FitAI**:
     - The **first** (with the wrench icon) is the **project**.
     - The **second** (with the “A” app icon) is the **app target**.
   - For **all four** dropdowns — the two under Debug and the two under Release — set **Based on Configuration File** to **Supabase**. So: project under Debug → Supabase, target under Debug → Supabase, project under Release → Supabase, target under Release → Supabase.
   - If **Supabase** doesn’t appear in the list, the .xcconfig file isn’t part of the project: in the Project Navigator, confirm **Supabase.xcconfig** is listed and add it via **File → Add Files to "FitAI"…** if needed, then try again.

   **If the dropdown is grayed out or won’t change:** use **Option B** below instead and skip to step 3.

3. **Pass the keys into the app via Info.plist**  
   In the Project Navigator, click the **FitAI** *target* (under TARGETS), then the **Info** tab (or open **FitAI/Info.plist** if you have one). Under **Custom iOS Target Properties**, add two entries (click the **+** button):
   - Key: `SUPABASE_URL`   → Value: `$(SUPABASE_URL)`  *(only the variable name inside the parentheses — the xcconfig file defines the real URL)*
   - Key: `SUPABASE_ANON_KEY` → Value: `$(SUPABASE_ANON_KEY)`  *(only the variable name — the xcconfig defines the real key)*

   **Wrong:** `$(https://yourproject.supabase.co)` or `$(eyJhbG...)` — do **not** put the actual URL or key inside the parentheses. The `$(...)` means “use the build setting named …”, so it must be exactly `$(SUPABASE_URL)` and `$(SUPABASE_ANON_KEY)`.

   *(If you don’t see a + or the list, use “Add row” or the equivalent; the key names must be exactly `SUPABASE_URL` and `SUPABASE_ANON_KEY` so the Swift code can read them.)*

   **Option B — Easiest: paste real values (no parentheses)**  
   Skip the xcconfig substitution and type your real values directly in Info.plist — **no** `$(...)`:
   - Key: `SUPABASE_URL`   → Value: your full URL only, e.g. `https://vxfisgydupfgwvbval.supabase.co`
   - Key: `SUPABASE_ANON_KEY` → Value: your anon key only (paste the long string, no parentheses)  
   The app will read these and work. **Important:** If you ever share or publish your code, remove these values or use the xcconfig method so your keys aren’t in the repo.

4. **Clean and build**  
   **Product → Clean Build Folder** (⇧⌘K), then **Product → Build** (⌘B). Fix any errors (e.g. typos in key names).

**Checkpoint:** Build succeeds and the app is configured to read the two keys from the build.

---

## Step 6: Add the Supabase client and connection check

1. **Add the Swift file**  
   In Cursor (or Finder), you should have a file **`SupabaseClient.swift`** in your FitAI folder. In Xcode, right‑click the **FitAI** group (where `ContentView.swift` and `FitAIApp.swift` live) → **Add Files to "FitAI"…** → select **SupabaseClient.swift** → leave “Copy items if needed” unchecked if it’s already inside the project folder → **Add**. Ensure the **FitAI** target is checked.

2. **Show the connection status in the UI**  
   Open **ContentView.swift** in Xcode. Replace its entire contents with the code below. This will:
   - Read the URL and key from your config (via Info.plist).
   - Create the Supabase client and try a simple request (if you created the `connection_test` table in Step 2).
   - Show “Supabase: Connected” or an error message.

   If you **did not** create the `connection_test` table, the app will still run and show “Supabase: Configured” when the keys are present; the “Connected” state appears only when the test query succeeds.

   **Replace the contents of ContentView.swift with:**

```swift
import SwiftUI

struct ContentView: View {
    @State private var status: String = "Checking…"

    var body: some View {
        VStack(spacing: 20) {
            Text("FitAI")
                .font(.title)
            Text("Supabase: \(status)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .task {
            if SupabaseClient.shared == nil {
                status = "Not configured"
                return
            }
            switch await SupabaseClient.checkConnection() {
            case .success:
                status = "Connected"
            case .failure(let error):
                status = "Error: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    ContentView()
}
```

3. **Run the app**  
   Press **⌘R**. You should see:
   - “FitAI” (or your hello text) and a line like **Supabase: Connected** (or **Configured** / an error if something is wrong).

**Checkpoint:** App runs and shows Supabase status. If you see “Connected,” Phase 1 is complete.

---

## If something goes wrong

- **Simulator shows “Supabase: Not configured”**  
  The app isn’t seeing a valid Supabase URL or anon key at runtime. Fix it like this:
  1. In Xcode, select the **FitAI** *target* (under TARGETS), open the **Info** tab, and find **Custom iOS Target Properties**.
  2. Ensure there are two rows: **`SUPABASE_URL`** and **`SUPABASE_ANON_KEY`**. Key names are case-sensitive and must match exactly.
  3. **If you use the xcconfig:** The values must be **`$(SUPABASE_URL)`** and **`$(SUPABASE_ANON_KEY)`** (no quotes, no spaces). The project must use **Supabase.xcconfig** for Debug and Release (project **Info** → **Configurations**), and **Supabase.xcconfig** must contain your real URL and key (the file in your project folder, not the .example).
  4. **Easiest fix — paste real values (Option B):** Set the *value* of `SUPABASE_URL` to your real URL, e.g. `https://abcdefgh.supabase.co` (from Supabase dashboard → Project Settings → API). Set the *value* of `SUPABASE_ANON_KEY` to your real anon key (the long string). No `$(...)` — type or paste the actual URL and key.
  5. **Product → Clean Build Folder** (⇧⌘K), then run again (⌘R). You should see “Supabase: Connected” or “Supabase: Configured” (or an error message if the connection test fails).

- **“Unable to find module dependency: 'Supabase'” or “No such module 'Supabase'”**  
  The app target isn’t linked to the Supabase package. Fix it like this:
  1. In the **left sidebar**, click the **FitAI** project (blue icon), then select the **FitAI** **target** (under TARGETS).
  2. Open the **General** tab and scroll to **Frameworks, Libraries, and Embedded Content**.
  3. Click the **+** button under that section. In the sheet that appears, choose **Package Dependencies** (or the **Add Other…** path). Find **supabase-swift** and add the **Supabase** library so it’s listed for the FitAI target.
  4. If you don’t see the package there, add it again: **File → Add Package Dependencies…** → paste `https://github.com/supabase/supabase-swift` → Add Package. When asked “Add to Target”, make sure **FitAI** is checked for the **Supabase** product, then Add Package.
  5. **Product → Clean Build Folder** (⇧⌘K), then **Product → Build** (⌘B). The Supabase import should resolve.

- **Supabase status shows an error**  
  - Check that `Supabase.xcconfig` has the correct URL and anon key (no extra spaces, full URL starting with `https://`).
  - Check that the project’s Configurations use **Supabase** and that Info.plist has `SUPABASE_URL` and `SUPABASE_ANON_KEY` with values `$(SUPABASE_URL)` and `$(SUPABASE_ANON_KEY)`.
  - If you use the connection test, ensure the SQL in Step 2 ran without errors and that the table `connection_test` exists and has the RLS policy.

- **“A server with the specified hostname could not be found”**  
  The URL in Info.plist is wrong or incomplete. It must be **exactly** in this form: **`https://YOUR_PROJECT_REF.supabase.co`** (no trailing slash, no path, no typo). In Supabase: **Project Settings** (gear) → **API** → copy **Project URL** and paste it as the value of `SUPABASE_URL`. If your project is paused (free tier), open the Supabase dashboard and resume it.

- **Fatal error when the app runs (e.g. in Supabase library around “defaultStorageKey” or “host”)**  
  The Supabase URL the app is using doesn’t have a valid host. That usually means the build isn’t substituting your real URL. Check: (1) In the **FitAI** target’s **Info** tab, the value for `SUPABASE_URL` must be either your real URL (e.g. `https://xxxxx.supabase.co`) or `$(SUPABASE_URL)` and the project must use **Supabase.xcconfig** for Debug/Release so that variable is set. (2) If you use Option B, paste your real URL directly as the value for `SUPABASE_URL` (no `$(...)`). (3) In **Supabase.xcconfig**, ensure `SUPABASE_URL` has no spaces and starts with `https://`. Then clean (⇧⌘K), build, and run again.

- **Simulator or device issues**  
  In Xcode, pick a different simulator (e.g. iPhone 15) or try a physical device if you have one set up.

---

## Phase 1 done?

When the app runs and shows **Supabase: Connected** (or **Configured** with no error), you’re ready for **Phase 2** (database and auth).
