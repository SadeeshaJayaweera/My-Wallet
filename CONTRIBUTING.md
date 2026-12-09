# Contributing to WalletTrack

Thank you for contributing to WalletTrack. Please follow these guidelines to
keep the repository clean, consistent, and production-ready.

## Branch & Commit Workflow

- Branch per phase: `phase/<n>-<name>`.
- Keep commits small (target under ~60 changed lines) and focused on one concern.
- Follow Conventional Commits with a summary under 72 characters, a body wrapped
  at 80 columns explaining what changed and why, and `Refs: PHASE-<n>`.
- Configure the commit template locally:
  ```bash
  git config commit.template .gitmessage
  ```

## Code Quality Checks

Before committing any code change:
1. Run `./scripts/lint.sh` (`swiftformat` and `swiftlint`).
2. Run `./scripts/test.sh` to verify builds and unit tests pass.
3. Never use force unwraps (`!`), `print()`, or `Double` for money (`Decimal`).

## Pull Requests

- Target `main` via a merge commit (squash merges are disabled for phase PRs).
- Ensure CI checks pass before requesting review.
- Document any architectural choices in `docs/DECISIONS.md`.
