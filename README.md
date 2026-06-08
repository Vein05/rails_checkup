# rails_checkup

One readable Rails checkup before you deploy.

`rails_checkup` will run Brakeman and bundler-audit, then turn their output into
one short fix-first report for humans and stable JSON for CI.

This project is not a security audit. It does not prove that an application is
secure. It is a small wrapper around trusted Rails security tools with clearer
default output.

## Status

Pre-implementation.

The first version is intentionally small:

1. Run Brakeman.
2. Run bundler-audit.
3. Normalize both tools into one finding model.
4. Print a practical text report.
5. Print stable JSON for automation.
6. Exit predictably in CI.

## Planned Usage

```bash
bundle exec rails_checkup
bundle exec rails_checkup --format json
bundle exec rails_checkup --ci
bundle exec rails_checkup --ci --strict
```

## Planned Text Report

```text
Rails Checkup

2 checks completed: Brakeman, bundler-audit

Summary:
  Critical: 1
  Warning:  2
  Info:     0

Fix first:
  1. Critical  actionpack 7.0.4 has a high-severity advisory
     Source: bundler-audit
     Fix:    update actionpack to a patched version.

  2. Warning   Possible SQL injection
     Source: Brakeman, high confidence
     Where:  app/controllers/search_controller.rb:18
     Fix:    use parameter binding or Rails hash conditions.
     Note:   static-analysis warnings can be false positives; review this path.
```

## Non-goals

- Replace Brakeman, bundler-audit, Dependabot, Snyk, Semgrep, CodeQL, or a real
  security review.
- Build a custom static analyzer.
- Auto-fix application code.
- Run broad code quality tools by default.
- Claim that an app is secure.

## Design Principle

Scanner output, turned into a fix-first queue.

