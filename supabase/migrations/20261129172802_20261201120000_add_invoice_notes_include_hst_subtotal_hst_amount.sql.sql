/*
# Add optional invoice pricing columns (notes, include_hst, subtotal, hst_amount)

1. Purpose
   - Some invoice-creation flows referenced the column names `notes`,
     `include_hst`, `subtotal` and `hst_amount` on the `invoices` table.
     Those columns did not exist (the live columns are `invoice_notes`,
     `hst_applied`, `line_items`), so inserts could fail. This migration
     adds the missing columns so both naming variants are valid.

2. Modified Tables
   - `invoices`:
     - `notes` (text, DEFAULT '') — free-form invoice notes (alias twin of `invoice_notes`).
     - `include_hst` (boolean, DEFAULT false) — whether 13% HST was added (alias twin of `hst_applied`).
     - `subtotal` (numeric, DEFAULT 0) — pre-tax subtotal of the line items.
     - `hst_amount` (numeric, DEFAULT 0) — calculated HST amount.
     - `line_items` default changed from NULL to `'[]'::jsonb` so new invoices
       always have an array, never NULL.

3. Security
   - No RLS changes; existing `admin_*` policies on `invoices` still govern access.
   - Explicit INSERT/UPDATE column grants re-asserted for `authenticated` on the
     new/related columns (table-level grant already covered them).

4. Important Notes
   - Fully idempotent: every ADD COLUMN is guarded by an existence check and the
     DEFAULT change is safe to re-run.
   - Non-destructive: no data is modified or dropped; existing rows keep their values.
*/

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'notes'
  ) THEN
    ALTER TABLE invoices ADD COLUMN notes text DEFAULT '';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'include_hst'
  ) THEN
    ALTER TABLE invoices ADD COLUMN include_hst boolean DEFAULT false;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'subtotal'
  ) THEN
    ALTER TABLE invoices ADD COLUMN subtotal numeric DEFAULT 0;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'invoices' AND column_name = 'hst_amount'
  ) THEN
    ALTER TABLE invoices ADD COLUMN hst_amount numeric DEFAULT 0;
  END IF;
END $$;

ALTER TABLE invoices ALTER COLUMN line_items SET DEFAULT '[]'::jsonb;

GRANT SELECT, INSERT, UPDATE, DELETE ON invoices TO authenticated;
GRANT INSERT (notes, include_hst, subtotal, hst_amount, line_items, invoice_notes, hst_applied) ON invoices TO authenticated;
GRANT UPDATE (notes, include_hst, subtotal, hst_amount, line_items, invoice_notes, hst_applied) ON invoices TO authenticated;
