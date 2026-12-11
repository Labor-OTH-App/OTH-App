---
name: i18n
description: Add, rename or remove user-facing translation strings in src/locales/de.json and en.json and keep both files in sync. Use whenever UI text is added or changed.
---

# i18n

Setup: [`src/i18n/index.ts`](../../../src/i18n/index.ts) loads `src/locales/en.json` and `de.json` (fallback `en`). Components use `const { t } = useTranslation();` from `react-i18next` and `t("section.sub.key")`.

## Rules

- Every key exists in **both** files, at the same path, in the same position.
- Keys are nested by screen/feature (`home`, `widgets`, `untis`, …), new keys in `snake_case` (some older sections are camelCase, e.g. `whatsNew`; keep existing names). Reuse `common.*` before adding a new generic string.
- German addresses the user with informal "du" (a few older strings still use "Sie"; don't copy them). Match the tone of nearby strings.
- Interpolation: `{{name}}` in the string, `t("key", { name })` in code.
- No user-facing literal strings in components.
- Renaming/removing a key: grep `src/` for the old key (`t("old.key"` and template-literal uses) and update all call sites.

## Verify

From the repo root, check both files have the same keys:

```bash
node -e '
const k=(o,p="")=>Object.entries(o).flatMap(([a,v])=>v&&typeof v==="object"?k(v,p+a+"."):[p+a]);
const de=new Set(k(require("./src/locales/de.json"))),en=new Set(k(require("./src/locales/en.json")));
const d=[...de].filter(x=>!en.has(x)),e=[...en].filter(x=>!de.has(x));
console.log("only de:",d,"only en:",e);process.exit(d.length||e.length?1:0)'
```

Then run the `check` skill.
