Feature: Pointer
  A thumb is a real range input that is too small to drag usefully with the
  browser's own handling, so the polyfill handles the pointer on the rangegroup.
  It cancels the browser's own drag on the tiny input, then handles the press,
  the drag and the release itself. A "pointer" is a mouse, a pen or a finger.

  The steps give a position on the track as a share of its length, so a press
  40% of the way along a track from 0 to 1000 asks for the value 400. The track
  is wide enough that such a press asks for exactly that value. A page is in
  left-to-right text unless a step sets dir="rtl", so the track starts at its
  left end.

  Each scenario states its own markup, and the notes under its steps give the
  reasons and the sources. The README in this folder explains the wording, the
  tags and how the sources rank.

  Rule: A press on the track moves the nearest enabled thumb to the pointer

    @explainer-only @untested
    Scenario: A press on the track moves the nearest thumb to the pointer at once, without a drag
      The press asks for the value 400. The first input, at 250, is 150 away and
      the second, at 750, is 350 away, so the first input moves.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the track 40% of the way from its left end with the primary button
      And I release the pointer
      Then the first input has the value 400
      And the first input has focus
      And one input event has fired on the first input
      And one change event fired on the first input when I released the pointer

      # Notes:
      #   The explainer says a click or tap on the track moves the thumb closest
      #   to it and moves it to that position, with no drag needed. That is also
      #   the single-pointer alternative to dragging that the Web Content
      #   Accessibility Guidelines (WCAG) 2.2 ask for (success criterion 2.5.7).
      #   Chromium adds three details that the explainer does not state: the
      #   pressed thumb's input receives focus, the distance is measured in
      #   pixels along the track, and the first input in document order wins an
      #   exact tie. The polyfill follows Chromium on all three.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L704
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#800
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1571

    @prototype-only @untested
    Scenario: A press exactly halfway between two thumbs moves the one that comes first in the document
      The press asks for the value 500, which is 250 away from both inputs.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the track 50% of the way from its left end
      And I release the pointer
      Then the first input has the value 500
      And the second input still has the value 750

      # Notes:
      #   Chromium keeps the first thumb it finds at the smallest distance, so
      #   an exact tie goes to the earlier input in document order, even when a
      #   later input has focus.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848

    @prototype-only @untested
    Scenario: A press on a thumb moves that thumb's centre to the pointer
      On a track 1000 pixels wide each pixel stands for a value of 1. The first
      thumb's centre is at 250 pixels, so a press at 260 pixels lands on the
      thumb, 10 pixels from its centre.

      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      And the track is 1000 CSS pixels wide
      When I press the first thumb at the point 260 pixels from the track's left end
      And I release the pointer
      Then the first input has the value 260

      # Notes:
      #   This describes a press on one thumb that no other thumb covers. The
      #   next scenarios cover thumbs that share a value. Chromium chooses the
      #   thumb under the pointer when the press lands on a thumb, and applies
      #   the pointer's position at once, with no offset kept from where the
      #   thumb was grabbed. So the thumb's centre jumps to the pointer even
      #   when the press lands off-centre. This is derived from the code and no
      #   test in the prototype presses a thumb off-centre.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#805
      #   Chromium, the press applied at once: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1216

    @prototype-only @untested
    Scenario: When two thumbs share a value, a press on the track beside them goes to the first thumb, and moves nothing when the first thumb cannot move that way
      Both inputs are at 0, so both thumbs are equally near the press, which
      asks for 300. It goes to the first thumb, and the first input may not rise
      above the second.

      Given a rangegroup with min="0", max="1000" and stepbetween="0"
      And the rangegroup holds two range inputs with step="10" and the values 0 and 0
      And I listen for input events and change events on both inputs
      When I press the track 30% of the way from its left end, where no thumb is drawn
      And I release the pointer
      Then the first input still has the value 0
      And the second input still has the value 0
      And none of my listeners has run

      # Notes:
      #   For a press on the bare track, which is a part of the track that no
      #   thumb covers, Chromium picks the nearest thumb and gives a tie to the
      #   first input in document order. Its test presses the track with both
      #   thumbs at 50. With a gap of 0 the first thumb cannot move up past the
      #   second, so a press on the bare track above the shared value moves
      #   nothing, at any shared value. A person separates such a pair in three
      #   ways: a press on the thumbs themselves and a drag up, which moves the
      #   second thumb as the next scenario states, a press on the track below
      #   the pair, which moves the first thumb down, or the keyboard.
      #   Open UI has not settled this. Issue 1184 discusses selecting
      #   overlapping thumbs without a decision, and the explainer says that the
      #   current lean is to allow overlap and that selecting overlapping thumbs
      #   needs further work. Issue 1278, on what a press on the track does,
      #   closed on 17 December 2026, and no comment on it records a resolution.
      #   The plan's departure was to pick the thumb that can move towards the
      #   pointer, so that this press moved the second thumb to 300. The owner's
      #   rule of 27 December 2026 is to follow Chromium where Open UI states no
      #   rule, unless there is proof that another rule is better. Nothing shows
      #   that Chromium's rule leaves a pair stuck, so the departure is dropped
      #   (decision 7 in the README).
      #   A press that lands on the stacked thumbs themselves is a different
      #   case, which the next scenario states.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848
      #   Chromium, its test, which presses the track and skips hit testing: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1689
      #   Chromium, the thumbs' stacking level: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287
      #   Open UI: https://github.com/openui/open-ui/issues/1184
      #   Open UI: https://github.com/openui/open-ui/issues/1278

    @prototype-only @untested
    Scenario Outline: A press on two thumbs that share a value goes to the thumb that is drawn on top, and only that thumb follows the drag
      Both thumbs sit 40% of the way along the track, and the second thumb is
      drawn on top. The second input can move up and may not go below the first.

      Given a rangegroup with min="0", max="1000" and stepbetween="0"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      And neither input has focus
      When I press the two thumbs where they sit on top of each other
      And I drag to <drag target> of the way from the track's left end
      Then the first input has the value <first>
      And the second input has the value <second>

      Examples:
        | drag target | first | second |
        | 60%         | 400   | 600    |
        | 20%         | 400   | 400    |

      # Notes:
      #   Chromium's thumbs have the same stacking level and a hit area of 36
      #   pixels, so its hit test gives the press to the thumb that is later in
      #   the document, and a drag from there moves that thumb only. With a gap
      #   of 0 the second thumb can move up and cannot go below the first, so a
      #   drag down moves nothing. That follows from the code and the styles,
      #   and no test covers it, because Chromium's test presses the track and
      #   skips hit testing. To move the first thumb down, a person presses the
      #   track below the pair or uses the keyboard.
      #   The polyfill draws the focused thumb on top of a thumb it overlaps, as
      #   keyboard.feature says, so that the focus outline stays visible. When
      #   the first input has focus, its thumb is on top and gets the press.
      #   This scenario starts with neither input focused, so the second thumb
      #   is on top, as in Chromium.
      #   The reference proposed a rule of its own before: the thumb that moves
      #   is the one that can move the way the drag goes, which moved the first
      #   thumb to 200 in the second row. The owner's rule of 27 December 2026
      #   is to follow Chromium where Open UI states no rule, unless there is
      #   proof that another rule is better, so that rule is dropped (decision 7
      #   in the README). The explainer names telling overlapping thumbs apart
      #   by the direction of the drag as an area for further work, so this
      #   scenario is one to re-check when Open UI issue 1184 moves.
      # Sources:
      #   Chromium, the thumbs' stacking level: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287
      #   Chromium, its test, which presses the track and skips hit testing: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1689
      #   Explainer, the open question: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L954
      #   Open UI: https://github.com/openui/open-ui/issues/1184

    @prototype-only @untested
    Scenario: When two thumbs share the rangegroup's max, a press below them moves the first thumb down
      Both inputs are at 1000, so both thumbs are equally near the press, which
      asks for 700. It goes to the first thumb, which can move down.

      Given a rangegroup with min="0", max="1000" and stepbetween="0"
      And the rangegroup holds two range inputs with step="10" and the values 1000 and 1000
      When I press the track 70% of the way from its left end, where no thumb is drawn
      And I release the pointer
      Then the first input has the value 700
      And the second input still has the value 1000

      # Notes:
      #   Chromium gives a tie between two thumbs to the first input in document
      #   order, and the first thumb can move down. The plan's earlier rule, to
      #   pick the thumb that can move towards the pointer, gave the same result
      #   here.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848

    @prototype-only @untested
    Scenario: A press and release on two thumbs that share a value, without a drag, moves neither thumb
      Given a rangegroup with min="0", max="1000" and stepbetween="0"
      And the rangegroup holds two range inputs with step="10" and the values 400 and 400
      And neither input has focus
      When I press the two thumbs where they sit on top of each other, 40% of the way from the track's left end
      And I release the pointer without moving it
      Then the first input still has the value 400
      And the second input still has the value 400
      And no input event or change event fires

      # Notes:
      #   The press goes to the second thumb, which is drawn on top, and asks
      #   for the value under the pointer, which is the 400 that the input
      #   already has. So nothing changes and no event fires. This follows from
      #   Chromium's code and no test covers it.
      # Sources:
      #   Chromium, the thumbs' stacking level: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287

  Rule: Which presses and pointers start a drag

    @prototype-only @untested
    Scenario: A press with a mouse button other than the primary one moves nothing, and a second pointer during a press is ignored
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the track 40% of the way from its left end with the secondary mouse button
      Then the first input still has the value 250
      And the browser's default action for that press still runs
      When I press the track 40% of the way from its left end with the primary button
      And I keep the button down
      And a second pointer touches the track 90% of the way from its left end
      Then the second input still has the value 750

      # Notes:
      #   Only the primary pointer's primary button starts a drag. Chromium
      #   starts a gesture only when none is active, the pointer is the primary
      #   pointer, and the button is the left button. A press with another
      #   button moves nothing and the event's default action is not cancelled.
      #   A second pointer that touches down during a gesture is ignored until
      #   the first gesture ends.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1147
      #   Chromium, its tests: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2036

    @prototype-only @untested
    Scenario: A dragged thumb stops short of its neighbour, and no more events fire while the pointer keeps going
      The first input may go no higher than 750 - 50 = 700.

      Given a rangegroup with min="0", max="1000" and stepbetween="50"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the first thumb
      And I drag it to 95% of the way from the track's left end
      Then the first input has the value 700
      When I keep dragging to 98% of the way from the track's left end
      Then the first input still has the value 700
      And no further input event fires

      # Notes:
      #   Each move applies the pointer's position through the same rules as a
      #   key, so the thumb stops at its neighbour minus the gap. Once the value
      #   stops changing, further pointer moves fire no input event.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1015
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1719

    @resolved @untested
    Scenario: Two fingers cannot drag two thumbs at once, and a two-finger pinch still zooms the page
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I put one finger on the first thumb
      And I put a second finger on the second thumb
      And I drag both fingers
      Then the computed touch-action of the track and of each thumb allows pinch zoom
      And the second input still has the value 750

      # Notes:
      #   The Open UI meeting of 27 August 2026 resolved not to support a
      #   multitouch gesture that moves two sliders at once by dragging two
      #   thumbs. The polyfill sets a touch-action value on the track and the
      #   thumbs that keeps a one-finger drag from scrolling the page along the
      #   track and leaves pinch-zoom working. Chromium sets pinch-zoom and its
      #   test pinches across the track and checks that the page zoomed. A test
      #   of the polyfill cannot observe a browser's pinch zoom reliably, so the
      #   steps check what the polyfill controls: the touch-action value and the
      #   second input's value. The second finger is a second pointer during a
      #   press, which the polyfill ignores, so the second thumb cannot move.
      #   The steps do not check the first input's value. The first finger's
      #   drag can move the first thumb before the browser takes the gesture
      #   as a pinch and cancels the drag, and a cancelled drag keeps the
      #   values it already set. Chromium's test checks neither value.
      # Sources:
      #   Minutes: https://www.w3.org/2026/08/27-openui-minutes.html
      #   Open UI: https://github.com/openui/open-ui/issues/1461
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-multitouch.tentative.html#37

  Rule: Direction and position on the track

    @prototype-only @untested
    Scenario: In a right-to-left rangegroup the track starts at its right end
      Given a rangegroup with dir="rtl", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      When I press the track 40% of the way from its right end
      And I release the pointer
      Then the first input has the value 400

      # Notes:
      #   Chromium measures the pointer from the inline start, which is the
      #   right end in right-to-left text, as a native range input does. The
      #   group owns the direction and a child's own writing mode is ignored
      #   (Open UI issue 1525, resolved on 8 October 2026). Upstream has not
      #   said which end the track starts from, so the prototype's choice
      #   stands, and docs/upstream-notes.md drafts the question.
      # Sources:
      #   Minutes: https://www.w3.org/2026/10/08-openui-minutes.html
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#781

    @prototype-only @untested
    Scenario: Each thumb is drawn at its value's share of the rangegroup's range
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      Then the centre of the first thumb is within 1 pixel of the point 25% of the way from the track's left end
      And the centre of the second thumb is within 1 pixel of the point 75% of the way from the track's left end

      # Notes:
      #   Chromium places a thumb at its value's fraction of the group's range
      #   along the track, counted from the inline start, and the polyfill puts
      #   each real input on its thumb, so that touch exploration, a magnifier
      #   and voice control land on the visible thumb.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#120

    @prototype-only @untested
    Scenario: In a right-to-left rangegroup each thumb's position is measured from the track's right end
      Given a rangegroup with dir="rtl", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 250 and 750
      Then the centre of the first thumb is within 1 pixel of the point 25% of the way from the track's right end

      # Notes:
      #   Chromium measures the thumb's position from the inline start, so the
      #   same values sit mirrored in right-to-left text.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1456

    @undefined-upstream @untested
    Scenario: A thumb is drawn at least 24 by 24 CSS pixels
      Given a rangegroup with min="0" and max="1000"
      And the rangegroup holds one range input with step="10" and the value 250
      Then the drawn thumb is 24 CSS pixels wide and 24 CSS pixels high

      # Notes:
      #   No source defines a default thumb size. Chromium draws a thumb 16
      #   pixels across with an invisible hit area of 36 pixels. The plan calls
      #   that size a placeholder in the prototype, and the change itself
      #   contains no such comment. The plan draws 24 pixels, which meets the
      #   target-size criterion (success criterion 2.5.8) of the Web Content
      #   Accessibility Guidelines (WCAG) 2.2 without relying on an invisible
      #   area.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#173

  Rule: Dragging an interval, an option that arrives after the first release

    The plan moves interval dragging to a phase after the first release. The
    attribute that switches it on is written interaction="range" here, but its
    name is a working name that Open UI has not settled (issue 1460), so this
    spelling may change. In this mode an "interval" is the stretch of track
    between two neighbouring thumbs, and a press on the track never moves a
    single thumb. Pressing a thumb itself still moves that one thumb.

    @explainer-only @untested
    Scenario: With interaction="range", a press on the track between two thumbs and a drag moves both thumbs and keeps their distance
      The pointer travels 20% of the track, which stands for 200, so both inputs
      rise by 200.

      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 400
      When I press the track 30% of the way from its left end
      And I drag to 50% of the way from its left end
      Then the first input has the value 400
      And the second input has the value 600

      # Notes:
      #   The Open UI meeting of 10 September 2026 resolved to build a prototype
      #   in which dragging a segment replaces moving a thumb by a track click.
      #   The explainer describes the rules asserted here and calls them
      #   resolved, but the resolution's own words do not state them, so this
      #   scenario has no resolution of its own. Chromium keeps the pressed
      #   point as the reference and shifts both thumbs by how far the pointer
      #   has travelled, behind its own flag.
      # Sources:
      #   Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L717
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1201

    @prototype-only @untested
    Scenario: With interaction="range", a dragged interval stops when one of its thumbs reaches the end of the track
      The second input can rise by 600, from 400 to the max of 1000. The first
      input rises by the same 600, to 800, so the two stay 200 apart.

      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 400
      When I press the track 30% of the way from its left end
      And I drag past the right end of the track
      Then the first input has the value 800
      And the second input has the value 1000

      # Notes:
      #   The shift is limited so that both thumbs stay inside the group's
      #   range, and the distance between them stays the same.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#310

    @explainer-only @untested
    Scenario: With interaction="range", a press on the track outside every interval moves the nearest interval so that its centre is under the pointer
      The interval from 200 to 400 has its centre at 300. The press asks for the
      value 800, which is 500 higher, so both inputs rise by 500.

      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 400
      When I press the track 80% of the way from its left end
      Then the first input has the value 700
      And the second input has the value 900

      # Notes:
      #   The explainer says a press before the first thumb or after the last
      #   moves the nearest interval instead, and dragging continues from there.
      #   The Open UI meeting's resolution does not state this rule. Chromium
      #   shifts the pair at once by the distance from the interval's centre to
      #   the pointer.
      # Sources:
      #   Minutes: https://www.w3.org/2026/09/10-openui-minutes.html
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L718
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1214

    @prototype-only @untested
    Scenario: With interaction="range", a dragged interval stops at the thumb next to it
      The press lands between the second input, at 300, and the third, at 700.
      The drag to the left end asks for a move of 500 down. With no stepbetween
      the second input may come down to the first input's value, 100. That is
      200 lower, so the third input comes down by 200 too.

      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds three range inputs with step="10" and the values 100, 300 and 700
      When I press the track 50% of the way from its left end
      And I drag to the left end of the track
      Then the second input has the value 100
      And the third input has the value 500
      And the first input still has the value 100

      # Notes:
      #   Neighbouring thumbs limit the pair, so an interval never squashes
      #   against its neighbour or jumps past it. With no stepbetween the gap is
      #   0, so the second thumb stops on the value of the first.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#946
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2690

    @prototype-only @untested
    Scenario: With interaction="range", a dragged interval moves in steps that fit both of its inputs
      The smallest number that is a multiple of both steps, 10 and 25, is 50.

      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds a first range input with step="10" and the value 200
      And the rangegroup holds a second range input with step="25" and the value 400
      When I press the track 30% of the way from its left end
      And I drag in small movements
      Then both inputs only ever change by multiples of 50

      # Notes:
      #   Chromium moves the pair by a multiple of a step that both inputs
      #   accept: the smallest value that is a multiple of both steps.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#101
      #   Chromium, its test: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#2722

    @explainer-only @untested
    Scenario: With interaction="range", a press on the track does nothing when fewer than two thumbs are enabled
      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds a first range input with step="10" and the value 200
      And the rangegroup holds a second range input with the disabled attribute, step="10" and the value 400
      When I press the track 60% of the way from its left end
      Then the first input still has the value 200
      And the second input still has the value 400

      # Notes:
      #   The explainer says that this mode does not fall back to moving one
      #   thumb, because that would make the same markup behave differently
      #   depending on how many thumbs are enabled at that moment. Pressing a
      #   thumb itself, and the keyboard, still work, so no value becomes
      #   unreachable. The Open UI meeting's resolution does not state this
      #   rule. Chromium does the opposite: when no adjacent pair of enabled
      #   thumbs exists, its press falls back to moving the nearest enabled
      #   thumb. That follows from the code and no test covers it. Interval
      #   dragging belongs to a later issue, so the scenario is written to the
      #   explainer. The owner decided on 27 December 2026 that the polyfill
      #   follows the explainer here, because Open UI comes first where it
      #   states a rule (decision 6 in the README).
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L723
      #   Chromium, the interval search: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#884
      #   Chromium, the fallback: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1164

    @prototype-only @untested
    Scenario: With interaction="range", a dragged interval fires an input event on each of its inputs, first input first, and a change event on each when the drag ends
      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 400
      When I press the track 30% of the way from its left end
      And I drag to 50% of the way from its left end
      And I release the pointer
      Then the first input receives an input event, then the second input does
      And after the release the first input receives a change event, then the second input does

      # Notes:
      #   Chromium sets both values first and then dispatches one input event on
      #   each thumb in document order for every change, and one change event on
      #   each at the end of the drag.
      # Sources:
      #   Chromium: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#996
      #   Chromium, the end of the drag: https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1131

    @undefined-upstream @untested
    Scenario: With interaction="range", Shift with an arrow key moves both thumbs of the neighbouring interval by one step
      Given a rangegroup with interaction="range", min="0" and max="1000"
      And the rangegroup holds two range inputs with step="10" and the values 200 and 400
      When I focus the first input
      And I press Shift+Arrow Right
      Then the first input has the value 210
      And the second input has the value 410

      # Notes:
      #   The explainer describes Shift with an arrow key, or with Page Up or
      #   Page Down, as a keyboard counterpart to dragging an interval that the
      #   proof-of-concept offers. The thumb in the direction of travel picks
      #   the pair, the other pair is used when that one is missing or disabled,
      #   and the pair keeps its width. Without Shift an arrow key still moves a
      #   single thumb. With fewer than two enabled thumbs Shift with an arrow
      #   does nothing. The explainer says the right contract is still open on
      #   Open UI issue 1511, and Chromium's prototype has no code for it, so no
      #   source settles it. The Open UI meeting of 17 December 2026 discussed
      #   the issue and recorded no resolution. It weighed an extra tab stop
      #   between the two thumbs against a modifier key such as Shift, and an
      #   attribute against a new element for the interval, and it agreed only
      #   that moving an interval is something an author opts into. The issue
      #   stays on the agenda. The plan's interval module includes it as the
      #   explainer describes it. The numbers in the steps are an example of the
      #   explainer's rule, not a figure from any source.
      # Sources:
      #   Explainer: https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L336
      #   Open UI: https://github.com/openui/open-ui/issues/1511
      #   Minutes: https://www.w3.org/2026/12/17-openui-minutes.html
      #   Open UI, the discussion of 17 December 2026: https://github.com/openui/open-ui/issues/1511#issuecomment-7819069463
      #   Open UI, its summary: https://github.com/openui/open-ui/issues/1511#issuecomment-7833759756
