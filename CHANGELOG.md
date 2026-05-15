# Changelog

## 2.3.0 (Public launch)

- Repository made public on GitHub with 11 discoverability topics.
- Description updated to reflect Mason brick reality (was stale, mentioning v1 CLI).
- README install order reworked: git URL is now the recommended path; brickhub.dev section explains the closed-alpha status with a link to the access form.
- Brick CHANGELOG: bumped to 1.2.1 with the same README clarification.
- End-to-end smoke test from public git URL verified working: `mason add` + `mason make` produces a clean Flutter project (analyze 0 issues, 14 tests pass).

## 2.2.0 (Onboarding)

- Generated projects ship with `docs/ARCHITECTURE.md`, `docs/ADDING_A_FEATURE.md`, `docs/STATE_MANAGEMENT.md`, and a `README.md` (with a Mermaid architecture diagram). Users have a clear path from "cloned" to "shipping" without reading our repo.
- Key generated files (`main.dart`, `app.dart`, DI files, theme, router, env, failures, use case base, auth repository impl, login page, auth remote data source) now have banner comments explaining what they are and what to edit.
- Brick version bumped to 1.2.0.

## 2.1.0 (Stabilization)

- **CI matrix**: GitHub Actions now runs the full 16-scenario brick generation matrix on every PR (2 state mgmt × 2 cache × 2 responsive × 2 debug). Each scenario verifies `mason make` + `flutter pub get` + `build_runner` + `flutter analyze` + `flutter test`.
- **APK build smoke**: One representative scenario also runs `flutter build apk --debug` so build-time issues surface in CI.
- **Generated projects ship with tests**: `validators_test.dart`, `login_usecase_test.dart`, and a `widget_test.dart` smoke test now ship in every generated project's `test/` directory.
- **Local test scripts**: `scripts/test_scenario.sh` and `scripts/test_all_scenarios.sh` for running the matrix locally before pushing.
- **Email validator improvements**: now accepts plus-aliases (`user+tag@domain.com`) and longer TLDs (`.engineer`, `.company`).
- **Contributor docs**: `CONTRIBUTING.md` covers local setup, testing flow, and PR process. PR template added.

## 2.0.0 (Mason brick)

- Converted from a clone-and-run project into a Mason brick.
- Run `mason make flutter_blueprint` to generate a clean project with zero IDE errors.
- All v1 features preserved: Clean Architecture, Riverpod/Bloc, optional offline cache, responsive layout, debug overlay, auth feature.
- Three install methods: brickhub.dev, git URL, local path.

## 1.0.0

- Initial release as a clone-and-run boilerplate with custom CLI.
- Available at the `v1.0.0` git tag.
