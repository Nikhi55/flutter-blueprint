# 1.2.1

- README: clarify that brickhub.dev is currently invite-only and lead with the git URL install method.

# 1.2.0

- Generated projects now ship with `docs/ARCHITECTURE.md`, `docs/ADDING_A_FEATURE.md`, `docs/STATE_MANAGEMENT.md`, and a top-level `README.md` with a Mermaid architecture diagram.
- Key source files have onboarding banner comments explaining their purpose and where to edit.

# 1.1.0

- Generated projects now ship with a starter test suite (`Validators`, `LoginUsecase`, smoke widget test).
- Email validator now accepts plus-aliases (e.g. `user+tag@example.com`).
- Tighter email regex: `{2,}` TLDs (was `{2,4}`) so `.engineer`, `.company`, etc. validate.

# 1.0.0

- Initial release of the flutter_blueprint Mason brick.
- Variables: project_name, org_name, state_management (riverpod/bloc), include_cache, include_responsive, include_debug, base_url.
- Generates a Flutter project with Clean Architecture, GoRouter, Dio + Retrofit, Freezed, theming, env config, and an authentication feature.
- Optional features: offline cache layer, responsive layout helpers, in-app debug overlay.
