# nutri-tracker

Design and implementation plan for an Android nutrition tracker modelled on FatSecret, aimed at the Russian market. Planned stack: Flutter, Riverpod, Drift (SQLite).

**Status: design stage. This repository contains specification and planning documents only; there is no application code yet.**

## Planned scope (v1)

- User profile and a daily calorie and macro target (Mifflin-St Jeor BMR, activity factor, goal).
- Local reference of Russian food products and food search.
- Barcode scanning (EAN-13 / UPC-A) and Chestny Znak (Data Matrix) scanning, with a lookup cascade: local database, then Open Food Facts, then a custom-product form.
- Food diary by meal (breakfast, lunch, dinner, snack) with daily progress against targets.
- Custom products, custom dishes and recipes with computed nutrition.
- Weight tracking with a chart, water tracking, activity tracking.
- Offline-first: only the Open Food Facts lookup needs a network. The data schema carries sync fields (`id`, `updated_at`, `is_dirty`, `is_deleted`) so cloud sync can be added later.

Explicitly out of scope for v1: cloud sync and accounts, social features, a recipe catalog, importing from other trackers, home-screen widgets, iOS builds.

## Documents

| Document | Contents |
| --- | --- |
| [Design spec](docs/superpowers/specs/2026-06-23-fatsecret-android-app-design.md) | Goals, tech stack, MVP scope, feature-first architecture, Drift data model, data sources, scanning flow, target calculation, screens, error handling, testing, open questions |
| [Phase 1 plan](docs/superpowers/plans/2026-06-23-fatsecret-phase-1-foundation.md) | Task-by-task plan for phase 1: project skeleton, goal calculator (TDD), Drift schema for all v1 tables, profile repository, app shell, profile screen and a dashboard with target rings |

## Open questions

Tracked in section 14 of the design spec: the source and license of the Russian base-products dataset, edge cases of the Chestny Znak Data Matrix format, and Open Food Facts API terms.

## License

MIT. See [LICENSE](LICENSE).
