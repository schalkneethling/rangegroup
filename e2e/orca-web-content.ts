// Moving Orca into the page, for the *.orca.ts tests, in place of `orca.navigateToWebContent()`.
import { orcaKeyCodeCommands } from "@guidepup/guidepup";
import type { OrcaPlaywright } from "@guidepup/playwright";
import type { Page } from "@playwright/test";

const maxTitleRequests = 5;

/**
 * Checks that Orca is on the browser window that shows `page`, then moves Orca to the top of the
 * page.
 *
 * `@guidepup/playwright` 0.21.0 does this in `orca.navigateToWebContent()`, with the commands
 * `orcaKeyCodeCommands.PresentTitle` and `orcaKeyCodeCommands.StartOfFile`. `@guidepup/guidepup`
 * 0.40.0 moved every Orca command under the name of its Orca service, so those two are undefined
 * and the call throws "Cannot read properties of undefined (reading 'service')". This sends the
 * same two commands by their new names. Unlike the original, it does not switch windows when Orca
 * is on another one: it asks again a few times, because on its first run in the workflow Orca
 * answered "Nightly" once before it answered with the page's title, and then stops with what Orca
 * said. The Orca workflow has one window.
 */
// WORKAROUND(@guidepup/playwright): orca.navigateToWebContent() uses Orca command names that @guidepup/guidepup 0.40.0 moved under their service | upstream: https://github.com/guidepup/guidepup-playwright/issues/54 | remove-when: a release whose navigateOrcaToWebContent uses the namespaced commands
export async function moveOrcaIntoPage(page: Page, orca: OrcaPlaywright): Promise<void> {
  const title = (await page.title()).toLowerCase();
  const heard: string[] = [];

  while (!heard.at(-1)?.toLowerCase().includes(title)) {
    if (heard.length === maxTitleRequests) {
      throw new Error(
        `Orca is not on the browser window. Asked for the window's title, it said ${JSON.stringify(heard)}, and none of those contains the page's title, ${JSON.stringify(title)}.`,
      );
    }
    await orca.perform(orcaKeyCodeCommands.WhereAmIPresenter.PresentTitle);
    heard.push(await orca.lastSpokenPhrase());
  }

  await page.bringToFront();
  await page.locator("body").click();
  await orca.perform(orcaKeyCodeCommands.CaretNavigator.StartOfFile);
}
