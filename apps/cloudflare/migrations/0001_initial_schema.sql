CREATE TABLE locations (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_id TEXT UNIQUE,
  name TEXT NOT NULL UNIQUE,
  timezone TEXT NOT NULL,
  address TEXT,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE location_opening_hours (
  id TEXT PRIMARY KEY NOT NULL,
  location_id TEXT NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
  weekday INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 7),
  period_order INTEGER NOT NULL DEFAULT 0 CHECK (period_order >= 0),
  opens_at TEXT NOT NULL,
  closes_at TEXT NOT NULL,
  UNIQUE (location_id, weekday, period_order)
);

CREATE TABLE members (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_customer_id TEXT UNIQUE,
  legacy_username TEXT UNIQUE,
  title TEXT,
  first_name TEXT,
  last_name TEXT,
  email TEXT,
  email_confirmed INTEGER NOT NULL DEFAULT 0 CHECK (email_confirmed IN (0, 1)),
  organisation TEXT,
  department TEXT,
  phone TEXT,
  alternate_phone TEXT,
  address_line_1 TEXT,
  address_line_2 TEXT,
  city TEXT,
  region TEXT,
  postal_code TEXT,
  country TEXT,
  status TEXT NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'suspended', 'archived')),
  stripe_customer_id TEXT UNIQUE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX members_email_unique
  ON members(email COLLATE NOCASE)
  WHERE email IS NOT NULL AND email <> '';

CREATE TABLE memberships (
  id TEXT PRIMARY KEY NOT NULL,
  member_id TEXT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
  legacy_membership_id TEXT UNIQUE,
  membership_type TEXT NOT NULL,
  status TEXT NOT NULL
    CHECK (status IN ('pending', 'active', 'expired', 'cancelled', 'suspended')),
  starts_on TEXT,
  expires_on TEXT,
  auto_renew INTEGER NOT NULL DEFAULT 0 CHECK (auto_renew IN (0, 1)),
  stripe_subscription_id TEXT UNIQUE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX memberships_member_id_idx ON memberships(member_id);
CREATE INDEX memberships_status_expiry_idx ON memberships(status, expires_on);

CREATE TABLE item_types (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL UNIQUE,
  parent_id TEXT REFERENCES item_types(id) ON DELETE SET NULL
);

CREATE TABLE categories (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE items (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_item_id TEXT UNIQUE,
  name TEXT NOT NULL,
  item_type_id TEXT REFERENCES item_types(id) ON DELETE SET NULL,
  home_location_id TEXT REFERENCES locations(id) ON DELETE RESTRICT,
  current_location_id TEXT REFERENCES locations(id) ON DELETE RESTRICT,
  shelf_code TEXT,
  manufacturer TEXT,
  model TEXT,
  serial_number TEXT,
  service_status TEXT NOT NULL DEFAULT 'active'
    CHECK (service_status IN ('active', 'retired', 'lost')),
  manually_unavailable INTEGER NOT NULL DEFAULT 0
    CHECK (manually_unavailable IN (0, 1)),
  in_transit INTEGER NOT NULL DEFAULT 0 CHECK (in_transit IN (0, 1)),
  historical_cost_minor INTEGER CHECK (historical_cost_minor >= 0),
  replacement_cost_minor INTEGER CHECK (replacement_cost_minor >= 0),
  cost_currency TEXT NOT NULL DEFAULT 'GBP',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX items_home_location_idx ON items(home_location_id);
CREATE INDEX items_current_location_idx ON items(current_location_id);
CREATE INDEX items_type_idx ON items(item_type_id);

CREATE TABLE item_categories (
  item_id TEXT NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (item_id, category_id)
);

CREATE TABLE maintenance_records (
  id TEXT PRIMARY KEY NOT NULL,
  item_id TEXT NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  maintenance_type TEXT NOT NULL,
  status TEXT NOT NULL
    CHECK (status IN ('scheduled', 'due', 'in_progress', 'completed', 'cancelled')),
  due_on TEXT,
  completed_at TEXT,
  next_due_on TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX maintenance_item_status_idx
  ON maintenance_records(item_id, status, due_on);

CREATE TABLE reservations (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_reservation_id TEXT UNIQUE,
  member_id TEXT NOT NULL REFERENCES members(id) ON DELETE RESTRICT,
  location_id TEXT NOT NULL REFERENCES locations(id) ON DELETE RESTRICT,
  starts_at TEXT NOT NULL,
  ends_at TEXT NOT NULL,
  fulfillment_method TEXT,
  status TEXT NOT NULL
    CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled', 'completed')),
  notes TEXT,
  admin_notes TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX reservations_member_dates_idx
  ON reservations(member_id, starts_at, ends_at);
CREATE INDEX reservations_location_dates_idx
  ON reservations(location_id, starts_at, ends_at);

CREATE TABLE reservation_items (
  id TEXT PRIMARY KEY NOT NULL,
  reservation_id TEXT NOT NULL REFERENCES reservations(id) ON DELETE CASCADE,
  item_id TEXT NOT NULL REFERENCES items(id) ON DELETE RESTRICT,
  UNIQUE (reservation_id, item_id)
);

CREATE INDEX reservation_items_item_id_idx ON reservation_items(item_id);

CREATE TABLE loans (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_loan_id TEXT UNIQUE,
  member_id TEXT NOT NULL REFERENCES members(id) ON DELETE RESTRICT,
  item_id TEXT NOT NULL REFERENCES items(id) ON DELETE RESTRICT,
  reservation_item_id TEXT REFERENCES reservation_items(id) ON DELETE SET NULL,
  checked_out_at TEXT NOT NULL,
  due_at TEXT NOT NULL,
  checked_in_at TEXT,
  checked_out_location_id TEXT REFERENCES locations(id) ON DELETE RESTRICT,
  checked_in_location_id TEXT REFERENCES locations(id) ON DELETE RESTRICT,
  renewal_count INTEGER NOT NULL DEFAULT 0 CHECK (renewal_count >= 0),
  status TEXT NOT NULL DEFAULT 'checked_out'
    CHECK (status IN ('checked_out', 'returned', 'lost', 'cancelled')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (status <> 'returned' OR checked_in_at IS NOT NULL)
);

CREATE INDEX loans_item_status_idx ON loans(item_id, status, due_at);
CREATE INDEX loans_member_status_idx ON loans(member_id, status, due_at);

CREATE TABLE transactions (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_transaction_id TEXT UNIQUE,
  member_id TEXT REFERENCES members(id) ON DELETE SET NULL,
  occurred_at TEXT NOT NULL,
  transaction_type_summary TEXT,
  currency TEXT NOT NULL DEFAULT 'GBP',
  opening_balance_minor INTEGER,
  subtotal_minor INTEGER,
  discount_minor INTEGER,
  total_charged_minor INTEGER,
  net_collected_minor INTEGER,
  closing_balance_minor INTEGER,
  processor_fee_minor INTEGER,
  application_fee_minor INTEGER,
  payment_method TEXT,
  payment_issue TEXT,
  provider_reference TEXT,
  recorded_by TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX transactions_member_date_idx ON transactions(member_id, occurred_at);

CREATE TABLE member_balance_snapshots (
  member_id TEXT NOT NULL REFERENCES members(id) ON DELETE CASCADE,
  captured_at TEXT NOT NULL,
  balance_minor INTEGER NOT NULL,
  currency TEXT NOT NULL DEFAULT 'GBP',
  PRIMARY KEY (member_id, captured_at)
);

CREATE TABLE gift_certificates (
  id TEXT PRIMARY KEY NOT NULL,
  legacy_gift_certificate_id TEXT UNIQUE,
  purchased_by_member_id TEXT REFERENCES members(id) ON DELETE SET NULL,
  purchaser_name TEXT,
  purchaser_email TEXT,
  recipient_name TEXT,
  recipient_email TEXT,
  message TEXT,
  gift_type TEXT,
  value_minor INTEGER NOT NULL CHECK (value_minor >= 0),
  currency TEXT NOT NULL DEFAULT 'GBP',
  status TEXT NOT NULL DEFAULT 'issued'
    CHECK (status IN ('issued', 'redeemed', 'cancelled', 'expired')),
  redeemed_at TEXT,
  redeemed_by_member_id TEXT REFERENCES members(id) ON DELETE SET NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
