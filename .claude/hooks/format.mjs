// PostToolUse hook: format files Claude edited in src/ with the project's Prettier.
// Never fails the tool call; formatting problems still surface in `npm run lint`.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const src = join(root, "src");
const prettier = join(src, "node_modules", ".bin", "prettier");

try {
  const input = JSON.parse(readFileSync(0, "utf8"));
  const file = input?.tool_input?.file_path;
  const rel = typeof file === "string" ? relative(src, file) : "";
  const inSrc = rel !== "" && !rel.startsWith("..") && !rel.startsWith("node_modules");
  if (inSrc && /\.(ts|tsx|js|mjs|cjs|json)$/.test(file) && existsSync(prettier)) {
    execFileSync(prettier, ["--write", "--log-level", "warn", file], {
      cwd: src,
      stdio: ["ignore", "ignore", "inherit"],
    });
  }
} catch {
  // ignore: formatting is best effort
}
