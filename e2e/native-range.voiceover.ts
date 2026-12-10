// What VoiceOver says about a native range input in WebKit on macOS.
import { voiceOverTest as test } from "@guidepup/playwright";
import { expect } from "@playwright/test";

import { moveToVolumeAndStepRight } from "./native-range.ts";

test("VoiceOver speaks the name, role and value of a native range input", async ({
  page,
  voiceOver,
}) => {
  const spoken = await moveToVolumeAndStepRight(page, voiceOver, () =>
    voiceOver.navigateToWebContent(),
  );

  expect(spoken.onFocus).toContain("Volume");
  expect(spoken.onFocus).toContain("slider");
  expect(spoken.onFocus).toContain("50");
  expect(spoken.afterArrowRight).toContain("51");
});
