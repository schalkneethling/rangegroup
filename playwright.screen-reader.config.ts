// Screen reader tests: Guidepup drives VoiceOver on macOS, NVDA on Windows and Orca on Linux, and
// records what each one says. A screen reader takes over the keyboard and the speech of the
// machine while it runs, so these tests are not part of `vp run quality`. Each project runs only
// on its own operating system, after the setup in docs/testing.md:
//
//   vp run test:voiceover   vp run test:nvda   vp run test:orca
import { withGuidepup } from "@guidepup/playwright";
import { defineConfig, devices } from "@playwright/test";

import { origin, webServer } from "./e2e/dev-server.ts";

// `withGuidepup` sets one worker, no parallel tests and a headed browser for every project: a
// machine has one screen reader, and a screen reader cannot read a headless browser.
export default defineConfig(
  withGuidepup({
    testDir: "./e2e",
    // Each test starts the screen reader and moves it into the page, which takes tens of seconds.
    timeout: 5 * 60 * 1000,
    // A screen reader sometimes fails to start or to find the browser window. A retry absorbs
    // that, and Playwright reports a test that passed on retry as flaky.
    retries: 1,
    // The workflows pass --forbid-only and --reporter=list,github.
    reporter: "list",
    use: { baseURL: origin, trace: "retain-on-failure", video: "retain-on-failure" },
    webServer,
    // One project per screen reader. The file suffix decides which screen reader runs a test, so
    // a project never picks up a test written for another one.
    projects: [
      {
        // Playwright's WebKit, the closest Playwright browser to Safari.
        name: "voiceover",
        testMatch: "**/*.voiceover.ts",
        use: { ...devices["Desktop Safari"] },
      },
      {
        // Chromium, the browser of Guidepup's own NVDA example. Guidepup also drives NVDA in
        // Firefox, but only with a workaround for NVDA losing its place in the page.
        name: "nvda",
        testMatch: "**/*.nvda.ts",
        use: { ...devices["Desktop Chrome"] },
      },
      {
        // Firefox, the only browser Guidepup documents and tests with Orca.
        name: "orca",
        testMatch: "**/*.orca.ts",
        use: { ...devices["Desktop Firefox"] },
      },
    ],
  }),
);
