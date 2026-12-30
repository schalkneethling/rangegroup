Feature: What the polyfill does to a page
  The other files describe how a rangegroup behaves. This file describes what
  the polyfill package itself does to the page that loads it: when it steps
  aside, when it enhances a rangegroup, what it writes onto the author's
  elements and how it takes all of that back. The proposal describes none of
  this, because a browser's own element needs no installation. The package's
  entry points, and its fallback in a browser that does not know the element,
  are in package.feature. To "enhance" a rangegroup means that the polyfill
  starts to hold its inputs to its rules and to draw its track.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: The polyfill steps aside for a browser that has the element

    @polyfill-only @untested
    Scenario: In a browser that defines HTMLRangeGroupElement, install() changes nothing on the page
      A spy is a wrapper that a test puts around a function to record each call.

      Given a browser that defines HTMLRangeGroupElement
      And a page holds a rangegroup with min="0" and max="1000"
      And the rangegroup holds a legend, and two range inputs with step="10" and the values 250 and 750
      When the page calls install()
      Then the rangegroup, its legend and its inputs have no attribute that the polyfill wrote
      And a spy on addEventListener on the rangegroup, its legend and its inputs has recorded no call from the polyfill

      # Notes:
      #   The plan's rule is to step aside whenever the browser defines the
      #   interface HTMLRangeGroupElement. The polyfill then writes nothing onto
      #   the page and adds no listener, so the function that install() returns
      #   has nothing to undo. This is the owner's choice and departs from
      #   section 3.5 of the W3C Technical Architecture Group (TAG) finding on
      #   polyfills, which advises a speculative polyfill not to detect or defer
      #   to a native implementation. The README gives the owner's reason. The
      #   plan also offers an option, named force, that enhances groups anyway
      #   for the polyfill's own tests. The shape of that option is not yet
      #   decided.

    @polyfill-only @untested
    Scenario: The polyfill does not define HTMLRangeGroupElement and does not register rangegroup as a custom element
      Given a browser that does not define HTMLRangeGroupElement
      When the page calls install()
      Then the name HTMLRangeGroupElement is still not defined
      And a rangegroup element is still an HTMLUnknownElement

      # Notes:
      #   A custom element's name must contain a hyphen, so registering
      #   "rangegroup" throws a SyntaxError in Chromium. The browser gives an
      #   unknown element the HTMLUnknownElement interface, which can be styled,
      #   found with a selector and listened on, and which the polyfill
      #   therefore uses as it is. The polyfill gives up what a custom element
      #   would provide: its lifecycle callbacks, which one mutation observer
      #   replaces, and its shadow root. It never defines the name
      #   HTMLRangeGroupElement, so that a later check for that name stays
      #   honest in a page that loaded the polyfill. docs/limits.md lists the
      #   consequences.

  Rule: The polyfill enhances rangegroups when it installs and when they arrive

    @polyfill-only @untested
    Scenario: install() enhances the rangegroups already in the page, and enhances a rangegroup that a script adds later one microtask after it arrives
      A microtask is work that the browser runs as soon as the running script
      finishes, before it handles the next event.

      Given a page holds a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10" and the value 750
      When the page calls install()
      Then the polyfill has enhanced the rangegroup
      When a script appends a second rangegroup to the page
      Then the polyfill has not enhanced the second rangegroup in the same task
      And the polyfill has enhanced the second rangegroup after the next microtask

      # Notes:
      #   The plan says a group that a script adds is enhanced a moment later,
      #   on the next microtask, because the polyfill watches for new groups
      #   with a mutation observer. A page that needs the group at once can call
      #   one of the exported functions with it, which enhances it immediately.
      #   The plan does not name the function that does this, so the issue that
      #   builds it decides.

  Rule: Everything the polyfill writes is listed, and install()'s result removes it

    @polyfill-only @untested
    Scenario: The polyfill keeps a role and a legend id that the author wrote, and adds one track element
      Given a rangegroup with min="0", max="1000" and role="region"
      And the rangegroup holds a legend with an id, and two range inputs with step="10" and the values 200 and 800
      When the polyfill enhances the rangegroup
      Then the rangegroup's role is still "region"
      And the legend's id is unchanged
      And the rangegroup has one new element, a track, as its last child

      # Notes:
      #   The polyfill writes only what the plan lists. It keeps a role and a
      #   legend id that the author wrote, and it never replaces a min or max
      #   that the author wrote. The plan lists everything that the polyfill
      #   writes onto an author's elements.
      #   On the group it writes a marker attribute, a role of group and an
      #   aria-labelledby that points at the first legend, and a state attribute
      #   when every thumb is disabled. It writes the role and the name only
      #   when the author set none. On the legend it writes an id only when the
      #   legend has none. On each input it writes min and max where the author
      #   left them out, two attributes for styling, a start position for the
      #   thumb and the disabled attribute while the group is disabled. It also
      #   writes that disabled attribute on every other form control in the
      #   group, as disabled.feature says. Inside the group it
      #   adds one track element as the last child, hidden from assistive
      #   technology. The plan's list has one more item, a min or max that
      #   reaches outside the group's range, which the owner's decision 3 of 27
      #   December 2026 removed, as the scenario about what the polyfill writes
      #   onto each input in constraints.feature says. The names of the marker
      #   and styling attributes are decided in the issues that build them.

    @polyfill-only @untested
    Scenario: The function that install() returns removes everything the polyfill wrote
      Without a min or max of its own, the second input has the browser's default
      range of 0 to 100 again, so the browser lowers its value from 750 to 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with max="2000", step="10", the value 1000 and no min
      And the rangegroup holds a second range input with step="10", the value 750 and no min or max
      And the polyfill has enhanced the rangegroup
      When the page calls the function that install() returned
      Then the first input has no min attribute again and still has max="2000"
      And the second input has no min attribute and no max attribute
      And the rangegroup has no attribute and no element that the polyfill wrote
      And the first input has the value 1000
      And the second input has the value 100

      # Notes:
      #   The plan says that the returned function removes all of it: the
      #   attributes, the track, the listeners and the wrapped setters. The
      #   polyfill never changed a min or max that the author wrote, so only the
      #   ones it filled in go. On uninstall the polyfill writes no value, so an
      #   input keeps the value it holds at that moment, except that the browser
      #   cuts a value to the range the remaining attributes give. The
      #   polyfill's one planned write of a value happens at enhancement, as the
      #   scenario about what the polyfill writes onto each input in
      #   constraints.feature describes. An input with no min or max of its own
      #   has the default range of 0 to 100, so the second input reads 100
      #   afterwards, as in that scenario.

    @prototype-only @untested
    Scenario: An input moved out of its rangegroup gets its own range back, and the browser then lowers its value to fit
      Outside the rangegroup the input has the browser's default range of 0 to
      100, so the browser lowers its value from 750 to 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10" and the value 750
      And the polyfill has enhanced the rangegroup
      When a script moves the input outside the rangegroup
      Then the input has no min attribute and no max attribute again
      And after the pending tasks have run the input has the value 100

      # Notes:
      #   Chromium re-checks an input that leaves a group against its own range,
      #   in a task of its own. Its test takes an input at 750 out of a group of
      #   0 to 1000 and finds 100 afterwards, since the input then has the
      #   default range of 0 to 100. The plan does not say when the polyfill
      #   takes back the range it wrote onto a single input. This scenario
      #   states the result Chromium gives. The owner decided on 27 December
      #   2026 that the polyfill follows it and does not restore the value the
      #   author wrote (decision 9 in the README).
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1762
