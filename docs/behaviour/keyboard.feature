Feature: Keyboard
  Each thumb of a rangegroup is a real range input, so the browser handles the
  keys. The polyfill lets the browser change the value and then holds the
  result to the rangegroup's rules, which constraints.feature describes. A key
  that cannot move an input because the input is already at its limit changes
  nothing and fires no event, and events.feature holds that scenario.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: Each enabled thumb is a tab stop, and keys change only the focused thumb

    @resolved @untested
    Scenario: Tab stops on each enabled input once, in the order the inputs appear in the document
      Given a page holds a button "Before", then a rangegroup with min="0" and max="1000", then a button "After"
      And the rangegroup holds three enabled range inputs with step="10"
      And the button "Before" has focus
      When I press Tab three times
      Then focus stops on the first input, then on the second input, then on the third input
      When I press Tab once more
      Then the button "After" has focus
      When I press Shift+Tab three times
      Then focus stops on the third input, then on the second input, then on the first input

      # Notes:
      #   The Open UI meeting of 15 May 2025 resolved that each tab stop goes on
      #   a thumb. The rejected alternative was one tab stop for the whole group
      #   with the arrow keys moving between thumbs (issue 1185), because the
      #   arrow keys already change a thumb's value. The polyfill never sets
      #   tabindex, so the browser's own tab order applies. An empty group or a
      #   group whose inputs are all disabled has no tab stop.
      # Sources:
      #   Minutes: https://www.w3.org/2025/05/15-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1185
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L322
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#83

    @explainer-only @untested
    Scenario: An arrow key changes the focused input's value and leaves focus where it is
      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I focus the first input
      And I press Arrow Right
      Then the first input has the value 260
      And the first input still has focus

      # Notes:
      #   The explainer says Arrow Right raises the focused thumb's value by one
      #   step, and that arrow keys only change the value and do not move focus
      #   between thumbs. The Open UI meeting of 15 May 2025 resolved that Page
      #   Up, Page Down, Home and End keep their behaviour from a range input
      #   today. Its resolution does not name the arrow keys, so this scenario
      #   has no resolution of its own.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L326
      #   Minutes: https://www.w3.org/2025/05/15-openui-minutes.html

    @undefined-upstream @untested
    Scenario: The focused thumb is drawn on top of a thumb it overlaps
      Given a rangegroup with min="0", max="1000" and stepbetween="0"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      When I focus the first input
      Then the first thumb is drawn on top of the second thumb
      And the first thumb's focus outline is fully visible

      # Notes:
      #   No source defines which thumb sits on top when two thumbs share a
      #   value. In Chromium every thumb has the same stacking level, so the
      #   thumb later in the document covers the earlier one even when the
      #   earlier one has focus. The plan raises the focused input above the
      #   other, so that its focus outline is never covered, which meets the
      #   focus-not-obscured criterion (success criterion 2.4.11) of the Web
      #   Content Accessibility Guidelines (WCAG) 2.2. The README lists this as
      #   a difference from Chromium.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287

  Rule: Keys do what they do on a single range input

    @explainer-only @untested
    Scenario Outline: Each arrow key asks for the value that it asks for on a single range input with the same range
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10" and the value 250
      When I focus the input
      And I press <key>
      Then the input has the value <result>

      Examples:
        | key         | result |
        | Arrow Right | 260    |
        | Arrow Up    | 260    |
        | Arrow Left  | 240    |
        | Arrow Down  | 240    |

      # Notes:
      #   The explainer's list of keys says that an arrow key changes the value
      #   by one step. The Open UI meeting of 15 May 2025 resolved what Page Up,
      #   Page Down, Home and End do, and its resolution does not name the arrow
      #   keys, so the next scenario holds those four keys. The group then holds
      #   the requested value to its rules, as the following scenarios show.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L325
      #   Minutes: https://www.w3.org/2025/05/15-openui-minutes.html
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#298

    @resolved @untested
    Scenario Outline: Page Up, Page Down, Home and End ask for the value that they ask for on a single range input with the same range
      Page Up and Page Down move by a page step, which is a tenth of the input's
      range and at least one step. Here the range is 1000, so a page step is 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10" and the value 250
      When I focus the input
      And I press <key>
      Then the input has the value <result>

      Examples:
        | key       | result |
        | Page Up   | 350    |
        | Page Down | 150    |
        | Home      | 0      |
        | End       | 1000   |

      # Notes:
      #   The Open UI meeting of 15 May 2025 resolved that Page Up, Page Down,
      #   Home and End keep the behaviour they have on a range input today. The
      #   group then holds the requested value to its rules, as the following
      #   scenarios show.
      # Sources:
      #   Minutes: https://www.w3.org/2025/05/15-openui-minutes.html
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L327
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#298

    @prototype-only @untested
    Scenario Outline: A key that asks for a value beyond the neighbouring input stops short of it
      End on the first input asks for 1000 and stops at 750 - 50 = 700. Home on
      the second input asks for 0 and stops at 250 + 50 = 300.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I focus the <input> input
      And I press <key>
      Then the <input> input has the value <result>

      Examples:
        | input  | key  | result |
        | first  | End  | 700    |
        | second | Home | 300    |

      # Notes:
      #   The key's result is held to the group's rules, so a thumb stops at its
      #   neighbour minus or plus the value of stepbetween and never pushes the
      #   neighbour. Home on the second thumb stops at the first thumb.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#28

    @prototype-only @untested
    Scenario: Home stops at the rangegroup's min when the input's own min is lower
      Given a rangegroup with min="10" and max="90"
      And the rangegroup holds one range input with min="0", max="100" and the value 30
      When I focus the input
      And I press Home
      Then the input has the value 10

      # Notes:
      #   Chromium asks the input for its own minimum and lets the group pull
      #   the result back into the thumb's range, so Home lands on the group's
      #   minimum. The polyfill leaves the input's min="0" as the author wrote
      #   it. The browser's own key handling takes the value to 0, and the
      #   polyfill then gives the input the nearest value the group's rules
      #   allow, which is 10.
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245 that
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error", and left what a browser does with such a thumb to issue
      #   1559, which is open. An input of 0 to 100 in a group of 10 to 90
      #   is that error, so the result here is the prototype's and may change.
      #   The scenarios under "Each thumb's range is the overlap of its own
      #   range and the rangegroup's" in constraints.feature have the detail.
      # Sources:
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#52

    @prototype-only @untested
    Scenario: Page Up moves by a tenth of the input's own range, even when the rangegroup's range is narrower
      The input's own range of 0 to 100 is 100 wide, so the page step is 10 and
      Page Up from 30 gives 40.

      Given a rangegroup with min="10" and max="90"
      And the rangegroup holds one range input with min="0", max="100", step="1" and the value 30
      When I focus the input
      And I press Page Up
      Then the input has the value 40

      # Notes:
      #   A native range input derives its page step from its own min and max.
      #   Chromium leaves the input's own attributes alone, so in a group of 10
      #   to 90 an input of 0 to 100 with step 1 keeps a page step of 10, and
      #   Page Up from 30 gives 40. The polyfill does the same, because it
      #   writes no min or max onto an input that has its own. The example is
      #   derived from the code and nothing in the prototype tests it.
      #   The plan's mechanism narrowed the input's range to 10 to 90, which
      #   gave a page step of 8 and a result of 38, and docs/limits.md listed
      #   that as a limit. The owner's decision 3 of 27 December 2026 removed
      #   the narrowing, and the limit went with it.
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245 that
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error", and left what a browser does with such a thumb to issue
      #   1559, which is open. An input of 0 to 100 in a group of 10 to 90
      #   is that error, so the result here is the prototype's and may change.
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245 that
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error", and left what a browser does with such a thumb to issue
      #   1559, which is open. An input of 0 to 100 in a group of 10 to 90
      #   is that error, and the difference shows only in such markup.
      #   The scenarios under "Each thumb's range is the overlap of its own
      #   range and the rangegroup's" in constraints.feature have the detail.
      # Sources:
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#357

  Rule: The rangegroup owns the direction of the keys

    @resolved @untested
    Scenario: In a right-to-left rangegroup Arrow Left raises the value and Arrow Right lowers it
      The first input cannot rise above 700, because the second input is at 750
      and stepbetween is 50. So Arrow Left, the key that raises the value here,
      is refused.

      Given a rangegroup with dir="rtl", min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 700 and 750
      When I focus the first input
      And I press Arrow Left
      Then the first input still has the value 700
      And no input event or change event fires
      When I press Arrow Right
      Then the first input has the value 690

      # Notes:
      #   The Open UI meeting of 8 October 2026 resolved on issue 1525 that a
      #   rangegroup follows the defaults of a range input and that a child
      #   input's own orientation does not matter. In a right-to-left group
      #   Arrow Left raises the value and Arrow Right lowers it. A thumb at its
      #   upper limit therefore refuses Arrow Left.
      # Sources:
      #   Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1525
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-writing-modes.tentative.html#22

    @prototype-only @untested
    Scenario: A vertical writing mode on one input does not change which way its arrow keys point
      Given a rangegroup with min="0" and max="1000", in horizontal left-to-right text
      And the rangegroup holds one range input with step="10" and the value 20
      And the input's own style sets a vertical writing mode
      When I focus the input
      And I press Arrow Right
      Then the input has the value 30

      # Notes:
      #   The Open UI meeting of 8 October 2026 resolved that a child's
      #   orientation does not matter. The key direction asserted here comes
      #   from Chromium, which reads the direction from the group, and its test
      #   presses Arrow Right on an input with a vertical writing mode and gets
      #   the higher value. The plan's accessibility section says the polyfill
      #   lets the browser handle keys and that the browser follows each input's
      #   own direction, so the polyfill as planned does not meet this scenario.
      #   The plan does not say how the polyfill would ignore a child's own
      #   direction. The owner decided on 27 December 2026 that the polyfill
      #   overrides the key direction of such an input, because Open UI and
      #   Chromium agree (decision 12 in the README). The issue that builds it
      #   decides how.
      # Sources:
      #   Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-writing-modes.tentative.html#83

  Rule: A screen reader's adjust command obeys the rangegroup's rules

    @prototype-only @untested
    Scenario: A screen reader's increase command cannot move an input past its limit
      The first input cannot rise above 700, because the second input is at 750
      and stepbetween is 50.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 700 and 750
      When I use the screen reader's increase command on the first input
      Then the first input still has the value 700
      And no input event or change event reaches a listener that the page added

      # Notes:
      #   A screen reader's increase and decrease commands change an input's
      #   value without a key event, so the polyfill checks the result of every
      #   input event, whatever caused it. Chromium sends the accessibility
      #   set-value request through the same resolver, which is the code that
      #   works out the nearest value the group's rules allow, and refuses it
      #   when no legal value exists. On Windows, Chromium's UI Automation (UIA)
      #   interface, which is the interface Windows assistive technology uses to
      #   set a value, also rejects a value outside the range the thumb reports
      #   instead of clamping it.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_slider.cc#90
      #   Chromium, the Windows interface: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/ui/accessibility/platform/ax_platform_node_win.cc#3500

    @polyfill-only @untested
    Scenario: A phone screen reader's swipe or volume key cannot move an input past its limit
      The first input cannot rise above 700, because the second input is at 750
      and stepbetween is 50.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 700 and 750
      When I swipe up on the first input with VoiceOver on an iPhone
      Then the first input still has the value 700

      # Notes:
      #   VoiceOver on iOS (a swipe up or down) and TalkBack on Android (the
      #   volume keys) send no key events at all, which is why the plan has the
      #   polyfill correct the result of every input event. Chromium's code
      #   covers only the accessibility set-value action on a desktop, so the
      #   phone behaviour is a requirement of the polyfill and not of the
      #   prototype. Guidepup, the tool that drives desktop screen readers in
      #   this project's tests, does not reach phones, so a person with a phone
      #   checks this scenario.
      # Sources:
      #   Chromium, the set-value action: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_slider.cc#90
