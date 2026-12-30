Feature: Constraints between thumbs
  A rangegroup draws several range inputs as thumbs on one shared track. The
  rangegroup decides which inputs take part, what range each thumb may use, and
  where a thumb may stand compared with the thumbs next to it. These scenarios
  describe that behaviour.

  Some steps say that "a key, the pointer or a call to setRangeValue asks the
  input for the value N". Any of the three gives the same result, because the
  rangegroup holds all three to its rules. Where no key and no point on the
  track asks for exactly N, call setRangeValue(group, position, N), where
  position counts the inputs from 0. A script that assigns to an input's value
  property is different, and script-writes.feature covers it.

  To "enhance" a rangegroup means that the polyfill starts to hold its inputs to
  its rules and to draw its track.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: Which inputs take part

    @prototype-only @untested
    Scenario: Each range input whose nearest rangegroup is this one gets a thumb, in the order the inputs appear in the document
      Given a rangegroup holds a label that wraps a range input called "Low"
      And after the label the rangegroup holds a number input
      And after the number input the rangegroup holds a div that wraps a range input called "High"
      Then the rangegroup has two thumbs
      And thumb 1 belongs to "Low"
      And thumb 2 belongs to "High"
      And the number input has no thumb

      # Notes:
      #   A range input takes part when its nearest rangegroup ancestor is this
      #   group, and the order of the thumbs is the order of the inputs in the
      #   document, not the order of their values. Labels and other wrappers
      #   between the group and the input do not matter, and an input of another
      #   type does not take part.
      #   Explainer: line 120 says the group wraps any number of range inputs
      #   but does not define the tree rule, and line 185 leaves slots and
      #   shadow trees to Open UI issue 1542.
      #   Open UI: the meeting of 10 December 2026 resolved on that issue "if
      #   you can automatically do it now then do flat tree. otherwise wait for
      #   figuring out how to do this more generally", and left the issue open.
      #   The flat tree is the tree a browser draws, in which a slot holds the
      #   elements that the page assigned to it. The resolution names a
      #   direction and a condition and does not state the rule a browser
      #   applies, so it does not make this scenario @resolved. This markup has
      #   no slot and no shadow root, so the flat tree and the document give the
      #   same two thumbs in the same order.
      #   Polyfill's choice: follow the prototype, because Open UI states no
      #   rule here, and the owner's rule is then to follow Chromium.
      #   The two trees differ for an input that a slot places inside a group,
      #   and for an input in a shadow root below a group. The prototype and
      #   the polyfill give neither a thumb, and the flat tree gives both one.
      #   The owner decided on 27 December 2026 that the polyfill stays with
      #   the group's descendants in the document until Open UI or a browser
      #   adopts the flat tree (decision 14 in the README). The resolution
      #   itself says to wait where a browser cannot do it automatically.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L120
      #   Explainer, slots and shadow trees: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L185
      #   Open UI: https://github.com/openui/open-ui/issues/1542
      #   Minutes: https://www.w3.org/2026/12/10-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1542#issuecomment-7597897448
      #   Chromium, the filter: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#426
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#283

    @explainer-only @untested
    Scenario: A rangegroup nested inside another has its own thumbs, and the outer rangegroup has none for the nested inputs
      Given an outer rangegroup holds two range inputs called "First" and "Last"
      And the outer rangegroup holds an inner rangegroup
      And the inner rangegroup holds one range input called "Nested"
      When the polyfill enhances the page
      Then the outer rangegroup has two thumbs, for "First" and "Last"
      And the inner rangegroup has one thumb, for "Nested"
      And the console shows one warning about the nested rangegroup

      # Notes:
      #   The Open UI meeting of 19 November 2026 resolved that nested
      #   rangegroups are not conforming, which means a page author should not
      #   write them. The resolution says nothing about what a browser does with
      #   one. Since its commit e6d1c1ee of 7 December 2026, the explainer
      #   proposes a recovery rule: a range input supplies a thumb only in its
      #   nearest rangegroup ancestor, and each group draws its own slider.
      #   Chromium's code does the same. The polyfill follows it and adds one
      #   console warning because the markup is non-conforming. disabled.feature
      #   covers what a disabled outer group does to a nested group.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L209
      #   Minutes: https://www.w3.org/2026/11/19-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1541#issuecomment-7019655303
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#283

    @prototype-only @untested
    Scenario: An input whose type a script changes from range to number loses its thumb
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs called "Low" and "High", with step="10"
      When a script changes the type of "High" to "number"
      Then the rangegroup has one thumb
      And that thumb belongs to "Low"

      # Notes:
      #   The participant test reads the input's type each time it runs, so a
      #   type change removes the thumb and renumbers the rest. The plan states
      #   the same rule for the polyfill.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#431
      #   Chromium, the type change: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#945

    @polyfill-only @untested
    Scenario: A rangegroup inside a shadow root is enhanced only when the page passes that root to the polyfill
      Given a custom element holds a rangegroup with min="0" and max="1000", and its range inputs, inside its shadow root
      And the page has not passed that shadow root to the polyfill
      Then the polyfill leaves that rangegroup as separate range inputs

      # Notes:
      #   This is a limit of the polyfill and not a rule of the proposal. A
      #   script cannot look inside a shadow root that the page keeps closed to
      #   it, so the polyfill enhances a group inside one only when the page
      #   passes that root to it. docs/limits.md lists the limit.
      #   Open UI issue 1542 asks a different question, which is how inputs in
      #   slots and in descendant shadow trees take part in the proposal. The
      #   meeting of 10 December 2026 resolved on it "if you can automatically
      #   do it now then do flat tree. otherwise wait for figuring out how to do
      #   this more generally", and left the issue open. The flat tree is the
      #   tree a browser draws, in which a slot holds the elements that the page
      #   assigned to it. The resolution does not change this scenario, whose
      #   group and inputs sit in one shadow root, with no slot between them.
      #   Chromium's code takes the group's descendants in the document only, so
      #   the prototype never follows a slot and never reaches into a shadow
      #   root below the group. The polyfill plans the same. If a browser
      #   adopts the flat tree, an input that a slot places inside a group gets
      #   a thumb there and none in the polyfill, and the polyfill cannot read
      #   an input in a closed shadow root below a group at all. The owner
      #   decided on 27 December 2026 that the polyfill stays with the group's
      #   descendants in the document until Open UI or a browser adopts the
      #   flat tree (decision 14 in the README).
      # Sources:
      #   Open UI: https://github.com/openui/open-ui/issues/1542
      #   Minutes: https://www.w3.org/2026/12/10-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1542#issuecomment-7597897448
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#429

  Rule: How many thumbs a rangegroup has, and how they are numbered

    @resolved @untested
    Scenario: A rangegroup may hold any number of range inputs, and each one gets a thumb
      A segment is a stretch of the track between two neighbouring points, where
      the points are the track's start, each thumb and the track's end. Five
      thumbs give six segments.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds five range inputs with step="10"
      Then the rangegroup has five thumbs
      And the track has six segments

      # Notes:
      #   The Open UI meeting of 1 May 2025 resolved to go for multiple handles
      #   and that the maximum is the author's choice. The explainer repeats
      #   that there is no upper limit.
      # Sources:
      #   Minutes: https://www.w3.org/2025/05/01-openui-minutes.html
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L934

    @explainer-only @untested
    Scenario: A rangegroup with one range input draws its track with one thumb, and stepbetween has no effect
      With one thumb there is no neighbour to stay 50 away from, so End goes all
      the way to the max of 1000.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds one range input with step="10" and the value 250
      Then the rangegroup draws its track with one thumb and two segments
      When I focus the input
      And I press End
      Then the input has the value 1000

      # Notes:
      #   The explainer says a group of one is valid, shows the composite
      #   control with a single thumb, and says stepbetween has no effect with
      #   one thumb. The prototype draws two segments for one input. No Open UI
      #   meeting recorded this rule, so it has no resolution.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L122
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1357

    @resolved @untested
    Scenario: A rangegroup with no range input draws an empty track
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds no range input
      Then the rangegroup draws its track with one segment and no thumb
      And the rangegroup is not hidden
      And the rangegroup is not disabled

      # Notes:
      #   The Open UI meeting of 10 September 2026 resolved that a rangegroup
      #   with no range input has an empty track. The explainer adds that the
      #   track is neither hidden nor disabled, and that an implied thumb was
      #   rejected because it would have no input behind it, so it would have no
      #   script interface and no submitted value. The polyfill draws one
      #   segment and no thumb.
      # Sources:
      #   Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1515
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L213
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#390

    @resolved @untested
    Scenario: A thumb's number is the position of its input in the document
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs called "Low" and "High", with step="10" and the values 250 and 750
      Then thumb 1 belongs to "Low"
      And thumb 2 belongs to "High"
      When a script inserts a range input called "Mid" between them
      Then thumb 1 belongs to "Low"
      And thumb 2 belongs to "Mid"
      And thumb 3 belongs to "High"

      # Notes:
      #   The Open UI meeting of 8 October 2026 resolved on issue 1524 that
      #   thumb number n follows the document order of the inputs and renumbers
      #   when an input is inserted or removed. Crossing values do not change
      #   the numbers.
      # Sources:
      #   Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L948
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#155

  Rule: Each thumb's range is the overlap of its own range and the rangegroup's

    @explainer-only @untested
    Scenario Outline: An input's value stays inside both its own range and the rangegroup's range
      Given a rangegroup with min="<group min>" and max="<group max>"
      And the rangegroup holds one range input with min="<input min>" and max="<input max>"
      When a key, the pointer or a call to setRangeValue asks the input for the value <requested>
      Then the input has the value <result>

      Examples:
        | group min | group max | input min | input max | requested | result |
        | 0         | 100       | 0         | 200       | 180       | 100    |
        | 0         | 100       | 0         | 70        | 90        | 70     |
        | 10        | 90        | 0         | 100       | 5         | 10     |
        | 10        | 90        | 40        | 60        | 95        | 60     |

      # Notes:
      #   The explainer defines a thumb's effective range as the overlap of its
      #   own min and max with the group's, and says the tightest constraint
      #   wins. A thumb with a narrower range than the group still sits on the
      #   group's track. The prototype intersects the two ranges the same way.
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error. This should be made clear to authors via DevTools, to be
      #   determined how the "broken thumb" should behave in the range group
      #   when that happens". The first and third rows of the table are that
      #   error: an input max of 200 lies above the group's max of 100, and an
      #   input min of 0 lies below the group's min of 10. The second and fourth
      #   rows are not, because the input's range lies inside the group's.
      #   The resolution says the markup is an error and does not say what a
      #   browser does with it, so it does not make this scenario @resolved.
      #   Open UI issue 1559 asks that question and is open. One of its options
      #   is to widen the track to cover the input's range, which would replace
      #   the explainer's clamp. Until Open UI decides, the explainer's rule
      #   stands (line 696), and the first and third rows follow it.
      #   The polyfill has no DevTools of its own, so it logs a console warning
      #   for the inputs of the first and third rows, as the next scenario
      #   states (decision 15 in the README).
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L691
      #   Explainer, a range that exceeds the group's: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L696
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#16

    @resolved @untested
    Scenario: The polyfill logs one console warning for each input whose min or max lies beyond the rangegroup's
      The first input's max of 200 lies above the rangegroup's max of 100. The
      second input's range of 20 to 80 lies inside the rangegroup's range.

      Given a rangegroup with min="0" and max="100"
      And the rangegroup holds a first range input with min="0", max="200" and the value 50
      And the rangegroup holds a second range input with min="20", max="80" and the value 60
      When the polyfill enhances the rangegroup
      Then the browser's console shows one warning, and it names the first input
      And the first input still has min="0", max="200" and the value 50

      # Notes:
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error. This should be made clear to authors via DevTools". The
      #   console is the part of a browser's developer tools that a script can
      #   write to, so the polyfill logs a warning there. The resolution states
      #   that authors are told, which gives the tag @resolved. It does not say
      #   how a browser words the message or how often it shows it, so one
      #   warning for each such input, when the polyfill enhances the group, is
      #   the polyfill's choice.
      #   The owner decided on 27 December 2026 that the polyfill warns whenever
      #   an input's min or max goes beyond the group's, and not only when the
      #   two ranges do not overlap, because the resolution calls every such
      #   range an error (decision 15 in the README). An input that leaves out
      #   min or max takes the group's value and draws no warning. The warning
      #   changes nothing on the page: the input keeps its attributes and its
      #   value.
      # Sources:
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592

    @explainer-only @untested
    Scenario: An input with no min or max of its own uses the rangegroup's min and max
      Outside a rangegroup the input would have the browser's default range of 0
      to 100, and the browser would lower the value 750 to 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10", value="750" and no min or max
      Then the input has the value 750
      And the input's range is 0 to 1000

      # Notes:
      #   The explainer says an input that leaves out min or max takes the
      #   group's value in place of the usual 0 and 100, so that value="750" in
      #   a group of 0 to 1000 is not clamped to 100. The prototype also uses
      #   the group's min as the step base, which is the value the steps count
      #   from, when the input has no min of its own. That means an input with
      #   step="2" in a group of 5 to 15 allows 5, 7, 9 and so on. The polyfill
      #   gets the same step base because it writes the group's min onto the
      #   input.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L693
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#178
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1751

    @polyfill-only @untested
    Scenario: The polyfill writes the rangegroup's min and max onto an input that leaves them out and never changes an input's own, and the function that install() returned takes them back
      Once the polyfill has taken its attributes back, the first input has the
      browser's default range of 0 to 100 again, so the browser lowers its value
      from 750 to 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with step="10", value="750" and no min or max
      And the rangegroup holds a second range input with step="10", max="500", value="400" and no min
      And the rangegroup holds a third range input with step="10", max="2000", value="800" and no min
      When the polyfill enhances the rangegroup
      Then the first input has min="0", max="1000" and the value 750
      And the second input has min="0", max="500" and the value 400
      And the third input has min="0", max="2000" and the value 800
      When the page calls the function that install() returned
      Then the first input has no min attribute and no max attribute again
      And the first input has the value 100
      And the second input has no min attribute, max="500" and the value 400
      And the third input has no min attribute, max="2000" and the value 800

      # Notes:
      #   A browser without the element clamps value="750" to 100 before any
      #   script runs, because the input has the default range of 0 to 100. The
      #   polyfill therefore fills in a min or max that an input leaves out
      #   with the group's value, so that the browser gives the input the range
      #   a rangegroup gives it. It never changes a min or max that the author
      #   wrote, also where that reaches outside the group's range, as the
      #   third input's max="2000" does. A request on such an input is held to
      #   the group's range by the resolver, and the scenario about a value
      #   above the rangegroup's max, further on, has the reason. The polyfill
      #   remembers which attributes it wrote and removes them on uninstall,
      #   which is a call to the function that install() returned.
      #   The plan's mechanism was to write the effective range, which is the
      #   overlap of the input's range and the group's, and so to narrow the
      #   third input's max to 1000. The owner chose that on 28 November 2026.
      #   On 27 December 2026 the owner decided to follow Chromium for a value
      #   beyond the group's range (decision 3 in the README). Chromium leaves
      #   an input's own attributes alone, so the polyfill no longer narrows
      #   them.
      #   Where filling in the range un-clamps an input that nobody has touched,
      #   the polyfill restores its value from the value attribute.

    @prototype-only @untested
    Scenario: When a script changes the rangegroup's min or max, the inputs follow, and the browser moves a value that no longer fits
      With max="600" the browser lowers the first input's value from 900 to 600.
      With no max on the rangegroup the first input has the browser's default
      max of 100 again, so the browser lowers 600 to 100.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with step="10", the value 900 and no min or max
      And the rangegroup holds a second range input with step="10" and max="500"
      And I listen for input events and change events on both inputs
      When a script sets the rangegroup's max to "600"
      Then the first input has min="0", max="600" and the value 600
      And the second input has max="500"
      And none of my listeners has run
      When a script removes the rangegroup's max attribute
      Then the first input has the value 100

      # Notes:
      #   Chromium re-checks every input's value against its own range when the
      #   group's min or max changes. With a group of 0 to 1000 and an input at
      #   900, setting the group's max to 600 gives 600, and then removing the
      #   group's max gives 100, because the input falls back to its own default
      #   range. The code reads the current value back, so a value that was
      #   clamped stays clamped when the range widens again. That last point is
      #   derived from the code and no test checks it. The one test that watches
      #   for events changes the group's bounds without changing any value and
      #   sees none. The code path that rewrites a value is Chromium's existing
      #   code for a range input, which the change does not touch, and no test
      #   checks its events. The plan says the polyfill never changes a value on
      #   its own: not when it enhances a group, after a form reset or after the
      #   browser restores form values. It does not say what happens when the
      #   group's min or max changes. The polyfill rewrites a min or max that it
      #   filled in, so that it follows the group, which means the browser
      #   itself clamps the value, so the outcome matches Chromium. It leaves a
      #   min or max that the author wrote alone. This scenario follows
      #   Chromium. The owner decided on 27 December 2026 that the polyfill does
      #   not restore the author's value when the range widens again, because
      #   Chromium does not (decision 2 in the README). The scenario covers an
      #   input with no range of its own. An input with a wider range of its own
      #   keeps its attributes and its value, as the scenario about a value
      #   above the rangegroup's max, two scenarios further on, describes.
      #   The plan's example for issue 7 of this project, which installs the
      #   polyfill and tracks groups, is a group max that changes from 1000 to
      #   2000. It says only that an input without max follows it, and the next
      #   scenario, about a script that raises the rangegroup's max, states it
      #   as steps.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1806
      #   Chromium, the handler: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#2127

    @explainer-only @untested
    Scenario: When a script raises the rangegroup's max, an input with no max of its own follows it, and an input with its own max keeps it
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with step="10", value="750" and no max
      And the rangegroup holds a second range input with step="10", max="500" and value="400"
      When a script sets the rangegroup's max to "2000"
      Then the first input has max="2000" and the value 750
      And the second input has max="500" and the value 400

      # Notes:
      #   The plan's example for a change to the group's range: an input that
      #   left out max follows the group when the group's max changes from 1000
      #   to 2000, and an input with its own max keeps it. The explainer says an
      #   input without min or max takes the group's value. The values of both
      #   inputs stay where they are, because both lie inside the new range.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L693

    @prototype-only @untested
    Scenario: An input keeps a value above the rangegroup's max when its own max allows it, and the next key brings the value inside the rangegroup's range
      Arrow Left asks for 1490. The highest value the rangegroup allows is its
      max of 1000, so the input moves to 1000.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10", max="2000" and value="1500"
      When the polyfill enhances the rangegroup
      Then the input still has max="2000" and the value 1500
      When I focus the input
      And I press Arrow Left
      Then the input has the value 1000
      And one input event and one change event fire

      # Notes:
      #   Chromium leaves the input's own attributes alone and takes the input's
      #   own range for its value, so it keeps 1500 on load, when the group's
      #   min or max changes and when a script writes the value. Only a request
      #   is held to the group's range, because the resolver works on the
      #   overlap of the two ranges. This follows from the code and no test
      #   covers it.
      #   The plan's mechanism wrote the group's max onto the input, and the
      #   browser then lowered 1500 to 1000 when the polyfill enhanced the
      #   group. That contradicted the plan's own rule that the polyfill never
      #   changes a value on its own. The owner decided on 27 December 2026 to
      #   follow Chromium (decision 3 in the README). So the polyfill writes no
      #   min or max onto an input that has its own, and it holds the group's
      #   range in the resolver only.
      #   Open UI: the meeting of 17 December 2026 resolved on issue 1245 that
      #   "Having a child going beyond the min/max scope of it's parent is an
      #   author error", to be made clear to authors in DevTools, and left what
      #   a browser does with such a thumb to issue 1559, which is open. An
      #   input with max="2000" in a group with max="1000" is that error, and
      #   no source says yet what happens to its value. The owner asked to
      #   watch issue 1559, and this scenario changes if Open UI settles it
      #   another way. The reference does not say where the thumb of a value
      #   outside the group's range is drawn, because no source does.
      # Sources:
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium, the input's own range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#198
      #   Chromium, the resolver: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

  Rule: A rangegroup with no min or max uses each input's own range

    @prototype-only @untested
    Scenario: In a rangegroup with no min or max, an input keeps its own range and the polyfill writes no attribute onto it
      The input has the browser's default range of 0 to 100, so a request for
      150 gives 100.

      Given a rangegroup with no min and no max
      And the rangegroup holds one range input with no min and no max
      When a key, the pointer or a call to setRangeValue asks the input for the value 150
      Then the input has the value 100
      And the polyfill has written no attribute onto the input

      # Notes:
      #   The prototype falls back to each input's own min and max when the
      #   group has none, and the explainer's progressive-enhancement example is
      #   written this way. The polyfill writes nothing onto the inputs of such
      #   a group. An input with no range of its own has the usual range of 0 to
      #   100.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L408
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#495

    @prototype-only @untested
    Scenario: In a rangegroup with no min or max, each thumb is placed by its own input's range, so two inputs can sit on different scales
      The value 50 is halfway through the first input's range of 0 to 100, and a
      quarter of the way through the second input's range of 0 to 200.

      Given a rangegroup with no min and no max
      And the rangegroup holds a first range input with min="0", max="100" and the value 50
      And the rangegroup holds a second range input with min="0", max="200" and the value 50
      Then the first thumb sits 50% of the way from the track's left end
      And the second thumb sits 25% of the way from the track's left end

      # Notes:
      #   Chromium places a thumb at its value's fraction of the group's range,
      #   and when the group has no range it uses that input's own range. Two
      #   inputs with different ranges therefore share a track but not a scale.
      #   A thumb at 50 in an input of 0 to 100 sits at 50% of the track, and a
      #   thumb at 50 in an input of 0 to 200 sits at 25%. The plan does not
      #   cover this case, so the polyfill follows the prototype. The example is
      #   derived from the code and the prototype has no test for it.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#767

    @prototype-only @untested
    Scenario: A rangegroup whose max is below its min is treated as having its max equal to its min
      Given a rangegroup with min="500" and max="100"
      And the rangegroup holds one range input
      Then the only value the input can have is 500

      # Notes:
      #   Chromium raises the group's max to its min, so the group's range has
      #   no width. The plan states the same rule for the polyfill.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#502

  Rule: The stepbetween distance between neighbouring thumbs

    @explainer-only @untested
    Scenario: The one stepbetween distance applies to every pair of neighbouring inputs
      End on the second input asks for 1000 and stops at 700 - 50 = 650. Home on
      the second input asks for 0 and stops at 100 + 50 = 150.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds three range inputs with step="10" and the values 100, 300 and 700
      When I focus the second input
      And I press End
      Then the second input has the value 650
      When I press Home
      Then the second input has the value 150

      # Notes:
      #   The explainer says stepbetween is one minimum distance for the group,
      #   with no per-pair value and no maximum gap in version 1. The Open UI
      #   meeting of 27 August 2026 discussed both and no formal resolution was
      #   recorded: the explainer's author wrote that issue 1463 has no formal
      #   resolution and that issue 1462 is left out of version 1.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L669
      #   Open UI: https://github.com/openui/open-ui/issues/1463
      #   Open UI: https://github.com/openui/open-ui/issues/1462
      #   Minutes: https://www.w3.org/2026/08/27-openui-minutes.html

    @prototype-only @untested
    Scenario Outline: A missing, non-numeric or negative stepbetween counts as 0
      With a stepbetween of 0 two inputs may share a value but may not cross, so
      Arrow Right on the first input is refused.

      Given a rangegroup with min="0", max="1000" and stepbetween=<attribute>
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      When I focus the first input
      And I press Arrow Right
      Then the first input still has the value 400

      Examples:
        | attribute |
        | "-50"     |
        | "abc"     |
        | ""        |

      # Notes:
      #   Chromium reads stepbetween as a number and falls back to 0 when the
      #   attribute is missing, cannot be read as a number, or is negative. The
      #   plan states the same rule for the polyfill. Nothing treats a wrong gap
      #   as a validation error. The negative value is minus 50 so that the
      #   example shows the rule: read literally, a gap of minus 50 would let
      #   the first thumb rise to 410.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#511

    @prototype-only @untested
    Scenario: Two neighbouring inputs may be exactly the stepbetween distance apart
      End on the first input asks for 1000 and stops at 750 - 50 = 700, which is
      exactly 50 below the second input.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I focus the first input
      And I press End
      Then the first input has the value 700

      # Notes:
      #   Chromium keeps the end of each excluded zone as a legal value, so two
      #   thumbs may stand exactly one gap apart.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#187
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#138

  Rule: Thumbs never cross

    @prototype-only @untested
    Scenario: A thumb stops short of its neighbour and never pushes it
      A request for 900 on the first input gives 750 - 50 = 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When a key, the pointer or a call to setRangeValue asks the first input for the value 900
      Then the first input has the value 700
      And the second input still has the value 750

      # Notes:
      #   The rule is that a thumb is held between the thumbs next to it in
      #   document order, so thumbs never cross, a moving thumb stops at its
      #   neighbour, and it never moves the neighbour. With a gap of 0 two
      #   thumbs may share a value.
      #   Explainer: it calls crossing an open question, says the current
      #   consensus leans towards allowing overlap for the initial version, and
      #   says authors can prevent overlap with stepbetween or per-thumb min and
      #   max (line 954). Open UI issue 1184 is open, and its meeting of 1 May
      #   2025 recorded no resolution.
      #   Prototype: thumbs never cross, and equal values are allowed when the
      #   gap is 0. Only the interval that the element builds from the two
      #   neighbours stops a crossing.
      #   Polyfill's choice: follow the prototype. The owner's rule gives code
      #   priority over an open question. The plan also rejects the
      #   alternatives: forbidding equal values is incredibly limiting according
      #   to the meeting of 1 May 2025, and pushing a neighbour is hard to
      #   announce and awkward at the ends of the track.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L954
      #   Open UI: https://github.com/openui/open-ui/issues/1184
      #   Minutes: https://www.w3.org/2025/05/01-openui-minutes.html
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#602

    @prototype-only @untested
    Scenario: With no stepbetween, two inputs may share a value but may not cross
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      When a key, the pointer or a call to setRangeValue asks the first input for the value 500
      Then the first input still has the value 400
      When a key, the pointer or a call to setRangeValue asks the second input for the value 300
      Then the second input still has the value 400

      # Notes:
      #   Chromium holds equal values legal when the gap is 0 and still stops a
      #   thumb at its neighbour. Values 30 and 70 with a request of 90 on the
      #   first thumb end at 70 and 70 in its own test.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-convenience-api.tentative.html#116

    @prototype-only @untested
    Scenario: An input between two others stays the stepbetween distance away from both
      The second input may move between 10 + 20 = 30 and 90 - 20 = 70.

      Given a rangegroup with min="0", max="100" and stepbetween="20"
      And the rangegroup holds three range inputs with step="1" and the values 10, 50 and 90
      When a key, the pointer or a call to setRangeValue asks the second input for the value 15
      Then the second input has the value 30
      When a key, the pointer or a call to setRangeValue asks the second input for the value 85
      Then the second input has the value 70

      # Notes:
      #   A thumb in the middle has a neighbour on each side, so its range is
      #   the stretch between the previous thumb plus the gap and the next thumb
      #   minus the gap. The first request in this example moves it near the
      #   first thumb and the second moves it near the third.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#602

  Rule: Each thumb keeps its own step

    @prototype-only @untested
    Scenario: A requested value becomes the nearest value on the input's own steps that the rules allow
      The first input's steps are 3, 8, 13 and 18. It may not pass the second
      input at 12, so the highest step it can reach is 8.

      Given a rangegroup with min="0" and max="20"
      And the rangegroup holds a first range input with min="3", step="5" and the value 3
      And the rangegroup holds a second range input with the value 12
      When a key, the pointer or a call to setRangeValue asks the first input for the value 20
      Then the first input has the value 8

      # Notes:
      #   Each input keeps its own step. The resolver, which is the code that
      #   works out the nearest value the rules allow, lines up both ends of the
      #   thumb's current range with the steps counted from the input's min,
      #   then returns the nearest value on those steps. An input with min="3"
      #   and step="5" has the values 3, 8, 13 and 18. In a group of 0 to 20
      #   with the next thumb at 12 and a gap of 0, the highest value on the
      #   steps that does not pass 12 is 8.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#33

    @prototype-only @untested
    Scenario: Steps of 0.1 give exact decimal values, with no floating-point error
      Given a rangegroup holds one range input with min="0" and step="0.1"
      When a key, the pointer or a call to setRangeValue asks the input for the value 0.30000000000000004
      Then the input has exactly the value 0.3

      # Notes:
      #   Steps are counted in decimal, so steps of 0.1 do not drift. Chromium
      #   does its arithmetic in a decimal type. Its tests use the requests 0.26
      #   and 0.25 on steps of 0.1. That a request of 0.30000000000000004 gives
      #   exactly 0.3 follows from counting whole steps from the step base
      #   (3.0000000000000004 steps rounds to 3 steps), so this example is
      #   derived from the code and no test checks it. JavaScript numbers are
      #   binary floating point, so the polyfill first turns every number into
      #   a whole count of the smallest decimal unit in play, and counts steps
      #   in those. With min="0.05" and step="0.1" the unit is 0.01: the step is
      #   10 units, and the values 0.05, 0.15 and 0.25 are 5, 15 and 25 units.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#82

    @prototype-only @untested
    Scenario: With step="any" a requested value inside the range is kept exactly as asked
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="any"
      When a key, the pointer or a call to setRangeValue asks the input for the value 33.337
      Then the input has the value 33.337

      # Notes:
      #   With step "any" the request is only held inside the range. Chromium
      #   skips the step alignment when the input has no step and clamps the
      #   request to the thumb's current range.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#29

  Rule: A requested value exactly halfway between two allowed values

    @prototype-only @untested
    Scenario: A requested value exactly halfway between two steps goes to the step further from the input's min
      The value 0.25 is halfway between the steps 0.2 and 0.3. The steps count
      from the input's min of 0, so the value goes to 0.3. Positions count from
      0, so position 0 in the call is the first input.

      Given a rangegroup, held in the variable group, with min="0" and max="1"
      And the rangegroup holds one range input with min="0" and step="0.1"
      When a script calls setRangeValue(group, 0, 0.25)
      Then the input has the value 0.3

      # Notes:
      #   The step base is the value the steps count from, which is the input's
      #   min. The count of steps from the step base is rounded by Chromium's
      #   Decimal Round(), which rounds a half away from zero. A request of 0.25
      #   on steps of 0.1 from 0 is 2.5 steps and becomes 3 steps, which is 0.3.
      #   A halfway request above the step base therefore goes to the higher
      #   value. The README states the whole rule and cites every line.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#82
      #   Chromium, Round(), which is not part of the change: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/platform/wtf/decimal.cc#861

    @prototype-only @untested
    Scenario: A requested value exactly halfway between two stretches of allowed values goes to the lower stretch
      The fourth input, at 40, is out of order, and the second input must stay 10
      away from it. That leaves the second input the stretches 10 to 30 and 50 to
      90. A request for 40 is 10 from both. Position 1 is the second input.

      Given a rangegroup, held in the variable group, with min="0", max="100" and stepbetween="10"
      And the rangegroup holds four range inputs with step="1" and the values 0, 40, 100 and 40, in that order
      When a script calls setRangeValue(group, 1, 40)
      Then the second input has the value 30

      # Notes:
      #   Chromium cuts a stretch of one gap on each side out of the range for
      #   every other thumb, not only for the neighbours. Three thumbs in order
      #   never show the effect, because the neighbours' stretches already end
      #   at the thumb's own range. It shows only when values already break the
      #   group's order. Here the fourth input sits at 40, inside the second
      #   thumb's range of 10 to 90, so that range splits into 10 to 30 and 50
      #   to 90. A request of 40 is 10 from 30 and 10 from 50. Neither value is
      #   the request rounded to the steps, so the lower value wins. When one of
      #   the two candidates equals the request rounded to the steps, that
      #   candidate wins first. No test in the prototype checks that second
      #   branch.
      #   This example is derived from the code and no test checks it through
      #   the element. The plan's description of the resolver leaves out the
      #   cut-outs around thumbs other than the neighbours, and the README lists
      #   that omission.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#146
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#163

  Rule: An input's own range that lies entirely outside the rangegroup's

    @prototype-only @untested
    Scenario: An input whose own range lies entirely outside the rangegroup's range cannot be moved, and the polyfill leaves its attributes alone
      Given a rangegroup with min="0" and max="100"
      And the rangegroup holds one range input with min="200", max="300" and the value 250
      When the polyfill enhances the rangegroup
      Then the input still has min="200", max="300" and the value 250
      When I focus the input
      And I press Arrow Left
      Then the input still has the value 250
      And no input event or change event fires

      # Notes:
      #   Open UI issue 1245 raised this case. The meeting of 17 December 2026
      #   resolved on it "Having a child going beyond the min/max scope of it's
      #   parent is an author error. This should be made clear to authors via
      #   DevTools, to be determined how the "broken thumb" should behave in the
      #   range group when that happens", and the issue closed on 18 December
      #   2026. So this markup is an author error, and what a browser does with
      #   it is still open. Open UI issue 1559 asks that question and uses this
      #   markup as its example. It lists four options: pin the thumb to the
      #   nearest end of the group's track, widen the track to cover the
      #   input's range without changing any attribute, draw the thumb at the
      #   end of the track and disable it, or leave the thumb off the track so
      #   that the error shows. None is resolved.
      #   The explainer covers a thumb whose range lies inside the group's and
      #   one whose range reaches past it, but not one that lies entirely
      #   outside. The prototype finds no legal value and refuses every request:
      #   a key changes nothing and fires no event, a pointer move is ignored,
      #   and its script method throws.
      #   The polyfill follows the prototype, so the tag stays @prototype-only.
      #   The README lists this case as undefined upstream because Open UI has
      #   decided that the markup is an error and has not decided what a browser
      #   does with it. The polyfill logs a console warning for this input, as
      #   the scenario about an input whose min or max lies beyond the
      #   rangegroup's states (decision 15 in the README).
      #   The polyfill never writes a min or max onto an input that has its
      #   own, so the input's min, max and value stay as the author wrote them.
      #   The owner confirmed that on 27 December 2026 (decision 8 in the
      #   README): it is what Chromium does, and it stands until Open UI issue
      #   1559 settles what a browser does with such a thumb.
      # Sources:
      #   Open UI: https://github.com/openui/open-ui/issues/1245
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1245#issuecomment-7818300592
      #   Open UI, the follow-up issue: https://github.com/openui/open-ui/issues/1559
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

  Rule: Values that already break the rangegroup's rules

    @undefined-upstream @untested
    Scenario: When the polyfill enhances a rangegroup whose values are out of order, it leaves them as the author wrote them
      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 900 and 750, in that order
      When the polyfill enhances the rangegroup
      Then the first input has the value 900
      And the second input has the value 750
      And no input event or change event fires

      # Notes:
      #   Markup can list thumbs out of order. Nothing in the explainer, the
      #   issues or the minutes says what a browser does with such values.
      #   Chromium has no code that repairs them: it never rewrites a value to
      #   restore the order or the gap. The plan's rule is that the polyfill
      #   never changes a value on its own, so that what the page submits is
      #   what the page set.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1460

    @prototype-only @untested
    Scenario Outline: When the values are already out of order, a key moves an input to its nearest allowed value, even against the key
      The first input, at 900, is only allowed 0 to 700. The second, at 750, is
      only allowed 950 to 1000.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 900 and 750, in that order
      When I focus the <input> input
      And I press <key>
      Then the key asks for the value <requested>
      And the <input> input has the value <result>
      And one input event and one change event fire

      Examples:
        | input  | key         | requested | result |
        | first  | Arrow Left  | 890       | 700    |
        | first  | Arrow Right | 910       | 700    |
        | first  | Home        | 0         | 0      |
        | first  | End         | 1000      | 700    |
        | first  | Page Up     | 1000      | 700    |
        | first  | Page Down   | 800       | 700    |
        | second | Arrow Left  | 740       | 950    |
        | second | Arrow Right | 760       | 950    |
        | second | Home        | 0         | 950    |
        | second | End         | 1000      | 1000   |
        | second | Page Up     | 850       | 950    |
        | second | Page Down   | 650       | 950    |

      # Notes:
      #   The values here are 900 and 750 with a gap of 50, so the first thumb
      #   may move only between 0 and 700 and the second thumb only between 950
      #   and 1000. Both values lie outside their own range.
      #   Chromium moves the thumb into its range on the first request,
      #   whichever way the key points. Arrow Right on the first thumb asks for
      #   910 and the thumb moves down to 700. Arrow Left on the second thumb
      #   asks for 740 and the thumb moves up to 950. These results follow from
      #   reading the code, and no test in the prototype uses these values.
      #   Nothing in the explainer, the issues or the minutes covers values
      #   that are already out of order.
      #   The plan had a rule of its own: refuse a move whose nearest legal
      #   value lies on the opposite side of the current value from the
      #   request. Six of these twelve keys differed. The owner decided on 27
      #   December 2026 to follow Chromium, because the plan's rule was a third
      #   direction that neither source has (decision 1 in the README). A
      #   pointer drag and a call to setRangeValue follow the same rule.
      # Sources:
      #   Chromium, the range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#580
      #   Chromium, the resolver: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#214
      #   Chromium, the keys: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316

    @prototype-only @untested
    Scenario: An input whose neighbours leave it no allowed value stays where it is, whatever key is pressed
      The second input would have to be at least 500 + 50 = 550 and at most
      540 - 50 = 490, so the rules allow it no value.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds three range inputs with step="10" and the values 500, 520 and 540
      When I focus the second input
      And I press Arrow Right
      Then the second input still has the value 520
      And no input event or change event fires
      And the same holds for Arrow Left, Home, End, Page Up and Page Down on the second input

      # Notes:
      #   If the previous thumb plus the gap lies above the next thumb minus the
      #   gap, the thumb has no legal value, and Chromium refuses every key,
      #   pointer move and script call for it until a neighbour's value changes
      #   and leaves it one. A script can make that change, and so can a key
      #   press or a drag on a neighbour that can still move. Here Home moves
      #   the first input to 0, which gives the second input the range 50 to
      #   490, and Arrow Left then moves it from 520 to 490.
      #   The plan's resolver also returns no value when none is legal, so the
      #   polyfill refuses in the same way. The example is derived from the code
      #   and no test in the prototype checks it.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#621
