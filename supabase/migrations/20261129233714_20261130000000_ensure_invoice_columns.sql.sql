/*
# Ensure invoices table has itemized breakdown and customer contact columns

1. Purpose
- Idempotently guarantee the `invoices` table carries every column the Billing
  module writes when creating/editing itemized Labor & Materials invoices.
- Safe to run repeatedly: `ADD COLUMN IF NOT EXISTS` is a no-op for columns
  that already exist (they were added by earlier migrations
  20261129120000 / 20261201120000 / 20261201130000 / 20261201140000).

2. Modified Tables
- `public.invoices` — ensures these columns exist with defaults:
  - `line_items` (jsonb, default '[]') — array of {description, qty, unit_price, kind}
  - `subtotal` (numeric, default 0) — pre-tax total of line items
  - `include_hst` (boolean, default false) — mirrors `hst_applied`
  - `hst_amount` (numeric, default 0) — 13% HST when `include_hst` is true
  - `notes` (text, default '') — plain-text mirror of `invoice_notes`
  - `customer_phone` (text, default '') — WhatsApp recipient
  - `customer_email` (text, default '') — email recipient

3. Security
- No changes: existing RLS policies and grants on `invoices` are untouched.

4. Notes
- Ends with `NOTIFY pgrst, 'reload schema'` so the Data API (PostgREST) picks
  up the final column set immediately, avoiding PGRST204 cache-mismatch errors.
*/

ALTER TABLE public.invoices
ADD COLUMN IF NOT EXISTS line_items jsonb DEFAULT '[]'::jsonb,
ADD COLUMN IF NOT EXISTS subtotal numeric DEFAULT 0,
ADD COLUMN IF NOT EXISTS include_hst boolean DEFAULT false,
ADD COLUMN IF NOT EXISTS hst_amount numeric DEFAULT 0,
ADD COLUMN IF NOT EXISTS notes text DEFAULT '',
ADD COLUMN IF NOT EXISTS customer_phone text DEFAULT '',
ADD COLUMN IF NOT EXISTS customer_email text DEFAULT '';

NOTIFY pgrst, 'reload schema';