# Phase 3: Manual meal logging — step-by-step

Phase 3 adds the ability to **log meals by hand**: enter calories, protein, fat, and carbs (and an optional name), save to Supabase, and see your meals in a list.

Do the steps in order. By the end, you’ll have a meal list and an “Add meal” form that saves to your **meals** table.

---

## What you’ll see in the app

- **Main screen:** A list of your meals (newest first). A toolbar button **“Add”** opens the form.
- **Add meal sheet:** Fields for meal name (optional), calories, protein, fat, carbs. **Save** sends the meal to Supabase and closes the sheet; the list refreshes.

No database or Supabase dashboard steps are required — the **meals** table and RLS from Phase 2 are used as-is.

---

## Part A: Add the new Swift files in Xcode

1. In the Project Navigator, right-click the **FitAI** group (the one that contains `ContentView.swift`, `FitAIApp.swift`, `MainAppView.swift`, etc.).
2. Choose **Add Files to "FitAI"…**.
3. In the folder that contains your app Swift files, select:
   - **Meal.swift**
   - **MealsViewModel.swift**
   - **AddMealView.swift**
   (Hold ⌘ to select more than one.)
4. Leave **Copy items if needed** unchecked. Click **Add**.
5. Ensure the **FitAI** target is checked for all three files.

---

## Part B: Update MainAppView

1. Open **MainAppView.swift** in Xcode.
2. **MainAppView** has already been updated in your project to show the meal list, **Add** button, and **Sign out**. If you still see the old “Supabase: Connected” / “You’re signed in” only, replace the entire file contents with the Phase 3 version (list + Add + Sign out). The Phase 3 version is in the same **MainAppView.swift** file in your app folder — just build and run after adding the three new files.

---

## Part C: Test the checkpoint

1. Run the app (⌘R) and sign in.
2. You should see **“My meals”** (or similar) and an empty list (or any meals you already have).
3. Tap **Add** (or “Add meal”). Fill in:
   - Meal name (optional), e.g. “Lunch”
   - Calories, protein, fat, carbs (use numbers)
4. Tap **Save**. The sheet should close and the new meal should appear in the list.
5. Optional: Sign out, sign back in — your meals should still be there (they’re stored in Supabase for your user).

**Checkpoint:** You can add a meal manually and see it in the list; data is stored in Supabase and only for that user.

---

## If something goes wrong

- **“Could not save” / insert fails** — Check that the **meals** table and RLS policies exist (Phase 2 SQL). Ensure you’re signed in (RLS requires `auth.uid()`).
- **List is empty after adding** — Pull to refresh or restart the app; the list loads on appear. If it’s still empty, check Supabase **Table Editor** → **meals** and confirm rows exist for your user.
- **App crashes when opening Add meal** — Ensure **Meal.swift**, **MealsViewModel.swift**, and **AddMealView.swift** are added to the FitAI target and that **MainAppView** was replaced with the Phase 3 version.

---

## What’s next

After Phase 3, **Phase 4** will add “Log with photo”: take or pick a photo, call an AI API to estimate calories and macros, then reuse this same Save flow to store the meal.
