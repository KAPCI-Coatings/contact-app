# Contact App — instructions for Claude

Before making changes in this repo, read
`.claude/skills/flutter-contact-app/SKILL.md` and its `references/` files
(`architecture.md`, `conventions.md`, `data-model.md`, `roadmap.md`). They
describe the state-management pattern (provider), the SQLite schema, the
shared widgets (`AppAvatar`, `MultiFieldEditor`), and the form/navigation
conventions this app already follows — new screens, models, and services
should match them rather than introduce a different pattern.

Quick facts:
- Flutter, Material 3, `provider` for state, `sqflite` + `shared_preferences`
  for local storage, `url_launcher` for `tel:`/`mailto:`, `image_picker` for
  photos. No backend — this is a fully local/offline app.
- `flutter create .` has not been run in this checkout — `android/`/`ios/`
  folders don't exist yet. See `README.md` for first-run setup and the
  native permissions `url_launcher`/`image_picker` need.
- No automated tests exist yet; see `references/roadmap.md` for what's worth
  testing first if asked.

If a request implies a bigger architectural change (real backend, auth
provider, labeled multi-value fields, contact import/export), flag that
it's a larger change and confirm scope before diving in — see
`references/roadmap.md` for specifics on each of these.
