// The fixture page with one native range input, and the steps that the three screen reader tests
// of that page share: e2e/native-range.voiceover.ts, .nvda.ts and .orca.ts.
import { expect, type Page } from "@playwright/test";

export const nativeRange = "/e2e/fixtures/native-range.html";

/** The part of Guidepup's VoiceOver, NVDA and Orca objects that the shared steps use. */
interface ScreenReader {
  navigateToWebContent(): Promise<void>;
  press(key: string): Promise<void>;
  lastSpokenPhrase(): Promise<string>;
  spokenPhraseLog(): Promise<string[]>;
}

/** What the screen reader said last after each of the two key presses. */
interface Spoken {
  onFocus: string;
  afterArrowRight: string;
}

/**
 * Opens the fixture page, moves the screen reader into it, presses Tab to move to the Volume
 * slider and then Arrow Right to raise its value from 50 to 51.
 *
 * Both keys go through the screen reader, the way a person's key presses do. The checks on the
 * page between the steps tell a key that never reached the page apart from a screen reader that
 * said something unexpected. The whole phrase log goes to the test's output, where a pull request
 * can quote it from.
 */
export async function moveToVolumeAndStepRight(
  page: Page,
  screenReader: ScreenReader,
): Promise<Spoken> {
  const volume = page.getByRole("slider", { name: "Volume" });

  await page.goto(nativeRange);
  await expect(volume).toHaveValue("50");
  await screenReader.navigateToWebContent();

  await screenReader.press("Tab");
  await expect(volume).toBeFocused();
  const onFocus = await screenReader.lastSpokenPhrase();

  await screenReader.press("ArrowRight");
  await expect(volume).toHaveValue("51");
  const afterArrowRight = await screenReader.lastSpokenPhrase();

  console.log("Spoken on focus:", JSON.stringify(onFocus));
  console.log("Spoken after Arrow Right:", JSON.stringify(afterArrowRight));
  console.log("Spoken phrase log:", JSON.stringify(await screenReader.spokenPhraseLog(), null, 2));

  return { onFocus, afterArrowRight };
}
