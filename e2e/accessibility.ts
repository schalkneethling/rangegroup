// The accessibility check that every page and fixture test runs.
import AxeBuilder from "@axe-core/playwright";
import { expect, type Page } from "@playwright/test";

/**
 * Runs the rules axe enables by default, which include its best practices, and fails on any
 * violation. axe leaves some rules off by default, such as `target-size`, and this does not turn
 * them on.
 *
 * Call it once the page is in the state under test, because axe checks only what is rendered.
 */
export async function expectNoAxeViolations(page: Page): Promise<void> {
  const results = await new AxeBuilder({ page }).analyze();
  expect(results.violations).toEqual([]);
}
