// What Orca says about a native range input in Firefox on Linux.
import { orcaTest as test } from "@guidepup/playwright";
import { expect } from "@playwright/test";

import { moveToVolumeAndStepRight } from "./native-range.ts";
import { moveOrcaIntoPage } from "./orca-web-content.ts";

// Orca speaks the name of a key before it speaks what the key did. Guidepup's default, "initial",
// stops listening at the first thing Orca says, so it would record "tab" for a press of Tab and
// hand the slider's announcement to the next key press. `true` listens until Orca has been quiet
// for a second and joins what it heard.
test.use({ orcaStartOptions: { capture: true } });

test("Orca speaks the name, role and value of a native range input", async ({ page, orca }) => {
  const spoken = await moveToVolumeAndStepRight(page, orca, () => moveOrcaIntoPage(page, orca));

  expect(spoken.onFocus).toContain("Volume");
  expect(spoken.onFocus).toContain("slider");
  expect(spoken.onFocus).toContain("50");
  expect(spoken.afterArrowRight).toContain("51");
});
