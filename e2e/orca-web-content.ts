// Moving Orca into the page, for the *.orca.ts tests, in place of `orca.navigateToWebContent()`.
import { orcaKeyCodeCommands } from "@guidepup/guidepup";
import type { OrcaPlaywright } from "@guidepup/playwright";
import type { Page } from "@playwright/test";

/**
 * Checks that Orca is on the browser window that shows `page`, then moves Orca to the top of the
 * page.
 *
 * `@guidepup/playwright` 0.21.0 does this in `orca.navigateToWebContent()`, with the commands
 * `orcaKeyCodeCommands.PresentTitle` and `orcaKeyCodeCommands.StartOfFile`. `@guidepup/guidepup`
 * 0.40.0 moved every Orca command under the name of its Orca service, so those two are undefined
 * and the call throws "Cannot read properties of undefined (reading 'service')". This sends the
 * same two commands by their new names. Unlike the original, it does not switch windows when Orca
 * is on another one: it stops with what Orca said, because the Orca workflow has one window.
 */
// WORKAROUND(@guidepup/playwright): orca.navigateToWebContent() uses Orca command names that @guidepup/guidepup 0.40.0 moved under their service | remove-when: a release whose navigateOrcaToWebContent uses the namespaced commands
export async function moveOrcaIntoPage(page: Page, orca: OrcaPlaywright): Promise<void> {
  const title = await page.title();

  await orca.perform(orcaKeyCodeCommands.WhereAmIPresenter.PresentTitle);
  const spoken = await orca.lastSpokenPhrase();
  if (!spoken.toLowerCase().includes(title.toLowerCase())) {
    throw new Error(
      `Orca is not on the browser window. Asked for the window's title, it said ${JSON.stringify(spoken)}, which does not contain the page's title, ${JSON.stringify(title)}.`,
    );
  }

  await page.bringToFront();
  await page.locator("body").click();
  await orca.perform(orcaKeyCodeCommands.CaretNavigator.StartOfFile);
}
