Feature: Script writes
  A page can change a thumb in two ways. It can assign to the input's own
  properties, such as value, or it can call one of the polyfill's exported
  functions, such as setRangeValue. The first way is left as written. The second
  way asks the group's rules for the nearest legal value. Unless a scenario says
  otherwise, a "group of 0 to 1000" means a rangegroup with min="0" max="1000",
  each input in it has step="10" and no min or max of its own, and "gap" means
  the value of the group's stepbetween attribute. The explainer lists the case
  of a value that a script changes in a way that breaks the group's rules as an
  open question, so the first rule below states the polyfill's choice and the
  prototype's matching behaviour, and not a decision of Open UI.

  Rule: A write to an input's own properties stays as written

    @prototype-only @untested
    Scenario: A script write that passes a neighbour stays as written, fires no event, and the next key is held to the rules
      Chromium does not touch the value setter, so a script can put a thumb past its
      neighbour or inside the gap, and the value stays. Its tests write 80 and 20
      to two inputs and see both kept. The explainer lists such a write as an open
      question about programmatic constraint violations. The polyfill leaves the
      write as written, fires no event, draws the thumb where its value now sits,
      and holds the next key press to the rules. After the write the first thumb
      reads 900 while the second sits at 750, so the first thumb's range is 0 to
      700 and the key's request of 890 lands on 700, which puts the pair back in
      order. Before that key press, while the pair still reads 900 and 750, the
      second thumb's range is 950 to 1000, and constraints.feature says what each
      key does from that state. After the key press the pair reads 700 and 750,
      and the second thumb's range is 750 to 1000.
      Sources:
        Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L964
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#177
        Chromium, its other test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2994

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 250 and 750
      And I listen for input and change events on both inputs
      When a script sets the first input's value to "900"
      Then the first input reads "900"
      And neither listener has run
      And the first thumb is drawn 90% along the track
      When I focus the first input and press Arrow Left
      Then the first input reads 700

    @prototype-only @untested
    Scenario: A script can put the thumbs in the opposite order, and both values stay
      Chromium's test writes 80 to the first input and 20 to the second one, and
      then reads that the first thumb is drawn at 80% and the second at 20%. The
      group keeps the document order of the inputs as the numbering of the thumbs,
      and not the order of their values.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#177

      Given a group of 0 to 100 holds inputs at 20 and 80 with step="1"
      When a script sets the first input's value to "80" and the second input's value to "20"
      Then the first thumb is drawn 80% along the track
      And the second thumb is drawn 20% along the track

    @undefined-upstream @untested
    Scenario: A write through valueAsNumber, stepUp or stepDown is left as written in the same way
      The plan says the polyfill wraps value, valueAsNumber, stepUp and stepDown,
      so that a write through any of them is noticed, and that none of them is held
      to the group's rules. Chromium changes none of the four, and its tests only
      check value, so for the other three this scenario follows from the same path through
      Chromium's existing code for a range input and not from a test.

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 700 and 750
      And I listen for input and change events on the first input
      When a script calls stepUp on the first input
      Then the first input reads 710
      And the listener has not run
      When a script sets the first input's valueAsNumber to 900
      Then the first input reads 900

    @undefined-upstream @untested
    Scenario: A write beyond the group's range is cut to the effective range by the browser
      The polyfill writes each thumb's effective range onto the input as min and
      max, so a native write beyond the group's range is cut to it by the browser,
      even when the author gave the input a wider range of its own. Chromium
      leaves the input's own attributes alone, so a write keeps a value that lies
      inside the input's own wider range and outside the group's, and the input
      in the example below reads 1500 there. The plan's rule says a write stays
      as written, and the two pieces do not fit together without this
      difference. The Chromium side of the example is derived from the code and
      no test covers it. The scenario about enhancing an input with a wider range
      in constraints.feature raises the same question for a value that is already
      on the page, and the README lists both for the owner to decide.
      Sources:
        Chromium, the child's range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#198

      Given a group of 0 to 1000 holds an input with max="2000" at 500
      When a script sets the input's value to "1500"
      Then the input reads 1000

    @polyfill-only @untested
    Scenario: A write to an input that is not a thumb passes through untouched
      The polyfill wraps the setters so that it notices a write to a thumb. A write
      to a range input outside any group, and to a text field or a checkbox,
      behaves as it always did, because the original setter runs first and the
      polyfill then finds that the input is not a thumb in a group it tracks. Where
      the wrapper sits, on each input or on the shared prototype, is still open
      in issue 5 of this project, which is a spike, meaning a short investigation
      that answers a question before anything is built. The owner prefers the
      narrower choice if it passes every check.
      Sources:
        This project's issue 5: https://github.com/schalkneethling/rangegroup/issues/5

      Given a range input outside any group holds the value 50
      And a text field holds the value "abc"
      When a script sets the range input's value to "80" and the text field's value to "xyz"
      Then the range input reads "80" and the text field reads "xyz"
      And no input or change event fires

  Rule: The exported functions ask the group's rules for the nearest legal value

    @explainer-only @untested
    Scenario: getValues, getInputs and getRangeInput read the group's thumbs in document order
      The explainer lists a values property, an inputs property, a getRangeInput
      method and a setRangeValue method on the group. The polyfill cannot add
      properties to an element it does not define, so it exports the functions
      getValues(group), getInputs(group), getRangeInput(group, index) and
      setRangeValue(group, index, value). The explainer's own example reads the
      values 100 and 750 for inputs at those values.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L799
        Explainer, the example: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L815

      Given a group of 0 to 1000 holds inputs at 100 and 750
      Then getValues(group) is [100, 750]
      And getInputs(group) holds the first input and then the second input
      And getRangeInput(group, 1) is the second input

    @prototype-only @untested
    Scenario: Each read returns a new array that later changes do not touch
      Chromium builds a new frozen array on every read of values and inputs, so an
      array a script kept earlier does not change when an input moves or leaves.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#54

      Given a group of 0 to 1000 holds inputs at 100 and 750
      When a script keeps the result of getValues(group) and then moves the first input to the end of the group
      Then the kept array is still [100, 750]
      And getValues(group) is now [750, 100]

    @prototype-only @untested
    Scenario: setRangeValue sets the nearest legal value and fires no event
      Chromium sends the request through the same resolver as every other source
      and writes the result without dispatching input or change. The first input's
      range is 0 to 700 here, because the second thumb sits at 750 and the gap is
      50, so a request for 720 gives 700.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#89
        Chromium, its other test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#185

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 250 and 750
      And I listen for input and change events on the first input
      When a script calls setRangeValue(group, 0, 720)
      Then the first input reads 700
      And the listener has not run

    @prototype-only @untested
    Scenario Outline: setRangeValue throws when the thumb does not exist or has no legal value
      Chromium throws an IndexSizeError for an index outside the group and an
      InvalidStateError when no legal value exists, which includes a disabled
      input and an input whose range lies entirely outside the group's. The plan
      copies both errors.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#283
        Chromium, its test for the index: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#93
        Chromium, its test for a disabled input: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#82

      Given a group of 0 to 100 holds <inputs>
      When a script calls setRangeValue(group, <index>, 50)
      Then the call throws <error>

      Examples:
        | inputs                                                  | index | error             |
        | one input at 20                                         | 9     | IndexSizeError    |
        | one disabled input at 20                                | 0     | InvalidStateError |
        | one input with min="200" and max="300" at 250           | 0     | InvalidStateError |
