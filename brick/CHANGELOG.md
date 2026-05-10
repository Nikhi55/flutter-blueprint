# 1.1.0

- Generated projects now ship with a starter test suite (`Validators`, `LoginUsecase`, smoke widget test).
- Email validator now accepts plus-aliases (e.g. `user+tag@example.com`).
- Tighter email regex: `{2,}` TLDs (was `{2,4}`) so `.engineer`, `.company`, etc. validate.

# 1.0.0

- Initial release of the flutter_blueprint Mason brick.
- Variables: project_name, org_name, state_management (riverpod/bloc), include_cache, include_responsive, include_debug, base_url.
- Generates a Flutter project with Clean Architecture, GoRouter, Dio + Retrofit, Freezed, theming, env config, and an authentication feature.
- Optional features: offline cache layer, responsive layout helpers, in-app debug overlay.
