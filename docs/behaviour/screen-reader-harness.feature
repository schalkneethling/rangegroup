Feature: Screen reader test harness
  A screen reader test starts a real screen reader, moves it through a page in
  a real browser window and checks what it said. Guidepup drives VoiceOver on
  macOS, NVDA on Windows and Orca on Linux. These scenarios describe the
  harness itself, on a page with one native range input and no polyfill. They
  are the baseline for what each screen reader says about a slider.

  Background:
    Given the native range fixture page has one range input labelled "Volume" with the value 50

  Rule: Each screen reader speaks the name, the role and the value of a native range input

    @voiceover:e2e/native-range.voiceover.ts
    Scenario: VoiceOver reads the input in WebKit on macOS
      Given the page is open in WebKit and VoiceOver's cursor is in the page
      When I press Tab
      Then the input has focus
      And VoiceOver speaks a phrase that contains "Volume", "slider" and "50"
      When I press Arrow Right
      Then the input's value is 51
      And VoiceOver speaks a phrase that contains "51"

    @nvda:e2e/native-range.nvda.ts
    Scenario: NVDA reads the input in Chromium on Windows
      Given the page is open in Chromium and NVDA's cursor is in the page
      When I press Tab
      Then the input has focus
      And NVDA speaks a phrase that contains "Volume", "slider" and "50"
      When I press Arrow Right
      Then the input's value is 51
      And NVDA speaks a phrase that contains "51"

    @orca:e2e/native-range.orca.ts
    Scenario: Orca reads the input in Firefox on Linux
      Given the page is open in Firefox and Orca's cursor is in the page
      When I press Tab
      Then the input has focus
      And Orca speaks a phrase that contains "Volume", "slider" and "50"
      When I press Arrow Right
      Then the input's value is 51
      And Orca speaks a phrase that contains "51"

  Rule: The fixture page behaves the same in every browser without a screen reader

    @playwright:e2e/native-range.e2e.ts
    Scenario: The page is one slider named Volume
      Given the page is open in Chromium, Firefox or WebKit
      Then the main landmark holds a level 1 heading and the slider "Volume" with the value 50

    @playwright:e2e/native-range.e2e.ts
    Scenario: The keys the screen reader tests press work on their own
      Given the page is open in Chromium, Firefox or WebKit
      When I press Tab
      Then the input has focus
      When I press Arrow Right
      Then the input's value is 51

    @playwright:e2e/native-range.e2e.ts
    Scenario: The page passes the automated accessibility check
      Given the page is open in Chromium, Firefox or WebKit
      When axe checks the page with the rules it enables by default
      Then it reports no violations

  Rule: The screen reader tests stay out of the quality check

    @manual:docs/behaviour/records/screen-reader-harness.md
    Scenario: The quality check starts no screen reader
      Given a Linux checkout with the Guidepup packages installed
      When I run "vp run quality"
      Then it exits with code 0
      And it runs no test from a file that ends in ".voiceover.ts", ".nvda.ts" or ".orca.ts"

    @manual:docs/behaviour/records/screen-reader-harness.md
    Scenario: Each screen reader workflow limits what it can do and keeps the evidence of a failure
      Given the VoiceOver, NVDA or Orca workflow
      Then its top-level permissions are "contents: read" and nothing else
      And its checkout step sets "persist-credentials" to false
      And every action it uses is pinned to a full commit SHA
      And it uploads the test results folder, which holds the trace and the video of a failed test
