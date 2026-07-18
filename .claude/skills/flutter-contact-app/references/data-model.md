# Data Model

## SQLite schema (`contact_app.db`, created in `DBHelper._initDB`)

```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  passwordHash TEXT NOT NULL,
  imagePath TEXT,
  jobTitle TEXT,
  phone TEXT
);

CREATE TABLE contacts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  department TEXT,
  division TEXT,
  localNumbers TEXT,   -- comma-joined list
  mobileNumbers TEXT,  -- comma-joined list
  emails TEXT,         -- comma-joined list
  imagePath TEXT
);
```

There is no migration system yet (`onCreate` only, `version: 1`). If you
change the schema:

1. Bump `version` in `openDatabase(...)`.
2. Add an `onUpgrade` callback with `ALTER TABLE` statements (sqflite runs
   `onUpgrade` when the on-device version is lower than the new one).
3. Update `Contact.toMap`/`fromMap` or `UserProfile.toMap`/`fromMap` to
   match.
4. Update this file.

## Why comma-joined strings for list fields

`localNumbers`, `mobileNumbers`, `emails` are stored as a single
comma-joined `TEXT` column rather than a child table, because:
- Order doesn't need independent metadata (no "label" like "home"/"work"
  per number in the current design).
- It keeps `ContactService`/`DBHelper` simple (no joins, no cascade
  deletes).

**If the user asks for labeled numbers/emails** (e.g. "home" vs "work") or
per-entry ordering guarantees beyond list order, that's a real schema change:
move to a child table (`contact_numbers(contact_id, type, value)`) rather
than trying to encode a label into the comma-joined string. Flag this as a
larger change before doing it.

`Contact._split` / the join logic assumes values never contain a literal
comma. Phone numbers and emails realistically won't, so this is safe as-is;
don't remove the assumption without adding a real delimiter/escaping
strategy.

## Model classes

Both `Contact` and `UserProfile` (in `lib/models/`) follow the same shape:

- Nullable `id` (null before insert, set after `DBHelper.insertX` returns the
  new rowid).
- `copyWith(...)` with a `bool clearImage = false` escape hatch, because
  `imagePath: null` in a normal `copyWith` call means "keep the old value,"
  not "clear it" — `clearImage: true` is how you explicitly remove a photo.
  Follow this pattern for any other nullable field that needs an explicit
  "clear" action later.
- `toMap()` / `factory X.fromMap(Map<String, dynamic>)` for sqflite
  round-tripping.
- A computed `initials` getter used by `AppAvatar` as the fallback when
  there's no image.

## Passwords

`AuthService._hashPassword` uses `sha256` from the `crypto` package,
unsalted. This is acceptable for a fully local, offline account store (no
server, no shared database), but if this app ever gains a backend or shared
storage, switch to a salted KDF (bcrypt/argon2/scrypt) server-side — don't
just keep sha256 in that scenario.
