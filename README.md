# rails_checkup

One readable Rails checkup before you deploy.

`rails_checkup` runs Brakeman, then turns its output into one short fix-first
report for humans and stable JSON for CI.

This project is not a security audit, an OWASP Top 10 scanner, or proof that an
application is secure. It is a small wrapper around Brakeman with clearer
default output.

## Status

Very early implementation.

The current slice supports:

1. Run Brakeman.
2. Normalize Brakeman JSON into one finding model.
3. Print a practical text report.
4. Print stable JSON for automation.
5. Exit predictably in CI.

Dependency advisory checks, such as bundler-audit, are planned next.

## Usage

```bash
bundle exec rails_checkup
bundle exec rails_checkup --format json
bundle exec rails_checkup --ci
bundle exec rails_checkup --ci --strict
bundle exec rails_checkup --path /path/to/rails/app
```

Best results come from running inside the target application's Ruby and Bundler
environment:

```bash
cd /path/to/rails/app
bundle exec rails_checkup
```

Cross-app scans with `--path` are best-effort. They use the Ruby and Brakeman
versions available to the current `rails_checkup` process, which may be older or
newer than the target app expects.

## Text Report

```text
Rails Checkup

1 check attempted: Brakeman

Environment:
  Ruby:     3.3.0 (ruby, arm64-darwin)
  Rails:    8.0.2
  Brakeman: 8.0.4
  Target:   /path/to/rails/app

Summary:
  Critical: 1
  Warning:  2
  Info:     0

Fix first:
  1. Warning   Possible SQL injection
     Source: Brakeman, high confidence
     Where:  app/controllers/search_controller.rb:18
     Fix:    use parameter binding or Rails hash conditions.
     Note:   static-analysis warnings can be false positives; review this path.
```

## Development

Run the fixture-based test suite:

```bash
bundle exec rake test
```

The tests exercise parser and reporter behavior from fixtures.

For an intentionally vulnerable local scan target, clone OWASP RailsGoat into
the ignored `sample_apps` directory:

```bash
mkdir -p sample_apps
git clone https://github.com/OWASP/railsgoat.git sample_apps/railsgoat
bundle exec rails_checkup --path sample_apps/railsgoat --ci --strict
```

RailsGoat is deliberately insecure, so the CI command should return a non-zero
exit after findings are reported. Keep it local and do not deploy it.

## Non-goals

- Replace Brakeman, Dependabot, Snyk, Semgrep, CodeQL, bundler-audit, or a real
  security review.
- Build a custom static analyzer.
- Auto-fix application code.
- Run broad code quality tools by default.
- Guarantee perfect cross-version scanner coverage from outside the target app.
- Claim that an app is secure.

## Design Principle

Scanner output, turned into a fix-first queue.
