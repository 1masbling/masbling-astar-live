/*
# Ensure invoice itemized-pricing columns exist and reload the API schema cache

1. Purpose
   - Idempotent safety net for the invoices itemized-breakdown flow: guarantees
     every column the edit/save screens write to exists, then asks the data API
     (PostgREST) to reload its schema cache so it serves the current table shape.

2. Modified Tables
   - `invoices`: adds (only if missing) line_items jsonb, subtotal numeric,
     include_hst boolean, hst_amount numeric, notes text, customer_phone text,
     customer_email text. All with sensible defaults and no data changes.

3. Security
   - No policy changes; existing admin_* policies continue to govern access.

4. Important Notes
   - Every statement is idempotent (IF NOT EXISTS / guarded DO block).
   - Ends with NOTIFY pgrst, 'reload schema' so the API picks up any change at once.
*/

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'line_items'
  ) THEN
    ALTER TABLE invoices ADD COLUMN line_items jsonb DEFAULT '[]'::jsonb;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'subtotal'
  ) THEN
    ALTER TABLE invoices ADD COLUMN subtotal numeric DEFAULT 0;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'include_hst'
  ) THEN
    ALTER TABLE invoices ADD COLUMN include_hst boolean DEFAULT false;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'hst_amount'
  ) THEN
    ALTER TABLE invoices ADD COLUMN hst_amount numeric DEFAULT 0;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'notes'
  ) THEN
    ALTER TABLE invoices ADD COLUMN notes text DEFAULT '';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'customer_phone'
  ) THEN
    ALTER TABLE invoices ADD COLUMN customer_phone text DEFAULT '';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'customer_email'
  ) THEN
    ALTER TABLE invoices ADD COLUMN customer_email text DEFAULT '';
  END IF;
END $$;

ALTER TABLE invoices ALTER COLUMN line_items SET DEFAULT '[]'::jsonb;

NOTIFY pgrst, 'reload schema';
