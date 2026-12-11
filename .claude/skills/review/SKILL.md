---
name: review
description: Review an MR, branch or local diff of the OTH app for bugs and violations of the project's rules. Use when asked to review changes, an MR or a branch.
---

# Review

1. Get the diff: for an MR use `glab mr diff <id>` (or `glab mr view <id>` for context); for a branch `git diff origin/development...HEAD`; otherwise the working tree. Read the touched files around the changes, not only the hunks.
2. Run the `check` skill; report failures as findings.
3. Look for, in this order:
   - **Bugs**: wrong logic, unhandled errors/loading states, race conditions, stale React state or effects with missing dependencies, broken navigation params.
   - **Type safety**: `any`, unchecked casts (`as`), non-null `!` and anything else that hides a real `undefined`.
   - **Stored data**: changed shapes of AsyncStorage/SecureStore values or persisted react-query data must still read what older app versions saved.
   - **Platforms**: behaviour that differs on iOS, Android or web.
   - **Project rules** from [AGENTS.md](../../../AGENTS.md): no `enum`/namespaces, user-facing text through i18n in both locales.
4. Verify each finding against the code before reporting it; drop what you cannot back up.

## Output

Findings most severe first, each with `file:line`, what goes wrong and a concrete fix. Mark style-only points as nits and keep them few. If nothing survives verification, say so.
