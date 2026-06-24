import { defineConfig } from "eslint/config";
import expoConfig from "eslint-config-expo/flat.js";
import eslintPluginPrettierRecommended from "eslint-plugin-prettier/recommended";
import { parser } from "typescript-eslint";

export default defineConfig([
  expoConfig,
  eslintPluginPrettierRecommended,
  {
    ignores: ["dist/*", "node_modules/*", ".expo/*"],
  },
  {
    files: ["**/*.ts", "**/*.tsx"],
    languageOptions: {
      parser: parser,
      parserOptions: {
        projectService: true,
        tsconfigRootDir: import.meta.dirname,
      },
    },
    rules: {
      "@typescript-eslint/consistent-type-definitions": ["warn", "type"],
      "import/no-named-as-default-member": "error",
      "import/no-named-as-default": "warn",
      "import/no-anonymous-default-export": [
        "error",
        {
          allowArray: false,
          allowArrowFunction: false,
          allowAnonymousClass: false,
          allowAnonymousFunction: false,
          allowCallExpression: true,
          allowLiteral: false,
          allowObject: false,
        },
      ],
      "quote-props": ["error", "as-needed"],
      "arrow-body-style": ["warn", "as-needed"],
      // Require let or const instead of var
      "no-var": "error",
      // If a variable is never reassigned, it must be declared with const
      "prefer-const": [
        "error",
        {
          destructuring: "all", // Suggests const only if ALL variables in a destructure can be const
          ignoreReadBeforeAssign: false,
        },
      ],
      curly: ["error", "all"],
      "@typescript-eslint/no-floating-promises": "error",
      // Enforce using `import type` for type-only imports.
      "@typescript-eslint/consistent-type-imports": [
        "warn",
        { prefer: "type-imports", fixStyle: "separate-type-imports" },
      ],
      // Warn against using `any` to encourage more precise typing and improve code quality.
      "@typescript-eslint/no-explicit-any": "error",
      "@typescript-eslint/no-unnecessary-condition": [
        "error",
        { allowConstantLoopConditions: true },
      ],
      // Enforce using `Record<string, T>` instead of `{ [key: string]: T }` for better consistency.
      "@typescript-eslint/consistent-indexed-object-style": ["warn", "record"],
      // Enforce using `??` instead of `||` for better handling of falsy values like `0`, `''`, and `false`.
      "@typescript-eslint/prefer-nullish-coalescing": [
        "warn",
        { ignorePrimitives: { string: true, boolean: true } },
      ],
      // Enforce consistent naming conventions.
      "@typescript-eslint/naming-convention": [
        "warn",
        {
          // 1. Interfaces, Types, and Classes must be PascalCase
          selector: "typeLike",
          format: ["PascalCase"],
        },
        {
          // 2. Variables can be camelCase (standard) OR PascalCase (for Components)
          // Also allowing UPPER_CASE for constants
          selector: "variable",
          filter: {
            regex: "^(?!(unstable_settings|\\+|__)).*$",
            match: true,
          },
          format: ["camelCase", "PascalCase", "UPPER_CASE"],
          leadingUnderscore: "allow",
        },
        {
          // 3. Functions can be camelCase (standard) OR PascalCase (for Components)
          selector: "function",
          format: ["camelCase", "PascalCase"],
        },
      ],
      // Enforce using dot notation whenever possible for better readability and maintainability.
      "dot-notation": "off",
      "@typescript-eslint/dot-notation": [
        "warn",
        { allowIndexSignaturePropertyAccess: false },
      ], // Auto-fixes obj['prop'] to obj.prop
      "@typescript-eslint/no-non-null-assertion": "error",
      "no-unused-vars": "off",
      "@typescript-eslint/no-unused-vars": [
        "warn",
        {
          argsIgnorePattern: "^_",
          varsIgnorePattern: "^_",
        },
      ],
      "@typescript-eslint/no-array-constructor": "error",
    },
  },
]);
