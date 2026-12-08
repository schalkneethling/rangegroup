Feature: Constraints between thumbs
  A rangegroup draws several range inputs as thumbs on one shared track. The
  group decides which inputs take part, what range each thumb may use, and
  where a thumb may stand compared with the thumbs next to it. These scenarios
  describe that behaviour. Every scenario names its source and, where the
  sources leave the behaviour open or disagree, the polyfill's choice and the
  reason. The README in this folder explains the tags and how the sources rank.

  Unless a scenario says otherwise, a "group of 0 to 1000" means a rangegroup
  with min="0" max="1000", and each input in it has step="10" and no min or
  max of its own. "Gap" means the value of the group's stepbetween attribute,
  the smallest distance allowed between two neighbouring thumbs.

  A "request" is any attempt to give a thumb a new value that the group holds
  to its rules: a key press, a pointer press or drag, or a call to the
  polyfill's script function setRangeValue. A script that assigns to an input's
  value property is not a request. The script-writes file covers that case.

  Rule: Which inputs take part

    @prototype-only @untested
    Scenario: The inputs that take part are the group's own range inputs, in document order
      A range input takes part when its nearest rangegroup ancestor is this
      group, and the order of the thumbs is the order of the inputs in the
      document, not the order of their values. Labels and other wrappers between
      the group and the input do not matter, and an input of another type does
      not take part.
      Explainer: line 120 says the group wraps any number of range inputs but does
      not define the tree rule. Open UI issue 1542 asks for it and is open.
      Polyfill's choice: follow the prototype, because the owner's rule gives the
      prototype's code priority over silence in the explainer.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L120
        Open UI: https://github.com/openui/open-ui/issues/1542
        Chromium, the filter: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#426
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#283

      Given a group holds a range input "Low" inside a label, a number input, and a range input "High" inside a div
      Then the group has two thumbs
      And thumb 1 belongs to "Low" and thumb 2 belongs to "High"
      And the number input has no thumb

    @explainer-only @untested
    Scenario: A nested group owns its own inputs and is independent of the outer group
      The Open UI telecon of 19 November 2026 resolved that nested rangegroups are
      not conforming, which means a page author should not write them. The
      resolution says nothing about what a browser does with one. Since its
      commit e6d1c1ee of 7 December 2026, the explainer proposes a recovery rule:
      a range input supplies a thumb only in its nearest rangegroup ancestor, and
      each group draws its own slider. Chromium's code does the same. The
      polyfill follows it and adds one console warning because the markup is
      non-conforming. disabled.feature covers what a disabled outer group does
      to a nested group.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L209
        Minutes: https://www.w3.org/2026/11/19-openui-minutes.html
        Recorded resolution: https://github.com/openui/open-ui/issues/1541#issuecomment-7019655303
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#283

      Given an outer group holds range inputs "First" and "Last" and an inner group holding the range input "Nested"
      When the polyfill enhances the page
      Then the outer group has two thumbs, "First" and "Last"
      And the inner group has one thumb, "Nested"
      And the console shows one warning about the nested group

    @prototype-only @untested
    Scenario: An input whose type changes to number stops taking part
      The participant test reads the input's type each time it runs, so a type
      change removes the thumb and renumbers the rest. The plan states the same
      rule for the polyfill.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#431
        Chromium, the type change: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#945

      Given a group of 0 to 1000 holds the range inputs "Low" and "High"
      When a script changes the type of "High" to "number"
      Then the group has one thumb, and it belongs to "Low"

    @polyfill-only @untested
    Scenario: A group inside a shadow root is enhanced only when the page hands that root to the polyfill
      This is a limit of the polyfill and not a rule of the proposal. A script
      cannot look inside a shadow root that the page keeps closed to it, so the
      polyfill enhances a group inside one only when the page passes that root
      to it. Open UI issue 1542 asks a different question, which is how inputs
      in slots and in descendant shadow trees take part in the proposal, and it
      is open. Chromium's code takes the group's descendants in the light tree
      only, so the prototype never reaches into a shadow tree.
      docs/limits.md lists the limit.
      Sources:
        Open UI: https://github.com/openui/open-ui/issues/1542
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#429

      Given a custom element holds a group of 0 to 1000 inside its shadow root
      And the page has not passed that shadow root to the polyfill
      Then the polyfill leaves that group as separate range inputs

  Rule: How many thumbs a group has, and how they are numbered

    @resolved @untested
    Scenario: A group may hold any number of inputs
      The Open UI telecon of 1 May 2025 resolved to go for multiple handles and
      that the maximum is the author's choice. The explainer repeats that there
      is no upper limit.
      Sources:
        Minutes: https://www.w3.org/2025/05/01-openui-minutes.html
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L934

      Given a group of 0 to 1000 holds five range inputs
      Then the group has five thumbs
      And the track has six segments, which are the stretches between the track start, each thumb and the track end

    @explainer-only @untested
    Scenario: One input still draws the group's track with one thumb
      The explainer says a group of one is valid, shows the composite control with
      a single thumb, and says stepbetween has no effect with one thumb. The
      prototype draws two segments for one input. No telecon recorded this
      rule, so it has no resolution.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L122
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1357

      Given a group of 0 to 1000 with stepbetween "50" holds one range input at 250
      Then the group draws its track with one thumb and two segments
      When I focus the thumb and press End
      Then the thumb reads 1000, because there is no neighbour to keep 50 away from

    @resolved @untested
    Scenario: An empty group draws an empty track
      The Open UI telecon of 10 September 2026 resolved that a rangegroup with no
      range input has an empty track. The explainer adds that the track is
      neither hidden nor disabled, and that an implied thumb was rejected because
      it would have no input behind it, so it would have no script interface and
      no submitted value. The polyfill draws one segment and no thumb.
      Sources:
        Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
        Open UI: https://github.com/openui/open-ui/issues/1515
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L213
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#390

      Given a group of 0 to 1000 holds no range input
      Then the group draws its track with one segment and no thumb
      And the group is not hidden
      And the group is not disabled

    @resolved @untested
    Scenario: A thumb's number is the position of its input in the document
      The Open UI telecon of 8 October 2026 resolved on issue 1524 that thumb
      number n follows the document order of the inputs and renumbers when an
      input is inserted or removed. Crossing values do not change the numbers.
      Sources:
        Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L948
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#155

      Given a group of 0 to 1000 holds the range inputs "Low" at 250 and "High" at 750
      Then thumb 1 belongs to "Low" and thumb 2 belongs to "High"
      When a script inserts a range input "Mid" between them
      Then thumb 1 belongs to "Low", thumb 2 belongs to "Mid" and thumb 3 belongs to "High"

  Rule: Each thumb's range is the overlap of its own range and the group's

    @explainer-only @untested
    Scenario Outline: A thumb stays inside both its own range and the group's
      The explainer defines a thumb's effective range as the overlap of its own
      min and max with the group's, and says the tightest constraint wins. A
      thumb with a narrower range than the group still sits on the group's
      track. The prototype intersects the two ranges the same way.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L691
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#16

      Given a group from <group min> to <group max> holds an input from <input min> to <input max>
      When a request asks for <requested>
      Then the thumb takes <result>

      Examples:
        | group min | group max | input min | input max | requested | result |
        | 0         | 100       | 0         | 200       | 180       | 100    |
        | 0         | 100       | 0         | 70        | 90        | 70     |
        | 10        | 90        | 0         | 100       | 5         | 10     |
        | 10        | 90        | 40        | 60        | 95        | 60     |

    @explainer-only @untested
    Scenario: An input without min or max takes the group's
      The explainer says an input that leaves out min or max takes the group's
      value in place of the usual 0 and 100, so that value="750" in a group of
      0 to 1000 is not clamped to 100. The prototype also uses the group's min as
      the step base when the input has no min of its own, which means an input
      with step="2" in a group of 5 to 15 allows 5, 7, 9 and so on. The polyfill
      gets the same step base because it writes the group's min onto the input.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L693
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#178
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1751

      Given a group of 0 to 1000 holds an input with value="750" and no min or max
      Then the thumb reads 750
      And the thumb's range is 0 to 1000

    @polyfill-only @untested
    Scenario: The polyfill writes each thumb's effective range onto its input and takes it back on uninstall
      A browser without the element clamps value="750" to 100 before any script
      runs, because the input has the default range of 0 to 100. The polyfill
      therefore writes the effective range onto each input, which is the owner's
      decision "Write the effective range". It fills in a missing min or max
      from the group and narrows an input's own min or max only where that
      reaches outside the group's range. It remembers what the author wrote and
      restores it on uninstall. It aligns a narrowed value to the input's own
      steps so that the steps do not shift: an input with min="3" and step="5" in
      a group with min="10" gets min="13", because 13 is the first value on the
      steps 3, 8, 13 that is at least 10. That last example follows from the
      plan's rule and is not written in the plan.
      Where filling in the range un-clamps an input that nobody has touched, the
      polyfill restores its value from the value attribute.

      Given a group of 0 to 1000 holds an input with value="750" and no min or max
      And the group holds an input with max="500" and value="400"
      And the group holds an input with max="2000" and value="800"
      When the polyfill enhances the group
      Then the first input reads min "0", max "1000" and value "750"
      And the second input reads max "500" and value "400"
      And the third input reads max "1000" and value "800"
      When the page uninstalls the polyfill
      Then the first input has no min or max attribute again
      And the first input reads 100, because the browser's default maximum of 100 clamps 750
      And the second input reads max "500" and value "400"
      And the third input reads max "2000" and value "800"

    @prototype-only @untested
    Scenario: A group's min or max that changes later reaches the inputs, and the browser clamps their values
      Chromium re-checks every input's value against its own range when the
      group's min or max changes. With a group of 0 to 1000 and an input at 900,
      setting the group's max to 600 gives 600, and then removing the group's
      max gives 100, because the input falls back to its own default range. The
      code reads the current value back, so a value that was clamped stays
      clamped when the range widens again. That last point is derived from the
      code and no test checks it. The one test that watches for events changes
      the group's bounds without changing any value and sees none. The code path
      that rewrites a value is Chromium's existing code for a range input, which
      the change does not touch, and no test checks its events. The plan says
      the polyfill never changes a value on its own: not when it enhances a
      group, after a form reset or after the browser restores form values. It
      does not say what happens when the group's min or max changes. The
      polyfill rewrites the input's min and max to follow the group, which means
      the browser itself clamps the value, so the outcome matches Chromium. This
      scenario follows Chromium and the README records the owner's decision:
      whether the polyfill should also restore the author's value when the range
      widens again, which Chromium does not do. The scenario covers an input
      with no range of its own. An input with a wider range of its own behaves
      differently, as the scenario after next describes.
      The plan's example for issue 7 of this project, which installs the polyfill and
      tracks groups, is a group max that changes from 1000 to 2000. It says only that
      an input without max follows it, and the next scenario states it as steps.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1806
        Chromium, the handler: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#2127

      Given a group of 0 to 1000 holds an input at 900 with no min or max
      And the group holds an input with max="500"
      And I have attached input and change listeners to both inputs
      When a script sets the group's max to "600"
      Then the first input reads min "0", max "600" and value "600"
      And the second input reads max "500"
      And neither listener has run
      When a script removes the group's max
      Then the first input reads value "100"

    @explainer-only @untested
    Scenario: A group's max that changes from 1000 to 2000 reaches an input that left out its own max
      The plan's example for a change to the group's range: an input that left out
      max follows the group when the group's max changes, and an input with its
      own max keeps it. The explainer says an input without min or max takes the
      group's value. The values of both inputs stay where they are, because both
      lie inside the new range.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L693

      Given a group of 0 to 1000 holds an input with value="750" and no max
      And the group holds an input with max="500" and value="400"
      When a script sets the group's max to "2000"
      Then the first input reads max "2000" and value "750"
      And the second input reads max "500" and value "400"

    @undefined-upstream @untested
    Scenario: Enhancing a group clamps a value that lies beyond the group's range when the input's own range is wider
      This is the open contradiction in the plan's choice to write the effective
      range. Take a group of 0 to 1000 and an input with max="2000" and
      value="1500". To narrow the input's max to 1000, the polyfill writes max
      onto the input, and the browser then clamps the value to 1000 at once. The
      polyfill therefore changes a value on its own at enhancement, which the
      plan says it never does. Chromium keeps 1500 on load, when the group's
      bounds change and when a script writes the value, because it leaves the
      input's own attributes alone and takes the input's own range for the
      value. That follows from the code and no test covers it.
      This scenario states what the planned mechanism does. The README lists
      the question for the owner: keep the clamp, restore the author's value from
      the value attribute as the plan does for an input that nobody touched, or
      stop narrowing the input's max and hold the group's range in the
      resolver only.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#198

      Given a group of 0 to 1000 holds an input with max="2000" and value="1500"
      When the polyfill enhances the group
      Then the input reads max "1000"
      And the input reads 1000, because the browser clamps 1500 to the new max
      When the page uninstalls the polyfill
      Then the input reads max "2000" again
      And the input still reads 1000

  Rule: A group with no min or max uses each input's own range

    @prototype-only @untested
    Scenario: Without group bounds an input keeps its own range and the polyfill writes nothing
      The prototype falls back to each input's own min and max when the group
      has none, and the explainer's progressive-enhancement example is written
      this way. The polyfill writes nothing onto the inputs of such a group. An
      input with no range of its own has the usual range of 0 to 100.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L408
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#495

      Given a group with no min and no max holds an input with no min and no max
      When a request asks for 150
      Then the thumb takes 100
      And the polyfill has written no attribute onto the input

    @prototype-only @untested
    Scenario: Without group bounds two inputs with different ranges sit on different scales of one track
      Chromium places a thumb at its value's fraction of the group's range, and
      when the group has no range it uses that input's own range. Two inputs
      with different ranges therefore share a track but not a scale. A thumb at
      50 in an input of 0 to 100 sits at 50% of the track, and a thumb at 50 in
      an input of 0 to 200 sits at 25%. The plan does not cover this case, so the
      polyfill follows the prototype. The example is derived from the code and
      the prototype has no test for it.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#767

      Given a group with no min and no max holds an input of 0 to 100 at 50 and an input of 0 to 200 at 50
      Then the first thumb sits 50% along the track
      And the second thumb sits 25% along the track

    @prototype-only @untested
    Scenario: A group whose max is below its min is treated as having max equal to min
      Chromium raises the group's max to its min, so the group's range has no
      width. The plan states the same rule for the polyfill.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#502

      Given a group with min="500" and max="100" holds an input
      Then the only value the thumb can take is 500

  Rule: The gap between neighbouring thumbs

    @explainer-only @untested
    Scenario: One gap applies to every pair of neighbouring thumbs
      The explainer says stepbetween is one minimum distance for the group, with
      no per-pair value and no maximum gap in version 1. The telecon of 27
      August 2026 discussed both and no formal resolution was recorded: the
      explainer's author wrote that issue 1463 has no formal resolution and that
      issue 1462 is left out of version 1.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L669
        Open UI: https://github.com/openui/open-ui/issues/1463
        Open UI: https://github.com/openui/open-ui/issues/1462
        Minutes: https://www.w3.org/2026/08/27-openui-minutes.html

      Given a group of 0 to 1000 with stepbetween "50" holds inputs at 100, 300 and 700
      When I focus the second thumb and press End
      Then the second thumb reads 650, which is 50 below the third thumb
      When I focus the second thumb and press Home
      Then the second thumb reads 150, which is 50 above the first thumb

    @prototype-only @untested
    Scenario Outline: A missing, invalid or negative stepbetween is 0
      Chromium reads stepbetween as a number and falls back to 0 when the
      attribute is missing, cannot be read as a number, or is negative. The
      plan states the same rule for the polyfill. Nothing treats a wrong gap as
      a validation error. The negative value is minus 50 so that the example
      shows the rule: read literally, a gap of minus 50 would let the first
      thumb rise to 410.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#511

      Given a group of 0 to 1000 with stepbetween <attribute> holds inputs at 400 and 400
      When I focus the first thumb and press Arrow Right
      Then the first thumb reads 400, because with a gap of 0 the thumbs may share a value but not cross

      Examples:
        | attribute |
        | "-50"     |
        | "abc"     |
        | ""        |

    @prototype-only @untested
    Scenario: A distance exactly equal to the gap is allowed
      Chromium keeps the end of each excluded zone as a legal value, so two
      thumbs may stand exactly one gap apart.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#187
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#138

      Given a group of 0 to 1000 with stepbetween "50" holds inputs at 250 and 750
      When I focus the first thumb and press End
      Then the first thumb reads 700, which is exactly 50 below the second thumb

  Rule: Thumbs never cross

    @prototype-only @untested
    Scenario: A thumb stops at its neighbour in document order and never pushes it
      The rule is that a thumb is held between the thumbs next to it in document
      order, so thumbs never cross, a moving thumb stops at its neighbour, and it
      never moves the neighbour. With a gap of 0 two thumbs may share a value.
      Explainer: it calls crossing an open question, says the current consensus
      leans towards allowing overlap for the initial version, and says authors can
      prevent overlap with stepbetween or per-thumb min and max (line 954).
      Open UI issue 1184 is open, and its telecon of 1 May 2025 recorded no
      resolution.
      Prototype: thumbs never cross, and equal values are allowed when the gap
      is 0. Only the interval that the element builds from the two neighbours
      stops a crossing.
      Polyfill's choice: follow the prototype. The owner's rule gives code
      priority over an open question. The plan also rejects the alternatives:
      forbidding equal values is incredibly limiting according to the telecon of
      1 May 2025, and pushing a neighbour is hard to announce and awkward at the
      ends of the track.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L954
        Open UI: https://github.com/openui/open-ui/issues/1184
        Minutes: https://www.w3.org/2025/05/01-openui-minutes.html
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#602

      Given a group of 0 to 1000 with stepbetween "50" holds inputs at 250 and 750
      When a request moves the first thumb to 900
      Then the first thumb takes 700
      And the second thumb still reads 750

    @prototype-only @untested
    Scenario: With a gap of 0 two thumbs may share a value but not cross
      Chromium holds equal values legal when the gap is 0 and still stops a thumb
      at its neighbour. Values 30 and 70 with a request of 90 on the first thumb
      end at 70 and 70 in its own test.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#116

      Given a group of 0 to 1000 holds inputs at 400 and 400
      When a request moves the first thumb to 500
      Then the first thumb takes 400, because equal values are allowed and crossing is not
      When a request moves the second thumb to 300
      Then the second thumb takes 400

    @prototype-only @untested
    Scenario: A middle thumb is held between both of its neighbours
      A thumb in the middle has a neighbour on each side, so its range is the
      stretch between the previous thumb plus the gap and the next thumb minus
      the gap. The first request in this example moves it near the first thumb
      and the second moves it near the third.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#602

      Given a group of 0 to 100 with stepbetween "20" holds inputs at 10, 50 and 90, each with step="1"
      When a request moves the second thumb to 15
      Then the second thumb takes 30
      When a request moves the second thumb to 85
      Then the second thumb takes 70

  Rule: Each thumb keeps its own step

    @prototype-only @untested
    Scenario: A request becomes the nearest value on the thumb's own steps that is inside its current range
      Each input keeps its own step. The resolver lines up both ends of the
      thumb's current range with the steps counted from the input's min, then
      returns the nearest value on those steps. An input with min="3" and
      step="5" has the values 3, 8, 13 and 18. In a group of 0 to 20 with the
      next thumb at 12 and a gap of 0, the highest value on the steps that does
      not pass 12 is 8.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#33

      Given a group of 0 to 20 holds an input at 3 with min="3" and step="5", followed by an input at 12
      When a request moves the first thumb to 20
      Then the first thumb takes 8

    @prototype-only @untested
    Scenario: Steps are counted in decimal, so steps of 0.1 do not drift
      Chromium does its arithmetic in a decimal type. Its tests use the requests
      0.26 and 0.25 on steps of 0.1. That a request of 0.30000000000000004
      gives exactly 0.3 follows from counting whole steps from the step base
      (3.0000000000000004 steps rounds to 3 steps), so this example is derived
      from the code and no test checks it. JavaScript numbers are binary
      floating point, so the polyfill counts whole steps from the step base
      and rounds to the step's decimal places.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#82

      Given a group holds an input with min="0" and step="0.1"
      When a request asks for 0.30000000000000004
      Then the thumb takes exactly 0.3

    @prototype-only @untested
    Scenario: With step "any" the request is only held inside the range
      Chromium skips the step alignment when the input has no step and clamps the
      request to the thumb's current range.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#29

      Given a group of 0 to 1000 holds an input with step="any"
      When a request asks for 33.337
      Then the thumb takes 33.337

  Rule: A request exactly halfway between two legal values

    @prototype-only @untested
    Scenario: A request halfway between two step values goes to the value further from the step base
      The count of steps from the step base is rounded by Chromium's Decimal
      Round(), which rounds a half away from zero. A request of 0.25 on steps of
      0.1 from 0 is 2.5 steps and becomes 3 steps, which is 0.3. A halfway
      request above the step base therefore goes to the higher value. The
      README states the whole rule and cites every line.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#82
        Chromium, Round(), which is not part of the change: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/platform/wtf/decimal.cc#861

      Given a group of 0 to 1 holds an input with min="0" and step="0.1"
      When a script calls setRangeValue(group, 0, 0.25), where 0 is the position of the first input
      Then the thumb takes 0.3

    @prototype-only @untested
    Scenario: A request halfway between two legal stretches takes the lower stretch
      Chromium cuts a stretch of one gap on each side out of the range for every
      other thumb, not only for the neighbours. Three thumbs in order never
      show the effect, because the neighbours' stretches already end at the
      thumb's own range. It shows only when values already break the group's
      order. Here the fourth input sits at 40, inside the second thumb's range
      of 10 to 90, so that range splits into 10 to 30 and 50 to 90. A request of
      40 is 10 from 30 and 10 from 50. Neither value is the request rounded to
      the steps, so the lower value wins. When one of the two
      candidates equals the request rounded to the steps, that candidate wins
      first. No test in the prototype checks that second branch.
      This example is derived from the code and no test checks it through the
      element. The plan's description of the resolver leaves out the cut-outs
      around thumbs other than the neighbours, and the README lists that gap.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#146
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#163

      Given a group of 0 to 100 with stepbetween "10" holds four inputs, each with step="1", at 0, 40, 100 and 40
      When a script calls setRangeValue(group, 1, 40), where 1 is the position of the second input
      Then the second thumb takes 30

  Rule: A child range that lies entirely outside the group's

    @prototype-only @untested
    Scenario: A thumb whose range does not overlap the group's range refuses every move
      Open UI issue 1245 raised this case and is open without an answer. The
      explainer covers a thumb whose range lies inside the group's and one whose
      range reaches past it, but not one that lies entirely outside. The
      prototype finds no legal value and refuses every request: a key changes
      nothing and fires no event, a pointer move is ignored, and its script
      method throws.
      The polyfill follows the prototype. The README lists this case as
      undefined upstream because Open UI has not decided it. The plan does not
      say what the polyfill writes onto min and max for such an input. Writing a
      max of 100 onto an input with min="200" would make the browser move 250
      to 200, which would change a value on its own, so this scenario asserts
      that the polyfill leaves the input's min, max and value as the author
      wrote them, and the README lists the choice for the owner.
      Sources:
        Open UI: https://github.com/openui/open-ui/issues/1245
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

      Given a group of 0 to 100 holds an input with min="200" and max="300" at 250
      When the polyfill enhances the group
      Then the input still reads min "200", max "300" and value "250"
      When I focus the thumb and press Arrow Left
      Then the thumb still reads 250
      And no input or change event fires

  Rule: Values that already break the group's rules

    @undefined-upstream @untested
    Scenario: Enhancing a group leaves values that break the group's order as the author wrote them
      Markup can list thumbs out of order. Nothing in the explainer, the issues
      or the minutes says what a browser does with such values. Chromium has no
      code that repairs them: it never rewrites a value to restore the order or
      the gap. The plan's rule is that the polyfill never changes a value on its
      own, so that what the page submits is what the page set.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1460

      Given a group of 0 to 1000 with stepbetween "50" holds an input at 900 followed by an input at 750
      When the polyfill enhances the group
      Then the first input reads 900 and the second input reads 750
      And no input or change event fires

    @undefined-upstream @untested
    Scenario Outline: A key on a thumb that already breaks the group's order never moves against the key
      The values here are 900 and 750 with a gap of 50, so the first thumb may
      move only between 0 and 700 and the second thumb only between 950 and
      1000. Both values lie outside their own range.
      Plan's rule: the polyfill refuses a move whose nearest legal value lies on
      the opposite side of the current value from the request. For example,
      Arrow Left on the second thumb asks for 740, the nearest legal value is
      950, which is above 750, so the move is refused.
      Chromium's code does something else. It clamps the thumb into its range
      on the first successful request, in whichever direction the key asked. The
      same Arrow Left moves the second thumb from 750 up to 950. Six of the twelve
      keys give a different result, all of them keys that ask for the opposite
      direction from where the range lies. The column on the right records
      Chromium's result for comparison. No step uses it.
      The scenario follows the plan's rule, and the README lists the
      disagreement for the owner to decide. The plan states only three of these
      twelve results, namely Arrow Left on both thumbs and Arrow Right on the
      second. The rest follow from its rule. The plan states the rule for key
      presses only. It does not say whether a pointer drag or a call to
      setRangeValue follows it too, so this scenario covers keys only and the
      README lists that gap.
      Sources:
        Chromium, the range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#580
        Chromium, the resolver: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#214
        Chromium, the keys: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316

      Given a group of 0 to 1000 with stepbetween "50" holds an input at 900 followed by an input at 750
      When I focus the <thumb> thumb and press <key>
      Then the key asks for <requested>
      And the <thumb> thumb reads <result>
      And <events>

      Examples:
        | thumb  | key         | requested | result | events                                 | Chromium's code gives |
        | first  | Arrow Left  | 890       | 700    | one input and one change event fire    | 700                   |
        | first  | Arrow Right | 910       | 900    | no input or change event fires         | 700                   |
        | first  | Home        | 0         | 0      | one input and one change event fire    | 0                     |
        | first  | End         | 1000      | 900    | no input or change event fires         | 700                   |
        | first  | Page Up     | 1000      | 900    | no input or change event fires         | 700                   |
        | first  | Page Down   | 800       | 700    | one input and one change event fire    | 700                   |
        | second | Arrow Left  | 740       | 750    | no input or change event fires         | 950                   |
        | second | Arrow Right | 760       | 950    | one input and one change event fire    | 950                   |
        | second | Home        | 0         | 750    | no input or change event fires         | 950                   |
        | second | End         | 1000      | 1000   | one input and one change event fire    | 1000                  |
        | second | Page Up     | 850       | 950    | one input and one change event fire    | 950                   |
        | second | Page Down   | 650       | 750    | no input or change event fires         | 950                   |

    @prototype-only @untested
    Scenario: A thumb whose neighbours leave it no room stays where it is
      If the previous thumb plus the gap lies above the next thumb minus the
      gap, the thumb has no legal value, and Chromium refuses every key, pointer
      move and script call for it until a script repairs the values. The plan's
      resolver also returns no value when none is legal, so the polyfill
      refuses in the same way. The example is derived from the code and no test
      in the prototype checks it.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#621

      Given a group of 0 to 1000 with stepbetween "50" holds inputs at 500, 520 and 540
      When I focus the second thumb and press Arrow Right
      Then the second thumb still reads 520
      And no input or change event fires
      And the same happens for Arrow Left, Home, End, Page Up and Page Down on the second thumb
