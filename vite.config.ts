import { defineConfig } from "vite-plus";

export default defineConfig({
  staged: {
    "*": "vp check --fix",
  },
  fmt: {
    // Calavera installs .agents and .calavera; formatting them would edit managed files.
    // Calavera also writes its entry in .mcp.json in a shape Oxfmt rejects
    // (schalkneethling/create-project-calavera#1356).
    ignorePatterns: [".agents/**", ".calavera/**", ".mcp.json"],
  },
  pack: {
    // `.` is the API without side effects; `./auto` installs the polyfill on import.
    entry: ["src/index.ts", "src/auto.ts"],
    format: ["esm"],
    platform: "browser",
    dts: true,
  },
  lint: {
    jsPlugins: [{ name: "vite-plus", specifier: "vite-plus/oxlint-plugin" }],
    rules: { "vite-plus/prefer-vite-plus-imports": "error" },
    options: { typeAware: true, typeCheck: true },
  },
});
