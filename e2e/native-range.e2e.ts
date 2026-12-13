// The native range input fixture, without a screen reader: what the screen reader tests of the
// same page rely on, checked in every browser and on every operating system.
import { expect, test } from "@playwright/test";

import { expectNoAxeViolations } from "./accessibility.ts";
import { nativeRange, tabToVolume } from "./native-range.ts";

test("the fixture is one slider named Volume with the value 50", async ({ page }) => {
  await page.goto(nativeRange);

  await expect(page.getByRole("main")).toMatchAriaSnapshot(`
    - main:
      - heading "Native range input" [level=1]
      - paragraph:
        - link "go to the volume control"
      - text: Volume
      - slider "Volume": "50"
  `);
});

test("Tab moves focus to the slider and Arrow Right raises its value to 51", async ({ page }) => {
  await page.goto(nativeRange);
  const volume = page.getByRole("slider", { name: "Volume" });

  await tabToVolume(page, () => page.keyboard.press("Tab"));

  await page.keyboard.press("ArrowRight");
  await expect(volume).toHaveValue("51");
});

test("the fixture has no axe violations", async ({ page }) => {
  await page.goto(nativeRange);

  await expectNoAxeViolations(page);
});
