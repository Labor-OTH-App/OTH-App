---
name: check
description: Run the CI checks (ESLint/Prettier and TypeScript) in src/ and fix what fails. Use before committing or opening an MR, or when asked to lint, typecheck or "make CI green".
---

# Check

Runs the same gate as the GitLab `analyze` stage. There is no test suite.

1. In `src/`:
    ```bash
    npm run lint
    npm run typecheck
    ```
2. Formatting errors (`prettier/prettier`): run `npx expo lint . --fix` and re-run lint.
3. Fix remaining errors in the source. Do not silence them with `eslint-disable`, `@ts-ignore`, `@ts-expect-error`, `any` or non-null `!` unless there is no sound alternative, and say so when you do.
4. Typical errors under [`src/tsconfig.json`](../../../src/tsconfig.json):
    - `noUncheckedIndexedAccess`: indexed access is `T | undefined`; narrow it or use `.at()` with a check.
    - `erasableSyntaxOnly`: no `enum`, `namespace` or constructor parameter properties; use string-literal unions or `as const` objects.
    - `verbatimModuleSyntax`: type-only imports need `import type`.
5. Re-run both commands until they pass, then report what changed.
