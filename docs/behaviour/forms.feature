Feature: Forms
  A rangegroup follows the model of the fieldset element for forms. The range
  inputs inside it submit their own values, and the rangegroup submits nothing.
  A form reset sets the inputs back to their defaults. In the steps, "the
  submitted data" is the list of name and value pairs that the form sends.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: Only the range inputs submit

    @explainer-only @untested
    Scenario: A form submits one name and value for each input and nothing for the rangegroup
      Given a form holds a rangegroup with name="price-range", min="0" and max="1000"
      And the rangegroup holds a range input with name="price-min", step="10" and the value 100
      And the rangegroup holds a range input with name="price-max", step="10" and the value 750
      When I submit the form
      Then the submitted data is price-min=100 and price-max=750
      And the submitted data has no entry named "price-range"
      And the submitted data has exactly two entries

      # Notes:
      #   The explainer says the group is a form-associated element but is not
      #   submittable, as with a fieldset, so each input submits under its own
      #   name and the group's name adds no entry. Chromium lists the group in
      #   form.elements, does not submit it, and lets each input submit with its
      #   own form owner, which is the form element that the input belongs to.
      #   The polyfill adds nothing, because the browser already submits its
      #   inputs, and so it adds no combined entry for the whole group either.
      #   The explainer keeps such an entry out of version 1, since it would
      #   make the payload depend on whether the browser has the element.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L236
      #   Explainer, the example: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L252
      #   Explainer, the combined entry: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L966
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#112
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#83

    @explainer-only @untested
    Scenario: A disabled input, and every input in a disabled rangegroup, is left out of the submitted data
      Given a form holds a rangegroup with the disabled attribute, min="0" and max="1000"
      And the rangegroup holds a range input with name="price-min", step="10" and the value 200
      And the rangegroup holds a range input with name="price-max", step="10" and the value 800
      When I submit the form
      Then the submitted data is empty
      When a script removes the rangegroup's disabled attribute
      And I submit the form again
      Then the submitted data is price-min=200 and price-max=800

      # Notes:
      #   The explainer says disabled thumbs, and all thumbs when the group is
      #   disabled, are excluded from submission. The polyfill sets the
      #   browser's own disabled attribute on each input while the group is
      #   disabled, so the browser leaves them out. After the group is enabled
      #   again, an input the author had disabled stays left out.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L239

    @undefined-upstream @untested
    Scenario: The polyfill's rangegroup is not listed in form.elements, and a selector finds it by its name
      Given a form holds a rangegroup with name="price-range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10"
      Then form.elements has no entry named "price-range"
      And the rangegroup's form property is undefined
      And a selector for the name attribute finds the rangegroup

      # Notes:
      #   The explainer says the name on the group identifies it in
      #   form.elements and in document.getElementsByName, and Chromium lists
      #   the group in form.elements, so form.elements["price-range"] is the
      #   group there. The browser builds form.elements itself, and a script
      #   cannot add the polyfill's group to it, since the element stays an
      #   HTMLUnknownElement. The polyfill therefore does not provide the group
      #   in form.elements and does not provide group.form either. Scripts look
      #   the group up with a selector, such as the attribute selector for name,
      #   or with the polyfill's exported functions. docs/limits.md lists this
      #   limit. The expected result follows none of the sources, so the
      #   scenario is tagged @undefined-upstream and not @explainer-only. The
      #   scenario does not cover document.getElementsByName.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L238
      #   Chromium, the listing: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#112
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#83

    @prototype-only @untested
    Scenario: Values that are out of order or closer together than stepbetween do not block the form's submission
      The values here are out of order: the first input, at 900, is above the
      second input, at 750.

      Given a form holds a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds a range input with name="a", step="10" and the value 900
      And the rangegroup holds a range input with name="b", step="10" and the value 750
      When I submit the form
      Then validation does not block the submission
      And the submitted data is a=900 and b=750

      # Notes:
      #   Chromium gives the group no validation: its willValidate is false, and
      #   its code sets no validity state on the group or on its inputs when
      #   their order or the distance between them is wrong. So a form with the
      #   values 900 and 750 and a stepbetween of 50 submits both values as they
      #   stand. The polyfill adds no validation either, so that what the page
      #   submits is what the page set.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#114

  Rule: A form reset sets the thumbs back and fires nothing

    @prototype-only @untested
    Scenario: A form reset puts each input back to its value attribute, fires no event, and the next key obeys the rules from there
      After the reset, End on the first input asks for 1000 and stops at
      750 - 50 = 700, as it would have before the script moved the input.

      Given a form holds a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10", the first with value="250" and the second with value="750"
      And I listen for input events and change events on the rangegroup
      When a script sets the first input's value property to "600"
      And the script resets the form
      Then the first input has the value 250
      And the second input has the value 750
      And no event has reached my listeners
      When I focus the first input
      And I press End
      Then the first input has the value 700

      # Notes:
      #   After form.reset(), each input holds the value its value attribute
      #   gives, and a listener on the group hears no input or change event,
      #   which Chromium's test asserts. The polyfill refreshes the groups in
      #   that form once the reset has finished, so that its next correction
      #   uses the reset values. It does not write a value itself. In this
      #   example the first input is at 250, a script moves it to 600, and the
      #   reset puts it back. End then asks for 1000 and the stepbetween of 50
      #   holds it at 700, as it did before the reset. The plan's criterion is
      #   the same, and the numbers here are derived from it.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1313

    @undefined-upstream @untested
    Scenario: A form reset to value attributes that break the rangegroup's rules leaves those values as the markup wrote them
      The value attributes here are out of order: 900 comes before 750.

      Given a form holds a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10", the first with value="900" and the second with value="750"
      When a script sets the first input's value property to "300"
      And the script resets the form
      Then the first input has the value 900
      And the second input has the value 750

      # Notes:
      #   Nothing says what a reset does when the default values break the
      #   group's order or the distance that stepbetween asks for. Chromium
      #   resets through its existing code for a range input and repairs
      #   nothing. The plan's rule is that the polyfill never changes a value on
      #   its own, not after a reset either. The example is derived from the
      #   plan's rule and from the code.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150

  Rule: Values a browser restores are left as they are

    @undefined-upstream @untested
    Scenario: After a reload or a back navigation the polyfill keeps the values the browser restored
      A spy is a wrapper that a test puts around a function to record each call.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I have moved the first input to the value 500
      When I reload the page
      And the browser restores the value 500 into the first input
      Then the first input still has the value 500
      And a spy on the first input's value setter has recorded no call from the polyfill
      When I focus the first input
      And I press Arrow Right
      Then the first input has the value 510

      # Notes:
      #   A browser restores the values of form controls on reload and on back
      #   navigation, and fires no event when it does. The plan's rule is that
      #   the polyfill never changes a value on its own, so what the browser
      #   restored is what the page now holds, and the polyfill refreshes each
      #   group when the page is shown again, on pageshow, so that its next
      #   correction uses those values. Chromium's change has no code for saving
      #   or restoring the group's state, and its files do not show what the
      #   inputs end up holding. Issue 5 of this project is a spike, which is a
      #   short investigation that answers a question before anything is built,
      #   and it records what each browser does. Until that record exists this
      #   scenario states only the polyfill's rule, and the browsers' own
      #   behaviour is unverified.
      # Sources:
      #   This project's issue 5: https://github.com/schalkneethling/rangegroup/issues/5
