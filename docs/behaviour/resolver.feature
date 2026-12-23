Feature: The constraint resolver
  The resolver is the polyfill's arithmetic. It is given a rangegroup's inputs
  and the value that one of them is asked to take, and it answers with the
  nearest value the rules allow, or that the input may not move. It reads
  nothing from the page and changes nothing, so these scenarios call it with
  values. The code that handles keys, the pointer and setRangeValue will call
  it, and constraints.feature describes what a person then sees.

  The inputs are counted in the order they appear in the document. Each
  scenario states its own markup, and the notes under its steps name the
  scenario in constraints.feature that gives the reasons.

  Rule: An input stays the stepbetween distance away from the inputs next to it

    @prototype-only @unit:src/resolver.test.ts
    Scenario: A value past the next input becomes the highest value that keeps the stepbetween distance
      The second input is at 750, so the first may go up to 750 - 50 = 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When the resolver is asked for the value 900 for the first input
      Then the resolver answers 700

      # Notes:
      #   "A thumb stops short of its neighbour and never pushes it" in
      #   constraints.feature gives the reasons.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#619

    @prototype-only @unit:src/resolver.test.ts
    Scenario: With no stepbetween, two inputs may share a value but may not cross
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      When the resolver is asked for the value 500 for the first input
      Then the resolver answers 400

      # Notes:
      #   The answer equals the input's current value, which means the input
      #   stays where it is. That is not a refusal.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#619

    @prototype-only @unit:src/resolver.test.ts
    Scenario: An input between two others stays the stepbetween distance away from both
      The second input may move between 10 + 20 = 30 and 90 - 20 = 70.

      Given a rangegroup with min="0", max="100" and stepbetween="20"
      And the rangegroup holds three range inputs with step="1" and the values 10, 50 and 90
      When the resolver is asked for the value 15 for the second input
      Then the resolver answers 30
      When the resolver is asked for the value 85 for the second input
      Then the resolver answers 70

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#580

    @prototype-only @unit:src/resolver.test.ts
    Scenario Outline: A stepbetween that is not a number, or is negative, counts as 0
      Given a rangegroup with min="0", max="1000" and stepbetween=<attribute>
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      When the resolver is asked for the value 500 for the first input
      Then the resolver answers 400

      Examples:
        | attribute |
        | "-50"     |
        | "abc"     |
        | ""        |

      # Notes:
      #   Read literally, a stepbetween of minus 50 would let the first input
      #   rise to 400 + 50 = 450.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#511

  Rule: An input's range is the overlap of its own range and the rangegroup's

    @explainer-only @unit:src/resolver.test.ts
    Scenario: A value above the rangegroup's max becomes the rangegroup's max, even when the input's own max allows it
      Given a rangegroup with min="0" and max="100"
      And the rangegroup holds one range input with min="0", max="200" and the value 50
      When the resolver is asked for the value 180 for the first input
      Then the resolver answers 100

      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L696
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

    @prototype-only @unit:src/resolver.test.ts
    Scenario: An input whose own range lies outside the rangegroup's range may not move
      Given a rangegroup with min="0" and max="100"
      And the rangegroup holds one range input with min="200", max="300" and the value 250
      When the resolver is asked for the value 250 for the first input
      Then the resolver answers that the input may not move
      And it gives the same answer for the values 0 and 1000

      # Notes:
      #   "An input whose own range lies entirely outside the rangegroup's range
      #   cannot be moved, and the polyfill leaves its attributes alone" in
      #   constraints.feature gives the reasons and the open question.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

    @prototype-only @unit:src/resolver.test.ts
    Scenario: In a rangegroup with no min or max, an input with none of its own has the range 0 to 100
      Given a rangegroup with no min and no max
      And the rangegroup holds one range input with no min, no max and the value 50
      When the resolver is asked for the value 150 for the first input
      Then the resolver answers 100

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#495

    @prototype-only @unit:src/resolver.test.ts
    Scenario: A rangegroup whose max is below its min allows only its min
      Given a rangegroup with min="500" and max="100"
      And the rangegroup holds one range input with no min, no max and the value 500
      When the resolver is asked for the value 900 for the first input
      Then the resolver answers 500
      When the resolver is asked for the value 0 for the first input
      Then the resolver answers 500

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#502

  Rule: Each input keeps its own steps

    @prototype-only @unit:src/resolver.test.ts
    Scenario: The answer is the nearest value on the input's own steps that the rules allow
      The first input's steps are 3, 8, 13 and 18. It may not pass the second
      input at 12, so the highest step it can reach is 8.

      Given a rangegroup with min="0" and max="20"
      And the rangegroup holds a first range input with min="3", step="5" and the value 3
      And the rangegroup holds a second range input with the value 12
      When the resolver is asked for the value 20 for the first input
      Then the resolver answers 8

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#36

    @prototype-only @unit:src/resolver.test.ts
    Scenario: Steps of 0.1 give exact decimal values
      Given a rangegroup with no min and no max
      And the rangegroup holds one range input with min="0", step="0.1" and the value 0
      When the resolver is asked for the value 0.30000000000000004 for the first input
      Then the resolver answers exactly 0.3

      # Notes:
      #   Chromium counts steps in a decimal type. JavaScript numbers are binary,
      #   so the resolver turns every number into a whole count of the smallest
      #   decimal unit in play, and does its arithmetic on those counts.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55

    @prototype-only @unit:src/resolver.test.ts
    Scenario: With step="any" a value inside the range is kept exactly as asked
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="any" and the value 0
      When the resolver is asked for the value 33.337 for the first input
      Then the resolver answers 33.337

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#29

    @prototype-only @unit:src/resolver.test.ts
    Scenario Outline: An attribute that is not a valid number counts as missing
      Given a rangegroup with min=<min> and max="1000"
      And the rangegroup holds one range input with step="10" and the value 500
      When the resolver is asked for the value 3 for the first input
      Then the resolver answers <answer>

      Examples:
        | min    | answer |
        | "10"   | 10     |
        | "1e1"  | 10     |
        | " 10"  | 0      |
        | "+10"  | 0      |
        | "10px" | 0      |
        | "10."  | 0      |

      # Notes:
      #   With no min that it can read, the rangegroup has none, and the input
      #   has its usual min of 0. The resolver accepts what the HTML Standard
      #   calls a valid floating-point number. Chromium reads the rangegroup's
      #   attributes with its strict function for number attributes, which
      #   refuses a leading space or plus sign and any text after the number.
      #   The Standard's own parsing rules are looser and would read every row
      #   here as 10.
      #
      #   Chromium 159, Firefox 159 and WebKit 27.2 give every row here the same
      #   answer for the min of a range input, except that WebKit reads "10." as
      #   10. They also differ on a point with no digit after it and an exponent:
      #   Chromium and WebKit read "5.e1" as 50, and Firefox and the resolver
      #   count it as missing.
      # Sources:
      #   HTML Standard: https://html.spec.whatwg.org/multipage/common-microsyntaxes.html#valid-floating-point-number
      #   HTML Standard, the looser rules: https://html.spec.whatwg.org/multipage/common-microsyntaxes.html#rules-for-parsing-floating-point-number-values
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#495
      #   Chromium, its parser, which is not part of the change: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/core/html/parser/html_parser_idioms.cc#72

  Rule: A value exactly halfway between two allowed values

    @prototype-only @unit:src/resolver.test.ts
    Scenario: A value halfway between two steps goes to the step further from the input's min
      The value 0.25 is halfway between the steps 0.2 and 0.3.

      Given a rangegroup with min="0" and max="1"
      And the rangegroup holds one range input with min="0", step="0.1" and the value 0
      When the resolver is asked for the value 0.25 for the first input
      Then the resolver answers 0.3

      # Notes:
      #   The README's section on the halfway rounding rule states the whole
      #   rule and cites every line.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#55
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#82

    @prototype-only @unit:src/resolver.test.ts
    Scenario: A value halfway between two stretches of allowed values goes to the lower stretch
      The fourth input, at 40, is out of order, and the second input must stay 10
      away from it. That leaves the second input the stretches 10 to 30 and 50 to
      90. The value 40 is 10 from both.

      Given a rangegroup with min="0", max="100" and stepbetween="10"
      And the rangegroup holds four range inputs with step="1" and the values 0, 40, 100 and 40, in that order
      When the resolver is asked for the value 40 for the second input
      Then the resolver answers 30

      # Notes:
      #   Every other input cuts a stretch out of an input's range, not only the
      #   inputs next to it. It shows only when values are already out of order.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#239
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver_test.cc#163

    @prototype-only @unit:src/resolver.test.ts
    Scenario: Between two stretches that are equally near, the stretch that holds the value rounded to the steps wins
      The fourth input, at 45, leaves the second input the stretches 5 to 40 and
      50 to 95. On steps of 10 the value 45 rounds to 50, and 50 starts the upper
      stretch.

      Given a rangegroup with min="0", max="100" and stepbetween="5"
      And the rangegroup holds four range inputs with step="10" and the values 0, 20, 100 and 45, in that order
      When the resolver is asked for the value 45 for the second input
      Then the resolver answers 50

      # Notes:
      #   Derived from Chromium's code. No test in the prototype checks this
      #   branch.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#146

  Rule: Values that already break the rangegroup's rules

    @undefined-upstream @unit:src/resolver.test.ts
    Scenario Outline: The resolver never answers with a value on the opposite side of the input's current value
      The first input, at 900, is only allowed 0 to 700. The second, at 750, is
      only allowed 950 to 1000.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 900 and 750, in that order
      When the resolver is asked for the value <requested> for the <input> input
      Then the resolver answers <answer>

      Examples:
        | input  | requested | answer                      |
        | first  | 890       | 700                         |
        | first  | 910       | that the input may not move |
        | first  | 0         | 0                           |
        | first  | 1000      | that the input may not move |
        | second | 740       | that the input may not move |
        | second | 760       | 950                         |
        | second | 0         | that the input may not move |
        | second | 1000      | 1000                        |

      # Notes:
      #   This is the plan's rule, and Chromium differs: it moves the input to
      #   its nearest allowed value in either direction. The README lists the
      #   disagreement for the owner (decision 1). The plan states the rule for
      #   key presses. The resolver applies it to every request, so a drag and a
      #   call to setRangeValue follow it too unless the owner decides
      #   otherwise.
      #
      #   The rule also refuses two moves that do not look like a move the
      #   opposite way. An input that sits off its steps, at 3 on steps of 10,
      #   may not move to 4, because the nearest step to 4 is 0. An input that
      #   sits nearer than stepbetween to an input other than a neighbour may
      #   not move further in, even when allowed values lie beyond that input.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

    @prototype-only @unit:src/resolver.test.ts
    Scenario: A request for an input's own value moves an input that breaks the rules to its nearest allowed value
      The first input, at 900, is only allowed 0 to 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 900 and 750, in that order
      When the resolver is asked for the value 900 for the first input
      Then the resolver answers 700

      # Notes:
      #   The request is on neither side of the current value, so the plan's
      #   rule does not refuse it. Code that calls the resolver must not ask
      #   for an input's own value unless it means to correct the input,
      #   because the polyfill never changes a value on its own.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247

    @prototype-only @unit:src/resolver.test.ts
    Scenario: An input whose neighbours leave it no allowed value may not move
      The second input would have to be at least 500 + 50 = 550 and at most
      540 - 50 = 490.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds three range inputs with step="10" and the values 500, 520 and 540
      When the resolver is asked for the value 530 for the second input
      Then the resolver answers that the input may not move
      And it gives the same answer for the values 510, 0 and 1000

      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#621

  Rule: The range an input may move in

    @prototype-only @unit:src/resolver.test.ts
    Scenario: The range an input may move in ends the stepbetween distance from each neighbour, on the input's own steps
      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When the resolver is asked for the range the first input may move in
      Then the resolver answers 0 to 700
      When the resolver is asked for the range the second input may move in
      Then the resolver answers 300 to 1000

      # Notes:
      #   This range does not account for the stretches that an input other
      #   than a neighbour cuts out when values are out of order. Asking for a
      #   value does.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#261

  Rule: An answer that a JavaScript number cannot hold

    @polyfill-only @unit:src/resolver.test.ts
    Scenario: The resolver refuses an answer that has more digits than a JavaScript number holds
      The input's steps are 0.01, 0.08, 0.15 and so on. The step nearest to the
      value asked for is 1000000000000000.03, which has 18 digits.

      Given a rangegroup with min="0" and max="2000000000000000"
      And the rangegroup holds one range input with min="0.01", step="0.07" and the value 0.01
      When the resolver is asked for the value 1000000000000000 for the first input
      Then the resolver answers that the input may not move
      When the resolver is asked for the range the first input may move in
      Then the resolver has no answer

      # Notes:
      #   A JavaScript number holds about 15 to 17 digits. As a number,
      #   1000000000000000.03 becomes 1000000000000000, which is not one of the
      #   input's steps, so the resolver refuses the move. The upper end of the
      #   input's range, 1999999999999999.98, has the same problem. Chromium's
      #   decimal type holds 18 digits, so a browser with the element built in
      #   can hold both values. The polyfill does not match that.
      # Sources:
      #   Chromium, kPrecision, which is not part of the change: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/platform/wtf/decimal.cc#49

  Rule: The resolver is arithmetic only

    @polyfill-only @unit:src/resolver.test.ts
    Scenario: The resolver's module imports nothing and never reads the page
      When I read the source of src/resolver.ts without its comments
      Then it has no import
      And it does not mention document or window

      # Notes:
      #   The plan keeps the arithmetic apart from the code that touches the
      #   page, so that it can be tested as a table of cases.
