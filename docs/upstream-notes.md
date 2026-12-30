# Draft feedback for Open UI

These are drafts, written for the project owner to read, edit and post. Nothing here has been posted anywhere. The polyfill has no behaviour yet, so where a draft says what the polyfill does, it states the planned behaviour and says that it is planned. Open UI is the W3C community group that is designing the `<rangegroup>` element, and it keeps its proposal in an explainer and its questions in issues on `github.com/openui/open-ui`.

Each draft says whether an Open UI issue already covers it, so the owner knows where to post it. A search of the open and the closed Open UI issues for `rangegroup` and for the terms of each draft, made on 5 December 2026, produced the "covered by" column below, and a draft says "no issue found" when that search found none. A check on 8 December 2026 found three `rangegroup` issues updated since that search: issue 1541, which closed, and issues 1542 and 1550, which gained no comment. A check on 23 December 2026 found three resolutions and one new issue. The meeting of 10 December 2026 resolved issues 1542 and 1550, on which inputs take part across slots and shadow trees and on a `<datalist>` inside the group, and no draft below covers either subject. The meeting of 17 December 2026 resolved issue 1245: a child range that goes beyond the group's is an author error, and the new [issue 1559](https://github.com/openui/open-ui/issues/1559) asks what a browser does with such a thumb. Issue 1245 then closed, so draft 4 now names issue 1559 and draft 7 names a new issue only. A comment of 17 December 2026 on issue 1184, from the person who opened it, says that the issue should already be closed and asks for new issues with dedicated questions, so drafts 1 and 2 now go in new issues, and so does draft 3, which shares draft 2's destination. A check on 30 December 2026 found no change to the explainer, to Chromium's prototype or to any `rangegroup` issue since 23 December. On 27 December 2026 the owner decided that the polyfill follows Chromium's prototype wherever Open UI states no rule, so drafts 1, 2 and 3 no longer describe a different plan for the polyfill. The evidence for every draft is in the [behaviour reference](behaviour/README.md), which is written against [explainer commit `e6d1c1ee`](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L1) and [Chromium change 8620854 at patch set 2](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2).

In the drafts, "Chromium's prototype" is the unmerged Chromium code change that implements the element, a "thumb" is one `<input type="range">` inside the group, and the "gap" is the value of the group's `stepbetween` attribute.

| #   | Draft                                                    | Covered by an existing issue                                                                                 |
| --- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| 1   | Which thumb a press picks when two thumbs share a value  | Partly, by [issue 1184](https://github.com/openui/open-ui/issues/1184)                                       |
| 2   | What happens when values already break the group's rules | Partly, by [issue 1184](https://github.com/openui/open-ui/issues/1184) and an open question in the explainer |
| 3   | Whether a script write to `value` is constrained         | Partly, by the same open question                                                                            |
| 4   | A child range that lies outside the group's              | Yes, [issue 1559](https://github.com/openui/open-ui/issues/1559), which follows the closed issue 1245        |
| 5   | A legend inside the group is invalid HTML                | Partly, by [issue 1541](https://github.com/openui/open-ui/issues/1541), which is closed                      |
| 6   | The range that a thumb reports to assistive technology   | No issue found                                                                                               |
| 7   | A change to the group's `min` or `max` rewrites a value  | No issue found                                                                                               |
| 8   | Form state restoration                                   | No issue found                                                                                               |
| 9   | The datalist arrow keys at the last option               | An open question in the explainer, no issue found                                                            |

## 1. Which thumb a press picks when two thumbs share a value

**Where to post.** A new Open UI issue that links [issue 1184](https://github.com/openui/open-ui/issues/1184), "Thumb collision handling". Issue 1184 is open, but a comment of 17 December 2026 on it, from the person who opened it, says it should already be closed and asks for new issues with dedicated questions. Issue 1184 asks which of two overlapping thumbs appears on top and how a pointer selects the other one. It does not ask which thumb a track press moves, so this draft adds the question.

**Draft.**

> The explainer says a press on the track moves the nearest thumb, and it does not say what "nearest" means when two thumbs share a value. For a press on the bare track, Chromium's prototype picks the first input in document order. With a gap of 0, take two thumbs at 0 on a track of 0 to 1000. A press 30% along the bare track picks the first thumb, which cannot move above the second thumb's value of 0, so the press moves nothing. At any shared value, a press on the bare track on the side that the first thumb cannot reach moves nothing, for the same reason. A press on the stacked thumbs themselves is a different case: the thumbs have the same stacking level, so the browser's hit test gives the press to the later thumb. That last point is derived from the code and the styles, and no test covers it.
>
> The polyfill that this project is building plans to do what the prototype does. Another rule would be to pick the thumb that can move towards the pointer, for a press on the bare track. Under that rule, both thumbs at 0 and a press at 30% moves the second thumb to 300, and both thumbs at 1000 and a press at 70% moves the first thumb to 700. Would Open UI like to define this, so that browsers agree, and to define what a press on the stacked thumbs followed by a drag does?

**Evidence.** [pointer.feature](behaviour/pointer.feature), Chromium's tie rule ([html_range_group_element.cc line 848](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#848)) and the thumbs' shared stacking level ([html_range_group_element.cc line 1287](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#1287)).

## 2. What happens when values already break the group's rules

**Where to post.** A new Open UI issue that links [issue 1184](https://github.com/openui/open-ui/issues/1184), for the reason that draft 1 gives. The opening post of issue 1184 lists programmatic changes among its questions, and a comment of 26 November 2026 asks how a `stepbetween` that cannot be satisfied is handled. The explainer also lists programmatic constraint violations as an open question ([line 964](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L964)).

**Draft.**

> Markup can list thumbs out of order, a script can write one thumb past another, and a browser restores form values on reload. None of that goes through the group's rules, and nothing says what a key or a press does afterwards.
>
> Take a group of 0 to 1000 with a gap of 50, where the markup lists the first thumb at 900 and the second at 750. The first thumb's legal range is now 0 to 700, and the second thumb's is 950 to 1000. Chromium's prototype moves a thumb to its nearest legal value in whichever direction the key pointed, so End on the first thumb lowers it from 900 to 700, and Arrow Left on the second thumb raises it from 750 to 950. Six of the twelve keys on this example move a thumb against the key.
>
> The polyfill that this project is building does the same. Another rule would be to refuse a move whose nearest legal value lies on the opposite side of the current value from the request. Under that rule, Arrow Left on the first thumb gives 700, which puts the pair back in order, and Arrow Left on the second thumb is refused. Which rule does Open UI want?

**Evidence.** The twelve-key table in [the README](behaviour/README.md#what-chromium-does-with-values-that-are-out-of-order), the resolver ([range_group_constraint_resolver.cc line 247](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247)) and the key handling ([range_input_type.cc line 316](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#316)).

## 3. Whether a script write to `value` is constrained

**Where to post.** A new Open UI issue: either the same one as draft 2, or a second one that also links [issue 1184](https://github.com/openui/open-ui/issues/1184). The explainer lists the question ([line 964](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L964)), and a search of the Open UI issues on 5 December 2026 found no issue that asks it for a write to `input.value`.

**Draft.**

> Nothing says whether `input.value = 900` is held to the group's rules. Chromium's prototype leaves the write as written: its tests write 80 to the first input and 20 to the second one and keep both values ([rangegroup-pseudo-dynamics.tentative.html line 177](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/web_tests/wpt_internal/rangegroup/rangegroup-pseudo-dynamics.tentative.html#177)). The prototype's own `setRangeValue` method on the group behaves differently: it sends the request through the group's rules and gives the nearest legal value ([html_range_group_element.cc line 280](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#280)). Is the difference intended?
>
> A related case is a write beyond the group's range. A group of 0 to 1000 holds an input with its own `max="2000"`. In Chromium's prototype a script write of 1500 stays 1500, because the code leaves the input's own attributes alone, and the polyfill that this project is building plans to do the same. That result is derived from the code and no test covers it. A script write beyond the group's range should either be clamped or not, in every browser.

**Evidence.** [script-writes.feature](behaviour/script-writes.feature), and the input's own range ([range_input_type.cc line 198](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_input_type.cc#198)).

## 4. A child range that lies outside the group's

**Where to post.** [Issue 1559](https://github.com/openui/open-ui/issues/1559), "Define behavior for out-of-bounds child inputs ('broken thumb')", which is open. It follows [issue 1245](https://github.com/openui/open-ui/issues/1245), "Attribute disagreements", which resolved on 17 December 2026 that a child range beyond the group's is an author error, and closed on 18 December 2026. Issue 1559 already lists four options for what a browser does with such a thumb, so this draft only adds what the prototype does.

**Draft.**

> For the example in this issue, where a thumb's own range does not overlap the group's, Chromium's prototype finds no legal value and refuses every request. A key changes nothing and fires no event, a pointer move is ignored, and `setRangeValue` throws an `InvalidStateError`. The polyfill that this project is building plans to do the same, so a thumb whose range is 200 to 300 in a group of 0 to 100 would not move. If Open UI prefers one of the options in this issue, such as pinning the thumb to the closest edge of the group's track, the prototype and the polyfill would change together.

**Evidence.** [constraints.feature](behaviour/constraints.feature), and the resolver ([range_group_constraint_resolver.cc line 247](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/range_group_constraint_resolver.cc#247)).

## 5. A legend inside the group is invalid HTML

**Where to post.** The explainer already says the change is needed ([line 268](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L268)), and [issue 1541](https://github.com/openui/open-ui/issues/1541) covered the content model. That issue resolved on 19 November 2026 that a legend's descendants should be phrasing content and not interactive elements, and it closed on 7 December 2026 when Open UI pull request 1553 added a content model to the explainer ([line 171](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L171)). The content model allows the legend as the group's first element child, so this note needs a new Open UI issue. A search of the `whatwg/html` issues on 5 December 2026 found no issue that asks for `<legend>` as the first child of `<rangegroup>`, so the owner decides whether to open one.

**Draft.**

> A `<legend>` as the first child of `<rangegroup>` is invalid HTML today, because the HTML standard allows a `<legend>` only as the first child of a `<fieldset>` or an `<optgroup>` ([the legend element](https://html.spec.whatwg.org/multipage/form-elements.html#the-legend-element)). The explainer's own examples use that form. A page that validates has to wrap the group in a `<fieldset>` and put the legend there, and the group is then named through `aria-labelledby`. A validator still reports the `<rangegroup>` tag itself, which no polyfill can avoid. This project's examples use the `<fieldset>` form for that reason. Could the explainer say which form it recommends before the content model change lands?

**Evidence.** [naming.feature](behaviour/naming.feature) and [the limits page](limits.md).

## 6. The range that a thumb reports to assistive technology

**Where to post.** No issue found. A new issue in `openui/open-ui` would carry it.

**Draft.**

> The explainer says each thumb announces its effective range, which is its own range overlapped with the group's ([line 340](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L340)). Chromium's prototype reports something narrower: the range the thumb can reach right now, which includes the neighbours and the gap. With a group of 0 to 100, a gap of 10 and inputs at 25 and 75 on step 5, Chromium reports 0 to 65 and 35 to 100, where the explainer's wording gives 0 to 100 for both. An author's `aria-valuemin` and `aria-valuemax` win in Chromium. When the input's value lies outside the interval that Chromium works out, Chromium reports the input's own range instead. Which one does Open UI want, and should the explainer say so?

**Evidence.** [naming.feature](behaviour/naming.feature), the range that Chromium reports ([ax_node_object.cc line 4849](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_node_object.cc#4849)), the rule that an author's `aria-valuemin` and `aria-valuemax` win ([ax_node_object.cc line 4842](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_node_object.cc#4842)) and the test of the fallback ([ax_object_test.cc line 540](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/modules/accessibility/ax_object_test.cc#540)).

## 7. A change to the group's `min` or `max` rewrites a value

**Where to post.** No issue found. A new issue would carry it, because [issue 1245](https://github.com/openui/open-ui/issues/1245), which this note named as the other place before, closed on 18 December 2026.

**Draft.**

> When the group's `min` or `max` changes, Chromium's prototype checks every input's value against its own range again. In a group of 0 to 1000 with an input at 900, setting the group's `max` to 600 gives 600. Setting the `max` back to 1000 afterwards leaves the value at 600, because the code reads the current value back and nothing records the earlier 900. That last step is derived from the code, and no test checks it. The one test that watches for events changes the group's bounds without changing any value, so no test shows whether a rewritten value fires an event ([html_range_group_element_test.cc line 1806](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element_test.cc#1806)). Is a silent rewrite of a value intended, and should the value come back when the range widens?

**Evidence.** [constraints.feature](behaviour/constraints.feature), and the handler for a change to the group's bounds ([html_input_element.cc line 2127](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_input_element.cc#2127)).

## 8. Form state restoration

**Where to post.** No issue found. This one may belong to a Chromium review comment instead.

**Draft.**

> A browser restores the values of form controls on reload and on back navigation, and fires no event when it does. Chromium's prototype has no code that saves or restores a group's state, and its files do not show what the inputs hold afterwards. Because the restored values never go through the group's rules, they can break the order or the gap. Is there a test for a restored group?

**Evidence.** [forms.feature](behaviour/forms.feature).

## 9. The datalist arrow keys at the last option

**Where to post.** The explainer lists keyboard snapping as an open question ([line 967](https://github.com/openui/open-ui/blob/e6d1c1ee03ce315b12d2fcd7153b3d1678d32272/site/src/pages/components/enhanced-range-input.explainer.mdx?plain=1#L967)), and a search of the Open UI issues on 5 December 2026 found no issue for it.

**Draft.**

> With a datalist attached, Chromium's prototype moves an arrow key to the next option that the group's rules allow the thumb. When the rules allow the thumb at least one option and none lies in that direction, it leaves the value alone and does not fall back to stepping by the input's step. It steps by the input's step only when the rules allow the thumb no option at all. With options 0, 100, 1000 and 10000 and the first thumb at 100, a second thumb at 1000 and a gap of 1, Arrow Right on the first thumb does nothing, because 0 and 100 are allowed and 1000 is out of reach. Should the key do nothing in that case, as it does today, or step?

**Evidence.** [datalist.feature](behaviour/datalist.feature), and the key handling for options ([html_range_group_element.cc line 655](https://chromium-review.googlesource.com/c/chromium/src/+/8620854/2/third_party/blink/renderer/core/html/forms/html_range_group_element.cc#655)).
