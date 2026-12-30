Feature: Events
  The inputs inside a rangegroup are real inputs, so the events are the ones a
  range input fires: "input" while a value changes and "change" when a change is
  finished. The rangegroup fires no events of its own. The polyfill lets the
  browser change a value, corrects the value when it breaks the rangegroup's
  rules, and stops the event when the correction leaves the value where it was.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: Events come from the inputs, and a key press fires them in a fixed order

    @prototype-only @untested
    Scenario: Input and change events fire on the input, and the rangegroup fires none of its own
      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the first input and on the rangegroup
      When I focus the first input
      And I press Arrow Right
      Then the first input receives one input event and one change event
      And my listeners on the rangegroup hear the same two events as they bubble up from the first input
      And no event has the rangegroup as its target

      # Notes:
      #   Chromium dispatches input and change only on an input and never on the
      #   group. Because each input is a real element inside the group, a
      #   listener on the group hears the same events when they bubble.
      #   Chromium's own tests do not check that a group's listener receives a
      #   child's event, because the dispatch code is outside the change, so
      #   this statement about bubbling rests on how events work in a browser
      #   and not on a prototype test.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1006
      #   Chromium, the change events: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1128

    @prototype-only @untested
    Scenario: A key that changes the value fires one input event and then one change event, and both carry the corrected value
      End asks for 1000. The polyfill corrects that to 750 - 50 = 700 before any
      listener on the input runs.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the first input
      When I focus the first input
      And I press End
      Then the first input has the value 700
      And the first input receives one input event, then one change event
      And my listener sees the value 700 during both events

      # Notes:
      #   Chromium's interaction test presses End and sees an input event
      #   followed by a change event on the input. The polyfill corrects the
      #   value in a capture-phase listener on the group, which runs before any
      #   listener on the input, and then lets the same event continue carrying
      #   the legal value. A listener on the input therefore reads 700 and never
      #   the 1000 that the browser first wrote.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#28

    @prototype-only @untested
    Scenario: A refused key press fires no events at all
      The first input is already at its limit of 750 - 50 = 700, so Arrow Right
      is refused.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 700 and 750
      And I listen for input events and change events on the first input, on the rangegroup and on the document, without the capture option
      When I focus the first input
      And I press Arrow Right
      Then the first input still has the value 700
      And none of my listeners has run

      # Notes:
      #   The first thumb sits at its limit of 700, so Arrow Right would give
      #   710 and the polyfill's correction would put the value back to 700.
      #   When the corrected value equals the value before the key press, the
      #   polyfill stops the input event in the capture phase on the group, and
      #   it stops the matching change event too. No listener on the input then
      #   hears them, and neither does a listener on the group or the document
      #   that was added without the capture option. This matches Chromium,
      #   which marks the key press as handled and fires no event for a key that
      #   resolves to the same value. Where the polyfill is certain which way a
      #   key points, it also cancels the key press itself when the thumb
      #   already sits at its limit and the key would push it further, so the
      #   browser changes nothing, no event exists, and a screen reader has
      #   nothing to announce. Where it cannot be certain, it lets the browser
      #   change the value, corrects the result and stops the events, as above.
      #   In that second case a capture listener on the document or the window
      #   runs before the polyfill's listener, and so does a capture listener
      #   that the page added to the group before the polyfill added its own,
      #   because listeners on one element run in the order they were added.
      #   Each of those still hears the input event and reads the browser's
      #   value. The next scenario covers that limit for the document.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-interaction-datalist.tentative.html#130

    @polyfill-only @untested
    Scenario: A capture listener that the page put on the document or the window sees the value before the correction
      A capture listener runs while an event travels down from the document to
      its target, so it runs before the polyfill's listener on the rangegroup.
      End asks for 1000, and the polyfill corrects that to 750 - 50 = 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And the page has a capture listener for input events on the document
      When I focus the first input
      And I press End
      Then the document's capture listener sees the value 1000
      And a listener on the first input sees the value 700

      # Notes:
      #   The polyfill's listener sits on the group. An event travels down from
      #   the document to its target, so a capture listener that the page
      #   attached to the document or the window runs earlier and sees the
      #   browser's value, not the corrected one. The plan lists this as a limit
      #   of the approach, and docs/limits.md repeats it.

    @polyfill-only @untested
    Scenario: React still hears the corrected value through onChange
      End asks for 1000, and the polyfill corrects that to 750 - 50 = 700.

      Given a React component renders a rangegroup with min="0", max="1000" and stepbetween="50"
      And the component's state sets two range inputs with step="10" to the values 250 and 750 in one render
      Then both inputs have the values from the state
      When I focus the first input
      And I press End
      Then onChange fires once
      And the state holds 700 for the first input

      # Notes:
      #   A framework that tracks the value still sees the correction. The
      #   polyfill writes its correction with the browser's original value
      #   setter and not through the input's own value property. React replaces
      #   that property on each input to remember the last value it saw, and a
      #   write through it would make React conclude that nothing changed and
      #   skip onChange.

    @polyfill-only @untested
    Scenario: The events of a drag are not trusted, and the events of a key press that the browser handles are
      An event's isTrusted property is true when the browser created the event
      and false when a script created it. A press and release on the track is
      the shortest drag.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the track 40% of the way from its left end
      And I release the pointer
      Then the input event on the first input has isTrusted set to false
      When I focus the first input
      And I press Arrow Right
      Then the input event on the first input has isTrusted set to true

      # Notes:
      #   The polyfill dispatches the events of a drag itself, so
      #   event.isTrusted is false for them. The browser dispatches the events
      #   of a key press, so those stay trusted. A page that rejects untrusted
      #   events will ignore a drag. The plan lists this limit, and
      #   docs/limits.md repeats it. One kind of key press is an exception. The
      #   optional keyboard module for a datalist handles the arrow keys itself
      #   and dispatches its own events, so those are not trusted either, as
      #   datalist.feature describes. This scenario has no datalist.

  Rule: A drag fires one input per changed value and one change at the end

    @prototype-only @untested
    Scenario: A drag fires an input event for every changed value and one change event when it ends
      A test tool can move the pointer from 40% to 60% in a single move, which
      gives the two input events below. A drag by hand passes through more
      values, and each new value fires one input event.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the first input
      When I press the track 40% of the way from its left end
      And I move the pointer in a single move to 60% of the way from its left end
      And I release the pointer
      Then the first input has the value 600
      And the first input receives two input events, with the values 400 and then 600
      And the first input receives one change event, after the release

      # Notes:
      #   Chromium fires input once for every pointer move that changes the
      #   value and one change at the end, and only if the value changed during
      #   the drag. In its test a drag from 20% to 40% to 60% gives two input
      #   events and one change event. The values here are the plan's, which has
      #   the same shape.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1652
      #   Chromium, the code: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1031

    @prototype-only @untested
    Scenario: A press and release on the track fires pointerdown, input, pointerup and change, in that order
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I log pointerdown events and pointerup events on the track
      And I log input events and change events on the first input
      When I press the track 40% of the way from its left end
      And I release the pointer
      Then the log holds pointerdown, input, pointerup, change, in that order

      # Notes:
      #   Chromium's test listens for pointerdown and pointerup on the track,
      #   because the press lands on the track and not on an input, and for
      #   input and change on the input that moves. It logs the order
      #   pointerdown, input, pointerup, change across those two elements. The
      #   polyfill handles the pointer on the group, so a page sees the same
      #   order when it listens on the group, which receives the pointer events
      #   from the track and the bubbling input and change events from the
      #   input.
      # Sources:
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1592

    @prototype-only @untested
    Scenario: A press on the track that leaves the value unchanged fires no event
      The first input is already at 400, the value that the press asks for.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 750
      And I listen for input events and change events on the first input
      When I press the track 40% of the way from its left end
      And I release the pointer
      Then the first input still has the value 400
      And no input event or change event fires

      # Notes:
      #   Chromium sets the value and fires input only when the resolved value
      #   differs from the current one, and fires change only when a value
      #   changed during the gesture.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1111

    @prototype-only @untested
    Scenario: A cancelled drag keeps the value it reached and never fires a change event
      A test tool can move the pointer from 40% to 50% in a single move, which
      gives the two input events below: one for the press and one for the move.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the first input
      When I press the track 40% of the way from its left end
      And I move the pointer in a single move to 50% of the way from its left end
      And the browser cancels the pointer
      Then the first input has the value 500
      And the first input has received two input events
      And the first input has received no change event
      When the first input loses focus
      Then the first input has still received no change event

      # Notes:
      #   Chromium's pointercancel and lostpointercapture end the gesture as
      #   cancelled. The moves made so far already fired input events and keep
      #   their values, and no change event follows, not even when the input
      #   later loses focus. The plan's table says "a cancelled drag fires
      #   nothing". Read literally that would also remove the input events of
      #   the moves already made. This scenario follows Chromium, and the owner
      #   confirmed that on 27 December 2026 (decision 5 in the README).
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1257
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1954

  Rule: Changes the page makes fire no events

    @prototype-only @untested
    Scenario: A script that changes the rangegroup's markup fires no input event and no change event
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And I listen for input events and change events on the rangegroup
      When a script toggles the rangegroup's disabled attribute
      And the script inserts an input into the rangegroup
      And the script removes that input again
      Then none of my listeners has run

      # Notes:
      #   Chromium's tests listen on the group while a script resets a form, and
      #   while a script removes inputs, changes their type, moves them and
      #   toggles disabled. No input or change event arrives in either test.
      # Sources:
      #   Chromium, the form reset: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-authoring-api-form.tentative.html#150
      #   Chromium, the other changes: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-large-n.tentative.html#78
