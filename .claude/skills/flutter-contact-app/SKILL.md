---
name: flutter-contact-app
description: Use this whenever working on the Contact App Flutter project — adding or editing screens, models, services, or widgets; fixing bugs; extending the contacts/profile/auth features; or restyling the UI. Contains the project's architecture, file map, state-management pattern, data model, and conventions so new code matches the existing style instead of introducing a different pattern. Always consult this before creating a new screen, model, or service in this repo, and before changing theming, storage, or the call/email launcher behavior.
---

# Flutter Contact App — Project Skill

This is a local-first Flutter contact management app: login/register, a
contacts tab with search, a profile tab, and native call/email integration.
This skill captures how it's built so future changes stay consistent.

Read `references/architecture.md` and `references/conventions.md` before
making non-trivial changes. Read `references/data-model.md` before touching
`Contact`, `UserProfile`, or the SQLite schema. Read `references/roadmap.md`
for known gaps and likely next asks.

## Quick orientation

```
lib/
  models/       Contact, UserProfile — plain data classes with toMap/fromMap
  services/     DBHelper (sqflite), AuthService, ContactService,
                ThemeService, LauncherService — all ChangeNotifier except
                DBHelper and LauncherService (stateless helpers)
  screens/      One file per screen, paired as list + edit where relevant
  widgets/      AppAvatar, MultiFieldEditor — shared building blocks
  theme/        AppTheme — Material 3 light/dark, single seed color
```

State management: **provider** (`ChangeNotifierProvider` + `context.read` /
`context.watch` / `Consumer`). Do not introduce Bloc, Riverpod, GetX, or
`setState`-only globals — stay consistent with the existing pattern.

Storage: **sqflite** for `contacts` and `users` tables (see
`references/data-model.md` for schema), **shared_preferences** for session
(`logged_in_user_id`) and theme (`dark_mode_enabled`). There is no backend —
"login/register" is a local, on-device account store. Don't silently add a
network layer; if the user asks for sync/multi-device, flag that it's a
bigger change (new auth model, hosted DB) before implementing.

## Core conventions (see `references/conventions.md` for full detail)

- Multi-value fields (mobile numbers, local numbers, emails) are edited with
  the shared `MultiFieldEditor` widget — a list of `TextEditingController`s
  with add/remove rows. Reuse it for any new repeatable-field list; don't
  hand-roll another pattern.
- Avatars (contact photo or profile photo) always go through `AppAvatar`,
  which falls back to initials when there's no image. Pass `onTap` only on
  edit screens to show the camera-badge affordance.
- Every add/edit screen uses a `GlobalKey<FormState>`, `TextFormField` with
  `validator`, and a single primary `ElevatedButton` at the bottom that shows
  a `CircularProgressIndicator` while saving. Match this shape for new forms.
- Search matches if the query is a case-insensitive substring of **name OR
  department OR division** (`Contact.matches`). If the user asks to extend
  search to other fields (e.g. phone/email), extend `matches`, not the UI
  layer.
- Calling/emailing always goes through `LauncherService` (`tel:` / `mailto:`
  via `url_launcher`, `LaunchMode.externalApplication`), with a snackbar
  fallback on failure. Don't call `url_launcher` directly from a screen.
- Theming: colors/shapes come from `AppTheme` (Material 3,
  `ColorScheme.fromSeed`). Don't hardcode colors in screens/widgets — use
  `Theme.of(context).colorScheme`.

## Adding a new screen/model/service — checklist

1. **Model**: plain class in `lib/models/`, with `toMap`/`fromMap` (see
   `Contact`/`UserProfile` for the pattern: nullable `id`, `copyWith`, list
   fields serialized as comma-joined strings if stored in SQLite).
2. **Service**: if it needs to notify the UI of changes, extend
   `ChangeNotifier` and register it in `main.dart`'s `MultiProvider`. If it's
   a stateless helper (like `LauncherService`), keep it as static methods.
3. **Screen**: one file in `lib/screens/`. Use `Scaffold` + `AppBar`. Reuse
   `AppAvatar`/`MultiFieldEditor` where the shape fits. Wire navigation with
   `Navigator.push(MaterialPageRoute(builder: (_) => ...))` — no named routes
   are used in this project, keep it that way unless the user asks for deep
   linking.
4. **Wire it up**: if it's reachable from a tab, add it to `HomeScreen`'s
   `_tabs` (only 2 destinations today: Contacts, Profile) or from an
   existing screen's navigation.
5. Update `references/data-model.md` if you changed the SQLite schema, and
   bump `references/roadmap.md` if you closed a known gap.

## Environment note

This sandbox does not have the Flutter SDK installed, so code here is
written carefully but not compiled/run in-session. When making changes,
double-check imports, const-correctness, and null-safety by reading the
surrounding file rather than assuming a build will catch it. If the user has
Flutter available (Claude Code on their machine, or they report errors back),
prefer `flutter analyze` / `flutter run` feedback over guessing.
