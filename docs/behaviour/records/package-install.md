# Installing the packed tarball into an empty project

This is the written record for the two scenarios in `docs/behaviour/package.feature` that import `install` from the packed tarball, one in Node.js and one in a page. No automated test covers them, because they need a second project and a package install.

## Result

Checked against the package at version 0.0.0, on macOS with Node.js 26.13.1 and pnpm 12. Every step passed.

| Steps  | Checked on       | Where the module ran                                                                          |
| ------ | ---------------- | --------------------------------------------------------------------------------------------- |
| 1 to 4 | 29 November 2026 | Node.js 26.13.1                                                                               |
| 5      | 3 December 2026  | The browser builds of Playwright 1.65.1: Chromium 159.0.8154.6, Firefox 159.0 and WebKit 27.2 |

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

5. In the same folder, add this page, serve the folder as static files, and open the page in each browser:

   ```html
   <!doctype html>
   <html lang="en">
     <head>
       <meta charset="utf-8" />
       <title>Packed tarball check</title>
       <script type="importmap">
         {
           "imports": {
             "@schalkneethling/rangegroup-polyfill": "/node_modules/@schalkneethling/rangegroup-polyfill/dist/index.js",
             "@schalkneethling/rangegroup-polyfill/auto": "/node_modules/@schalkneethling/rangegroup-polyfill/dist/auto.js"
           }
         }
       </script>
     </head>
     <body>
       <script type="module">
         import { install } from "@schalkneethling/rangegroup-polyfill";

         console.log(typeof install); // "function"
         console.log(typeof install()); // "function"
         await import("@schalkneethling/rangegroup-polyfill/auto"); // resolves
       </script>
     </body>
   </html>
   ```

   In each browser, both files answered with status 200 and the page reported no error.

## What this does not cover

A browser cannot find a package by its name alone, so the page in step 5 names the two files in an import map. That means step 5 shows that the packed files load and run in a browser, but not that the `exports` field in the package's `package.json` points at them. Step 3 covers `exports`, because Node.js resolves the package name through that field.

No project that uses a bundler was checked.
