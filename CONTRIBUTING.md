# Contributing

`rails_checkup` is designed to stay small.

The project should feel like a senior Rails developer triaging two trusted
tools: Brakeman for Rails code warnings and bundler-audit for dependency
advisories.

## Scope

Good first-version contributions should improve one of these areas:

- running Brakeman reliably,
- running bundler-audit reliably,
- parsing documented JSON output,
- producing a clear text report,
- producing stable JSON,
- making CI exits predictable,
- improving tests around those behaviors.

Changes are probably out of scope for v1 if they add:

- custom static analysis,
- auto-fixes,
- broad code quality tools,
- dashboards,
- hosted services,
- a second ignore system,
- configuration before the default behavior is proven.

## Reporting Style

The text report is the product. Every finding should answer:

- What failed?
- Where is it?
- How bad is it?
- Why does it matter?
- What should I do first?
- Could this be a false positive?

Use direct, bounded language. Do not use panic language. Do not claim the app is
secure when no findings are present.

## Implementation Style

- Prefer Ruby standard library until the CLI needs more.
- Prefer subprocesses and documented JSON over private tool internals.
- Keep dependency constraints loose enough for older Rails apps.
- Keep JSON output stable once released.
- Convert expected tool failures into useful report entries.

## Tests

Prefer fixture-based tests for parser and reporter behavior. Integration tests
can run real scanners after the core behavior is stable.

Useful tests include:

- Brakeman warning parsing,
- bundler-audit advisory parsing,
- tool failure handling,
- text report ordering,
- JSON schema stability,
- CI exit behavior.

