# Installing the packed tarball into an empty project

This is the written record for the scenario "Importing install from the packed tarball" in `docs/behaviour/package.feature`. No automated test covers it, because it needs a second project and a package install.

## Result

Checked on 29 November 2026, on macOS with Node.js 26.13.1 and pnpm 12, against the package at version 0.0.0. Every step passed.

## Steps

1. Build the package and pack it:

   ```bash
   vp run build
   pnpm pack --pack-destination <folder>
   ```

   The tarball holds `dist/index.js`, `dist/index.d.ts`, `dist/auto.js`, `dist/auto.d.ts`, `package.json`, `README.md` and `LICENSE`, and nothing else.

2. In an empty folder, create a `package.json` with `"type": "module"`, then install the tarball and TypeScript:

   ```bash
   pnpm add <folder>/schalkneethling-rangegroup-polyfill-0.0.0.tgz typescript
   ```

3. Run this module with Node.js:

   ```js
   import { install } from "@schalkneethling/rangegroup-polyfill";

   console.log(typeof install); // "function"
   console.log(typeof install()); // "function"
   await import("@schalkneethling/rangegroup-polyfill/auto"); // resolves
   ```

4. Type check this file with `module` and `moduleResolution` set to `nodenext` and `strict` on. `tsc` exits with code 0, so the type declarations resolve for both entry points:

   ```ts
   import { install, type Uninstall } from "@schalkneethling/rangegroup-polyfill";
   import "@schalkneethling/rangegroup-polyfill/auto";

   const uninstall: Uninstall = install();
   uninstall();
   ```

## What this does not cover

The scenario's module ran in Node.js, not in a browser page. The browser tests in `e2e/playground.e2e.ts` import the polyfill's source in a page, but not the packed tarball.
