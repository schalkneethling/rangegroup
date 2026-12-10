Feature: Pointer
  A thumb is a real range input that is too small to drag usefully with the
  browser's own handling, so the polyfill handles the pointer on the group. It
  cancels the browser's own drag on the tiny input, then handles the press, the
  drag and the release itself. A "pointer" is a mouse, a pen or a finger, and
  "along the track" is a position measured from the start of the track, which is
  the left end in left-to-right text. Unless a scenario says otherwise, a "group
  of 0 to 1000" means a rangegroup with min="0" max="1000", each input in it has
  step="10" and no min or max of its own, and the track is wide enough that a
  press at 40% along it asks for the value 400.

  Rule: A press on the track moves the nearest enabled thumb to the pointer

    @explainer-only @untested
    Scenario: A press on the track moves the nearest thumb there at once
      The explainer says a click or tap on the track moves the thumb closest to
      it and moves it to that position, with no drag needed. That is also the
      single-pointer alternative to dragging that the Web Content Accessibility
      Guidelines (WCAG) 2.2 ask for (success criterion 2.5.7). Chromium adds
      three details that the explainer does not state: the pressed thumb's input
      receives focus, the distance is measured in pixels along the track, and
      the first input in document order wins an exact tie. The polyfill follows
      Chromium on all three.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L704
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#800
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1571

      Given a group of 0 to 1000 holds inputs at 250 and 750
      When I press the track with the primary button 40% along it and release
      Then the first input reads 400
      And the first input has focus
      And one input event fired on the first input
      And one change event fired on the first input when I released

    @prototype-only @untested
    Scenario: A press exactly halfway between two thumbs moves the first one in document order
      Chromium keeps the first thumb it finds at the smallest distance, so an exact
      tie goes to the earlier input in document order, even when a later input
      has focus.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848

      Given a group of 0 to 1000 holds inputs at 250 and 750
      When I press the track 50% along it and release
      Then the first input reads 500
      And the second input still reads 750

    @prototype-only @untested
    Scenario: A press on a thumb moves that thumb's centre to the pointer
      This describes a press on one thumb that no other thumb covers. The next
      scenarios cover thumbs that share a value. Chromium chooses the thumb
      under the pointer when the press lands on a thumb, and applies the
      pointer's position at once, with no offset kept from where the thumb was
      grabbed. So the thumb's centre jumps to the pointer even when the press
      lands off-centre. This is derived from the code and no test in the
      prototype presses a thumb off-centre.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#805
        Chromium, the press applied at once: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1216

      Given a group of 0 to 1000 holds inputs at 250 and 750 on a track 1000 CSS pixels wide
      When I press the first thumb at a point 260 pixels along the track and release
      Then the first input reads 260

    @undefined-upstream @untested
    Scenario: When two thumbs share a value a press on the bare track moves the one that can move towards the pointer
      Nothing upstream defines which thumb a press picks when two thumbs sit on
      the same value, and Open UI issue 1184 discusses selecting overlapping
      thumbs without a decision. For a press on the bare track, Chromium picks
      the first input in document order, and its test presses the track with
      both thumbs at 50. With a gap of 0 the first thumb cannot move up past the
      second, so a press on the bare track above the shared value moves nothing,
      and the pair stays where it is. The plan's departure is to pick the thumb
      that can move towards the pointer. The plan words the problem as "both
      thumbs at the group minimum", but the same state arises at any shared value
      when the bare track is pressed above it.
      A press that lands on the stacked thumbs themselves is a different case.
      The thumbs have the same stacking level and a hit area of 36 pixels, so
      Chromium's hit test gives the press to the thumb that is later in the
      document, and a drag from there moves the later thumb. That follows from
      the code and the styles, and no test covers it. The next scenarios state
      the polyfill's rule for it.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848
        Chromium, its test, which presses the track and skips hit testing: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1689
        Chromium, the thumbs' stacking level: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287
        Open UI: https://github.com/openui/open-ui/issues/1184
        Open UI: https://github.com/openui/open-ui/issues/1278

      Given a group of 0 to 1000 with a gap of 0 holds inputs at 0 and 0
      When I press the bare track 30% along it and release
      Then the second input reads 300
      And the first input still reads 0

    @undefined-upstream @untested
    Scenario Outline: Pressing stacked thumbs and dragging moves the thumb that can move in the direction of the drag
      The plan says a press picks the pressed thumb, and the thumb that can move
      towards the pointer when thumbs share a value. When a press lands on
      stacked thumbs, the pointer is exactly on their shared value, so the press
      alone moves nothing. The polyfill's rule is then that the thumb that moves
      is the one that can move in the direction of the pointer's first movement
      away from the shared value, and that no thumb moves when neither can. With
      a gap of 0 exactly one thumb can move in each direction: the first thumb
      can only move down and the second thumb can only move up. The plan does not
      state this rule and the README lists it for the owner. The numbers are
      derived from the plan's rule.

      Given a group of 0 to 1000 with a gap of 0 holds inputs at 400 and 400
      When I press the stacked thumbs and drag to <drag target> along the track
      Then the first input reads <first>
      And the second input reads <second>

      Examples:
        | drag target | first | second |
        | 60%         | 400   | 600    |
        | 20%         | 200   | 400    |

    @undefined-upstream @untested
    Scenario: When two thumbs share the top value a press below moves the first thumb down
      With both thumbs at 1000 Chromium also moves the first thumb, because the
      first thumb can move down, so for a press below the shared value the plan's
      rule and Chromium agree. The plan lists this example next to the one
      above, and only the example above shows a difference.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848

      Given a group of 0 to 1000 with a gap of 0 holds inputs at 1000 and 1000
      When I press the bare track 70% along it and release
      Then the first input reads 700
      And the second input still reads 1000

    @undefined-upstream @untested
    Scenario: A press exactly at the shared value moves nothing
      Neither thumb can move towards a pointer that is already at their value, so
      the polyfill moves neither. The pointer is on the stacked thumbs, so this
      is a press on the thumbs and not on the bare track. This follows from the
      plan's rule and the plan does not state it.

      Given a group of 0 to 1000 with a gap of 0 holds inputs at 400 and 400
      When I press the stacked thumbs, which sit 40% along the track, and release without moving
      Then the first input still reads 400
      And the second input still reads 400
      And no input or change event fires

  Rule: Which presses and pointers start a drag

    @prototype-only @untested
    Scenario: Only the primary pointer's primary button starts a drag, and a second pointer is ignored
      Chromium starts a gesture only when none is active, the pointer is the
      primary pointer, and the button is the left button. A press with another
      button moves nothing and the event's default action is not cancelled. A
      second pointer that touches down during a gesture is ignored until the
      first gesture ends.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1147
        Chromium, its tests: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2036

      Given a group of 0 to 1000 holds inputs at 250 and 750
      When I press the track 40% along it with the secondary mouse button
      Then the first input still reads 250
      And the browser's default action for that press still runs
      When I press the track 40% along it with the primary button and keep it down
      And a second pointer touches the track 90% along it
      Then the second input still reads 750

    @prototype-only @untested
    Scenario: A drag stops at the neighbouring thumb and fires nothing while the pointer keeps going
      Each move applies the pointer's position through the same rules as a key,
      so the thumb stops at its neighbour minus the gap. Once the value stops
      changing, further pointer moves fire no input event.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1015
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1719

      Given a group of 0 to 1000 with a gap of 50 holds inputs at 250 and 750
      When I press the first thumb and drag it to 95% along the track
      Then the first input reads 700
      When I keep dragging to 98% along the track
      Then the first input still reads 700
      And no further input event fires

    @resolved @untested
    Scenario: Two fingers never drag two thumbs and a two-finger gesture stays a pinch zoom
      The Open UI telecon of 27 August 2026 resolved not to support a multitouch
      gesture that moves two sliders at once by dragging two thumbs. The
      polyfill sets a touch-action value on the track and the thumbs that keeps a
      one-finger drag from scrolling the page along the track and leaves
      pinch-zoom working. Chromium sets pinch-zoom and its test pinches across the
      track and checks that the page zoomed. A test of the polyfill cannot
      observe a browser's pinch zoom reliably, so the steps check what the
      polyfill controls: the touch-action value and the two values.
      Sources:
        Minutes: https://www.w3.org/2026/08/27-openui-minutes.html
        Open UI: https://github.com/openui/open-ui/issues/1461
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-multitouch.tentative.html#37

      Given a group of 0 to 1000 holds inputs at 250 and 750
      When I put one finger on each thumb and drag both
      Then the computed touch-action of the track and of each thumb allows pinch zoom
      And the first input still reads 250
      And the second input still reads 750

  Rule: Direction and position on the track

    @prototype-only @untested
    Scenario: In a right-to-left group the track starts at the right
      Chromium measures the pointer from the inline start, which is the right end
      in right-to-left text, as a native range input does. The group owns the
      direction and a child's own writing mode is ignored (Open UI issue 1525,
      resolved on 8 October 2026). Upstream has not said which end the track
      starts from, so the prototype's choice stands, and docs/upstream-notes.md
      drafts the question.
      Sources:
        Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#781

      Given a group of 0 to 1000 with dir="rtl" holds inputs at 250 and 750
      When I press the track 40% of the way from its right end and release
      Then the first input reads 400

    @prototype-only @untested
    Scenario: Each thumb is drawn at its value's share of the group's range
      Chromium places a thumb at its value's fraction of the group's range along
      the track, counted from the inline start, and the polyfill puts each real
      input on its thumb, so that touch exploration, a magnifier and voice
      control land on the visible thumb.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#120

      Given a group of 0 to 1000 holds inputs at 250 and 750
      Then the centre of the first thumb is within 1 pixel of 25% along the track
      And the centre of the second thumb is within 1 pixel of 75% along the track

    @prototype-only @untested
    Scenario: In a right-to-left group a thumb is drawn from the right end
      Chromium measures the thumb's position from the inline start, so the same
      values sit mirrored in right-to-left text.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1456

      Given a group of 0 to 1000 with dir="rtl" holds inputs at 250 and 750
      Then the centre of the first thumb is within 1 pixel of 25% of the track's width from its right end

    @undefined-upstream @untested
    Scenario: A thumb is drawn at least 24 by 24 CSS pixels
      No source defines a default thumb size. Chromium draws a thumb 16 pixels
      across with an invisible hit area of 36 pixels. The plan calls that size a
      placeholder in the prototype, and the change itself contains no such
      comment. The plan draws 24 pixels, which meets the target-size criterion
      (success criterion 2.5.8) of the Web Content Accessibility Guidelines
      (WCAG) 2.2 without relying on an invisible area.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#173

      Given a group of 0 to 1000 holds an input at 250
      Then the drawn thumb is 24 CSS pixels wide and 24 CSS pixels high

  Rule: Dragging an interval, an option that arrives after the first release

    The plan moves interval dragging to a phase after the first release. The
    attribute that switches it on is written interaction="range" here, but its
    name is a working name that Open UI has not settled (issue 1460), so this
    spelling may change. In this mode an "interval" is the stretch of track
    between two neighbouring thumbs, and a press on the track never moves a
    single thumb. Pressing a thumb itself still moves that one thumb.

    @explainer-only @untested
    Scenario: A press inside an interval drags both of its thumbs and keeps the distance between them
      The Open UI telecon of 10 September 2026 resolved to build a prototype in
      which dragging a segment replaces moving a thumb by a track click. The
      explainer describes the rules asserted here and calls them resolved, but the
      resolution's own words do not state them, so this scenario has no
      resolution of its own. Chromium keeps the pressed point as the reference and shifts both
      thumbs by how far the pointer has travelled, behind its own flag.
      Sources:
        Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L717
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1201

      Given a group of 0 to 1000 with interaction="range" holds inputs at 200 and 400
      When I press the track 30% along it and drag to 50% along it
      Then the first input reads 400
      And the second input reads 600

    @prototype-only @untested
    Scenario: A dragged interval stops when one of its thumbs reaches the end of the track
      The shift is limited so that both thumbs stay inside the group's range, and
      the distance between them stays the same.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#310

      Given a group of 0 to 1000 with interaction="range" holds inputs at 200 and 400
      When I press the track 30% along it and drag past the end of the track
      Then the first input reads 800
      And the second input reads 1000

    @explainer-only @untested
    Scenario: A press outside every interval moves the nearest interval so its centre is at the pointer
      The explainer says a press before the first thumb or after the last moves
      the nearest interval instead, and dragging continues from there. The
      telecon's resolution does not state this rule.
      Chromium shifts the pair at once by the distance from the interval's centre
      to the pointer.
      Sources:
        Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L718
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1214

      Given a group of 0 to 1000 with interaction="range" holds inputs at 200 and 400
      When I press the track 80% along it
      Then the first input reads 700
      And the second input reads 900

    @prototype-only @untested
    Scenario: A dragged interval stops at the thumb next to it
      Neighbouring thumbs limit the pair, so an interval never squashes against
      its neighbour or jumps past it. With no stepbetween the gap is 0, so the
      second thumb stops on the value of the first.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#946
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2690

      Given a group of 0 to 1000 with interaction="range" holds inputs at 100, 300 and 700
      When I press the track 50% along it and drag towards the start of the track
      Then the second input reads 100
      And the third input reads 500
      And the first input still reads 100

    @prototype-only @untested
    Scenario: A dragged interval moves in steps that fit both inputs
      Chromium moves the pair by a multiple of a step that both inputs accept: the
      smallest value that is a multiple of both steps.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#101
        Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2722

      Given a group of 0 to 1000 with interaction="range" holds an input with step="10" at 200 and an input with step="25" at 400
      When I press the track 30% along it and drag in small movements
      Then both inputs only ever change by multiples of 50

    @explainer-only @untested
    Scenario: With fewer than two enabled thumbs a press on the track does nothing
      The explainer says that this mode does not fall back to moving one thumb,
      because that would make the same markup behave differently depending on
      how many thumbs are enabled at that moment. Pressing a thumb itself, and
      the keyboard, still work, so no value becomes unreachable. The telecon's
      resolution does not state this rule. Chromium does the opposite: when no
      adjacent pair of enabled thumbs exists, its press falls back to moving the
      nearest enabled thumb. That follows from the code and no test covers it.
      Interval dragging belongs to a later issue, so the scenario is written to
      the explainer, and the README lists the disagreement for the owner.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L723
        Chromium, the interval search: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#884
        Chromium, the fallback: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1164

      Given a group of 0 to 1000 with interaction="range" holds an enabled input at 200 and a disabled input at 400
      When I press the track 60% along it
      Then the first input still reads 200
      And the second input still reads 400

    @prototype-only @untested
    Scenario: A dragged interval fires input on both inputs in document order and change on both at the end
      Chromium sets both values first and then dispatches one input event on each
      thumb in document order for every change, and one change event on each at
      the end of the drag.
      Sources:
        Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#996
        Chromium, the end of the drag: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1131

      Given a group of 0 to 1000 with interaction="range" holds inputs at 200 and 400
      When I press the track 30% along it, drag to 50% along it and release
      Then the first input receives an input event, then the second input does
      And after the release the first input receives a change event, then the second input does

    @undefined-upstream @untested
    Scenario: Shift with an arrow key moves the adjacent interval
      The explainer describes Shift with an arrow key, or with Page Up or Page
      Down, as a keyboard counterpart to dragging an interval that the
      proof-of-concept offers. The thumb in the direction of travel picks the
      pair, the other pair is used when that one is missing or disabled, and
      the pair keeps its width. Without Shift an arrow key still moves a single
      thumb. With fewer than two enabled thumbs Shift with an arrow does nothing.
      The explainer says the right contract is still open on Open UI issue 1511,
      and Chromium's prototype has no code for it, so no source settles it. The
      plan's interval module includes it as the explainer describes it. The
      numbers below are an example of the explainer's rule, not a figure from
      any source.
      Sources:
        Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L336
        Open UI: https://github.com/openui/open-ui/issues/1511

      Given a group of 0 to 1000 with interaction="range" holds inputs at 200 and 400
      When I focus the first input and press Shift+Arrow Right
      Then the first input reads 210
      And the second input reads 410
