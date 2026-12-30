# Library of Things (LoT)

This is a system for manageing a Library of Things installation.

Based on the experience of running the Reading Library of Things, using the
[lotreading.myturn.com](https://lotreading.myturn.com/) software.

The system keeps an inventroy of the things. Allows members of the library to
reserve mutiple items provided that it is available. Check the item out, and
then back in when returned.

Users create a membership account and pay the annual membership fee using stripe.
The system will save the card details (in stripe) and renew the membership on an
annual basis.

Reminders will be sent via email for confirming reservations, reminding when return
is due, and for overdue items. Reminders for membership renewal and links to cancel
membership.

The system manages mutiple locations, each with their own opening times. An item can
only be reserved starting on a dat the location is open, and returned to the same
location on an opening day.

Items can have a maitence shedule, such as PAT testing. When maitence is due the
item is marked as in maitence until this is compleated. Items can also be marked
as in maitence if a fault is discovered, and the system keps notse on the repair
progress.

There are 3 teirs of access:

1. super admin - configre the system
2. admin - library operations, check in & out, add items, mateniance
3. members - reserve items

unauthinated access allows viewing all of the items available.

## Development

The site uses SvelteKit and runs on a Cloudflare Worker. Use Node.js 22 or newer
and pnpm to install dependencies and run the project.

```sh
pnpm install
pnpm dev:web
```

The web development server is for building the site. To run it through the
Cloudflare Worker locally, use `pnpm cf:dev`. Build the site with `pnpm build`.
Deploy it to the Cloudflare account you are signed in to with `pnpm cf:deploy`.

## Project structure

```text
apps/
  web/         SvelteKit website and API routes
  cloudflare/  Cloudflare Worker configuration and entry point
```

The Worker serves the website and API from one deployment. Cloudflare D1,
payments, email, and account features can be added as their requirements are
defined.
