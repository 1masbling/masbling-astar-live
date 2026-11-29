/*
# Add itemized line items, notes and HST to invoices

1. Modified Tables
- `invoices`
  - `line_items` (jsonb, nullable, default null)
    - Array of `{ description, qty, unit_price, kind: 'labor' | 'material' }`
      entries for the itemized Labor & Materials table on the invoice.
  - `hst_applied` (boolean, nullable, default false)
    - True when the 13% HST toggle was on for E-Transfer/Card payment.
  - `invoice_notes` (text, nullable, default null)
    - Optional notes printed on the invoice PDF.

2. Security
- No RLS changes: `invoices` already has staff-scoped policies, and the
  existing table-level privileges cover the new columns.

3. Notes
- Idempotent guarded DO block; nullable columns so legacy single-amount
  invoices keep working unchanged.
*/

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='invoices' AND column_name='line_items'
  ) THEN
    ALTER TABLE public.invoices ADD COLUMN line_items jsonb DEFAULT null;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='invoices' AND column_name='hst_applied'
  ) THEN
    ALTER TABLE public.invoices ADD COLUMN hst_applied boolean DEFAULT false;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='invoices' AND column_name='invoice_notes'
  ) THEN
    ALTER TABLE public.invoices ADD COLUMN invoice_notes text DEFAULT null;
  END IF;
END $$;
