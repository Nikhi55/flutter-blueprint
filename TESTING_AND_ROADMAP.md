# flutter_blueprint — Testing Strategy & Roadmap

## Where we are (v2.0.0)

- ✅ Mason brick on `main`, v1 CLI preserved at `v1.0.0` tag
- ✅ Pushed to `Nikhi55/flutter-blueprint` (private)
- ✅ 6 manual generation scenarios verified clean (`flutter analyze` = 0 issues)
- ✅ Pre-gen hook validates `project_name`, `org_name`, derives helper booleans
- ✅ Post-gen hook deletes unused variant files, runs `pub get` + `build_runner` + `format`
- ✅ `example/` directory committed (Riverpod + all features) for browsing
- ❌ **Zero automated tests** — both for the brick and for the generated app
- ❌ **Zero CI/CD** — no GitHub Actions, no automated regression coverage
- ❌ **Brick is on private GitHub only** — not on brickhub.dev

## Risk surface

| Area | Risk | Severity |
|---|---|---|
| Brick generation across 16 combos | Untested except for 6 manual runs | **High** |
| Generated app `flutter test` | No tests exist in template | **High** |
| Generated app actually `flutter run`s on device | Never verified | **High** |
| Post-gen hook silent failures (`pub get`, `build_runner`) | Logs warning, continues anyway | **Medium** |
| Edge-case inputs (long names, special chars, unusual orgs) | Pre-gen regex may pass invalid Mason input | **Medium** |
| Dep version drift (Riverpod 4, freezed 4, etc.) | No alerting | **Medium** |
| Brick rendering on Windows | Path separators, line endings, hooks portability | **Medium** |
| Stale `example/` after brick changes | Drifts from current template | **Low** (cosmetic) |

---

## Phase A — Stabilize for v2.1 (immediate)

### A1. Brick generation matrix (CI-driven)

Test all **16 core scenarios** automatically:
- 2 state mgmt × 2 cache × 2 responsive × 2 debug = 16

For each scenario, verify:
1. `mason make` exits with code 0
2. Generated project has expected files (and not the unselected ones)
3. `flutter pub get` succeeds
4. `dart run build_runner build` succeeds
5. `flutter analyze` → 0 issues
6. `flutter test` → existing tests pass
7. (Smoke test) `flutter build apk --debug` succeeds for one scenario

**Implementation:** A bash matrix script + GitHub Actions workflow. ~10 min runtime end-to-end on hosted runners.

### A2. Generated-project test suite (in `__brick__/`)

The generated app should ship with **its own** tests so users have a starting point and CI can catch regressions:

- **Domain layer**: unit tests for all use cases (login, signup, forgot password, logout, get current user) using `mocktail`
- **Data layer**: tests for `AuthRepositoryImpl` (network success, failure, offline fallback), `AuthLocalDataSource` (token CRUD)
- **Presentation layer**:
  - `AuthBloc` tests (Bloc variant) using `bloc_test`
  - `AuthNotifier` tests (Riverpod variant) using `ProviderContainer`
- **Widget tests**: `LoginPage` form validation (smoke), `AdaptiveLayout` breakpoint switching (if responsive included)
- **Cache tests** (if include_cache): `SharedPrefsCacheManager` round-trip, expiry
- **Integration smoke**: `app_test.dart` boots app and pumps to first screen

These need Mustache conditionals so the right tests ship per-variant. Roughly 15-20 test files, ~1500 LOC.

### A3. Edge-case input regression suite

Create `brick/test/pre_gen_test.dart` (Mason supports hook tests). Cover:
- `project_name`: `"my_app"` ✓, `"My_App"` ✗, `"1starts"` ✗, `"with-hyphen"` ✗, `"a"` ✓, very long name ✓
- `org_name`: `"com.example"` ✓, `"com"` ✗, `"COM.EXAMPLE"` ✗, `"com.foo-bar"` ✗
- `state_management`: anything other than riverpod/bloc → enum auto-rejects
- `base_url`: empty string, missing `https://`, trailing slash — what does the app do?

### A4. Post-gen hook hardening

- Fail loudly: if `flutter pub get` fails, throw and exit non-zero (currently returns silently)
- Add `flutter --version` precheck — fail with helpful message if Flutter not installed
- Log the working directory at start so users can debug "where did it go?"
- Print git-init suggestion at the end: `git init && git add -A && git commit -m "Initial commit from flutter_blueprint"`

### A5. CI workflow file

`.github/workflows/brick.yml` — runs on PR + main:
1. Setup: Flutter stable, Mason CLI
2. Brick smoke: render Riverpod+all and Bloc+all to `/tmp/`
3. Generated-app verify: analyze + test in each
4. Matrix run: 16 scenarios in parallel jobs (or 4 representative ones to keep runtime sane)

Plus `.github/workflows/example.yml` that regenerates `example/` when brick changes and opens a PR if drifted.

---

## Phase B — Make it public-ready for v2.2

### B1. Documentation polish
- Add screenshots/GIFs of generated app running
- Architecture diagram (data/domain/presentation flow)
- "Adding a new feature" guide with copy-paste DI snippets
- "Migrating from v1" guide for legacy users
- Troubleshooting section (Flutter not found, build_runner fails, etc.)

### B2. Open-source hygiene
- `CONTRIBUTING.md` — how to test brick changes locally
- `CODE_OF_CONDUCT.md`
- Issue templates (bug, feature, brick-output question)
- PR template with checklist (regenerated example, ran 16-scenario matrix, etc.)
- Make repo **public** (currently private)
- Add topics/tags on GitHub for discoverability

### B3. Publish to brickhub.dev
- Create brickhub account
- `mason login`
- `mason publish --directory brick/`
- Update README with `mason add flutter_blueprint` (no flags) instructions

### B4. Multi-platform check
- Verify generation works on Windows (path separators, line endings)
- Verify on Linux CI runners
- Document min Flutter/Dart version explicitly in `brick.yaml`

---

## Phase C — Standout features for v3 (the differentiators)

These are what take the project from "another Flutter starter" to "the one people recommend":

### C1. The deferred premium features (from earlier plan)
- **Analytics hooks**: `AnalyticsService` abstract + `AnalyticsRouteObserver` for GoRouter (+ optional Firebase Analytics integration toggle)
- **Performance monitoring**: `PerformanceMonitor` singleton + Dio interceptor that records request timings
- **Feature generator brick**: a *separate* mason brick (`flutter_blueprint_feature`) that adds new features into existing projects (`mason make flutter_blueprint_feature --name=products`)

### C2. Real production essentials
- **Internationalization (i18n)**: `flutter_localizations` + ARB files, `easy_localization` or built-in `gen_l10n`, with example en/es/fr files
- **App flavors**: dev/staging/prod build configs for both Android (`productFlavors`) and iOS (xcconfig)
- **Deep linking**: GoRouter deep link config + iOS associated domains placeholder + Android intent filters
- **Push notifications scaffold**: pluggable `PushNotificationService` interface (FCM optional toggle)
- **App icons + splash**: `flutter_launcher_icons` + `flutter_native_splash` configured by default

### C3. Developer experience moats
- **Pre-built UI kit**: shimmer loading, empty state, error widget, pull-to-refresh, infinite scroll, custom dialogs (10-15 widgets)
- **Onboarding flow scaffold**: animated splash + multi-page onboarding with skip/dots, first-launch detection
- **Form builder**: declarative form with validation, error states, common field types (email, password, phone)
- **Navigation rails + breadcrumbs** for desktop layouts
- **Theme switcher UI** ready-made (system/light/dark dropdown)

### C4. Quality moats
- **Golden tests**: visual regression tests for the AdaptiveLayout in 3 breakpoints
- **Coverage badge**: `lcov` + GitHub Actions coverage upload (codecov.io)
- **`bloc_test` and `riverpod_test`** examples in the generated test suite
- **Mocktail-based test fixtures** library (`test/helpers/`) so users can copy-paste

### C5. Discovery & adoption
- **Blog post**: write up the v1→v2 Mason conversion journey (technical, useful, drives traffic)
- **Submit to Flutter Awesome** and r/FlutterDev
- **Example apps**: ship 2-3 example apps using the brick (e.g., a notes app, a marketplace) in a separate `examples/` repo
- **Video walkthrough**: 5-min YouTube of running `mason make` and getting a working app

### C6. Stretch ambitions (v4+)
- **Backend brick**: companion `flutter_blueprint_api` brick that scaffolds a Dart Frog/serverpod backend matching the auth contract
- **GraphQL variant**: `state_management: graphql` option using `graphql_flutter`
- **Web/desktop optimizations**: keyboard shortcuts, window menu, system tray for desktop
- **Offline-first sync engine**: replace SyncQueue with a proper CRDT-backed sync (would be a flagship feature)

---

## Deployment plan (concrete checklist)

### Step 1: v2.1 — Hardening (1-2 days)
- [ ] Write `.github/workflows/brick.yml` (matrix CI)
- [ ] Add 5 representative test files in `brick/__brick__/test/` (under appropriate Mustache conditionals)
- [ ] Harden `post_gen.dart` (fail loudly on critical errors, add precheck)
- [ ] Run full 16-scenario matrix locally and on CI
- [ ] Tag `v2.1.0`, push, create release

### Step 2: v2.2 — Public release (1-2 days)
- [ ] Add `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, issue/PR templates
- [ ] Polish README: screenshots, architecture diagram, troubleshooting
- [ ] Add migration guide for v1 users
- [ ] Make repo public on GitHub
- [ ] Submit to brickhub.dev
- [ ] Tag `v2.2.0`

### Step 3: v3 — Standout (2-3 weeks)
Pick 3-5 items from Phase C based on what excites you most. My recommendation:
- C1: feature generator brick (the "wow" factor)
- C2: i18n + flavors + push notifications (real-world essential)
- C3: UI kit (lots of "why doesn't every Flutter starter have this")
- C5: blog post + Flutter Awesome submission

### Step 4: Promote
- Tweet/X thread with the "before/after" code comparison
- Post to r/FlutterDev when v3 ships
- Reach out to a few Flutter YouTubers for review

---

## What I recommend right now

**Don't do all of this at once.** Sequencing matters:

1. **Today / next session**: Build the 16-scenario CI matrix (Step 1 above). Without that, every change risks a regression. ~3 hours work.
2. **Next**: Add a small but representative test suite to `__brick__/test/` so generated apps ship with examples. ~4 hours.
3. **Then**: Make repo public + submit to brickhub.dev. Cheap and high-leverage. ~1 hour.
4. **Then**: Pick ONE C-tier feature and ship it cleanly as v3.0.0 (i18n is the highest-value/lowest-risk).

The trap to avoid: building 5 features in parallel and shipping none. Better to ship v2.1 → v2.2 → v3.0 sequentially, each one production-quality.
