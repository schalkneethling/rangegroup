Feature: Naming and semantics
  A rangegroup is exposed to assistive technology as a labelled group of
  sliders. Each slider is the real range input, with the name its own label
  gives it, and the rangegroup is never a slider itself. "Assistive technology"
  means a screen reader or a similar tool. It reads the browser's accessibility
  tree, which is the tree of roles and names that the browser builds from the
  page, and which a browser's developer tools can show.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: The rangegroup is a named group and never a slider

    @explainer-only @untested
    Scenario: The rangegroup is exposed as a group named by its first legend
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a legend with the text "Price range", then a legend with the text "Ignored"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      Then the accessibility tree has a group named "Price range"
      And the group's name does not include "Ignored"
      And the polyfill has written role="group" and aria-labelledby onto the rangegroup

      # Notes:
      #   The explainer says the group is exposed as a group with its accessible
      #   name taken from its first legend child or from aria-labelledby, and
      #   that only the first legend names it, as with a fieldset. Chromium
      #   exposes the role group and takes the name from the first legend child.
      #   The polyfill sets role="group" unless the author set a role. It sets
      #   aria-labelledby to point at the first legend child, and gives that
      #   legend a generated id only when the legend has none, unless the author
      #   set aria-label or aria-labelledby. The explainer adds that a legend
      #   directly inside a rangegroup is invalid markup until the HTML standard
      #   allows it, and that a browser without the element does not associate
      #   it with anything. The polyfill names the group from that legend
      #   anyway, because the native element will. A validator still reports the
      #   rangegroup tag itself, so the polyfill cannot make a page validate.
      #   This project's own examples wrap the group in a fieldset with a
      #   legend, which is valid today.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L227
      #   Explainer, the first legend: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L268
      #   Explainer, the invalid markup: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L270
      #   Chromium, the role: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_node_object.cc#2900
      #   Chromium, the name: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_node_object.cc#7854
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_object_test.cc#441

    @undefined-upstream @untested
    Scenario: The polyfill gives no name to a rangegroup that has no legend of its own, even inside a named fieldset
      Given a fieldset holds a legend with the text "Price range"
      And the fieldset holds a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      And the rangegroup has no legend child
      Then the polyfill does not write aria-labelledby onto the rangegroup

      # Notes:
      #   The explainer says the fieldset pattern names the group through
      #   aria-labelledby, which the author writes. No source says what a
      #   browser without the element exposes for the unnamed inner group. The
      #   plan's choice is that the polyfill adds no name in this case, so the
      #   group gets no second name. Issue 12 of this project, which adds group
      #   semantics, tests whether VoiceOver, NVDA and Orca announce a group
      #   twice, and if one does, it decides whether an unnamed group directly
      #   inside a fieldset gets no role. Whether a screen reader then announces
      #   two groups is not known yet, and this scenario will record the
      #   decision once it exists. Until then it states only what the polyfill
      #   writes.
      # Sources:
      #   This project's issue 12: https://github.com/schalkneethling/rangegroup/issues/12

    @explainer-only @untested
    Scenario: The polyfill never replaces an aria-label or aria-labelledby that the author wrote on the rangegroup
      Given a rangegroup with aria-label="Budget", min="0" and max="1000"
      And the rangegroup holds a legend with the text "Price range"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      Then the accessibility tree has a group named "Budget"
      And the rangegroup has no aria-labelledby attribute

      # Notes:
      #   The explainer lists aria-labelledby next to the legend as a way to
      #   name the group. The polyfill writes its own aria-labelledby only when
      #   the author set neither aria-label nor aria-labelledby, and it never
      #   removes what the author wrote.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L227

    @explainer-only @untested
    Scenario: The rangegroup is not a slider and has no value of its own
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      Then the accessibility tree has a group that holds two sliders
      And the rangegroup does not have the slider role
      And the rangegroup has no aria-valuenow, aria-valuemin or aria-valuemax attribute

      # Notes:
      #   The explainer says the group has no slider role and carries no
      #   aria-valuenow, aria-valuemin or aria-valuemax, because those belong to
      #   the input inside it. The group's name attribute is not an accessible
      #   name either. Chromium hides its own track, thumbs and ticks from
      #   assistive technology with aria-hidden. In the polyfill each input is
      #   its own thumb, so the inputs stay the only sliders in the tree.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L228
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1272

    @explainer-only @untested
    Scenario: A rangegroup with no inputs stays in the accessibility tree
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a legend with the text "Price range" and no input
      Then the accessibility tree has a group named "Price range"

      # Notes:
      #   The explainer says a group without inputs is still exposed as a group,
      #   like a fieldset with no controls, so that a group that a script fills
      #   later does not flicker in and out of assistive technology. The
      #   explainer also warns that the name attribute does not name the group
      #   for assistive technology, so an empty group that carries only a name
      #   attribute is usually not announced, and a group that matters before it
      #   has thumbs needs a legend.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L227
      #   Explainer, the name attribute: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L230

  Rule: Each thumb is named by its own label

    @explainer-only @untested
    Scenario: A label names its input, and a click on the label focuses the input
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a label with the text "Minimum" that wraps a range input with step="10" and the value 200
      Then the accessibility tree has a slider named "Minimum"
      When I click the label's text
      Then the input has focus

      # Notes:
      #   The explainer says each input should have its own accessible name,
      #   that a wrapping label is the recommended way, and that clicking a
      #   label focuses the input it belongs to. Open UI discussed on 8 October
      #   2026 whether a label or an aria attribute is the better way to name a
      #   thumb (issue 1521), leaned towards the label, and left the question
      #   open without a resolution. The polyfill touches no label. It names no
      #   thumb itself and never hides an input from assistive technology.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L272
      #   Explainer, the click: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L317
      #   Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1521
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_object_test.cc#86

    @explainer-only @untested
    Scenario: A click on the legend focuses nothing
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a legend with the text "Price range"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      When I click the legend's text
      Then no input in the rangegroup has focus

      # Notes:
      #   The explainer says a legend gives the group a name but has no default
      #   click-to-focus behaviour, even in a group with one thumb, as with a
      #   fieldset.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L318

    @undefined-upstream @untested
    Scenario: The polyfill adds nothing to the rangegroup that makes a screen reader read its min, max or stepbetween
      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds a legend with the text "Price range"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And the rangegroup has no aria-describedby attribute
      Then the polyfill has not written aria-describedby, aria-valuemin, aria-valuemax or a description onto the rangegroup
      And the rangegroup's accessible description is empty

      # Notes:
      #   The Open UI meeting of 11 December 2025 resolved to "look for a way to
      #   make the rangegroup pronounce" its min, max and stepbetween when focus
      #   enters the group, and then to have each thumb pronounce its own range
      #   and value. That resolution asks for a search and does not fix a
      #   behaviour. The explainer states the behaviour as something that should
      #   happen, and the plan's polyfill does not do it, because a script
      #   cannot make a screen reader read attributes of a group on entry. The
      #   polyfill adds a group role and a name and leaves the group's min, max
      #   and stepbetween off the group's description, so an author who wants
      #   them read adds aria-describedby. docs/limits.md lists the difference
      #   from the explainer. The expected result follows none of the sources,
      #   so the scenario is tagged @undefined-upstream and not @explainer-only.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L340
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1339#issuecomment-3643442599

  Rule: A thumb reports the range it can move in

    @prototype-only @untested
    Scenario: Each input reports the range its thumb can move in right now to assistive technology
      The first input may go no higher than 75 - 10 = 65, and the second input
      may go no lower than 25 + 10 = 35.

      Given a rangegroup with min="0", max="100" and stepbetween="10"
      And the rangegroup holds two range inputs with step="5" and the values 25 and 75
      Then the first input reports a minimum of 0 and a maximum of 65 to assistive technology
      And the second input reports a minimum of 35 and a maximum of 100 to assistive technology

      # Notes:
      #   Chromium reports the range the thumb can move in right now, which
      #   includes the neighbours and the gap: 0 to 65 and 35 to 100 for this
      #   markup. It falls back to the input's own min and max when the value
      #   lies outside the interval that it works out, so a group whose values
      #   break the gap reports each input's own range.
      #   The explainer says each thumb announces its effective minimum and
      #   maximum, which is the overlap of the input's min and max with the
      #   group's. It lists as an open question whether the neighbours and the
      #   gap should narrow what a thumb reports, so it does not settle this,
      #   and the prototype's answer gives the tag @prototype-only.
      #   The owner leans towards Chromium's answer, on the grounds that its
      #   engineers know best what is practical here (decision 4 in the README,
      #   27 December 2026). It is a lean and not a firm decision, because the
      #   polyfill cannot do this the way a browser does. A browser reports a
      #   computed range and leaves the attributes alone. A script has two ways.
      #   It can rewrite min and max on every move, which changes what the page
      #   reads and what the browser clamps. Or it can set aria-valuemin and
      #   aria-valuemax, and nobody has yet tested whether screen readers use
      #   those on a native range input. The spike in issue 5 of this project
      #   tests it. If neither way works, each input reports the min and max it
      #   has, which is the group's range for an input that leaves them out and
      #   the input's own range otherwise, and docs/limits.md says so.
      # Sources:
      #   Chromium, the report of the current range: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_node_object.cc#4849
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_object_test.cc#509
      #   Chromium, the fallback and its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_object_test.cc#540
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L340
      #   Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L959
      #   This project's issue 5: https://github.com/schalkneethling/rangegroup/issues/5

  Rule: Each thumb stays a native slider

    @polyfill-only @untested
    Scenario: The polyfill never sets tabindex on an input
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a label with the text "Minimum" that wraps a range input with step="10" and the value 200
      Then the input has no tabindex attribute written by the polyfill

      # Notes:
      #   The plan requires that the polyfill never sets tabindex on an input,
      #   so that the browser's own tab order and focus rules apply, as they do
      #   for the native element. The scenario above about a label already
      #   covers the input keeping its slider role and name.
