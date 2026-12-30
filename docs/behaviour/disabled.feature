Feature: Disabled states
  A rangegroup can be disabled as a whole with its disabled attribute, and each
  range input in it can be disabled on its own. The model follows the fieldset
  element.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: A disabled rangegroup disables the form controls in it

    @resolved @untested
    Scenario: The disabled attribute on the rangegroup makes every range input in it unusable
      Given a rangegroup with the disabled attribute, min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      Then both inputs are disabled
      And Tab skips both inputs
      And pressing a key on either input changes nothing
      And pressing the track changes nothing
      And the track and both thumbs are drawn in a disabled style

      # Notes:
      #   The Open UI meeting of 11 December 2025 resolved that a disabled state
      #   on the group makes it completely disabled and that a thumb can also be
      #   disabled on its own. The explainer adds that the disabled group
      #   matches :disabled and that its track and thumbs ignore the pointer.
      #   Leaving the tab order and form submission follows from HTML's rules
      #   for a disabled form control, which the explainer extends to the group.
      #   Chromium does this without writing anything onto the inputs:
      #   input.disabled stays false while the input matches :disabled. The
      #   polyfill cannot make :disabled match without writing, so it sets the
      #   native disabled attribute on each range input while the group is
      #   disabled, remembers what the author wrote, and restores it. So
      #   input.disabled reads true in the polyfill and false in Chromium.
      #   docs/limits.md lists this difference, which follows from how a
      #   polyfill works. Minutes: the meeting's own minutes page does not
      #   exist, so the record is the comment on the issue.
      # Sources:
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L350
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#709
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#204

    @explainer-only @untested
    Scenario: A disabled rangegroup disables every form control inside it, not only its range inputs
      Given a rangegroup with the disabled attribute, min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 800
      And the rangegroup holds a button and a select, outside any legend
      Then both range inputs are disabled
      And the button is disabled
      And the select is disabled
      When a script removes the rangegroup's disabled attribute
      Then the button is enabled
      And the select is enabled

      # Notes:
      #   Since its commit e6d1c1ee of 7 December 2026, the explainer says the
      #   group's disabled attribute disables the form controls among its
      #   descendants: range inputs, other input types, buttons, selects,
      #   textareas and form-associated custom elements. This reaches into a
      #   nested group, and a control inside the group's first legend is exempt,
      #   as the scenario after the next one states.
      #   Chromium's prototype reaches less. The one place where a group makes
      #   an input disabled is HTMLInputElement::IsDisabledFormControl, which
      #   asks the input's nearest group about an input that is a range input.
      #   The change contains no code for other controls. It also leaves alone
      #   the browser's existing walk up the tree, which looks for a disabled
      #   fieldset only, so a disabled outer group does not reach a nested
      #   group. This follows from the code, because no prototype test puts
      #   another control or a nested group inside a disabled group.
      #   The plan chose range inputs only for the first release. The owner
      #   decided on 27 December 2026 that the polyfill follows the explainer,
      #   because Open UI comes first where it states a rule (decision 10 in the
      #   README). The polyfill sets the native disabled attribute on each such
      #   control while the group is disabled, remembers what the author wrote
      #   and restores it, as it does for a range input. So the disabled
      #   property reads true in the polyfill on a button, an input, a select
      #   and a textarea, which docs/limits.md lists. A form-associated custom
      #   element gets the attribute too. It has a disabled property only when
      #   its author defined one, so the reference states nothing about that
      #   property.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L370
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#709
      #   Chromium, the existing walk: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/core/html/forms/listed_element.cc#750
      #   HTML Standard, when a form control is disabled: https://html.spec.whatwg.org/multipage/form-control-infrastructure.html#enabling-and-disabling-form-controls:-the-disabled-attribute

    @explainer-only @untested
    Scenario: An input that was disabled on its own is still disabled after the rangegroup is disabled and enabled again
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with the disabled attribute, step="10" and the value 200
      And the rangegroup holds a second range input with step="10" and the value 800
      When a script sets the rangegroup's disabled attribute
      And the script removes the rangegroup's disabled attribute
      Then the first input is still disabled
      And the second input is enabled
      When a script sets the rangegroup's disabled attribute
      And the script removes the disabled attribute from the first input
      Then the first input is still disabled
      When a script removes the rangegroup's disabled attribute
      Then the first input is enabled

      # Notes:
      #   The explainer says a control's own disabled attribute stays in effect
      #   beside the group's, as with a fieldset. So an input that was disabled
      #   on its own before the group was disabled is still disabled when the
      #   group is enabled again, and Chromium's test asserts this. The polyfill
      #   adds one rule: when a script removes disabled from one input while the
      #   group is disabled, that input stays disabled until the group is
      #   enabled, and is enabled afterwards.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L370
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1435

    @explainer-only @untested
    Scenario: A range input inside the rangegroup's first legend stays enabled when the rangegroup is disabled
      Given a rangegroup with the disabled attribute, min="0" and max="1000"
      And the rangegroup holds a legend that contains a range input with step="10" and the value 200
      And the rangegroup holds, outside the legend, a range input with step="10" and the value 800
      Then the input in the legend is enabled
      And the input outside the legend is disabled

      # Notes:
      #   The Open UI meeting of 19 November 2026 resolved that a legend's
      #   descendants should not be interactive elements, and the explainer's
      #   content model now says so, which means this case is for markup that is
      #   not conforming. For that markup the explainer proposes a recovery rule
      #   that follows the fieldset: a form control inside the first legend that
      #   is a direct child of the group does not receive the group's
      #   disabledness, and a range input there still takes part in the group. A
      #   later legend, or a legend inside a wrapper, gives no exemption.
      #   Chromium keeps such an input usable and its test drags it while the
      #   group is disabled.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L392
      #   Minutes: https://www.w3.org/2026/11/19-openui-minutes.html
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1541#issuecomment-7019655303
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#735
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1525

    @prototype-only @untested
    Scenario: Disabling the rangegroup or the dragged input during a drag ends the drag without a change event
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for change events on the first input
      When I press the track 40% of the way from its left end
      And I drag to 50% of the way from its left end
      And a script sets the rangegroup's disabled attribute
      And I release the pointer
      Then the first input has the value 500
      And no change event has fired

      # Notes:
      #   Chromium ends a gesture as cancelled when the group's disabled state
      #   or the dragged input's disabled state changes. The moves already made
      #   keep their values, and no change event follows.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#377

  Rule: A disabled thumb is locked, and the others stay usable

    @explainer-only @untested
    Scenario: A disabled input is not a tab stop and cannot be moved
      A press on a disabled thumb counts as a press on the track at that point.
      The second input is the only enabled one, so it moves to 200, the value
      under the pointer, which is also the value of the disabled input.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with the disabled attribute, step="10" and the value 200
      And the rangegroup holds a second range input with step="10" and the value 800
      When I press Tab from the element before the rangegroup
      Then focus skips the first input and stops on the second input
      When I press the centre of the first thumb
      Then the first input still has the value 200
      And focus has not moved to the first input
      And the second input has the value 200

      # Notes:
      #   The Open UI meeting of 11 December 2025 resolved that a thumb can be
      #   disabled on its own, and the resolution says no more about it. The
      #   explainer states the behaviour asserted here: a thumb with the
      #   disabled attribute stays at its value, cannot be tabbed to and cannot
      #   be changed by pointer or keyboard, while the other thumbs keep
      #   working. Chromium draws a disabled thumb with pointer events off, so a
      #   press on it falls through to the track and becomes a track press at
      #   that point. With the first thumb disabled at 200 and a gap of 0, that
      #   track press moves the second thumb to 200. This follows from the code
      #   and no test covers the press.
      # Sources:
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L374
      #   Chromium, the pointer-events rule: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1307
      #   Chromium, its test of focus: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#229
      #   Chromium, its test of movement: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#82

    @explainer-only @untested
    Scenario: A press on the track moves the nearest enabled thumb, even when a disabled thumb is nearer
      The press asks for the value 100. The disabled first input, at 200, is
      nearer, but only the second input is enabled, so it moves. It stops at
      200 because it may not pass the first input.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with the disabled attribute, step="10" and the value 200
      And the rangegroup holds a second range input with step="10" and the value 800
      When I press the track 10% of the way from its left end
      And I release the pointer
      Then the second input has the value 200
      And the first input still has the value 200

      # Notes:
      #   The explainer says disabled thumbs are left out of the nearest-thumb
      #   calculation and that when only one thumb is interactive a press moves
      #   that thumb. So a track press skips a disabled thumb, and a single
      #   enabled thumb takes every press. The disabled thumb still counts as a
      #   neighbour, so the second thumb stops at the disabled thumb's value
      #   when the gap is 0. The example is derived from the code, and the
      #   prototype's tests that look near it disable the whole group instead.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L711
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#838

    @prototype-only @untested
    Scenario: A disabled input still limits how far its neighbour can move
      Home on the second input asks for 0 and stops at 200 + 50 = 250.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds a first range input with the disabled attribute, step="10" and the value 200
      And the rangegroup holds a second range input with step="10" and the value 800
      When I focus the second input
      And I press Home
      Then the second input has the value 250

      # Notes:
      #   Chromium reads every input's value when it works out a thumb's range,
      #   without asking whether the input is disabled, so a disabled thumb acts
      #   as a fixed neighbour. The plan states the same rule, and adds that a
      #   disabled thumb is never moved.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#605

    @prototype-only @untested
    Scenario: Disabling the focused input removes its focus, and focus does not move to another input in the rangegroup
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds three range inputs with step="10" and the values 100, 500 and 900
      And the second input has focus
      When a script sets the disabled attribute on the second input
      Then no input in the rangegroup has focus

      # Notes:
      #   The browser blurs an input that becomes disabled, which is its
      #   existing behaviour for a form control and which the change does not
      #   alter, and Chromium picks no other thumb. The same happens in the
      #   polyfill once it sets the attribute. Chromium also cancels any gesture
      #   on that input when the attribute changes.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#2109
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-focus.tentative.html#105

  Rule: A rangegroup whose range inputs are all disabled is disabled itself

    @resolved @untested
    Scenario: When every range input is disabled the rangegroup behaves as disabled, and its own disabled attribute stays absent
      The state attribute is the attribute that the polyfill sets on a rangegroup
      whose range inputs are all disabled, so that a stylesheet can match it.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds a first range input with the disabled attribute, step="10" and the value 200
      And the rangegroup holds a second range input with step="10" and the value 800
      And the rangegroup holds a button
      When a script sets the disabled attribute on the second input
      Then the polyfill sets its state attribute on the rangegroup
      And the rangegroup still has no disabled attribute
      And the track is drawn in its disabled style
      And Tab skips both range inputs
      And the button is still enabled

      # Notes:
      #   The Open UI meeting of 11 December 2025 resolved that when all thumbs
      #   are disabled the group should behave like a fully disabled group. The
      #   explainer's current text, changed by Open UI pull request 1552 and
      #   merged on 1 December 2026, adds the details: the group counts as
      #   disabled only when it has at least one participating range input and
      #   all of them are disabled, whether on their own or through inherited
      #   disabledness. It then matches :disabled, its track uses disabled
      #   styling, its disabled attribute does not change, and disabledness does
      #   not spread to other descendants. Open UI pull request 1553, merged on
      #   7 December 2026, adds that a control that is not a range input does
      #   not count towards the rule. Chromium matches this text. The polyfill
      #   cannot make :disabled match an element that the browser does not
      #   define, so rangegroup:disabled does not match, and the polyfill sets a
      #   state attribute on the group instead. The plan does not say how the
      #   polyfill finds out that an input is disabled by an ancestor such as a
      #   fieldset, so the issue that builds this decides.
      # Sources:
      #   Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L398
      #   Pull requests: https://github.com/openui/open-ui/pull/1552
      #     https://github.com/openui/open-ui/pull/1553
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#684
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2460

    @explainer-only @untested
    Scenario: A rangegroup with no range inputs is not disabled
      The state attribute is the attribute that the polyfill sets on a rangegroup
      whose range inputs are all disabled, so that a stylesheet can match it.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds no range input
      Then the polyfill does not set its state attribute on the rangegroup
      And the track is not drawn in its disabled style

      # Notes:
      #   The explainer says an empty group is not automatically disabled, since
      #   a group with nothing in it has nothing to disable. It also says the
      #   empty group is not hidden and not exposed as disabled to assistive
      #   technology. Chromium returns false for an empty group.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L398
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#686
