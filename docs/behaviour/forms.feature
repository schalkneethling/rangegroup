Feature: Forms
  A rangegroup follows the model of the fieldset element for forms. The range
  inputs inside it submit their own values, and the group submits nothing. A
  form reset sets the inputs back to their defaults. Unless a scenario says
  otherwise, a "group of 0 to 1000" means a rangegroup with min="0" max="1000",
  each input in it has step="10" and no min or max of its own, and "gap" means
  the value of the group's stepbetween attribute. "Form owner" is the form
  element that an input belongs to, and "entry list" is the list of name and
  value pairs a form sends when it is submitted.

  Rule: Only the range inputs submit

    @explainer-only @untested
    Scenario: A form submits one name and value for each input and nothing for the group
      The explainer says the group is a form-associated element but is not
      submittable, as with a fieldset, so each input submits under its own name and
      the group's name adds no entry. Chromium lists the group in form.elements,
      does not submit it, and lets each input submit with its own form owner. The
      polyfill adds nothing, because the browser already submits its inputs, and
      so it adds no combined entry for the whole group either. The explainer
      keeps such an entry out of version 1, since it would make the payload
      depend on whether the browser has the element.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L236
        Explainer, the example: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L252
        Explainer, the combined entry: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L966
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#112
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#83

      Given a form holds a group named "price-range" from 0 to 1000 with inputs named "price-min" at 100 and "price-max" at 750
      When the form is submitted
      Then the entry list is "price-min=100" and "price-max=750"
      And the entry list has no entry named "price-range"
      And the entry list has exactly two entries

    @explainer-only @untested
    Scenario: A disabled input and every input in a disabled group are left out of the submission
      The explainer says disabled thumbs, and all thumbs when the group is
      disabled, are excluded from submission. The polyfill sets the browser's own
      disabled attribute on each input while the group is disabled, so the browser
      leaves them out. After the group is enabled again, an input the author had
      disabled stays left out.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L239

      Given a form holds a group of 0 to 1000 with the disabled attribute and inputs named "price-min" at 200 and "price-max" at 800
      When the form is submitted
      Then the entry list is empty
      When a script removes the group's disabled attribute and the form is submitted
      Then the entry list is "price-min=200" and "price-max=800"

    @explainer-only @untested
    Scenario: The polyfill's group is not listed in form.elements, and a selector finds it by its name
      The explainer says the name on the group identifies it in form.elements and
      in document.getElementsByName, and Chromium lists the group in form.elements,
      so form.elements["price-range"] is the group there.
      The browser builds form.elements itself, and a script cannot add the
      polyfill's group to it, since the element stays an HTMLUnknownElement. The
      polyfill therefore does not provide the group in form.elements and does not
      provide group.form either. Scripts look the group up with a selector, such as
      the attribute selector for name, or with the polyfill's exported functions.
      docs/limits.md lists this limit. The scenario does not cover
      document.getElementsByName.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L238
        Chromium, the listing: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#112
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#83

      Given a form holds a group named "price-range" from 0 to 1000 with two inputs
      Then form.elements has no entry named "price-range"
      And group.form is undefined
      And a selector for the name attribute finds the group

    @prototype-only @untested
    Scenario: A group whose values break the order or the gap is not a validation error
      Chromium gives the group no validation: its willValidate is false, and its
      code sets no validity state on the group or on its inputs when their order or
      their gap is wrong. So a form with the values 900 and 750 and a gap of 50
      submits both values as they stand. The polyfill adds no validation either,
      so that what the page submits is what the page set.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.h#114

      Given a form holds a group of 0 to 1000 with a gap of 50 and inputs named "a" at 900 and "b" at 750
      When the form is submitted
      Then the form is not blocked by validation
      And the entry list is "a=900" and "b=750"

  Rule: A form reset sets the thumbs back and fires nothing

    @prototype-only @untested
    Scenario: A reset sets each input to its default value and the next key is held to the reset values
      After form.reset(), each input holds the value its value attribute gives, and
      a listener on the group hears no input or change event, which Chromium's test
      asserts. The polyfill refreshes the groups in that form once the reset has
      finished, so that its next correction uses the reset values. It does not write
      a value itself. In this example the first input is at 250, a script moves it
      to 600, and the reset puts it back. End then asks for 1000 and the gap of 50
      holds it at 700, as it did before the reset. The plan's criterion is the
      same, and the numbers here are derived from it.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1313

      Given a form holds a group of 0 to 1000 with a gap of 50 and inputs at 250 and 750 set by their value attributes
      And I listen for input and change events on the group
      When a script sets the first input's value to "600" and then resets the form
      Then the first input reads 250 and the second input reads 750
      And the listener has not run
      When I focus the first input and press End
      Then the first input reads 700

    @undefined-upstream @untested
    Scenario: A reset to defaults that already break the group's rules leaves them as the markup wrote them
      Nothing says what a reset does when the default values break the group's
      order or its gap. Chromium resets through its existing code for a range
      input and repairs nothing. The
      plan's rule is that the polyfill never changes a value on its own, not after
      a reset either. The example is derived from the plan's rule and from the code.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150

      Given a form holds a group of 0 to 1000 with a gap of 50 and inputs at 900 and 750 set by their value attributes
      When a script sets the first input's value to "300" and then resets the form
      Then the first input reads 900 and the second input reads 750

  Rule: Values a browser restores are left as they are

    @undefined-upstream @untested
    Scenario: After a reload or a back navigation the polyfill keeps the values the browser restored
      A browser restores the values of form controls on reload and on back
      navigation, and fires no event when it does. The plan's rule is that the
      polyfill never changes a value on its own, so what the browser restored is
      what the page now holds, and the polyfill refreshes each group when the page
      is shown again, on pageshow, so that its next correction uses those values.
      Chromium's change has no code for saving or restoring the group's state,
      and its files do not show what the inputs end up holding. Issue 5 of this
      project is a spike, which is a short investigation that answers a question
      before anything is built, and it records what each browser does. Until
      that record exists this scenario states only the polyfill's rule, and the
      browsers' own behaviour is unverified.
      Sources:
        This project's issue 5: https://github.com/schalkneethling/rangegroup/issues/5

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 250 and 750
      And I have moved the first input to 500
      When I reload the page and the browser restores 500 into the first input
      Then the first input still reads 500
      And a spy on the first input's value setter has recorded no call from the polyfill
      When I focus the first input and press Arrow Right
      Then the first input reads 510
