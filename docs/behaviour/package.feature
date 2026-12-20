Feature: Installing and loading the package
  A developer adds the polyfill to a page by importing it from the package. The
  package has two entry points: the main one exports install() and does nothing
  until install() is called, and "auto" calls install() when it is imported.
  The polyfill has no behaviour yet, so these scenarios describe only what the
  package and a browser without the element do today.

  Rule: The package exports install()

    @polyfill-only @unit:src/index.test.ts
    Scenario: In Node, install() returns a function that returns nothing
      When I call install()
      Then it returns a function
      And calling that function returns nothing

    @polyfill-only @unit:src/auto.test.ts
    Scenario: Importing the "auto" entry point calls install() once
      When a module imports the "auto" entry point
      Then install() has been called once

    @polyfill-only @playwright:e2e/playground.e2e.ts
    Scenario: In a page, install() returns a function
      Given the playground page is open in Chromium, Firefox or WebKit
      When the page imports install from the polyfill's source
      And the page calls install()
      Then it returns a function

    @polyfill-only @manual:docs/behaviour/records/package-install.md
    Scenario: The packed tarball exports install as a function in Node
      Given the tarball that "pnpm pack" writes is installed into an empty project
      When a module imports install from "@schalkneethling/rangegroup-polyfill"
      Then the type of install is "function"
      And the package's type declarations resolve for both entry points

    @polyfill-only @manual:docs/behaviour/records/package-install.md
    Scenario: The packed tarball exports install as a function in a page
      Given the tarball that "pnpm pack" writes is installed into an empty project
      And a page in that project maps the package's two entry points in an import map
      When the page imports install from "@schalkneethling/rangegroup-polyfill" in Chromium, Firefox or WebKit
      Then the type of install is "function"
      And importing the "auto" entry point resolves

  Rule: Without the polyfill's behaviour, the browser shows the fallback

    @polyfill-only @playwright:e2e/playground.e2e.ts
    Scenario: The playground's script loads and runs without an error
      Given the playground page is open in Chromium, Firefox or WebKit
      Then its script, the "auto" entry point, loads and runs without an error

    @polyfill-only @playwright:e2e/playground.e2e.ts
    Scenario: The browser treats rangegroup as an unknown element
      Given the playground page is open in Chromium, Firefox or WebKit
      Then the rangegroup element is an HTMLUnknownElement

    @polyfill-only @playwright:e2e/playground.e2e.ts
    Scenario: The fallback is a named group with two labelled sliders
      Nothing gives the inputs the rangegroup's range of 0 to 1000 yet, so each
      keeps the default range of 0 to 100 and the browser lowers both values to
      100.

      Given the playground page is open in Chromium, Firefox or WebKit
      Then the group "Price range" holds the sliders "Minimum price" and "Maximum price"
      And both sliders have the value 100

    @polyfill-only @playwright:e2e/playground.e2e.ts
    Scenario: The playground passes the automated accessibility check
      Given the playground page is open in Chromium, Firefox or WebKit
      When axe checks the page with the rules it enables by default
      Then it reports no violations
