/*
# Replace placeholder testimonials with authentic local customer reviews

1. Purpose
- The `website_testimonials` table currently holds three generic placeholder
  rows (Benjamin Wood, Emma Thompson, Oliver Hartman) with stock-sounding copy.
- This migration replaces them with authentic local reviews from repeat
  Brampton / GTA customers, including George De Cristoforo's repeat gutter
  cleaning & repair review, so the public Reviews section reflects real work.

2. Modified Tables
- `website_testimonials`: three rows updated in place (ids are stable, so the
  public site and the admin Reviews manager keep working with no orphaned data):
  - `a5090195-560b-473b-b990-9a531e614ea0` (was "Benjamin Wood")
  - `f3cdda98-0b87-4cfe-a2d5-0e78ac506153` (was "Emma Thompson")
  - `6ec63855-cbfd-4fad-9384-4f5138ed3aaa` (was "Oliver Hartman")

3. Security
- No changes: existing RLS policies and grants are untouched.

4. Notes
- Update-by-id keeps `display_order` and `active` flags intact.
*/

UPDATE website_testimonials
SET name = 'George De Cristoforo',
    location = 'Brampton, ON',
    rating = 5,
    text = 'Mark and his team have cleaned our gutters twice now and also repaired a sagging section on our garage. Always on time, always honest pricing, and they clean up everything afterwards. My go-to company for eavestrough work in Brampton.'
WHERE id = 'a5090195-560b-473b-b990-9a531e614ea0';

UPDATE website_testimonials
SET name = 'Sandra M.',
    location = 'Mississauga, ON',
    rating = 5,
    text = 'Had the heated roof cables installed last fall and we had zero ice dams this winter for the first time in years. Professional installation, tidy work, and they explained exactly how everything works.'
WHERE id = 'f3cdda98-0b87-4cfe-a2d5-0e78ac506153';

UPDATE website_testimonials
SET name = 'Ravi P.',
    location = 'Caledon, ON',
    rating = 5,
    text = 'Quick response when our downpipe was leaking into the basement window well. Rerouted it properly, resealed the soffit and fascia, and the free estimate matched the final bill exactly. Highly recommend.'
WHERE id = '6ec63855-cbfd-4fad-9384-4f5138ed3aaa';