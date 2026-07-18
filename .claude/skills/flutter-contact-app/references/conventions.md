# Conventions

## Forms

Every add/edit screen (`ContactEditScreen`, `ProfileEditScreen`,
`LoginScreen`, `RegisterScreen`) follows this shape:

- `GlobalKey<FormState> _formKey` on a `Form` wrapping a `ListView` (edit
  screens) or `Column` inside `SingleChildScrollView` (auth screens).
- Each field is a `TextFormField` with a `validator` returning a
  user-readable string or `null`.
- A single local `bool _saving` (or `_loading`) flag disables the primary
  button and swaps its child for a small `CircularProgressIndicator` while an
  async save/auth call is in flight.
- On success, `Navigator.pop` (edit screens) back to the caller, which is
  listening via `Consumer`/`context.watch` and will reflect the change
  automatically — screens never need to manually refresh a list after
  popping.
- On failure, set a local `String? _error` and render it in the error color
  (`Theme.of(context).colorScheme.error`) rather than a dialog, except for
  destructive confirmations (delete contact, log out), which use
  `showDialog` + `AlertDialog`.

## Repeatable fields (numbers, emails)

`MultiFieldEditor` (in `widgets/`) takes a `List<TextEditingController>` plus
`onAdd`/`onRemove` callbacks — the parent screen owns the controllers list in
its `State` and calls `setState` inside those callbacks to mutate it. Always
`dispose()` every controller in the list. If you need a new repeatable field
type, reuse this widget rather than writing bespoke add/remove UI.

## Images

- Picked via `image_picker`, `ImageSource.gallery`, `imageQuality: 80`.
- Stored as a raw local file path string (`imagePath` field) — no copying
  into app-managed storage, no cloud upload. This is fine for a local-only
  app; if the user asks for photo persistence across reinstalls/devices,
  that's a bigger change (needs either copying into app support directory at
  minimum, or real upload).
- Rendered via `AppAvatar`, which checks `File(imagePath).existsSync()`
  before trying to render it, falling back to initials otherwise — always
  route new avatar UI through this widget instead of raw `CircleAvatar`.

## Theming & styling

- Never hardcode a `Color` in a screen/widget — pull from
  `Theme.of(context).colorScheme`.
- Corner radii are consistently ~12–18px (`AppTheme` sets this on cards,
  inputs, buttons, chips, FAB). Match this radius range for any new
  container/card rather than introducing sharp corners or a different
  radius scale.
- `Card` is the default container for grouped content (contact detail
  sections, profile card, settings list). Prefer `Card` + `ListTile`/`Column`
  over raw `Container` + `BoxDecoration` when the content is "a labeled group
  of stuff," to stay visually consistent.

## Naming & structure

- One screen = one file, named `<thing>_screen.dart` or `<thing>_tab.dart`
  for the two tab roots.
- Private helper widgets that are only used within one screen file are kept
  in that same file as `_PascalCase` classes (see `_ContactTile`,
  `_SectionCard`, `_ActionRow` in `contact_detail_screen.dart`). Only promote
  a widget to `lib/widgets/` once it's reused across ≥2 screens.
- Async service methods return either `void`/`Future<void>` (mutating
  operations that call `notifyListeners()`) or a small result type like
  `AuthResult` (for operations that can fail with a user-facing reason).
  Don't throw exceptions across the service boundary for expected failure
  cases (wrong password, duplicate email, etc.) — return a result object
  instead so the UI can show a message without a try/catch.

## Search

`Contact.matches(String keyword)` is the single source of truth for what
"search" means — case-insensitive substring match against `name`,
`department`, `division`. `ContactService.filtered` calls this per contact.
If asked to add more searchable fields, extend this method; don't duplicate
matching logic in the screen.

## Null-safety / defensive UI

- `ContactDetailScreen` looks up the contact by id from the live
  `ContactService.all` list on every rebuild (via `Consumer`) rather than
  holding a stale `Contact` copy — this is what makes edits/deletes reflect
  immediately without manual refresh, and it's why the screen defensively
  pops itself if the id disappears (e.g. after a delete). Follow this
  "look up by id, don't cache the object" pattern for any screen that shows
  a single mutable item.
