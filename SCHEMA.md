# FitAI database schema (reference)

Use this when building Phase 3 (manual meal logging) and beyond.

## Table: `public.meals`

| Column     | Type        | Nullable | Default        | Notes                          |
|-----------|-------------|----------|----------------|--------------------------------|
| id        | uuid        | no       | gen_random_uuid() | Primary key                   |
| user_id   | uuid        | no       | —              | References auth.users(id)      |
| logged_at | timestamptz | no      | now()          | When the meal was logged       |
| name      | text        | yes      | —              | Optional meal name/description |
| calories  | int         | no       | 0              | Calories                       |
| protein   | decimal(10,2) | no     | 0              | Protein in grams               |
| fat       | decimal(10,2) | no     | 0              | Fat in grams                   |
| carbs     | decimal(10,2) | no     | 0              | Carbs in grams                 |
| source    | text        | yes      | 'manual'       | 'manual' or 'photo'            |
| photo_url | text        | yes      | —              | Optional image URL (Storage)   |

**RLS:** Enabled. Users can only SELECT, INSERT, UPDATE, DELETE their own rows (`auth.uid() = user_id`).
