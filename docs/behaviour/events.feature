Feature: Events
  The inputs inside a rangegroup are real inputs, so the events are the ones a
  range input fires: "input" while a value changes and "change" when a change is
  finished. The group fires no events of its own. The polyfill lets the browser
  change a value, corrects the value when it breaks the group's rules, and
  stops the event when the correction leaves the value where it was. Unless a
  scenario says otherwise, a "group of 0 to 1000" means a rangegroup with
  min="0" max="1000", each input in it has step="10" and no min or max of its
  own, and "gap" means the value of the group's stepbetween attribute.

  Rule: Events come from the inputs, and a key press fires them in a fixed order

    @prototype-only @untested
    Scenario: The input and change events come from the input, and the group fires nothing of its own
      Chromium dispatches input and change only on an input and never on the group.
      Because each input is a real element inside the group, a listener on the
      group hears the same events when they bubble. Chromium's own tests do not
      check that a group's listener receives a child's event, because the
      dispatch code is outside the change, so this statement about bubbling
      rests on how events work in a browser and not on a prototype test.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1006
        Chromium, the change events: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1128

      Given a group of 0 to 1000 holds inputs at 250 and 750 with a gap of 50
      And I listen for input and change events on the first input and on the group
      When I focus the first input and press Arrow Right
      Then the first input receives one input event and one change event
      And the group's listener hears the same two events bubble up from the first input
      And no event has the group as its target

    @prototype-only @untested
    Scenario: A key that changes the value fires one input event and then one change event, both reading the legal value
      Chromium's interaction test presses End and sees an input event followed by
      a change event on the input. The polyfill corrects the value in a
      capture-phase listener on the group, which runs before any listener on the
      input, and then lets the same event continue carrying the legal value. A
      listener on the input therefore reads 700 and never the 1000 that the
      browser first wrote.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#28

      Given a group of 0 to 1000 holds inputs at 250 and 750 with a gap of 50
      And I listen for input and change events on the first input
      When I focus the first input and press End
      Then the first input reads 700
      And the first input receives one input event, then one change event
      And both events read the value 700

    @prototype-only @untested
    Scenario: A refused key press fires no events at all
      The first thumb sits at its limit of 700, so Arrow Right would give 710 and
      the polyfill's correction would put the value back to 700. When the
      corrected value equals the value before the key press, the polyfill stops the
      input event in the capture phase so that no listener on the input, the
      group or the document hears it, and it stops the matching change event
      too. This matches Chromium, which marks the key press as handled and fires
      no event for a key that resolves to the same value. Where the polyfill is
      certain which way a key points, it also cancels the key press itself when
      the thumb already sits at its limit and the key would push it further, so
      the browser changes nothing and a screen reader has nothing to announce.
      Where it cannot be certain, it lets the browser change the value, corrects
      the result and stops the event, as above.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#130

      Given a group of 0 to 1000 holds inputs at 700 and 750 with a gap of 50
      And I listen for input and change events on the first input, on the group and on the document
      When I focus the first input and press Arrow Right
      Then the first input still reads 700
      And none of the three listeners runs

    @polyfill-only @untested
    Scenario: A capture listener the page put on the document or the window sees the value before the correction
      The polyfill's listener sits on the group. An event travels down from the
      document to its target, so a capture listener that the page attached to the
      document or the window runs earlier and sees the browser's value, not the
      corrected one. The plan lists this as a limit of the approach, and
      docs/limits.md repeats it.

      Given a group of 0 to 1000 holds inputs at 250 and 750 with a gap of 50
      And the page has a capture listener for input events on the document
      When I focus the first input and press End
      Then the document's listener reads 1000
      And a listener on the first input reads 700

    @polyfill-only @untested
    Scenario: A framework that tracks the value still sees the correction
      The polyfill writes its correction with the browser's original value
      setter and not through the input's own value property. React replaces that
      property on each input to remember the last value it saw, and a write
      through it would make React conclude that nothing changed and skip
      onChange.

      Given a React component renders a group of 0 to 1000 with a gap of 50 whose state sets the values 250 and 750 in one render
      Then both inputs hold the values from the state
      When I focus the first input and press End
      Then onChange fires once
      And the state holds 700 for the first input

    @polyfill-only @untested
    Scenario: A drag's events are not trusted and a key press's events are
      The polyfill dispatches the events of a drag itself, so event.isTrusted is
      false for them. The browser dispatches the events of a key press, so those
      stay trusted. A page that rejects untrusted events will ignore a drag. The
      plan lists this limit, and docs/limits.md repeats it.

      Given a group of 0 to 1000 holds inputs at 250 and 750
      When I press the track 40% along it and release
      Then the input event's isTrusted is false
      And when I focus the first input and press Arrow Right the input event's isTrusted is true

  Rule: A drag fires one input per changed value and one change at the end

    @prototype-only @untested
    Scenario: A drag fires an input event for every changed value and one change event when it ends
      Chromium fires input once for every pointer move that changes the value and
      one change at the end, and only if the value changed during the drag. In
      its test a drag from 20% to 40% to 60% gives two input events and one
      change event. The values here are the plan's, which has the same shape.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1652
        Chromium, the code: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1031

      Given a group of 0 to 1000 holds inputs at 250 and 750
      And I listen for input and change events on the first input
      When I press the track 40% along it and drag to 60% along it and release
      Then the first input reads 600
      And the first input receives two input events, reading 400 and then 600
      And the first input receives one change event, after the release

    @prototype-only @untested
    Scenario: A track click fires its events in the order pointer down, input, pointer up, change
      Chromium's test listens for pointerdown and pointerup on the track, because
      the press lands on the track and not on an input, and for input and change
      on the input that moves. It logs the order pointerdown, input, pointerup,
      change across those two elements. The polyfill handles the pointer on the
      group, so a page sees the same order when it listens on the group, which
      receives the pointer events from the track and the bubbling input and
      change events from the input.
      Sources:
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1592

      Given a group of 0 to 1000 holds inputs at 250 and 750
      And I log pointerdown and pointerup on the track and input and change on the first input
      When I press the track 40% along it and release
      Then the log reads pointerdown, input, pointerup, change, in that order

    @prototype-only @untested
    Scenario: A press that does not change the value fires nothing
      Chromium sets the value and fires input only when the resolved value differs
      from the current one, and fires change only when a value changed during the
      gesture.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1111

      Given a group of 0 to 1000 holds inputs at 400 and 750
      And I listen for input and change events on the first input
      When I press the track 40% along it and release
      Then the first input still reads 400
      And no input or change event fires

    @prototype-only @untested
    Scenario: A cancelled drag keeps the value it reached and never fires change
      Chromium's pointercancel and lostpointercapture end the gesture as cancelled.
      The moves made so far already fired input events and keep their values, and no
      change event follows, not even when the input later loses focus. The plan's
      table says "a cancelled drag fires nothing". Read literally that would
      also remove the input events of the moves already made. This scenario follows
      Chromium, and the README asks the owner to confirm.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1257
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1954

      Given a group of 0 to 1000 holds inputs at 250 and 750
      And I listen for input and change events on the first input
      When I press the track 40% along it, drag to 50% along it and the browser cancels the pointer
      Then the first input reads 500
      And the first input received two input events
      And the first input received no change event
      When the first input loses focus
      Then the first input still has received no change event

  Rule: Changes the page makes fire no events

    @prototype-only @untested
    Scenario: Changing the group's markup fires no input or change event
      Chromium's tests listen on the group while a script resets a form, and
      while a script removes inputs, changes their type, moves them and
      toggles disabled. No input or change event arrives in either test.
      Sources:
        Chromium, the form reset: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150
        Chromium, the other changes: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-large-n.tentative.html#78

      Given a group of 0 to 1000 holds inputs at 250 and 750
      And I listen for input and change events on the group
      When a script toggles the group's disabled attribute, inserts an input and removes it again
      Then the listener has not run
