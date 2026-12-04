// The playground page: what a browser without the element makes of the markup, and that the
// polyfill's entry point loads in a real page.
import { expect, test } from "@playwright/test";

import { expectNoAxeViolations } from "./accessibility.ts";

const playground = "/playground/";

test("the playground's own script loads and runs without an error", async ({ page }) => {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(error.message));
  const script = page.waitForResponse(
    (response) => new URL(response.url()).pathname === "/src/auto.ts",
  );

  await page.goto(playground);

  expect((await script).status()).toBe(200);
  expect(errors).toEqual([]);
});

test("the browser treats rangegroup as an unknown element", async ({ page }) => {
  await page.goto(playground);

  const isUnknown = await page
    .locator("rangegroup")
    .evaluate((element) => element instanceof HTMLUnknownElement);

  expect(isUnknown).toBe(true);
});

test("install returns a function in the page", async ({ page }) => {
  await page.goto(playground);

  const returned = await page.evaluate(async () => {
    // A variable, so TypeScript does not try to resolve a path that only the dev server knows.
    const specifier = "/src/index.ts";
    const polyfill = (await import(specifier)) as typeof import("../src/index.ts");
    return typeof polyfill.install();
  });

  expect(returned).toBe("function");
});

// Without the polyfill nothing gives the inputs the group's range, so each keeps the default
// range of 0 to 100 and the browser clamps both values, 250 and 750, to 100.
test("the fallback is a named group with two labelled sliders", async ({ page }) => {
  await page.goto(playground);

  await expect(page.getByRole("group", { name: "Price range" })).toMatchAriaSnapshot(`
    - group "Price range":
      - text: Price range Minimum price
      - slider "Minimum price": "100"
      - text: Maximum price
      - slider "Maximum price": "100"
  `);
});

test("the playground has no axe violations", async ({ page }) => {
  await page.goto(playground);

  await expectNoAxeViolations(page);
});
