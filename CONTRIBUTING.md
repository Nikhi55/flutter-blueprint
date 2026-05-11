# Contributing to flutter_blueprint

Thanks for your interest in improving the brick! This doc covers how to set up locally, test changes, and submit a PR.

## Local setup

```bash
# 1. Clone
git clone https://github.com/Nikhi55/flutter-blueprint
cd flutter-blueprint

# 2. Install Flutter (stable channel) and Mason CLI
dart pub global activate mason_cli

# 3. Validate the brick parses
cd brick/hooks && dart pub get && cd ../..
mason get  # uses workspace mason.yaml at repo root
```

## Testing your changes

The brick has **16 generation scenarios** (2 state mgmt × 2 cache × 2 responsive × 2 debug). Every brick template change should pass them all.

### Run a single scenario

```bash
scripts/test_scenario.sh \
  --state-management riverpod \
  --include-cache true \
  --include-responsive true \
  --include-debug true
```

### Run the full matrix (~25 min locally)

```bash
scripts/test_all_scenarios.sh
```

### CI

GitHub Actions runs the full matrix automatically on every PR. See `.github/workflows/brick.yml`.

## Repository layout

```
flutter-blueprint/
├── brick/
│   ├── brick.yaml          # Variable schema
│   ├── hooks/
│   │   ├── pre_gen.dart    # Validates inputs, derives use_riverpod/use_bloc booleans
│   │   └── post_gen.dart   # Cleans up unused files, runs flutter pub get + build_runner
│   └── __brick__/          # Mustache template files (this is what gets rendered)
├── example/                # Pre-generated sample (Riverpod + all features)
├── scripts/
│   ├── test_scenario.sh        # Generate + verify ONE scenario
│   └── test_all_scenarios.sh   # Run all 16
└── .github/workflows/brick.yml # CI matrix
```

## Common tasks

### Add a new variable to the brick

1. Edit `brick/brick.yaml` — add var to `vars:` block
2. If it's an enum or boolean affecting code paths, derive a friendly boolean in `brick/hooks/pre_gen.dart` (e.g., `use_X`)
3. Wrap conditional template content with `{{#use_X}}...{{/use_X}}` in `brick/__brick__/`
4. Add it to the GitHub Actions matrix in `.github/workflows/brick.yml` so CI tests both branches
5. Update README and brick README

### Add a new file that should only ship for some variants

Two options:
- **Inline `{{#use_X}}` block** within an existing file
- **Whole-file inclusion** — put it in `__brick__/` normally, then add to `brick/hooks/post_gen.dart` deletion logic so it's removed when not selected

(Mason doesn't support `/` inside Mustache filenames on macOS, so we use post_gen for whole-file conditionals.)

### Update the example

```bash
rm -rf example
mason make flutter_blueprint \
  -c <(echo '{"project_name":"flutter_blueprint_example","org_name":"com.flutter_blueprint.example","state_management":"riverpod","include_cache":true,"include_responsive":true,"include_debug":true,"base_url":"https://api.example.com"}') \
  -o ./example
```

Then commit the result. Reviewers will check the example for drift against `brick/__brick__/` during PR review.

## PR process

1. Branch off `main`
2. Make changes; run `scripts/test_all_scenarios.sh` locally
3. Open PR; fill in the template
4. CI must pass (the 16-scenario matrix takes ~10 min on GitHub-hosted runners)
5. Squash + merge

## Reporting bugs

Open a GitHub issue with:
- Output of `mason --version` and `flutter --version`
- The variable values you used
- The full output of `mason make ...`
- What you expected vs. what happened
