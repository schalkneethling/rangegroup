# Testing

The project has three kinds of test: unit tests, browser tests and screen reader tests. `vp run quality` runs the first two. The screen reader tests run on their own, one operating system each, because a screen reader takes over the keyboard and the speech of the machine while it runs.

| Kind          | Command                 | Test files           | In `vp run quality` | Workflow                              |
| ------------- | ----------------------- | -------------------- | ------------------- | ------------------------------------- |
| Unit          | `vp test`               | `src/**/*.test.ts`   | Yes                 | Quality                               |
| Browser       | `vp run test:e2e`       | `e2e/*.e2e.ts`       | Yes                 | Quality                               |
| Screen reader | `vp run test:voiceover` | `e2e/*.voiceover.ts` | No                  | VoiceOver, on `macos-26` with WebKit  |
| Screen reader | `vp run test:nvda`      | `e2e/*.nvda.ts`      | No                  | NVDA, on `windows-2025` with Chromium |
| Screen reader | `vp run test:orca`      | `e2e/*.orca.ts`      | No                  | Orca, on `ubuntu-26.04` with Firefox  |
| Mutation      | `vp run test:mutation`  | The unit tests       | No                  | None. Run it by hand.                 |

The scenarios in `docs/behaviour/` say which test covers each behaviour.

## Unit tests

```bash
vp test
```

Unit tests run in Node.js with Vitest, through Vite+. They import from `vite-plus/test`, not from `vitest`, because the lint rule `vite-plus/prefer-vite-plus-imports` rejects the direct import.

## Mutation tests

```bash
vp run test:mutation
```

Stryker changes the source one small piece at a time and runs the unit tests against each change. A change that no test fails on is a gap in the tests. The run fails when fewer than 90% of the changes are caught. That threshold is `thresholds.break` in `stryker.thresholds.mjs`, which is the config the command gives to Stryker: it takes the settings in `stryker.config.json` and adds the threshold. Calavera's state file lists `stryker.config.json` as a file it manages, so the threshold cannot live there. It applies to the score of all source files together. No workflow runs the mutation tests, so the threshold holds only when someone runs the command.

## Browser tests

The browser tests use Playwright Test in Chromium, Firefox and WebKit. Install the three browsers once, and again after an update to `@playwright/test`:

```bash
vp run e2e:install
```

Then run the tests:

```bash
vp run test:e2e
```

Playwright starts the Vite+ dev server on port 4317 and stops it afterwards. The tests load pages from it: the playground, and the pages in `e2e/fixtures/`. Every page gets an axe check through `expectNoAxeViolations` in `e2e/accessibility.ts`.

## Screen reader tests

A screen reader test starts a real screen reader, moves it through a page in a real browser window and checks what it said. [Guidepup](https://www.guidepup.dev/) drives the screen reader, and `@guidepup/playwright` hands it to a Playwright test as a fixture named `voiceOver`, `nvda` or `orca`.

The file suffix decides which screen reader runs a test. `playwright.screen-reader.config.ts` has one project per screen reader, and each project matches one suffix and uses one browser.

| Screen reader | Runs on                   | Browser             | Why this browser                                                                          |
| ------------- | ------------------------- | ------------------- | ----------------------------------------------------------------------------------------- |
| VoiceOver     | macOS                     | Playwright WebKit   | It is the closest Playwright browser to Safari.                                           |
| NVDA          | Windows                   | Playwright Chromium | Guidepup's own NVDA example uses it. Guidepup needs a workaround to keep NVDA in Firefox. |
| Orca          | Ubuntu 26.04 or Debian 13 | Playwright Firefox  | It is the only browser that Guidepup documents and tests with Orca.                       |

### What is covered

| Screen reader | Covered in continuous integration                                  | Ran on a developer machine |
| ------------- | ------------------------------------------------------------------ | -------------------------- |
| VoiceOver     | Yes, on macOS 26 with Playwright WebKit                            | No                         |
| NVDA          | Yes, on Windows Server 2025 with Playwright Chromium               | No                         |
| Orca          | Yes, on Ubuntu 26.04 with Playwright Firefox, through a workaround | No                         |

`docs/behaviour/records/screen-reader-harness.md` quotes what each screen reader said in those runs. Nobody has run a screen reader test on a developer machine yet, so the local commands below come from Guidepup's documentation and source and are untested here.

The Orca test does not use Guidepup's `orca.navigateToWebContent()`, which throws in `@guidepup/playwright` 0.21.0 with `@guidepup/guidepup` 0.40.0 or later. `e2e/orca-web-content.ts` does the same job until [guidepup-playwright issue 54](https://github.com/guidepup/guidepup-playwright/issues/54) is fixed.

The three workflows are advisory. They are not required checks, because screen reader automation fails for reasons that have nothing to do with the change under test more often than the Quality job does. Each workflow uploads `test-results/`, which holds the Playwright trace and the video of a failed test, as an artifact of the run.

### Before you run one on your own machine

Three things happen on your machine during a run, and all three stop when the run ends.

- The screen reader speaks and reacts to every key. Do not type or click until the run ends, because your input goes to the screen reader and changes what it says.
- If your own VoiceOver, NVDA or Orca is running, Guidepup quits it before the test and starts it again afterwards.
- A browser window opens, because a screen reader cannot read a headless browser.

Running a test needs two steps first. The setup step changes the machine and runs once per machine. The install step downloads the files Guidepup needs and runs once per checkout, and again after an update to `@guidepup/guidepup`.

### VoiceOver on macOS

```bash
vp run screen-reader:setup --macos-ignore-tcc-db
```

```bash
vp run voiceover:install
```

```bash
vp run test:voiceover
```

The setup step is the one to read before you run it, because it changes system settings. `--macos-ignore-tcc-db` leaves out its widest change, the last row of the table, which a developer machine does not need: macOS asks for each permission in a dialog instead. This is what `@guidepup/setup` 0.30.0 does on macOS, read from its source, and how to undo each change.

| What setup changes                                                                                                                                                                                                                                                                                                                                                                                           | How to undo it                                                                                                                                                                                                                                                                      |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| It sets `SCREnableAppleScript` to true in the `com.apple.VoiceOver4/default` preferences, which is half of allowing AppleScript to control VoiceOver.                                                                                                                                                                                                                                                        | Run `defaults delete com.apple.VoiceOver4/default SCREnableAppleScript`.                                                                                                                                                                                                            |
| It opens VoiceOver Utility and waits up to five minutes for you to tick "Allow VoiceOver to be controlled with AppleScript" on the General tab. That is the other half. It skips this when the box is already ticked.                                                                                                                                                                                        | Untick the same box.                                                                                                                                                                                                                                                                |
| It sets `doNotShowSplashScreen` to true in `com.apple.VoiceOverTraining`, so VoiceOver does not show its welcome dialog when it starts.                                                                                                                                                                                                                                                                      | Run `defaults delete com.apple.VoiceOverTraining doNotShowSplashScreen`.                                                                                                                                                                                                            |
| It sets `AppleDictationAutoEnable` to false in `com.apple.HIToolbox`, so macOS does not offer to turn on dictation.                                                                                                                                                                                                                                                                                          | Run `defaults delete com.apple.HIToolbox AppleDictationAutoEnable`.                                                                                                                                                                                                                 |
| If VoiceOver has never run for your user, it starts VoiceOver and stops it again, so that VoiceOver writes its first preferences file.                                                                                                                                                                                                                                                                       | Nothing to undo.                                                                                                                                                                                                                                                                    |
| Unless you pass `--macos-ignore-tcc-db`, it tries to add rows to the macOS permissions database (TCC, for Transparency, Consent and Control) with `sudo -n`. The rows grant `/bin/bash`, `/bin/zsh`, `/usr/sbin/sshd`, `osascript` and Terminal Accessibility, Full Disk Access, Microphone, Screen Recording and the right to send keystrokes and to control VoiceOver, Finder, System Events and browsers. | The step fails, and setup carries on, when `sudo` needs a password or cannot write to the database. If it did succeed, switch the entries off under System Settings, Privacy & Security. `tccutil reset <service>` also works, but it resets that permission for every application. |

`defaults delete` removes the key, so the setting goes back to the macOS default. If you had set one of these keys yourself, note its value with `defaults read` before you run setup.

When the permissions step is skipped or fails, macOS asks for each permission in a dialog the first time a test needs it. The dialogs name the application that runs the tests, which is your terminal or editor. To undo those grants, open System Settings, Privacy & Security, and switch the application off under Accessibility and under Automation.

Setup behaves differently in three ways with `--ci`, which the workflow passes and you should not: it turns on Do Not Disturb, it stops when it cannot write to the permissions database, and it fails instead of waiting for you to tick the box.

The install step downloads a disk image of VoiceOver preferences from Guidepup's GitHub releases into `~/Library/Caches/guidepup/` and checks its SHA-256 hash, and it downloads Playwright's WebKit. To undo it, delete `~/Library/Caches/guidepup/`.

A test run makes changes of its own each time VoiceOver starts. It mounts that disk image at `/Volumes/GuidepupVoiceOverPreferences`, with a shadow file named after the image and ending in `.shadow` beside it in the cache, and detaches it when VoiceOver stops. It adds Guidepup's identifier to the `SCRCUserDefaultsAlwaysUsePortableIDs` list in `com.apple.VoiceOver4.local.plist`. It creates four symbolic links named `com.apple.VoiceOver4.portable.*` in `~/Library/Group Containers/group.com.apple.VoiceOver/Library/Preferences/`. It restarts the macOS preferences daemon twice with `killall cfprefsd`, so that VoiceOver reads the new preferences. The list entry and the links stay after the run. The links point into the disk image, so they point at nothing once it is detached, and you can delete them.

### NVDA on Windows

```bash
vp run nvda:install
```

```bash
vp run test:nvda
```

There is no setup step to run on Windows. `vp run screen-reader:setup` does nothing there in `@guidepup/setup` 0.30.0.

The install step downloads a portable copy of NVDA from Guidepup's GitHub releases into `%LOCALAPPDATA%\guidepup\` and checks its SHA-256 hash, and it downloads Playwright's Chromium. It does not install NVDA on the system and does not change the configuration of an NVDA you already have. A test run starts the portable copy with its own configuration folder inside the same directory. To undo all of it, delete `%LOCALAPPDATA%\guidepup\`.

### Orca on Linux

```bash
vp run screen-reader:setup
```

```bash
vp run orca:install
```

```bash
xvfb-run dbus-run-session -- vp run test:orca
```

Guidepup supports Orca on Ubuntu 26.04 or later and Debian 13 or later, with Linux kernel 7. Setup stops with an error on another distribution or an older release. The install step and the test stop with "Linux version not supported" on another kernel.

The setup step runs `sudo apt-get update` and then installs these packages with `sudo apt-get install -y`: `dbus-x11`, `dconf-cli`, `libglib2.0-bin`, `orca`, `pulseaudio`, `python3-dasbus`, `x11-utils`, `xauth`, `xdotool` and `xvfb`. To undo it, remove the packages you did not have before with `sudo apt-get remove`.

The install step downloads Guidepup's build of Orca into `~/.cache/guidepup/` and checks its SHA-256 hash, and it downloads Playwright's Firefox. Firefox also needs system libraries, which `vp exec playwright install --with-deps firefox` installs. To undo the install step, delete `~/.cache/guidepup/`.

`xvfb-run` starts a display that exists only in memory, and `dbus-run-session` starts a message bus for the run. Firefox and Orca have to share both, which is why the two commands wrap the whole test run. The Orca workflow uses the same command. With this command the browser window is not on your own display, so you can keep working while the test runs.

A test run loads Guidepup's Orca settings into dconf under `/org/gnome/orca/guidepup/` and resets that path when Orca stops. If a run is killed before it can clean up, run `dconf reset -f /org/gnome/orca/guidepup/`.

### Writing a screen reader test

`e2e/native-range.voiceover.ts`, `e2e/native-range.nvda.ts` and `e2e/native-range.orca.ts` are the models, and `e2e/native-range.ts` holds the steps they share. Each test opens `e2e/fixtures/native-range.html`, moves the screen reader to the top of the page, presses Tab through the screen reader with `press()` until the slider has focus, presses Arrow Right the same way, and reads what the screen reader said with `lastSpokenPhrase()`.

Three things in those files are there because the screen readers differ, and a new test needs them too.

- Keyboard focus starts in a different place for each screen reader. Guidepup's `navigateToWebContent()` presses Tab once itself for NVDA and not for VoiceOver or Orca. Press Tab until the element you want has focus, as `tabToVolume` does, and give the page something that takes focus before that element, as the link in the fixture does. Then the last Tab is always one the test pressed, and the phrase it reads is the one spoken on arrival.
- Orca speaks the name of a key before it speaks what the key did. Guidepup's default capture, `"initial"`, stops listening at the first thing Orca says, so an Orca test sets `orcaStartOptions: { capture: true }`, which listens until Orca has been quiet for a second.
- A check on the page after each key press, such as `toBeFocused()` or `toHaveValue()`, tells a key that never reached the page apart from a screen reader that said something unexpected.

Assert on the words that matter with `toContain`, not on the whole phrase. The three screen readers order and word the same information differently, and the wording changes between releases of the screen reader and of the operating system.

A test prints the whole phrase log to its output. Quote it in the pull request, so a reviewer can read what the screen reader said without running it.
