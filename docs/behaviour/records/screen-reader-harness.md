# The screen reader harness in continuous integration

This is the written record for the two scenarios in `docs/behaviour/screen-reader-harness.feature` that no test file covers: the quality check starts no screen reader, and each screen reader workflow limits what it can do and keeps the evidence of a failure. It also quotes what VoiceOver, NVDA and Orca said in the first runs of the three screen reader tests, as the baseline for a native range input.

## Result

Checked on 8 December 2026 against commit `87afe50` of pull request 27, with `@guidepup/guidepup` 0.41.0, `@guidepup/playwright` 0.21.0, `@guidepup/setup` 0.30.0 and Playwright 1.65.1. Every step passed.

## What each screen reader said

Each test pressed Tab until the Volume slider had focus, then Arrow Right. The table quotes the whole phrase the screen reader spoke after each of those two key presses.

| Screen reader                  | Runner and browser                                          | On reaching the slider                                       | After Arrow Right | Run                                                                                   |
| ------------------------------ | ----------------------------------------------------------- | ------------------------------------------------------------ | ----------------- | ------------------------------------------------------------------------------------- |
| VoiceOver of macOS 26.7.2      | `macos-26`, Playwright WebKit 27.2                          | "50 Volume slider main"                                      | "51"              | [48067654240](https://github.com/schalkneethling/rangegroup/actions/runs/48067654240) |
| NVDA 2026.3.2                  | `windows-2025` (Windows Server 2025), Chromium 159.0.8154.6 | "Volume, slider, 50"                                         | "51"              | [48067654171](https://github.com/schalkneethling/rangegroup/actions/runs/48067654171) |
| Orca 51.2, in Guidepup's build | `ubuntu-26.04` (Ubuntu 26.04.1), Playwright Firefox 159.0   | "tab. tab. tab. Volume. slider. 50. 50 percent.. Focus mode" | "51"              | [48067654158](https://github.com/schalkneethling/rangegroup/actions/runs/48067654158) |

Three details of those phrases matter to later tests.

- VoiceOver speaks the value first and adds "main", the landmark the slider is in. NVDA and Orca speak the name first.
- Orca's phrase starts with "tab", the name of the key, because Orca speaks a key before it speaks what the key did. The test captures everything Orca says until it has been quiet for a second and joins the parts with a full stop, which is where "tab. tab. tab." and "50. 50 percent.." come from.
- Orca says "Focus mode" on reaching the slider, which means it passes the arrow keys to the page from then on. NVDA and VoiceOver say nothing about a mode. Arrow Right reached the page and changed the value to 51 with all three.

The whole phrase log of each run, as the test printed it:

```text
VoiceOver
  "main"
  "50 Volume slider main"
  "51"

NVDA
  "heading, level 1, Native range input"
  "go to the volume control, same page, link"
  "Volume, slider, 50"
  "51"

Orca
  "Nightly"
  "Nightly. Native range input. document web. Finished loading Native range input.. main content. Native range input. heading 1"
  "main content. Native range input. heading 1"
  "tab. tab. tab. go to the volume control. link"
  "tab. tab. tab. Volume. slider. 50. 50 percent.. Focus mode"
  "51"
```

VoiceOver's log has no entry for the link, because WebKit on macOS moved focus from the top of the page straight to the slider on the first Tab. "Nightly" is the name of Playwright's Firefox, which Orca gave when the test first asked it for the window's title.

## Steps

1. The quality check starts no screen reader. The Quality workflow ran `vp run quality` on `ubuntu-26.04` with the three Guidepup packages installed, in [run 48067654153](https://github.com/schalkneethling/rangegroup/actions/runs/48067654153). It exited with code 0 and its browser tests were 24 tests from `e2e/native-range.e2e.ts` and `e2e/playground.e2e.ts`. Knip loaded `playwright.screen-reader.config.ts` in that run, which imports `@guidepup/playwright`, and the import did not throw.

2. The same check on a laptop. List the tests of the configuration that `vp run quality` uses:

   ```bash
   vp exec playwright test --list
   ```

   Every file in the list ends in `.e2e.ts`.

3. Each workflow limits what it can do. Read `.github/workflows/voiceover.yml`, `nvda.yml` and `orca.yml`. Each has `permissions:` at the top level with `contents: read` and nothing else, a checkout step with `persist-credentials: false`, and a 40-character commit SHA after the `@` of every `uses:`.

4. Each workflow keeps the evidence of a failure. The last step of each workflow uploads `test-results/` and runs after a failure too. The first NVDA run of the pull request failed, in [run 48065436688](https://github.com/schalkneethling/rangegroup/actions/runs/48065436688), and its `nvda-results` artifact holds a `trace.zip` and a `video.webm` for the first attempt and for the retry. The first two Orca runs failed and uploaded `orca-results` the same way. No VoiceOver run has failed yet, so the VoiceOver upload has only been read, not seen to work.
