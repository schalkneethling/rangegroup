Feature: Disabled states
  A rangegroup can be disabled as a whole with its disabled attribute, and each
  range input in it can be disabled on its own. The model follows the fieldset
  element. Unless a scenario says otherwise, a "group of 0 to 1000" means a
  rangegroup with min="0" max="1000", each input in it has step="10" and no min
  or max of its own, and "gap" means the value of the group's stepbetween
  attribute.

  Rule: A disabled group disables the range inputs in it

    @resolved @untested
    Scenario: The disabled attribute on the group makes every range input in it unusable
      The Open UI telecon of 11 December 2025 resolved that a disabled state on
      the group makes it completely disabled and that a thumb can also be
      disabled on its own. The explainer adds that the disabled group matches
      :disabled and that its track and thumbs ignore the pointer. Leaving the tab
      order and form submission follows from HTML's rules for a disabled form
      control, which the explainer extends to the group. Chromium does this without
      writing anything onto the inputs: input.disabled stays false while the
      input matches :disabled. The polyfill cannot make :disabled match without
      writing, so it sets the native disabled attribute on each range input
      while the group is disabled, remembers what the author wrote, and restores
      it. So input.disabled reads true in the polyfill and false in Chromium.
      docs/limits.md lists this difference, which follows from how a polyfill
      works. Minutes: the telecon's own minutes page does not exist, so the
      record is the comment on the issue.
      Sources:
        Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L350
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#709
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#204

      Given a group of 0 to 1000 with the disabled attribute holds inputs at 200 and 800
      Then both inputs are disabled
      And Tab skips both inputs
      And pressing a key on either input changes nothing
      And pressing the track changes nothing
      And the track and both thumbs are drawn in a disabled style

    @prototype-only @untested
    Scenario: The group disables range inputs only, and not other controls inside it
      Since its commit e6d1c1ee of 7 December 2026, the explainer says the
      group's disabled attribute disables every form control inside the group,
      such as a button or a select, and that this reaches into a nested group.
      Chromium's prototype reaches less. The one place where a group makes an
      input disabled is HTMLInputElement::IsDisabledFormControl, which asks the
      input's nearest group about an input that is a range input. The change
      contains no code for other controls. It also leaves alone the browser's
      existing walk up the tree, which looks for a disabled fieldset only, so a
      disabled outer group does not reach a nested group. This follows from the
      code, because no prototype test puts another control or a nested group
      inside a disabled group. The plan chose range inputs only for the first
      release, so this scenario follows the prototype and the plan and departs
      from the explainer. The README lists the difference for the owner to
      decide, and docs/limits.md lists the limit.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L370
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#709
        Chromium, the existing walk: https://chromium.googlesource.com/chromium/src/+/7c43f4a1794d8356db0b34c44511235a10fb7b8e/third_party/blink/renderer/core/html/forms/listed_element.cc#750

      Given a group of 0 to 1000 with the disabled attribute holds inputs at 200 and 800 and a button
      Then both range inputs are disabled
      And the button is not disabled by the group

    @explainer-only @untested
    Scenario: A thumb that was disabled before the group keeps that state when the group is enabled again
      The explainer says a control's own disabled attribute stays in effect
      beside the group's, as with a fieldset. So an input that was disabled on
      its own before the group was disabled is still disabled when the group is
      enabled again, and Chromium's test asserts this. The polyfill adds one
      rule: when a script removes disabled from one input while the group is
      disabled, that input stays disabled until the group is enabled, and is
      enabled afterwards.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L370
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1435

      Given a group of 0 to 1000 holds an input at 200 with the disabled attribute and an input at 800
      When a script sets the group's disabled attribute and then removes it
      Then the first input is still disabled
      And the second input is enabled
      When a script sets the group's disabled attribute and removes the disabled attribute from the first input
      Then the first input is still disabled
      When a script removes the group's disabled attribute
      Then the first input is enabled

    @explainer-only @untested
    Scenario: An input inside the group's first legend stays enabled when the group is disabled
      The Open UI telecon of 19 November 2026 resolved that a legend's
      descendants should not be interactive elements, and the explainer's
      content model now says so, which means this case is for markup that is not
      conforming. For that markup the explainer proposes a recovery rule that
      follows the fieldset: a form control inside the first legend that is a
      direct child of the group does not receive the group's disabledness, and a
      range input there still takes part in the group. A later legend, or a
      legend inside a wrapper, gives no exemption. Chromium keeps such an input
      usable and its test drags it while the group is disabled.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L392
        Minutes: https://www.w3.org/2026/11/19-openui-minutes.html
        Recorded resolution: https://github.com/openui/open-ui/issues/1541#issuecomment-7019655303
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#735
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1525

      Given a group of 0 to 1000 with the disabled attribute holds a legend that contains a range input at 200, and a range input at 800
      Then the input in the legend is enabled
      And the input outside the legend is disabled

    @prototype-only @untested
    Scenario: Disabling the group or a thumb during a drag ends the drag without a change event
      Chromium ends a gesture as cancelled when the group's disabled state or
      the dragged input's disabled state changes. The moves already made keep
      their values, and no change event follows.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#377

      Given a group of 0 to 1000 holds inputs at 250 and 750
      And I listen for change events on the first input
      When I press the track 40% along it and drag to 50% along it
      And a script sets the group's disabled attribute
      And I release the pointer
      Then the first input reads 500
      And no change event fired

  Rule: A disabled thumb is locked, and the others stay usable

    @explainer-only @untested
    Scenario: A disabled thumb is not a tab stop and cannot be moved
      The telecon of 11 December 2025 resolved that a thumb can be disabled on
      its own, and the resolution says no more about it. The explainer states
      the behaviour asserted here: a thumb with the disabled attribute stays at
      its value, cannot be tabbed to and cannot be changed by pointer or
      keyboard, while the other thumbs keep working. Chromium draws a disabled
      thumb with pointer events off, so a press on it falls through to the track
      and becomes a track press at that point. With the first thumb disabled at
      200 and a gap of 0, that track press moves the second thumb to 200. This
      follows from the code and no test covers the press.
      Sources:
        Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L374
        Chromium, the pointer-events rule: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1307
        Chromium, its test of focus: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#229
        Chromium, its test of movement: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-constraints-dynamics.tentative.html#82

      Given a group of 0 to 1000 holds an input at 200 with the disabled attribute and an input at 800
      Then Tab skips the first input and stops on the second input
      When I press the first thumb
      Then the first input still reads 200
      And focus did not move to the first input
      And the second input reads 200

    @explainer-only @untested
    Scenario: A track press skips a disabled thumb, and a single enabled thumb takes every press
      The explainer says disabled thumbs are left out of the nearest-thumb
      calculation and that when only one thumb is interactive a press moves that
      thumb. The disabled thumb still counts as a neighbour, so the second thumb
      stops at the disabled thumb's value when the gap is 0.
      The example is derived from the code, and the prototype's tests that look
      near it disable the whole group instead.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L711
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#838

      Given a group of 0 to 1000 holds an input at 200 with the disabled attribute and an input at 800
      When I press the track 10% along it and release
      Then the second input reads 200
      And the first input still reads 200

    @prototype-only @untested
    Scenario: A disabled thumb still holds its neighbour back
      Chromium reads every input's value when it works out a thumb's range,
      without asking whether the input is disabled, so a disabled thumb acts as a
      fixed neighbour. The plan states the same rule, and adds that a disabled
      thumb is never moved.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#605

      Given a group of 0 to 1000 with a gap of 50 holds an input at 200 with the disabled attribute and an input at 800
      When I focus the second input and press Home
      Then the second input reads 250

    @prototype-only @untested
    Scenario: Disabling the focused thumb clears focus and does not move it to another thumb
      The browser blurs an input that becomes disabled, which is its existing
      behaviour for a form control and which the change does not alter, and
      Chromium picks no other thumb. The same happens in the polyfill once it
      sets the attribute. Chromium also cancels any gesture on that input when
      the attribute changes.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#2109
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-focus.tentative.html#105

      Given a group of 0 to 1000 holds inputs at 100, 500 and 900
      And the second input has focus
      When a script sets the disabled attribute on the second input
      Then no input in the group has focus

  Rule: A group whose inputs are all disabled is disabled itself

    @resolved @untested
    Scenario: When every input is disabled the group behaves as disabled and the group's attribute is unchanged
      The Open UI telecon of 11 December 2025 resolved that when all thumbs are
      disabled the group should behave like a fully disabled group. The
      explainer's current text, changed by Open UI pull request 1552 and merged
      on 1 December 2026, adds the details: the group counts as disabled only
      when it has at least one participating range input and all of them are
      disabled, whether on their own or through inherited disabledness. It then
      matches :disabled, its track uses disabled styling, its disabled attribute
      does not change, and disabledness does not spread to other descendants.
      Open UI pull request 1553, merged on 7 December 2026, adds that a control
      that is not a range input does not count towards the rule. Chromium
      matches this text. The polyfill cannot make :disabled match an
      element that the browser does not define, so rangegroup:disabled does not
      match, and the polyfill sets a state attribute on the group instead. The
      plan does not say how the polyfill finds out that an input is disabled by
      an ancestor such as a fieldset, so the issue that builds this decides.
      Sources:
        Recorded resolution: https://github.com/openui/open-ui/issues/1338#issuecomment-3643489654
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L398
        Pull requests: https://github.com/openui/open-ui/pull/1552
          https://github.com/openui/open-ui/pull/1553
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#684
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2460

      Given a group of 0 to 1000 holds an input at 200 with the disabled attribute, an input at 800, and a button
      When a script sets the disabled attribute on the second input
      Then the polyfill sets its state attribute on the group
      And the group's own disabled attribute is still absent
      And the track is drawn in its disabled style
      And Tab skips both range inputs
      And the button is still enabled

    @explainer-only @untested
    Scenario: An empty group is not disabled
      The explainer says an empty group is not automatically disabled, since a
      group with nothing in it has nothing to disable. It also says the empty
      group is not hidden and not exposed as disabled to assistive technology.
      Chromium returns false for an empty group.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L398
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#686

      Given a group of 0 to 1000 holds no range input
      Then the polyfill does not set its state attribute on the group
      And the track is not drawn in its disabled style
