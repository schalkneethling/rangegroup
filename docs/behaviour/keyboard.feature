Feature: Keyboard
  Each thumb of a rangegroup is a real range input, so the browser handles the
  keys. The polyfill lets the browser change the value and then holds the
  result to the group's rules, as the constraints file describes. Unless a
  scenario says otherwise, a "group of 0 to 1000" means a rangegroup with
  min="0" max="1000", and each input in it has step="10" and no min or max of
  its own. "Gap" means the value of the group's stepbetween attribute. A key
  that cannot move a thumb because the thumb already sits at its limit changes
  nothing and fires no event. The events file holds that scenario.

  Rule: Each enabled thumb is a tab stop, and keys change only the focused thumb

    @resolved @untested
    Scenario: Tab visits each enabled thumb in document order
      The Open UI telecon of 15 May 2025 resolved that each tab stop goes on a
      thumb. The rejected alternative was one tab stop for the whole group with
      the arrow keys moving between thumbs (issue 1185), because the arrow keys
      already change a thumb's value. The polyfill never sets tabindex, so the
      browser's own tab order applies. An empty group or a group whose inputs are
      all disabled has no tab stop.
      Sources:
        Minutes: https://www.w3.org/2025/05/15-openui-minutes.html
        Open UI: https://github.com/openui/open-ui/issues/1185
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L322
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#83

      Given a button, then a group of 0 to 1000 holding three enabled range inputs, then a second button
      When I press Tab starting on the first button
      Then focus moves to the first input, then the second input, then the third input
      And the next Tab press moves focus to the second button
      And Shift+Tab moves focus back through the third, second and first inputs

    @explainer-only @untested
    Scenario: An arrow key changes the focused thumb's value and does not move focus
      The explainer says Arrow Right raises the focused thumb's value by one step,
      and that arrow keys only change the value and do not move focus between
      thumbs. The Open UI telecon of 15 May 2025 resolved that Page Up, Page
      Down, Home and End keep their behaviour from a range input today. Its
      resolution does not name the arrow keys, so this scenario has no
      resolution of its own.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L326
        Minutes: https://www.w3.org/2025/05/15-openui-minutes.html

      Given a group of 0 to 1000 holds inputs at 250 and 750 with a gap of 50
      When I focus the first input and press Arrow Right
      Then the first input reads 260
      And the first input still has focus

    @undefined-upstream @untested
    Scenario: The focused thumb is drawn above a thumb it overlaps
      No source defines which thumb sits on top when two thumbs share a value. In
      Chromium every thumb has the same stacking level, so the thumb later in the
      document covers the earlier one even when the earlier one has focus. The
      plan raises the focused input above the other, so that its focus outline is
      never covered, which meets the focus-not-obscured criterion (success
      criterion 2.4.11) of the Web Content Accessibility Guidelines (WCAG) 2.2.
      The README lists this as a difference from Chromium.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287

      Given a group of 0 to 1000 with a gap of 0 holds inputs at 400 and 400
      When I focus the first input
      Then the first input is drawn above the second input
      And its focus outline is fully visible

  Rule: Keys do what they do on a single range input

    @resolved @untested
    Scenario Outline: Each key asks for the value a single range input would take
      The Open UI telecon of 15 May 2025 resolved that Page Up, Page Down, Home
      and End keep the behaviour they have on a range input today. The rows for
      the arrow keys come from the explainer's list of keys and not from the
      resolution. A page step is a tenth of the input's range but at least
      one step. The group then holds the requested value to its rules, as the
      following scenarios show.
      Sources:
        Minutes: https://www.w3.org/2025/05/15-openui-minutes.html
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L324
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#298

      Given a group of 0 to 1000 holds one input at 250
      When I focus the input and press <key>
      Then the input reads <result>

      Examples:
        | key         | result |
        | Arrow Right | 260    |
        | Arrow Up    | 260    |
        | Arrow Left  | 240    |
        | Arrow Down  | 240    |
        | Page Up     | 350    |
        | Page Down   | 150    |
        | Home        | 0      |
        | End         | 1000   |

    @prototype-only @untested
    Scenario Outline: A key stops at the neighbouring thumb
      The key's result is held to the group's rules, so a thumb stops at its
      neighbour minus or plus the gap and never pushes it. Home on the second
      thumb stops at the first thumb.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#28

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 250 and 750
      When I focus the <thumb> input and press <key>
      Then the <thumb> input reads <result>

      Examples:
        | thumb  | key  | result |
        | first  | End  | 700    |
        | second | Home | 300    |

    @prototype-only @untested
    Scenario: Home goes to the group's minimum when the input's own minimum is lower
      Chromium asks the input for its own minimum and lets the group pull the
      result back into the thumb's range, so Home lands on the group's minimum. The
      polyfill gets the same result because it narrows the input's min to the
      group's min.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#52

      Given a group from 10 to 90 holds an input with min="0" and max="100" at 30
      When I focus the input and press Home
      Then the input reads 10

    @undefined-upstream @untested
    Scenario: A page step follows the input's range, which the polyfill may have narrowed
      The polyfill narrows an input's min and max where they reach outside the
      group's range, and a native range input derives its page step from its own
      range. Chromium leaves the input's own attributes alone, so its page step
      comes from the input's full range. An input of 0 to 100 with step 1 in a
      group of 10 to 90 has a page step of 10 in Chromium and 8 in the polyfill,
      so Page Up from 30 gives 40 in Chromium and 38 in the polyfill. The
      example is derived from the code and nothing in the prototype tests it.
      docs/limits.md lists this difference, which follows from how a polyfill
      works.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#357

      Given a group from 10 to 90 holds an input with min="0", max="100" and step="1" at 30
      When I focus the input and press Page Up
      Then the input reads 38

  Rule: The group owns the direction of the keys

    @resolved @untested
    Scenario: In a right-to-left group an arrow key that raises the value points left
      The Open UI telecon of 8 October 2026 resolved on issue 1525 that a
      rangegroup follows the defaults of a range input and that a child input's
      own orientation does not matter. In a right-to-left group Arrow Left raises
      the value and Arrow Right lowers it. A thumb at its upper limit therefore
      refuses Arrow Left.
      Sources:
        Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
        Open UI: https://github.com/openui/open-ui/issues/1525
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-writing-modes.tentative.html#22

      Given a group of 0 to 1000 with dir="rtl" and a gap of 50 holds inputs at 700 and 750
      When I focus the first input and press Arrow Left
      Then the first input still reads 700
      And no input or change event fires
      When I focus the first input and press Arrow Right
      Then the first input reads 690

    @prototype-only @untested
    Scenario: A writing mode on a child input does not change the direction of its keys
      The same resolution says that a child's orientation does not matter. The
      key direction asserted here comes from Chromium, which reads the direction
      from the group, and its test presses Arrow Right on an input with a
      vertical writing mode and gets the higher value. The plan's accessibility
      section says the polyfill lets the browser handle keys and that the browser
      follows each input's own direction, so the polyfill as planned does not
      meet this scenario. The plan does not say how the polyfill would ignore a
      child's own direction. The README lists this as a proposed departure for
      the owner to decide.
      Sources:
        Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-writing-modes.tentative.html#83

      Given a group of 0 to 1000 in horizontal left-to-right text holds an input at 20 whose own style sets a vertical writing mode
      When I focus the input and press Arrow Right
      Then the input reads 30

  Rule: A screen reader's adjust command obeys the group's rules

    @prototype-only @untested
    Scenario: A screen reader's increase command cannot push a thumb past its limit
      A screen reader's increase and decrease commands change an input's value
      without a key event, so the polyfill checks the result of every input
      event, whatever caused it. Chromium sends the accessibility set-value
      request through the same resolver and refuses it when no legal value
      exists. On Windows, Chromium's UI Automation (UIA) interface, which is the
      interface Windows assistive technology uses to set a value, also rejects a
      value outside the range the thumb reports instead of clamping it.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_slider.cc#90
        Chromium, the Windows interface: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/ui/accessibility/platform/ax_platform_node_win.cc#3500

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 700 and 750
      When I use the screen reader's increase command on the first input
      Then the first input still reads 700
      And no input or change event reaches an author's listener

    @polyfill-only @untested
    Scenario: A swipe or volume key on a phone's screen reader obeys the group's rules
      VoiceOver on iOS (a swipe up or down) and TalkBack on Android (the volume
      keys) send no key events at all, which is why the plan has the polyfill
      correct the result of every input event. Chromium's code covers only the
      accessibility set-value action on a desktop, so the phone behaviour is a
      requirement of the polyfill and not of the prototype. Guidepup, the tool
      that drives desktop screen readers in this project's tests, does not reach
      phones, so a person with a phone checks this scenario.
      Sources:
        Chromium, the set-value action: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_slider.cc#90

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 700 and 750
      When I swipe up on the first input with VoiceOver on an iPhone
      Then the first input still reads 700
