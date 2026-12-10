Feature: Datalist
  A rangegroup can point at a datalist element with its list attribute. The
  options draw shared tick marks on the track, and a pointer press snaps to the
  nearest option the pressed thumb may take. An optional keyboard module makes
  the arrow keys move from option to option. A datalist is the HTML element that
  holds a list of option elements an input can suggest. Unless a scenario says
  otherwise, a "group of 0 to 100" means a rangegroup with min="0" max="100",
  each input in it has step="1" and no min or max of its own, and "gap" means
  the value of the group's stepbetween attribute. A "legal" option is an option
  value that the group's rules allow for that thumb as it stands, which includes
  the thumb's own step, its range and the room its neighbours leave. The
  constraints file defines those rules.

  Rule: The group's list draws shared ticks

    @explainer-only @untested
    Scenario: A datalist on the group draws one tick for each option, placed by value
      The explainer says the datalist can be associated with the group as a whole
      and that all inputs in it share the same tick marks. Chromium draws the ticks
      as part of the track that assistive technology does not see, and its
      public pseudo-element for a tick is not exposed yet, so authors cannot
      style them there. The polyfill draws a tick for each option whose value is
      a number inside the group's range and places it by its share of the range.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L438
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0, 25, 50, 75 and 100
      Then the track shows five ticks, at 0%, 25%, 50%, 75% and 100% along it

    @prototype-only @untested
    Scenario: An option that is not a number, or lies outside the group's range, draws no tick
      Chromium draws a tick for each usable option inside the group's scale, which
      excludes an option with an empty or non-numeric value, a disabled option
      and a duplicate. The plan states the rule for the polyfill in the same
      terms for numbers and range.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0, 50, 150, "abc" and an option with no value
      Then the track shows two ticks, at 0% and 50% along it

    @undefined-upstream @untested
    Scenario: A tick's label text comes from the option's label or text and is written as text
      The explainer names a pseudo-element for the label of a tick and says
      nothing about where the label's text comes from. The polyfill reads the
      option's label attribute, or the option's text when it has none, and writes it
      as text and never as markup, so an option's text cannot add elements to the
      page.
      Sources:
        Explainer, the tick label: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L91

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds an option with value 50 and text "<b>Half</b>"
      Then the tick at 50% shows the characters "<b>Half</b>" as plain text
      And the tick contains no b element

    @undefined-upstream @untested
    Scenario: The ticks follow the datalist when its options, its id or the group's list attribute change
      No source says when ticks refresh. The polyfill draws them again when an
      option is added, removed or changed, when the datalist's id changes, and when
      the group's list attribute changes. It looks for the datalist in the group's
      own root, which is the document, or the shadow root that the page handed to
      the polyfill.

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0 and 100
      When a script adds an option 50 to the datalist
      Then the track shows three ticks, at 0%, 50% and 100% along it
      When a script changes the group's list attribute to "other"
      Then the track shows no ticks

    @prototype-only @untested
    Scenario: The ticks do not move when the thumbs' constraints change
      Chromium draws every usable option in the group's scale, whether or not a
      thumb may take it at that moment, so the ticks stay where they are while the
      set of options a thumb may snap to changes.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#293
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1638

      Given a group of 0 to 100 with a gap of 25 and list="stops" holds inputs at 25 and 75
      And a datalist "stops" holds options 0, 25, 50, 75 and 100
      When a script writes 50 to the first input's value
      Then the track still shows five ticks, at 0%, 25%, 50%, 75% and 100% along it

    @prototype-only @untested
    Scenario: The ticks are hidden from assistive technology
      Chromium marks every tick as hidden from the accessibility tree, and the plan
      does the same, so a screen reader reads sliders and no extra items.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1739

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0, 25, 50, 75 and 100
      Then the accessibility tree has no item for any tick

    @explainer-only @untested
    Scenario: The group's list wins over a child's list
      The explainer says the group's value takes precedence when the group is
      supported, so that an author can also set list on each child for browsers
      without the element. Chromium's group list wins, and a group with no list
      leaves each child's own list in force.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L461
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1592
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#53

      Given a group of 0 to 100 with list="group-stops" holds an input at 20 with list="child-stops"
      And a datalist "group-stops" holds options 0 and 100
      And a datalist "child-stops" holds options 10, 20 and 30
      Then the track shows two ticks, at 0% and 100% along it

    @undefined-upstream @untested
    Scenario: A datalist child with no list attribute draws nothing
      Open UI has not decided what a datalist directly inside the group, with no
      list attribute, means (issue 1550). The polyfill and Chromium both read only
      the datalist that the list attribute names, so such a datalist draws no
      ticks.
      Sources:
        Open UI: https://github.com/openui/open-ui/issues/1550
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#235

      Given a group of 0 to 100 holds inputs at 20 and 80 and a datalist with options 0 and 100
      And the group has no list attribute
      Then the track shows no ticks

  Rule: A pointer press snaps to the nearest option the thumb may take

    @explainer-only @untested
    Scenario: A press snaps to the nearest option
      The explainer says that a datalist on a range input today gives tick marks
      and pointer snapping. Chromium snaps the pointer's value to the closest legal
      option, with no limit on the distance, and the polyfill does the same, then
      holds the result to the group's rules. The nearest thumb to 48% is the
      first one, at 20, which is 28 away, where the second one at 80 is 32 away.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L334
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671

      Given a group of 0 to 100 with list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0, 25, 50, 75 and 100
      When I press the track 48% along it and release
      Then the first input reads 50

    @prototype-only @untested
    Scenario: A press skips an option that the pressed thumb may not take
      Chromium compares the press only with the options that the thumb may take at
      that moment. The group below has a gap of 50, so the first thumb's range runs
      from 0 to 30, because the second thumb sits at 80. The nearest option to 48
      is 50, which the first thumb may not take, so the press lands on 25, the
      nearest option the first thumb may take. The example is derived from the
      code and nothing in the prototype's tests uses these numbers.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#218

      Given a group of 0 to 100 with a gap of 50 and list="stops" holds inputs at 20 and 80
      And a datalist "stops" holds options 0, 25, 50, 75 and 100
      When I press the track 48% along it and release
      Then the first input reads 25

    @prototype-only @untested
    Scenario: A press halfway between two options takes the lower one
      Chromium keeps the first of two equally near options when it walks them in
      ascending order, so the lower option wins a tie. The group below has one
      thumb, so that both options are legal for it and the tie is the only thing
      that decides. The example is derived from the code.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1675

      Given a group of 0 to 100 with list="stops" holds one input at 10
      And a datalist "stops" holds options 0 and 100
      When I press the track 50% along it and release
      Then the input reads 0

    @prototype-only @untested
    Scenario: A press lands only on options while any option is legal for the thumb
      The plan says that when no option is legal for the thumb the group's own
      value stands. Chromium switches from snapping to the plain request in the
      same way. In this group the options 90 and 100 are both above the first
      thumb's range of 0 to 20, so the press keeps the position it asked for. The
      example is derived from the code.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1671

      Given a group of 0 to 100 with list="stops" holds inputs at 10 and 20
      And a datalist "stops" holds options 90 and 100
      When I press the track 14% along it and release
      Then the first input reads 14

  Rule: With the keyboard module the arrow keys move from option to option

    @prototype-only @untested
    Scenario: An arrow key moves to the next or previous option
      The explainer proposes that, with a datalist attached, the arrow keys move
      to the adjacent option, which is new behaviour and which it lists as an
      open question. Chromium implements it behind the flag
      RangeGroupDatalistKeyboardNavigation, and the polyfill ships it as an
      optional module. The module cancels the browser's own key handling, sets the
      value and fires an input event and then a change event on the input. Those
      events come from the polyfill, so event.isTrusted is false, which
      conflicts with the plan's statement that keyboard events stay trusted. This
      is a proposed departure that awaits the owner's decision. The module's
      alternative is to leave the browser's handling in place, which cannot
      reach a datalist option.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L334
        Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L967
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#641
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#23

      Given a group of 0 to 10000 with list="stops" holds an input at 100
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      When I focus the input and press Arrow Right
      Then the input reads 1000
      When I press Arrow Left twice
      Then the input reads 100 and then 0
      And each key press fired one input event and then one change event

    @prototype-only @untested
    Scenario: A value that is not an option moves to the nearest option in the key's direction
      Chromium picks the next larger legal option for an increase and the next
      smaller one for a decrease, so a value between two options moves to the one
      on the side of the key.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#655

      Given a group of 0 to 10000 with list="stops" holds an input at 150
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      When I focus the input and press Arrow Right
      Then the input reads 1000
      When I set the input back to 150 with a script and press Arrow Left
      Then the input reads 100

    @prototype-only @untested
    Scenario: A key with no legal option in its direction changes nothing and does not fall back to a step
      Chromium keeps the current value when no option lies in the key's direction,
      and it does not step by the input's step instead. The polyfill's module does
      the same and fires no event. In this group the first thumb's next option is
      1000, which the gap of 1 puts out of its reach, because the second thumb sits
      at 1000.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#655
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#23

      Given a group of 0 to 10000 with a gap of 1 and list="stops" holds inputs at 100 and 1000
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      When I focus the first input and press Arrow Right
      Then the first input still reads 100
      And no input or change event fires

    @prototype-only @untested
    Scenario: In a right-to-left group the arrow that points left moves to the higher option
      Chromium's module follows the writing direction, so in a right-to-left group
      Arrow Left raises the value, as it does for a native range input.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-datalist-keyboard.tentative.html#94

      Given a group of 0 to 10000 with dir="rtl" and list="stops" holds an input at 100
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      When I focus the input and press Arrow Left
      Then the input reads 1000

    @prototype-only @untested
    Scenario: Page Up, Page Down, Home and End keep their native behaviour
      Chromium sends only the two arrow directions through the datalist, and the
      other keys use the browser's own handling. A page step on an input with a
      range of 10000 and a step of 1 is 1000, so Page Up from 100 gives 1100.
      The Page Up result is derived from the page step rule in the keyboard file.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#291

      Given a group of 0 to 10000 with list="stops" holds an input at 100
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      When I focus the input and press Page Up
      Then the input reads 1100
      When I press Home
      Then the input reads 0

    @prototype-only @untested
    Scenario: Without the module the arrow keys step by the input's step
      Chromium's arrows step normally when the flag is off, and the polyfill
      without its optional module does the same, as on a native range input with a
      datalist.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#342

      Given a group of 0 to 10000 with list="stops" holds an input at 100 with step="10"
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      And the keyboard module is not loaded
      When I focus the input and press Arrow Right
      Then the input reads 110

  Rule: Uneven spacing is a convenience for discrete stops, and the track stays linear

    @explainer-only @untested
    Scenario: Options that are far apart draw ticks at their share of the range, and a pointer lands only on options
      The Open UI telecon of 10 September 2026 resolved on issue 1464 to
      prototype non-linear spacing with a datalist, as a native range input
      allows today, and to update the explainer with the result. The resolution
      does not describe the behaviour. The explainer's update does: the keyboard
      walks the options one by one, while the thumb position, the track and the
      pointer all stay in linear value space, and a scale attribute stays out of
      the first version. Ticks therefore sit at 0%, 1%, 10% and 100% for the
      options below, and a press at 5% along the track is a value of 500, whose
      nearest option is 100.
      Sources:
        Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
        Open UI: https://github.com/openui/open-ui/issues/1464
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L497

      Given a group of 0 to 10000 with list="stops" holds an input at 0
      And a datalist "stops" holds options 0, 100, 1000 and 10000
      Then the track shows four ticks, at 0%, 1%, 10% and 100% along it
      When I press the track 5% along it and release
      Then the input reads 100
