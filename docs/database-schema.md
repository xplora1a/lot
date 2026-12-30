# Initial database structure

The database uses Cloudflare D1, which is SQLite. The migration creates an empty
schema only. It does not import data from `data/`.

## Tables

| Area | Tables | Purpose |
| --- | --- | --- |
| Places | `locations`, `location_opening_hours` | Library locations, time zones, and repeating opening hours. A day can have more than one open period. |
| People | `members`, `memberships` | Member contact details and membership periods. Stripe IDs are references only. Card details stay with Stripe. |
| Catalogue | `items`, `item_types`, `categories`, `item_categories` | Physical items, their type hierarchy, and optional many-to-many categories. |
| Lending | `reservations`, `reservation_items`, `loans` | Reservations can include several items. Each checkout and return is tracked as a loan. |
| Maintenance | `maintenance_records` | Scheduled checks, faults, repair notes, and completion dates. |
| Money | `transactions`, `member_balance_snapshots`, `gift_certificates` | Transaction summaries, imported balance snapshots, and gift certificates. |

Item availability is not stored as a single mutable status. The application
should derive it from the item's service status, an open loan, overlapping
reservations, maintenance, and the `manually_unavailable` flag. This avoids
marking an item available while it is checked out or being repaired.

Money is stored as integer minor units, for example pence, with a currency code.
Times are stored as ISO 8601 text. Reservation times should include their UTC
offset; location opening hours use local time in the location's time zone.
Opening-hour weekdays use ISO numbering, where Monday is 1 and Sunday is 7.

## Spreadsheet coverage

The current exports have fields for items, users, memberships, locations,
reservations, loans, transactions, balances, and gift certificates. The schema
provides places for these records, but some values need mapping and cleanup
before import. In particular:

- The item type hierarchy and the separate categories need to be mapped from
  the catalogue export.
- An item's exported availability can disagree with the loan or maintenance
  records. Reconcile those records instead of importing availability blindly.
- The transaction export is a summary. It does not provide detailed line items
  for every charge.
- Balance exports are point-in-time snapshots, not a complete account ledger.
- The member schema leaves out date of birth, gender, and free-text member notes.
  Add them only if the service has a clear need to keep them.

The current model does not define sign-in credentials, staff roles, payment
rules, or a full accounting ledger. Those need separate decisions before the
service uses real member or payment data.

## Apply the local migration

After installing dependencies, apply the schema to the local D1 database with:

```sh
pnpm --filter @lot/cloudflare db:migrate:local
```

This does not create or change a database in the Cloudflare account. Remote
migrations should wait until the schema has been reviewed and the live D1
database has been created.
