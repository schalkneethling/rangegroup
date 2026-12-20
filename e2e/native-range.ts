// The fixture page with one native range input, and the steps that the three screen reader tests
// of that page share: e2e/native-range.voiceover.ts, .nvda.ts and .orca.ts.
import { expect, type Page } from "@playwright/test";

export const nativeRange = "/e2e/fixtures/native-range.html";

/** The part of Guidepup's VoiceOver, NVDA and Orca objects that the shared steps use. */
interface ScreenReader {
  press(key: string): Promise<void>;
  lastSpokenPhrase(): Promise<string>;
  spokenPhraseLog(): Promise<string[]>;
}

/** What the screen reader said last after each of the two key presses. */
interface Spoken {
  onFocus: string;
  afterArrowRight: string;
}

// The page has at most two stops for Tab: the link, which WebKit on macOS skips the way Safari
// does, and then the slider. The limit only stops a run in which Tab never reaches the page.
const maxTabPresses = 3;

/**
 * Presses Tab, through `pressTab`, until the Volume slider has focus, and fails if it never does.
 *
 * The number of presses depends on where keyboard focus starts and on the browser, so a caller
 * cannot press Tab a fixed number of times.
 */
export async function tabToVolume(page: Page, pressTab: () => Promise<void>): Promise<void> {
  const volume = page.getByRole("slider", { name: "Volume" });
  // A screen reader's key press can return before the browser has moved focus, so this waits a
  // moment for focus to arrive before it decides that another press is needed.
  const hasFocus = () =>
    expect(volume)
      .toBeFocused({ timeout: 1000 })
      .then(
        () => true,
        () => false,
      );

  for (let presses = 0; presses < maxTabPresses && !(await hasFocus()); presses++) {
    await pressTab();
  }
  await expect(volume).toBeFocused();
}

/**
 * Opens the fixture page, moves the screen reader into it, presses Tab until the Volume slider
 * has focus and then Arrow Right to raise its value from 50 to 51.
 *
 * `moveIntoPage` moves the screen reader to the top of the page, which leaves keyboard focus in
 * a different place for each screen reader: Guidepup presses Tab once itself for NVDA, which puts
 * focus on the link, and presses no Tab for VoiceOver and Orca. The page has the link before the
 * slider for that reason: the Tab that lands on the slider is always one this function pressed,
 * so the phrase it reads is the one the screen reader spoke on arriving there.
 *
 * Both keys go through the screen reader, the way a person's key presses do. The checks on the
 * page between the steps tell a key that never reached the page apart from a screen reader that
 * said something unexpected. The whole phrase log goes to the test's output, where a pull request
 * can quote it from.
 */
export async function moveToVolumeAndStepRight(
  page: Page,
  screenReader: ScreenReader,
  moveIntoPage: () => Promise<void>,
): Promise<Spoken> {
  const volume = page.getByRole("slider", { name: "Volume" });

  await page.goto(nativeRange);
  await expect(volume).toHaveValue("50");

  try {
    await moveIntoPage();

    await tabToVolume(page, () => screenReader.press("Tab"));
    const onFocus = await screenReader.lastSpokenPhrase();
    console.log("Spoken on focus:", JSON.stringify(onFocus));

    await screenReader.press("ArrowRight");
    await expect(volume).toHaveValue("51");
    const afterArrowRight = await screenReader.lastSpokenPhrase();
    console.log("Spoken after Arrow Right:", JSON.stringify(afterArrowRight));

    return { onFocus, afterArrowRight };
  } finally {
    // Also after a failed step, where the log shows what the screen reader said instead. The log
    // cannot be read once the screen reader has stopped, and that must not replace the step's
    // own error.
    const log = await screenReader.spokenPhraseLog().catch(() => "not available");
    console.log("Spoken phrase log:", JSON.stringify(log, null, 2));
  }
}
