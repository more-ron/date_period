# AGENTS.md

Guidance for coding agents working in the `date_period` Ruby gem repository.

## Project Overview

`date_period` is a lightweight Ruby gem providing immutable value-object classes for calendar periods (currently `DatePeriod::Month`), built on `activesupport`. Period objects support date/time range conversion, arithmetic, comparison, `Range` usage, `Enumerable#group_by`, and JSON serialization.

## Repository Layout

- `lib/date_period.rb` — Gem entrypoint; requires `date_period/version` and period classes.
- `lib/date_period/version.rb` — `DatePeriod::VERSION`.
- `lib/date_period/month.rb` — `DatePeriod::Month` implementation.
- `spec/spec_helper.rb` — RSpec configuration (auto-required via `.rspec`).
- `spec/date_period/month_spec.rb` — RSpec suite for `DatePeriod::Month`.
- `date_period.gemspec` — Gem metadata and dependencies (`activesupport` runtime; `rake`, `rspec` dev).
- `Rakefile` — Loads `bundler/gem_tasks` (no default `:spec` task is defined).
- `Gemfile` — Delegates dependencies to `gemspec`.

## Development & Test Commands

```bash
# Install dependencies
bundle install

# Run the full test suite
bundle exec rspec

# Run a single spec file or example by line number
bundle exec rspec spec/date_period/month_spec.rb
bundle exec rspec spec/date_period/month_spec.rb:10

# Build or install the gem locally (via bundler/gem_tasks)
bundle exec rake build
bundle exec rake install
```

### Environment Notes

- `.ruby-version` specifies `4.0.10`, and `activesupport` is unpinned in `date_period.gemspec`. Do not alter `.ruby-version`, `.rbenv-gemsets`, or gemspec dependency constraints unless explicitly asked.
- `Gemfile.lock` is gitignored (standard for gems); do not commit it.
- `date_period.gemspec` uses `git ls-files` for `spec.files`, so new files must be staged/tracked in git to be packaged in a built gem.

## Architecture & Conventions

### Adding or Updating Period Classes

- Place each period class in `lib/date_period/<period>.rb` under the `DatePeriod` namespace and `require` it from `lib/date_period.rb`.
- Mirror the file path in specs: `spec/date_period/<period>_spec.rb`.
- Follow the `DatePeriod::Month` value-object interface when implementing new periods (e.g., `Year`, `Quarter`, `Week`):
  - **Construction & serialization**: keyword-argument `initialize` defaulting to `Date.current`; class methods `.including(datish)`, `.current`, `.load(json)`, and `.dump(period)`.
  - **Boundaries & conversion**: `#first_day`, `#last_day`, `#date_period` (`Date` range), `#first_moment(zone: Time.zone)`, `#last_moment(zone: Time.zone)`, `#time_period` (`Time` range), `#to_date`, `#include?(datish)`.
  - **Navigation & arithmetic**: `#succ` (aliased as `#next`), `#prev`, `#+`, `#-` (accepting `ActiveSupport::Duration` or integers coerced to the period unit).
  - **Value semantics**: `include Comparable` (`#<=>`), `#eql?`, `#hash` (required for `Hash` keys, `Range`, and `group_by`), and concise `#inspect`.

### Style & Testing

- Use 2-space indentation and idiomatic Ruby matching existing files.
- Write tests with RSpec `expect(...)` syntax. `.rspec` already passes `--color --require spec_helper`.
- Cover boundary conversion, comparability, rangeability, arithmetic (`+`/`-`), `group_by`/hash equality, and `.load`/`.dump` round-trips for period classes.

## Known Codebase Quirks

- `lib/date_period/month.rb` currently defines `#date_period` twice (lines 56–58 and 76–78), and `spec/date_period/month_spec.rb` has a duplicate `describe '#date_period'` block.
- `DatePeriod::Month#succ` and `#prev` construct `month + 1` / `month - 1` directly without rolling over year boundaries (unlike `#+` / `#-`, which delegate to `first_day` + `Duration`). Keep this in mind if touching navigation or `Range` iteration across years.
- `DatePeriod::Month#hash` is currently declared `protected`; preserve working `eql?`/`hash` semantics for `Hash` keys and `Enumerable#group_by`.

## Change Guidelines

- Always run `bundle exec rspec` after making changes (when the Ruby/Bundler environment is available) and verify all specs pass.
- Do not bump `lib/date_period/version.rb` unless explicitly preparing a release.
- Keep diffs focused on the requested task; avoid unrelated refactors or formatting churn.
