# Phase 4: Photo + AI estimation — step-by-step

Phase 4 adds **“Log with photo”**: the user takes or picks a photo of their plate, the app sends it to an AI API to get estimated calories and macros, then the user can edit and save using the same Add Meal flow as manual logging.

---

## What’s already in the app

Your codebase already has most of the Phase 4 flow:

- **PhotoLogView** — User picks a photo from the library → taps “Analyze with AI” → sees estimated nutrition → can tap “Use these values” to open the Add Meal form with those numbers pre-filled.
- **FoodAIService** — Sends the image (as base64) to a **Supabase Edge Function** at `analyze-meals` and parses the response (calories, protein, fat, carbs).
- **MainAppView** — “Take Photo” quick action opens PhotoLogView; when the user chooses “Use these values,” AddMealView opens with the AI result so they can edit and save.

So the **missing piece** is the **backend**: the Supabase Edge Function `analyze-meals` must exist, be deployed, and call an AI API (e.g. OpenAI Vision) that returns nutrition estimates. Once that’s in place, the app flow is complete.

---

## What you’ll have when Phase 4 is done

1. **Deployed Edge Function** — `analyze-meals` runs on Supabase, receives a base64 image, calls an AI API, and returns JSON: `{ "calories": number, "protein_g": number, "fat_g": number, "carbs_g": number }`.
2. **App unchanged for basic flow** — Pick photo → Analyze → Use values → Edit in Add Meal → Save. Manual logging still works.
3. **Optional improvements** (later): take photo with camera (not just library), upload photo to Supabase Storage and save `photo_url` on the meal row.

---

## Part A: Create and deploy the Edge Function (Supabase)

You need a function that:

- Accepts a POST body: `{ "imageBase64": "<base64 string>" }`.
- Decodes the image and sends it to an AI API that can “see” the image and return nutrition (e.g. OpenAI GPT-4 Vision, or another food/nutrition API).
- Returns JSON in this shape (so the app’s `FoodAIResult` can decode it):

  ```json
  { "calories": 450, "protein_g": 35, "fat_g": 18, "carbs_g": 42 }
  ```

### Option 1: Supabase Edge Function + OpenAI Vision (recommended)

1. **Install Supabase CLI** (if you haven’t):  
   [Supabase CLI docs](https://supabase.com/docs/guides/cli)

2. **Log in and link your project:**
   ```bash
   npx supabase login
   npx supabase link --project-ref vxfisgydupfgwvbvabxm
   ```
   (Use your actual project ref from the Supabase dashboard URL.)

3. **Create the function:**
   ```bash
   npx supabase functions new analyze-meals
   ```

4. **Put this code in `supabase/functions/analyze-meals/index.ts`** (replace with your logic if you use another API):

   ```typescript
   import "https://deno.land/std@0.177.0/dotenv/load.ts";
   import { serve } from "https://deno.land/std@0.177.0/http/server.ts";

   const OPENAI_API_KEY = Deno.env.get("OPENAI_API_KEY");

   const corsHeaders = {
     "Access-Control-Allow-Origin": "*",
     "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
   };

   serve(async (req) => {
     if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

     if (!OPENAI_API_KEY) {
       return new Response(
         JSON.stringify({ error: "OPENAI_API_KEY not set" }),
         { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
       );
     }

     try {
       const { imageBase64 } = await req.json();
       if (!imageBase64) {
         return new Response(
           JSON.stringify({ error: "imageBase64 required" }),
           { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
         );
       }

       const imageUrl = `data:image/jpeg;base64,${imageBase64}`;

       const openaiRes = await fetch("https://api.openai.com/v1/chat/completions", {
         method: "POST",
         headers: {
           "Authorization": `Bearer ${OPENAI_API_KEY}`,
           "Content-Type": "application/json",
         },
         body: JSON.stringify({
           model: "gpt-4o",
           max_tokens: 500,
           messages: [
             {
               role: "user",
               content: [
                 {
                   type: "text",
                   text: "Look at this food photo and respond with ONLY a JSON object (no markdown, no explanation) with these exact keys: calories (number), protein_g (number), fat_g (number), carbs_g (number). Estimate the total for the whole plate.",
                 },
                 { type: "image_url", image_url: { url: imageUrl } },
               ],
             },
           ],
         }),
       });

       if (!openaiRes.ok) {
         const err = await openaiRes.text();
         return new Response(
           JSON.stringify({ error: err }),
           { status: openaiRes.status, headers: { ...corsHeaders, "Content-Type": "application/json" } }
         );
       }

       const data = await openaiRes.json();
       const content = data.choices?.[0]?.message?.content?.trim() ?? "{}";
       // Optional: strip markdown code fences if the model returns them
       const jsonStr = content.replace(/^```json?\s*|\s*```$/g, "");
       const parsed = JSON.parse(jsonStr);

       return new Response(JSON.stringify({
         calories: parsed.calories ?? 0,
         protein_g: parsed.protein_g ?? 0,
         fat_g: parsed.fat_g ?? 0,
         carbs_g: parsed.carbs_g ?? 0,
       }), {
         headers: { ...corsHeaders, "Content-Type": "application/json" },
       });
     } catch (e) {
       return new Response(
         JSON.stringify({ error: String(e) }),
         { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
       );
     }
   });
   ```

5. **Set your OpenAI API key in Supabase** (Dashboard → Project Settings → Edge Functions → Secrets, or via CLI):
   ```bash
   npx supabase secrets set OPENAI_API_KEY=sk-your-openai-key-here
   ```

6. **Deploy the function:**
   ```bash
   npx supabase functions deploy analyze-meals
   ```

7. **Get the function URL** from the deploy output or from Supabase Dashboard → Edge Functions. It should look like:
   `https://vxfisgydupfgwvbvabxm.supabase.co/functions/v1/analyze-meals`

8. **In the app** — You already set this in `FitAIApp.swift`; if your project ref or function name is different, update:
   ```swift
   FoodAIService.endpointURL = URL(string: "https://YOUR_PROJECT_REF.supabase.co/functions/v1/analyze-meals")
   ```

### Option 2: Another AI / nutrition API

If you use a different API (e.g. a dedicated nutrition/food API that accepts image or URL):

- Implement the same contract in `analyze-meals`: accept `imageBase64`, call your API, then return `{ calories, protein_g, fat_g, carbs_g }` so the app does not need to change.

---

## Part B: Test the checkpoint

1. Run the app (⌘R) and sign in.
2. On the dashboard, tap **“Take Photo”** (or the camera quick action).
3. Tap **“Choose meal photo”** and pick a clear photo of a meal.
4. Tap **“Analyze with AI”**. You should see a loading state, then **“Estimated nutrition”** with numbers.
5. Tap **“Use these values”**. The Add Meal sheet should open with calories and macros pre-filled; you can change meal type or edit numbers.
6. Tap **Save**. The meal should appear in your list like a manually entered one.
7. Confirm manual **“Log Meal”** still works (no photo).

**Checkpoint:** User can pick a photo, get AI estimates, optionally edit, and save as a meal log; manual logging still works.

---

## If something goes wrong

- **“Food AI endpoint not configured”** — `FoodAIService.endpointURL` is nil or wrong. Set it in `FitAIApp` init to your real Edge Function URL.
- **“Photo could not be analyzed” / 4xx or 5xx from function** — Check Supabase Edge Function logs (Dashboard → Edge Functions → `analyze-meals` → Logs). Ensure `OPENAI_API_KEY` is set and the request body includes `imageBase64`.
- **App shows “Estimated nutrition” but numbers are 0 or wrong** — The AI might return a different JSON shape. Ensure the function returns exactly `calories`, `protein_g`, `fat_g`, `carbs_g` (and that the model is instructed to output only that JSON).
- **CORS errors in browser** — If you ever call the function from a web app, the function must send the `Access-Control-Allow-*` headers (included in the sample above). The iOS app does not use CORS.

---

## What’s next (optional)

- **Camera capture** — Add “Take photo” with the device camera (e.g. `UIImagePickerController` with `.camera`) in addition to the photo library picker in PhotoLogView.
- **Store photo in Supabase** — When the user saves a meal that came from a photo, upload the image to Supabase Storage, get the public URL, and save it in the `meals.photo_url` column (and set `source` to `'photo'`).
- **Phase 5** — Polish, error messages, and validation (see Plan.MD).
