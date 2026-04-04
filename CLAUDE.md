# Motif

Recurring fragments for Ruby on Rails apps. A monorepo of loosely coupled gems
providing building blocks for websites — not a CMS, but a collection of tools.

## Architecture

- **Monorepo layout**: each gem lives in its own top-level directory (e.g.
  `breadcrumbs/`). Each directory contains a `.gemspec`, `Gemfile`, `lib/`, and
  `test/` (being migrated to `spec/` with rspec).
- **Gem naming**: gems are named `motif-<feature>` (e.g. `motif-breadcrumbs`).
  Ruby namespace is `Motif::<Feature>`.
- **Root Gemfile**: the root `Gemfile` references each gem via `path:` for
  development. Shared dev dependencies (rubocop, sorbet, tapioca) live here.
- **Loose coupling**: gems should not depend on each other. Each gem declares
  its own dependencies in its `.gemspec`.

## Compatibility

- Ruby >= 3.4
- Rails 8.0 and 8.1
- Each gem depends on `rails >= 8.0`

## Testing

- **Framework**: rspec. Existing minitest tests are being migrated to rspec.
  All new tests must use rspec.
- **Running tests**: `bin/test` runs the full suite from the root.
  Per-gem tests can be run from within the gem directory.
- **ViewComponent tests**: use `ViewComponent::TestHelpers` and Capybara
  matchers.

## Type Checking

- **Sorbet** is used for type checking. Add `# typed:` sigils to Ruby files.
- **Tapioca** generates RBI files (`sorbet/rbi/`). Run `bin/tapioca` for gem
  RBIs.
- Sorbet config is at `sorbet/config`.

## Style

- **Rubocop** with `rubocop-rails-omakase` (Rails house style).
- Lint with `bin/rubocop`.

## CI

- GitHub Actions (`.github/workflows/ci.yml`): lint + test on every push/PR.

## Adding a New Gem

1. Create a new top-level directory named after the feature.
2. Add a `motif-<feature>.gemspec` following the pattern in
   `breadcrumbs/motif-breadcrumbs.gemspec`.
3. Namespace under `Motif::<Feature>`.
4. Add a `Railtie` if the gem needs Rails integration.
5. Add the gem to the root `Gemfile` with `path:`.
6. Write rspec tests.
7. Use Sorbet type annotations.

## Existing Gems

- **breadcrumbs** (`motif-breadcrumbs`): breadcrumb trail management with
  ViewComponents for rendering and schema.org JSON-LD structured data.
