Feature: Datalist
  A rangegroup can point at a datalist element with its list attribute. A
  datalist is the HTML element that holds a list of option elements an input can
  suggest. The options draw shared tick marks on the track, and a pointer press
  snaps to the nearest option that the rules allow the pressed thumb. Those
  rules are the thumb's own step, its range and the room its neighbours leave,
  and constraints.feature defines them. An optional keyboard module makes the
  arrow keys move from option to option.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: The rangegroup's list attribute draws shared ticks

    @explainer-only @untested
    Scenario: The rangegroup's datalist draws one tick for each option, at the option's share of the range
      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0, 25, 50, 75 and 100
      Then the track shows five ticks, at 0%, 25%, 50%, 75% and 100% of the way from its left end

      # Notes:
      #   The explainer says the datalist can be associated with the group as a
      #   whole and that all inputs in it share the same tick marks. Chromium
      #   draws the ticks as part of the track that assistive technology does
      #   not see, and its public pseudo-element for a tick is not exposed yet,
      #   so authors cannot style them there. The polyfill draws a tick for each
      #   option whose value is a number inside the group's range and places it
      #   by its share of the range.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L438
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

    @prototype-only @untested
    Scenario: An option whose value is not a number, or lies outside the rangegroup's range, draws no tick
      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0, 50, 150 and "abc", and an option with no value
      Then the track shows two ticks, at 0% and 50% of the way from its left end

      # Notes:
      #   Chromium draws a tick for each usable option inside the group's scale,
      #   which excludes an option with an empty or non-numeric value, a
      #   disabled option and a duplicate. The plan states the rule for the
      #   polyfill in the same terms for numbers and range.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

    @undefined-upstream @untested
    Scenario: A tick's label shows the option's label or text as plain text and never as markup
      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds one option with the value 50 and the text "<b>Half</b>"
      Then the tick 50% of the way from the track's left end shows the characters "<b>Half</b>" as plain text
      And the tick contains no b element

      # Notes:
      #   The explainer names a pseudo-element for the label of a tick and says
      #   nothing about where the label's text comes from. The polyfill reads
      #   the option's label attribute, or the option's text when it has none,
      #   and writes it as text and never as markup, so an option's text cannot
      #   add elements to the page.
      # Sources:
      #   Explainer, the tick label: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L91

    @undefined-upstream @untested
    Scenario: The ticks are drawn again when the datalist's options, its id or the rangegroup's list attribute change
      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0 and 100
      When a script adds an option with the value 50 to the datalist
      Then the track shows three ticks, at 0%, 50% and 100% of the way from its left end
      When a script changes the rangegroup's list attribute to "other"
      Then the track shows no ticks

      # Notes:
      #   No source says when ticks refresh. The polyfill draws them again when
      #   an option is added, removed or changed, when the datalist's id
      #   changes, and when the group's list attribute changes. It looks for the
      #   datalist in the group's own root, which is the document, or the shadow
      #   root that the page handed to the polyfill.

    @prototype-only @untested
    Scenario: The ticks stay where they are when a new value changes which options the rules allow a thumb
      Given a rangegroup with min="0", max="100", stepbetween="25" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 25 and 75
      And a datalist with id="stops" holds options with the values 0, 25, 50, 75 and 100
      When a script sets the first input's value property to "50"
      Then the track still shows five ticks, at 0%, 25%, 50%, 75% and 100% of the way from its left end

      # Notes:
      #   Chromium draws every usable option in the group's scale, whether or
      #   not a thumb may take it at that moment, so the ticks stay where they
      #   are while the set of options a thumb may snap to changes.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#293
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

    @prototype-only @untested
    Scenario: The ticks are hidden from assistive technology
      The accessibility tree is the tree of roles and names that the browser
      builds from the page for assistive technology, such as a screen reader.

      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0, 25, 50, 75 and 100
      Then the accessibility tree has no item for any tick

      # Notes:
      #   Chromium marks every tick as hidden from the accessibility tree, and
      #   the plan does the same, so a screen reader reads sliders and no extra
      #   items.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1739

    @explainer-only @untested
    Scenario: The rangegroup's list attribute wins over an input's own list attribute
      Given a rangegroup with min="0", max="100" and list="group-stops"
      And the rangegroup holds one range input with list="child-stops", step="1" and the value 20
      And a datalist with id="group-stops" holds options with the values 0 and 100
      And a datalist with id="child-stops" holds options with the values 10, 20 and 30
      Then the track shows two ticks, at 0% and 100% of the way from its left end

      # Notes:
      #   The explainer says the group's value takes precedence when the group
      #   is supported, so that an author can also set list on each child for
      #   browsers without the element. Chromium's group list wins, and a group
      #   with no list leaves each child's own list in force.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L461
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1592
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#53

    @resolved @untested
    Scenario: A rangegroup that has no list attribute draws its ticks from the first datalist inside it
      Given a rangegroup with min="0" and max="100", and no list attribute
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And the rangegroup holds a first datalist whose options have the values 0 and 100
      And the rangegroup holds a second datalist whose options have the values 25, 50 and 75
      Then the track shows two ticks, at 0% and 100% of the way from its left end

      # Notes:
      #   Open UI: the meeting of 10 December 2026 resolved on issue 1550
      #   "Nesting a datalist in a rangegroup makes sense, but note that this
      #   could break non-polyfilled progressive enhancement capability. In case
      #   of more than 1 datalist, the first one gets picked. To be looked at
      #   how combining id reference with nesting should behave." So the first
      #   datalist inside the group belongs to the group. The resolution does
      #   not say whether "nesting" means a child of the group or any element
      #   inside it. A comment of 11 December 2026 on the issue proposes the
      #   first datalist child in tree order, and that is not resolved. Both
      #   datalists here are children of the group, so this scenario holds under
      #   either reading, and the issue that builds the ticks settles which one
      #   the polyfill reads until Open UI says. The issue stays open.
      #   Chromium: the code reads only the datalist that the group's list
      #   attribute names, so a datalist inside the group draws no ticks there.
      #   Explainer: it describes the list attribute only and does not record
      #   the resolution yet.
      #   The owner decided on 27 December 2026 that the polyfill follows the
      #   resolution, because Open UI comes first where it states a rule
      #   (decision 13 in the README). Until then this scenario expected
      #   Chromium's result, a track with no ticks. The datalist inside the
      #   group also gives the options that a pointer press snaps to and that
      #   the keyboard module's arrow keys move between, as a datalist that the
      #   list attribute names does.
      # Sources:
      #   Open UI: https://github.com/openui/open-ui/issues/1550
      #   Minutes: https://www.w3.org/2026/12/10-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1550#issuecomment-7597560447
      #   Open UI, the first datalist child: https://github.com/openui/open-ui/issues/1550#issuecomment-7635424415
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L438
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#235

    @prototype-only @untested
    Scenario: The rangegroup's list attribute wins over a datalist inside the rangegroup
      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And the rangegroup holds a datalist with no id whose options have the values 25, 50 and 75
      And a datalist with id="stops", outside the rangegroup, holds options with the values 0 and 100
      Then the track shows two ticks, at 0% and 100% of the way from its left end

      # Notes:
      #   The Open UI resolution of 10 December 2026 on issue 1550 left this
      #   case open: "To be looked at how combining id reference with nesting
      #   should behave." Chromium reads only the datalist that the group's list
      #   attribute names, so the named datalist wins there. A comment of 11
      #   December 2026 on the issue proposes the same, as a label's for
      #   attribute wins over the control inside the label, and it is not
      #   resolved. The owner decided on 27 December 2026 that the polyfill
      #   follows Chromium until Open UI resolves it (decision 13 in the
      #   README).
      # Sources:
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1550#issuecomment-7597560447
      #   Open UI, the list attribute winning: https://github.com/openui/open-ui/issues/1550#issuecomment-7635424415
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#235

  Rule: A pointer press snaps to the nearest option that the rules allow the thumb

    @explainer-only @untested
    Scenario: A press on the track moves the nearest thumb to the option nearest the pointer
      The press asks for the value 48. The first input, at 20, is 28 away and the
      second, at 80, is 32 away, so the first input moves. The option nearest to
      48 is 50.

      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0, 25, 50, 75 and 100
      When I press the track 48% of the way from its left end
      And I release the pointer
      Then the first input has the value 50

      # Notes:
      #   The explainer says that a datalist on a range input today gives tick
      #   marks and pointer snapping. Chromium snaps the pointer's value to the
      #   closest legal option, with no limit on the distance, and the polyfill
      #   does the same, then holds the result to the group's rules. A legal
      #   option is an option value that the group's rules allow for that thumb
      #   as it stands, which includes the thumb's own step, its range and the
      #   room its neighbours leave.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L334
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671

    @prototype-only @untested
    Scenario: A press skips an option that the rules do not allow the pressed thumb
      The first input may go no higher than 80 - 50 = 30. The option nearest to
      48 is 50, which is out of its reach, so it goes to 25, the nearest option
      that the rules allow it.

      Given a rangegroup with min="0", max="100", stepbetween="50" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      And a datalist with id="stops" holds options with the values 0, 25, 50, 75 and 100
      When I press the track 48% of the way from its left end
      And I release the pointer
      Then the first input has the value 25

      # Notes:
      #   Chromium compares the press only with the options that the thumb may
      #   take at that moment. The example is derived from the code and nothing
      #   in the prototype's tests uses these numbers.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#218

    @prototype-only @untested
    Scenario: A press exactly halfway between two options goes to the lower one
      The press asks for the value 50, which is 50 away from both options.

      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 10
      And a datalist with id="stops" holds options with the values 0 and 100
      When I press the track 50% of the way from its left end
      And I release the pointer
      Then the input has the value 0

      # Notes:
      #   Chromium keeps the first of two equally near options when it walks
      #   them in ascending order, so the lower option wins a tie. The group has
      #   one thumb, so that both options are legal for it and the tie is the
      #   only thing that decides. The example is derived from the code.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1675

    @prototype-only @untested
    Scenario: A press goes to an option only while the rules allow the thumb at least one, and otherwise to the pressed value
      The first input may go no higher than 20, where the second input sits.
      Both options, 90 and 100, are out of its reach, so the press keeps the
      value it asked for, 14.

      Given a rangegroup with min="0", max="100" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 10 and 20
      And a datalist with id="stops" holds options with the values 90 and 100
      When I press the track 14% of the way from its left end
      And I release the pointer
      Then the first input has the value 14

      # Notes:
      #   A press lands only on options while any option is legal for the thumb.
      #   The plan says that when no option is legal for the thumb the group's
      #   own value stands. Chromium switches from snapping to the plain request
      #   in the same way. The example is derived from the code.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671

  Rule: With the keyboard module the arrow keys move from option to option

    @prototype-only @untested
    Scenario: With the keyboard module, an arrow key moves the value to the next or the previous option
      Given a rangegroup with min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 100
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is loaded
      When I focus the input
      And I press Arrow Right
      Then the input has the value 1000
      When I press Arrow Left
      Then the input has the value 100
      When I press Arrow Left again
      Then the input has the value 0
      And each of the three key presses fired one input event and then one change event

      # Notes:
      #   The explainer proposes that, with a datalist attached, the arrow keys
      #   move to the adjacent option, which is new behaviour and which it lists
      #   as an open question. Chromium implements it behind the flag
      #   RangeGroupDatalistKeyboardNavigation, and the polyfill ships it as an
      #   optional module. The module cancels the browser's own key handling,
      #   sets the value and fires an input event and then a change event on the
      #   input. Those events come from the polyfill, so event.isTrusted is
      #   false, which conflicts with the plan's statement that keyboard events
      #   stay trusted. The owner decided on 28 December 2026 to ship the module
      #   with that limit (decision 11 in the README), and docs/limits.md lists
      #   it. The alternative was to leave the browser's handling in place,
      #   which cannot reach a datalist option.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L334
      #   Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L967
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#641
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#23

    @prototype-only @untested
    Scenario: With the keyboard module, an arrow key moves a value that lies between two options to the option on the key's side
      Given a rangegroup with min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 150
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is loaded
      When I focus the input
      And I press Arrow Right
      Then the input has the value 1000
      When a script sets the input's value property back to "150"
      And I press Arrow Left
      Then the input has the value 100

      # Notes:
      #   Chromium picks the next larger legal option for an increase and the
      #   next smaller one for a decrease, so a value between two options moves
      #   to the one on the side of the key.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#655

    @prototype-only @untested
    Scenario: With the keyboard module, an arrow key changes nothing when the rules allow the input no option on the key's side
      The next option above 100 is 1000. The second input is at 1000 and
      stepbetween is 1, so the first input may go no higher than 999. It cannot
      reach that option, and it does not move by its own step to 101 either.

      Given a rangegroup with min="0", max="10000", stepbetween="1" and list="stops"
      And the rangegroup holds two range inputs with step="1" and the values 100 and 1000
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is loaded
      When I focus the first input
      And I press Arrow Right
      Then the first input still has the value 100
      And no input event or change event fires

      # Notes:
      #   Chromium lists the options that the rules allow the input, here 0 and
      #   100. When that list has at least one option and none lies in the key's
      #   direction, it keeps the current value, and it does not step by the
      #   input's step instead. The polyfill's module does the same and fires no
      #   event. When the rules allow the input no option at all, Chromium does
      #   step by the input's step. That follows from the code, no test in the
      #   prototype checks it, and this scenario does not cover it.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#655
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#23

    @prototype-only @untested
    Scenario: With the keyboard module in a right-to-left rangegroup, Arrow Left moves to the next higher option
      Given a rangegroup with dir="rtl", min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 100
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is loaded
      When I focus the input
      And I press Arrow Left
      Then the input has the value 1000

      # Notes:
      #   Chromium's module follows the writing direction, so in a right-to-left
      #   group Arrow Left raises the value, as it does for a native range
      #   input.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#94

    @prototype-only @untested
    Scenario: With the keyboard module, Page Up, Page Down, Home and End still move as they do without a datalist
      A page step is a tenth of the input's range of 10000, which is 1000. So
      Page Up from 100 gives 1100, which is not an option.

      Given a rangegroup with min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 100
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is loaded
      When I focus the input
      And I press Page Up
      Then the input has the value 1100
      When I press Home
      Then the input has the value 0

      # Notes:
      #   Chromium sends only the two arrow directions through the datalist, and
      #   the other keys use the browser's own handling. A page step on an input
      #   with a range of 10000 and a step of 1 is 1000, so Page Up from 100
      #   gives 1100. The Page Up result is derived from the page step rule in
      #   keyboard.feature.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#291

    @prototype-only @untested
    Scenario: Without the keyboard module, an arrow key moves the value by the input's step
      Given a rangegroup with min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="10" and the value 100
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      And the polyfill's optional keyboard module is not loaded
      When I focus the input
      And I press Arrow Right
      Then the input has the value 110

      # Notes:
      #   Chromium's arrows step normally when the flag is off, and the polyfill
      #   without its optional module does the same, as on a native range input
      #   with a datalist.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#342

  Rule: Uneven spacing is a convenience for discrete stops, and the track stays linear

    @explainer-only @untested
    Scenario: Unevenly spaced options draw ticks at their share of the range, and a press still goes to the nearest option
      A press 5% of the way along a track from 0 to 10000 asks for the value 500.
      The nearest option is 100, which is 400 away.

      Given a rangegroup with min="0", max="10000" and list="stops"
      And the rangegroup holds one range input with step="1" and the value 0
      And a datalist with id="stops" holds options with the values 0, 100, 1000 and 10000
      Then the track shows four ticks, at 0%, 1%, 10% and 100% of the way from its left end
      When I press the track 5% of the way from its left end
      And I release the pointer
      Then the input has the value 100

      # Notes:
      #   The Open UI meeting of 10 September 2026 resolved on issue 1464 to
      #   prototype non-linear spacing with a datalist, as a native range input
      #   allows today, and to update the explainer with the result. The
      #   resolution does not describe the behaviour. The explainer's update
      #   does: the keyboard walks the options one by one, while the thumb
      #   position, the track and the pointer all stay in linear value space,
      #   and a scale attribute stays out of the first version. Ticks therefore
      #   sit at 0%, 1%, 10% and 100% for the options in this scenario, and a
      #   press at 5% along the track is a value of 500, whose nearest option is
      #   100. Issue 1464 closed on 17 December 2026 with the comment "This has
      #   been prototyped, so the outcome is resolved", and no later meeting
      #   changed the rule.
      # Sources:
      #   Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1464
      #   Open UI, the closing comment: https://github.com/openui/open-ui/issues/1464#issuecomment-7806654966
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L497
