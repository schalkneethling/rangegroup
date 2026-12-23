Feature: Script writes
  A page can change an input's value in two ways. It can assign to the input's
  own properties, such as value, or it can call one of the polyfill's exported
  functions, such as setRangeValue. A value assigned the first way stays as
  written. The second way gives the nearest value that the rangegroup's rules
  allow. The explainer lists a value that a script changes in a way that breaks
  the rules as an open question, so the first rule below states the polyfill's
  choice and the prototype's matching behaviour, and not a decision of Open UI.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: A write to an input's own properties stays as written

    @prototype-only @untested
    Scenario: A value that a script assigns beyond the neighbouring input stays as written and fires no event, and the next key obeys the rules
      After the write the first input is at 900 and the second at 750, so the
      first input may go no higher than 750 - 50 = 700. Arrow Left asks for 890,
      and the nearest value the rules allow is 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on both inputs
      When a script sets the first input's value property to "900"
      Then the first input has the value 900
      And none of my listeners has run
      And the first thumb is drawn 90% of the way from the track's left end
      When I focus the first input
      And I press Arrow Left
      Then the first input has the value 700

      # Notes:
      #   Chromium does not touch the value setter, so a script can put a thumb
      #   past its neighbour or inside the gap, and the value stays. Its tests
      #   write 80 and 20 to two inputs and see both kept. The explainer lists
      #   such a write as an open question about programmatic constraint
      #   violations. The polyfill leaves the write as written, fires no event,
      #   draws the thumb where its value now sits, and holds the next key press
      #   to the rules. After the write the first thumb reads 900 while the
      #   second sits at 750, so the first thumb's range is 0 to 700 and the
      #   key's request of 890 lands on 700, which puts the pair back in order.
      #   Before that key press, while the pair still reads 900 and 750, the
      #   second thumb's range is 950 to 1000, and constraints.feature says what
      #   each key does from that state. After the key press the pair reads 700
      #   and 750, and the second thumb's range is 750 to 1000.
      # Sources:
      #   Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L964
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#177
      #   Chromium, its other test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2994

    @prototype-only @untested
    Scenario: A script can put the values in the opposite order, and each thumb is drawn at its own value
      Given a rangegroup with min="0" and max="100"
      And the rangegroup holds two range inputs with step="1" and the values 20 and 80
      When a script sets the first input's value property to "80"
      And the script sets the second input's value property to "20"
      Then the first thumb is drawn 80% of the way from the track's left end
      And the second thumb is drawn 20% of the way from the track's left end

      # Notes:
      #   Chromium's test writes 80 to the first input and 20 to the second one,
      #   and then reads that the first thumb is drawn at 80% and the second at
      #   20%. Both values stay. The group keeps the document order of the
      #   inputs as the numbering of the thumbs, and not the order of their
      #   values.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#177

    @undefined-upstream @untested
    Scenario: A value written through valueAsNumber, stepUp or stepDown stays as written in the same way
      The rules allow the first input no value above 750 - 50 = 700, and both
      writes here go above it.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 700 and 750
      And I listen for input events and change events on the first input
      When a script calls stepUp() on the first input
      Then the first input has the value 710
      And none of my listeners has run
      When a script sets the first input's valueAsNumber property to 900
      Then the first input has the value 900

      # Notes:
      #   The plan says the polyfill wraps value, valueAsNumber, stepUp and
      #   stepDown, so that a write through any of them is noticed, and that
      #   none of them is held to the group's rules. Chromium changes none of
      #   the four, and its tests only check value, so for the other three this
      #   scenario follows from the same path through Chromium's existing code
      #   for a range input and not from a test.

    @undefined-upstream @untested
    Scenario: A value that a script assigns above the rangegroup's max is lowered to that max by the browser, even when the input's own max is higher
      The polyfill has written max="1000" onto the input in place of the
      author's max="2000", so the browser lowers 1500 to 1000.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with max="2000", step="10" and the value 500
      When a script sets the input's value property to "1500"
      Then the input has the value 1000

      # Notes:
      #   The polyfill writes each thumb's effective range, which is the overlap
      #   of the input's own range and the group's, onto the input as min and
      #   max. So a native write beyond the group's range is cut to it by the
      #   browser, even when the author gave the input a wider range of its own.
      #   Chromium leaves the input's own attributes alone, so a write keeps a
      #   value that lies inside the input's own wider range and outside the
      #   group's, and the input in this example reads 1500 there. The plan's
      #   rule says a write stays as written, and the two pieces do not fit
      #   together without this difference. The Chromium side of the example is
      #   derived from the code and no test covers it. The scenario about
      #   enhancing an input with a wider range in constraints.feature raises
      #   the same question for a value that is already on the page, and the
      #   README lists both for the owner to decide (decision 3).
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245 that
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error", and left what a browser does with such a thumb to issue
      #   1559, which is open. An input with max="2000" in a group with
      #   max="1000" is that error, and no source says yet what a write does.
      #   The scenarios under "Each thumb's range is the overlap of its own
      #   range and the rangegroup's" in constraints.feature have the detail.
      # Sources:
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium, the child's range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#198

    @polyfill-only @untested
    Scenario: A value that a script assigns to an input outside every rangegroup is left exactly as the browser sets it
      Given a page holds a range input outside every rangegroup, with the value 50
      And the page holds a text field with the value "abc"
      When a script sets the range input's value property to "80"
      And the script sets the text field's value property to "xyz"
      Then the range input has the value 80
      And the text field has the value "xyz"
      And no input event or change event fires

      # Notes:
      #   The polyfill wraps the setters so that it notices a write to a thumb.
      #   A write to a range input outside any group, and to a text field or a
      #   checkbox, behaves as it always did, because the original setter runs
      #   first and the polyfill then finds that the input is not a thumb in a
      #   group it tracks. Where the wrapper sits, on each input or on the
      #   shared prototype, is still open in issue 5 of this project, which is a
      #   spike, meaning a short investigation that answers a question before
      #   anything is built. The owner prefers the narrower choice if it passes
      #   every check.
      # Sources:
      #   This project's issue 5: https://github.com/schalkneethling/rangegroup/issues/5

  Rule: The exported functions give the nearest value that the rangegroup's rules allow

    @explainer-only @untested
    Scenario: getValues, getInputs and getRangeInput return the rangegroup's inputs in the order they appear in the document
      Positions count from 0, so position 1 is the second input.

      Given a rangegroup, held in the variable group, with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 100 and 750
      Then getValues(group) returns [100, 750]
      And getInputs(group) returns the first input and then the second input
      And getRangeInput(group, 1) returns the second input

      # Notes:
      #   The explainer lists a values property, an inputs property, a
      #   getRangeInput method and a setRangeValue method on the group. The
      #   polyfill cannot add properties to an element it does not define, so it
      #   exports the functions getValues(group), getInputs(group),
      #   getRangeInput(group, index) and setRangeValue(group, index, value).
      #   The explainer's own example reads the values 100 and 750 for inputs at
      #   those values.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L799
      #   Explainer, the example: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L815

    @prototype-only @untested
    Scenario: getValues returns a new array on each call, and a later change does not alter an array that a script kept
      Given a rangegroup, held in the variable group, with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 100 and 750
      When a script keeps the array that getValues(group) returns
      And the script moves the first input to the end of the rangegroup
      Then the kept array is still [100, 750]
      And getValues(group) now returns [750, 100]

      # Notes:
      #   Chromium builds a new frozen array on every read of values and inputs,
      #   so an array a script kept earlier does not change when an input moves
      #   or leaves.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#54

    @prototype-only @untested
    Scenario: setRangeValue sets the nearest value that the rules allow and fires no event
      The first input may go no higher than 750 - 50 = 700, so a call that asks
      for 720 gives 700. Positions count from 0, so position 0 is the first input.

      Given a rangegroup, held in the variable group, with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the first input
      When a script calls setRangeValue(group, 0, 720)
      Then the first input has the value 700
      And none of my listeners has run

      # Notes:
      #   Chromium sends the request through the same resolver as every other
      #   source and writes the result without dispatching input or change. The
      #   resolver is the code that works out the nearest value the group's
      #   rules allow. The first input's range is 0 to 700 here, because the
      #   second thumb sits at 750 and the gap is 50, so a request for 720 gives
      #   700.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#89
      #   Chromium, its other test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#185

    @prototype-only @untested
    Scenario Outline: setRangeValue throws when no input sits at that position or the rules allow the input no value
      Positions count from 0, so position 0 is the first input. The rangegroup
      holds one input, so position 9 names no input.

      Given a rangegroup, held in the variable group, with min="0" and max="100"
      And the rangegroup holds <inputs>
      When a script calls setRangeValue(group, <position>, 50)
      Then the call throws <error>

      Examples:
        | inputs                                                      | position | error             |
        | one range input with the value 20                           | 9        | IndexSizeError    |
        | one disabled range input with the value 20                  | 0        | InvalidStateError |
        | one range input with min="200", max="300" and the value 250 | 0        | InvalidStateError |

      # Notes:
      #   Chromium throws an IndexSizeError for an index outside the group and
      #   an InvalidStateError when no legal value exists, which includes a
      #   disabled input and an input whose range lies entirely outside the
      #   group's. The plan copies both errors.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#283
      #   Chromium, its test for the index: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#93
      #   Chromium, its test for a disabled input: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#82
