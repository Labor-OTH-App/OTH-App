---
name: release
description: Prepare an app release X.Y.Z - release branch, version bump in app.json and a user-facing changelog entry in config/changelog.ts. Use when asked to prepare, cut or bump a release.
---

# Release

Full process: [docs/ci-cd.md → How to Release](../../../docs/ci-cd.md#how-to-release). This skill covers step 1 (prepare); merging, tagging and store submission are done by a human.

1. Find the last version (`"version"` in `src/app.json`) and the changes since the last release tag (`git log --oneline vLAST..origin/development --no-merges`, plus merged issue branches). Ask for the new version if not given (semver: patch for fixes, minor for features).
2. Branch `release/prepare-X.Y.Z` from up-to-date `origin/development`.
3. Bump `expo.version` in `src/app.json`. Do **not** touch `versionCode`/`buildNumber`; Codemagic sets them.
4. Add a new entry at the **top** of `APP_CHANGELOG` in `src/config/changelog.ts` with `en` and `de` arrays:
   - Only changes users notice: no refactors, CI, dependencies or internal fixes.
   - One short line each, prefixed with the feature when useful (`WebUntis: …`, `Mensa: …`); same items in the same order in both languages.
   - Match the length and tone of previous entries; this text is shown in the in-app "What's new" modal and copied into store release notes.
5. Run the `check` skill, commit as `Prepare release X.Y.Z`, and show the changelog for review before pushing.

After the MR into `development` is merged, `development` is merged into `master` **without squashing**, then tag `vX.Y.Z` on `master` to trigger the store builds.
