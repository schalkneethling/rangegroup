// Browser tests for the polyfill. They load pages that the Vite+ dev server serves from the
// repository root, so a test can import the polyfill's source the way the playground does.
import { defineConfig, devices } from "@playwright/test";

import { origin, webServer } from "./e2e/dev-server.ts";

export default defineConfig({
  testDir: "./e2e",
  // `.e2e.ts`, so `vp test` (Vitest) does not pick these up.
  testMatch: "**/*.e2e.ts",
  forbidOnly: !!process.env.CI,
  reporter: process.env.CI ? [["list"], ["github"]] : "list",
  use: { baseURL: origin },
  webServer,
  projects: [
    { name: "chromium", use: { ...devices["Desktop Chrome"] } },
    { name: "firefox", use: { ...devices["Desktop Firefox"] } },
    { name: "webkit", use: { ...devices["Desktop Safari"] } },
  ],
});
