// What NVDA says about a native range input in Chromium on Windows.
import { nvdaTest as test } from "@guidepup/playwright";
import { expect } from "@playwright/test";

import { moveToVolumeAndStepRight } from "./native-range.ts";

test("NVDA speaks the name, role and value of a native range input", async ({ page, nvda }) => {
  const spoken = await moveToVolumeAndStepRight(page, nvda, () => nvda.navigateToWebContent());

  expect(spoken.onFocus).toContain("Volume");
  expect(spoken.onFocus).toContain("slider");
  expect(spoken.onFocus).toContain("50");
  expect(spoken.afterArrowRight).toContain("51");
});
