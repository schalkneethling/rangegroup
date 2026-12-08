// What Orca says about a native range input in Firefox on Linux.
import { orcaTest as test } from "@guidepup/playwright";
import { expect } from "@playwright/test";

import { moveToVolumeAndStepRight } from "./native-range.ts";
import { moveOrcaIntoPage } from "./orca-web-content.ts";

test("Orca speaks the name, role and value of a native range input", async ({ page, orca }) => {
  const spoken = await moveToVolumeAndStepRight(page, orca, () => moveOrcaIntoPage(page, orca));

  expect(spoken.onFocus).toContain("Volume");
  expect(spoken.onFocus).toContain("slider");
  expect(spoken.onFocus).toContain("50");
  expect(spoken.afterArrowRight).toContain("51");
});
