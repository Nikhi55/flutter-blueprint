## What

<!-- Describe the change in 1-2 sentences. -->

## Why

<!-- The problem this solves or the value it adds. -->

## Brick changes checklist

- [ ] If brick template files changed: ran `scripts/test_all_scenarios.sh` locally and all 16 pass
- [ ] If `brick.yaml` schema changed: bumped brick version, updated README, updated `pre_gen.dart` if new vars need derived booleans
- [ ] If `pubspec.yaml` template changed: verified deps resolve in both Riverpod and Bloc variants
- [ ] If `post_gen.dart` changed: tested error paths (e.g., what happens if `flutter pub get` fails?)
- [ ] If user-facing behavior changed: regenerated `example/` and committed the diff
- [ ] If a new feature toggle was added: added a new column to the test matrix in `.github/workflows/brick.yml`

## Test plan

<!-- How did you verify this? Local matrix run? Generated app + ran on device? -->

## Related issues

<!-- Closes #N -->
