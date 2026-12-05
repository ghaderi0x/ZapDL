# Contributing to ZapDL

Thanks for helping. ZapDL values **download integrity and honesty** over feature count: a download must never be reported complete unless it is, and the documentation must never describe a planned feature as finished.

Start with [DEVELOPERS.md](DEVELOPERS.md) for the architecture.

## Setup

```bash
git clone https://github.com/<you>/ZapDL.git
cd ZapDL
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

Requires Flutter 3.27 or newer. `dart tool/setup.dart` re-applies the platform patches (permissions, entitlements, the Kotlin service) if you regenerate the platform folders.

## Project rules

1. **No hard-coded user-facing text.** Add keys to `lib/l10n/app_en.arb` and the five other ARB files, then run `flutter gen-l10n`. A test fails if the files drift apart.
2. **No hard-coded colours.** Use `context.zap` and the theme.
3. **RTL-safe layouts.** Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start` and `end`; never `left` or `right` for content. Check Persian or Arabic before submitting UI changes.
4. **The engine stays pure Dart.** `lib/engine` must not import Flutter; the UI talks to it through cubits.
5. **No business logic in widgets.**
6. **No fake functionality.** Progress, speed and status must come from real transfers.
7. **Test what matters.** Engine changes need a test against the local server in `test/engine/engine_test.dart`. Tests never depend on third-party websites.
8. **Be explicit about platforms.** Claim a platform only if you ran it there.

## Commits and pull requests

[Conventional Commits](https://www.conventionalcommits.org/): `feat(engine): …`, `fix(ui): …`, `docs: …`, `test: …`. Fill in the PR template, say which platforms you tried, and keep PRs focused. Discuss large changes in an issue first.

## Security

Please do not open public issues for vulnerabilities. See [SECURITY.md](SECURITY.md).
