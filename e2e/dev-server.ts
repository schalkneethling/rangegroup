// The Vite+ dev server that the browser tests and the screen reader tests load pages from. It
// serves the repository root, so a test can open the playground and the pages in e2e/fixtures.
// Both Playwright configurations import this, so they start the same server on the same port.

// Not the dev server's default port, so a test run does not attach to a server started by hand.
const port = 4317;

export const origin = `http://localhost:${port}`;

export const webServer = {
  command: `vp dev --port ${port} --strictPort`,
  url: `${origin}/playground/`,
  reuseExistingServer: !process.env.CI,
};
