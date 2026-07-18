# Known Gaps & Likely Next Asks

Keep this file updated as things are added — remove items once closed, add
new ones as they come up in conversation with the user.

## Known limitations (by design, for a local-only v1)

- **No backend / no multi-device sync.** Login/register manage a local
  on-device SQLite `users` table. If asked for "sync across devices" or
  "share contacts with my team," that's a real backend + auth provider
  addition, not a small tweak — say so before starting.
- **No labeled numbers/emails** ("home" vs "work" vs "other") — see
  `data-model.md` for what changing this actually requires.
- **No import from device contacts / export (vCard, CSV).** Would need the
  `contacts_service`/`flutter_contacts` package (device permission) or
  `file_picker` + a vCard parser for import/export respectively.
- **No contact grouping/favorites/alphabet index** in the list — currently a
  flat alphabetically-sorted `ListView`.
- **Passwords are unsalted SHA-256**, fine for local-only, not fine if a
  backend is added later (see `data-model.md`).
- **Images aren't copied into app storage** — if the OS reclaims the picked
  file's original path (e.g. some Android gallery apps), the image can go
  missing. `AppAvatar` already degrades gracefully to initials in that case,
  but a more robust version would copy the file into
  `getApplicationDocumentsDirectory()` on pick.
- **No automated tests.** No widget/unit tests exist yet. If the user asks
  for tests, `ContactService`/`AuthService`/`Contact.matches` are the most
  valuable and easiest to unit-test (pure logic, no widget tree needed);
  screens would need `sqflite_common_ffi` or a mocked `DBHelper` to test
  without a real device/emulator.
- **Not verified against a real Flutter build** — this project was authored
  in a sandbox without the Flutter SDK. First time you have `flutter`
  available, run `flutter pub get && flutter analyze` and fix whatever
  surfaces before trusting the code blindly.

## Things to ask the user about before assuming, if they come up

- If they want per-number labels → confirm whether it's just a label string
  or needs to affect sort/display order too.
- If they want dark mode to follow system setting instead of a manual toggle
  → straightforward (`ThemeMode.system` + drop the switch, or keep both), but
  ask which they want since the current toggle is an explicit user choice.
- If they want search to include phone/email too → cheap, just extend
  `Contact.matches`; confirm they still want it to stay substring/
  case-insensitive.
