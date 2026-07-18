# Architecture

## Layers

```
UI (screens/, widgets/)
   │  context.read<X>() to call methods, context.watch<X>() / Consumer<X> to rebuild
   ▼
Services (services/) — ChangeNotifier, hold in-memory state + talk to storage
   │
   ▼
Storage — DBHelper (sqflite) for contacts/users, shared_preferences for
          session + theme flag
```

There is no repository/use-case layer beyond this — the app is small enough
that services own both state and persistence calls directly. Don't add a
separate "repository" abstraction unless the app grows enough to need
swappable data sources (e.g. real backend sync).

## App entry & routing (`main.dart`)

- `ContactApp` sets up a `MultiProvider` with three `ChangeNotifierProvider`s:
  `AuthService`, `ContactService`, `ThemeService`.
- `AuthService..restoreSession()` and `ThemeService..load()` run immediately
  on provider creation (cascade `..` calls) to restore persisted state before
  the first frame that matters.
- `_AuthGate` is the single routing decision point: while
  `AuthService.isInitializing` is true it shows a spinner; otherwise it shows
  `HomeScreen` if `isLoggedIn`, else `LoginScreen`. There is no named-route
  table — screens are pushed imperatively with `Navigator.push`.
- Logging out doesn't need explicit navigation: `AuthService.logout()` clears
  `_currentUser` and calls `notifyListeners()`, which flips `_AuthGate` back
  to `LoginScreen` automatically (it's the same widget tree, just a
  conditional swap based on `context.watch<AuthService>()`).

## Session & persistence

- **Session**: `SharedPreferences` key `logged_in_user_id` (int). Set on
  login/register success, cleared on logout, read once on app start by
  `restoreSession()`.
- **Theme**: `SharedPreferences` key `dark_mode_enabled` (bool), read by
  `ThemeService.load()`, written by `ThemeService.setDark()`.
- **Contacts & users**: single SQLite database `contact_app.db` opened via
  `sqflite`, lazily created on first access in `DBHelper.database` (getter
  with a cached `Database?`). Two tables: `users`, `contacts` — see
  `data-model.md`.

## Screen map

| Screen | File | Reached from |
|---|---|---|
| Login | `screens/login_screen.dart` | `_AuthGate` when logged out |
| Register | `screens/register_screen.dart` | Login screen "Register" link |
| Home (tab shell) | `screens/home_screen.dart` | `_AuthGate` when logged in |
| Contacts tab | `screens/contacts_tab.dart` | Home tab 0 |
| Contact detail | `screens/contact_detail_screen.dart` | Tapping a contact tile |
| Contact add/edit | `screens/contact_edit_screen.dart` | FAB or app-bar "+" on Contacts tab (add); edit icon on Contact detail (edit) — same widget handles both via optional `existing` param |
| Profile tab | `screens/profile_tab.dart` | Home tab 1 |
| Profile edit | `screens/profile_edit_screen.dart` | "Edit Profile" button on Profile tab |

`HomeScreen` uses an `IndexedStack` (not `PageView`/`TabBarView`) so both tabs
stay alive and don't rebuild/lose scroll position when switching.

## Why provider (not Bloc/Riverpod)

Kept intentionally simple: three small `ChangeNotifier`s, no code
generation, no extra build step. If the project grows a lot (many more
entities, complex async pipelines), Riverpod would be a reasonable
migration, but don't introduce a second state-management library alongside
provider — pick one and convert everything, and only do that if the user
explicitly asks for it.
