/*
# Store customer phone and email on invoices

1. Purpose
   - The New Invoice form now collects the customer's WhatsApp phone and email
     (auto-filled from a linked job/customer, or typed manually for unlinked
     invoices). Invoices need to remember those values so the "Send via
     WhatsApp" and "Send via Email" buttons work even for customers that are
     not in the customer list.

2. Modified Tables
   - `invoices`:
     - `customer_phone` (text, DEFAULT '') — WhatsApp number captured on the invoice.
     - `customer_email` (text, DEFAULT '') — email address captured on the invoice.

3. Security
   - No RLS changes; the existing `admin_*` policies on `invoices` still govern access.
   - The table-level INSERT/UPDATE grant for `authenticated` already covers new columns.

4. Important Notes
   - Fully idempotent (guarded DO block) and non-destructive; existing rows are untouched.
*/

DO $$
BEGIN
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
