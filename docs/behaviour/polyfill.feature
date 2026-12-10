Feature: What the polyfill does to a page
  The other files describe how a rangegroup behaves. This file describes what
  the polyfill package itself does to the page that loads it: when it steps
  aside, when it enhances a group, what it writes onto the author's elements and
  how it takes all of that back. The proposal describes none of this, because a
  browser's own element needs no installation. Five of the six scenarios here
  carry the status tag for behaviour of the polyfill alone, and the sixth, about
  an input that leaves a group, carries the tag for behaviour that comes from
  Chromium's prototype, because its expected value is the one Chromium's test
  finds. The package's entry points and its fallback in a browser that does
  not know the element are in the package file. "Enhancing" a group means that
  the polyfill starts to hold that group's inputs to the group's rules and to
  draw its track.

  Rule: The polyfill steps aside for a browser that has the element

    @polyfill-only @untested
    Scenario: When HTMLRangeGroupElement exists the polyfill does nothing
      The plan's rule is to step aside whenever the browser defines the
      interface HTMLRangeGroupElement. The polyfill then writes nothing onto the
      page and adds no listener, so the function that install() returns has
      nothing to undo. This is the owner's choice and departs from section 3.5
      of the W3C Technical Architecture Group (TAG) finding on polyfills, which
      advises a speculative polyfill not to detect or defer to a native
      implementation. The README gives the owner's reason. The plan also offers
      an option, named force, that enhances groups anyway for the polyfill's own
      tests. The shape of that option is not yet decided.

      Given a browser that defines HTMLRangeGroupElement
      And a page holds a group of 0 to 1000 with inputs at 250 and 750
      When the page calls install()
      Then the group, its legend and its inputs have no attribute that the polyfill wrote
      And a spy on addEventListener on the group, its legend and its inputs has recorded no call from the polyfill

    @polyfill-only @untested
    Scenario: The polyfill never defines the element's name and never registers a custom element
      A custom element's name must contain a hyphen, so registering "rangegroup"
      throws a SyntaxError in Chromium. The browser gives an unknown element the
      HTMLUnknownElement interface, which can be styled, found with a selector and
      listened on, and which the polyfill therefore uses as it is. The polyfill
      gives up what a custom element would provide: its lifecycle callbacks, which
      one mutation observer replaces, and its shadow root. It never defines the
      name HTMLRangeGroupElement, so that a later check for that name stays honest
      in a page that loaded the polyfill. docs/limits.md lists the consequences.

      Given a browser that does not define HTMLRangeGroupElement
      When the page calls install()
      Then the name HTMLRangeGroupElement is still not defined
      And a rangegroup element is still an HTMLUnknownElement

  Rule: The polyfill enhances groups when it installs and when they arrive

    @polyfill-only @untested
    Scenario: Groups in the page are enhanced when install() runs, and later groups a moment after they arrive
      The plan says a group that a script adds is enhanced a moment later, on the
      next microtask, because the polyfill watches for new groups with a mutation
      observer. A page that needs the group at once can call one of the exported
      functions with it, which enhances it immediately. The plan does not name the
      function that does this, so the issue that builds it decides.

      Given a page holds a group of 0 to 1000 with an input at 750
      When the page calls install()
      Then the group is enhanced
      When a script appends a second group to the page
      Then the second group is not enhanced in the same task
      And the second group is enhanced after the next microtask

  Rule: Everything the polyfill writes is listed, and install()'s result removes it

    @polyfill-only @untested
    Scenario: The polyfill writes only what the plan lists, and only where the author left a gap
      The plan lists everything that the polyfill writes onto an author's elements.
      On the group it writes a marker attribute, a role of group and an
      aria-labelledby that points at the first legend, and a state attribute when
      every thumb is disabled. It writes the role and the name only when the author
      set none. On the legend it writes an id only when the legend has none. On
      each input it writes min and max where the author left them out or where they
      reach outside the group's range, two attributes for styling, a start position
      for the thumb and the disabled attribute while the group is disabled. Inside
      the group it adds one track element as the last child, hidden from assistive
      technology. The plan's list has no other item, and the names of the marker
      and styling attributes are decided in the issues that build them.

      Given a group of 0 to 1000 holds a legend with an id, inputs at 200 and 800 and a role of "region"
      When the polyfill enhances the group
      Then the group's role is still "region"
      And the legend's id is unchanged
      And the group has one new element, a track, as its last child

    @polyfill-only @untested
    Scenario: The function that install() returns removes everything the polyfill wrote
      The plan says that the returned function removes all of it: the attributes,
      the track, the listeners and the wrapped setters. The author's own
      attributes come back, which means an input's authored min and max return.
      The polyfill writes no value, so an input keeps the value it holds at that
      moment, except that the browser cuts a value to the range the restored
      attributes give. An input with no min or max of its own has the default
      range of 0 to 100, so the second input below reads 100 afterwards, as in
      the scenario about the effective range in constraints.feature.

      Given a group of 0 to 1000 holds an input with max="2000" at 1000 and an input with no min or max at 750
      And the polyfill has enhanced the group
      When the page calls the function that install() returned
      Then the first input reads max "2000" again
      And the second input has no min or max attribute
      And the group has no attribute and no element that the polyfill wrote
      And the first input reads 1000
      And the second input reads 100

    @prototype-only @untested
    Scenario: An input that leaves the group gets its own range back, and the browser then clamps its value
      Chromium re-checks an input that leaves a group against its own range, in a
      task of its own. Its test takes an input at 750 out of a group of 0 to
      1000 and finds 100 afterwards, since the input then has the default range of
      0 to 100. The plan does not say when the polyfill takes back the range it
      wrote onto a single input. This scenario states the result Chromium gives, and
      the README asks the owner whether the polyfill should instead restore the
      value the author wrote.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1762

      Given a group of 0 to 1000 holds an input at 750 with no min or max of its own
      And the polyfill has enhanced the group
      When a script moves the input outside the group
      Then the input has no min or max attribute again
      And after the pending tasks the input reads 100
