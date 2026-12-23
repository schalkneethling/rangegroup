/*
 * The constraint resolver: given the value a thumb is asked to take, work out
 * the nearest value the group's rules allow.
 *
 * This module is arithmetic only. It never touches the page, so the code that
 * reads attributes and writes values calls it with plain numbers.
 *
 * The rules follow Chromium's prototype (change 8620854, patch set 2,
 * range_group_constraint_resolver.cc and html_range_group_element.cc), with one
 * addition from this project's plan: a request never moves a thumb the
 * opposite way. docs/behaviour/resolver.feature states each rule.
 *
 * Every number is turned into a whole number of the smallest decimal unit in
 * play before any arithmetic, and BigInt does the arithmetic. A request for
 * 0.30000000000000004 on steps of 0.1 is 3.0000000000000004 steps, which
 * rounds to 3 steps, and 3 steps is exactly 0.3. JavaScript numbers alone
 * would drift: 0.3 - 0.1 is 0.19999999999999998.
 */

/** The group's own attributes, as numbers. */
export interface Group {
  /** The group's `min`, or `null` when it has none. */
  readonly min: number | null;
  /** The group's `max`, or `null` when it has none. */
  readonly max: number | null;
  /** The smallest distance between two neighbouring thumbs, from `stepbetween`. Never negative. */
  readonly gap: number;
}

/** One range input of the group. The inputs are listed in the order they appear in the markup. */
export interface Participant {
  /** The value the input holds before the request. */
  readonly value: number;
  /** The input's own `min`, before the group narrows it. */
  readonly min: number;
  /** The input's own `max`, before the group narrows it. */
  readonly max: number;
  /** The distance between two allowed values, or `null` for `step="any"`. */
  readonly step: number | null;
  /** The value the steps count from. */
  readonly stepBase: number;
}

/** The lowest and the highest value a thumb may take. */
export interface LegalRange {
  readonly min: number;
  readonly max: number;
}

/** The group's attributes as written, with `null` for an attribute that is missing. */
export interface GroupAttributes {
  readonly min: string | null;
  readonly max: string | null;
  readonly stepbetween: string | null;
}

/** A range input's attributes as written, with `null` for an attribute that is missing. */
export interface ParticipantAttributes {
  readonly min: string | null;
  readonly max: string | null;
  readonly step: string | null;
  /** The `value` attribute, which the steps count from when neither the input nor the group has a `min`. */
  readonly defaultValue: string | null;
  /**
   * The input's `value` property before the request. Inside an `input` event
   * the property already holds the requested value, so read it earlier.
   */
  readonly value: string;
}

/** Everything `resolve()` works with, as whole numbers of 10 to the power of minus `places`. */
interface Problem {
  readonly places: number;
  readonly requested: bigint;
  readonly current: bigint;
  /** The value of every other thumb. */
  readonly others: readonly bigint[];
  readonly gap: bigint;
  /** The range the thumb's own attributes, the group and the two neighbours leave it. */
  readonly lo: bigint;
  readonly hi: bigint;
  readonly stepBase: bigint;
  readonly step: bigint | null;
}

type Stretch = readonly [lo: bigint, hi: bigint];

/*
 * HTML's "valid floating-point number". Chromium, Firefox and WebKit all read
 * a text of this shape in the min, max and step of a range input, and all
 * count " 10", "+10" and "10px" as missing. They disagree on two shapes that
 * this pattern refuses: WebKit reads "10.", and Chromium and WebKit read
 * "5.e1".
 */
const VALID_NUMBER = /^-?(?:\d+(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?$/;

const DEFAULT_MIN = 0;
const DEFAULT_MAX = 100;
const DEFAULT_STEP = 1;

/** Reads an attribute as a number, or returns `null` when it is missing or not a number. */
export function parseNumber(text: string | null): number | null {
  if (text === null || !VALID_NUMBER.test(text)) {
    return null;
  }

  const parsed = Number(text);

  // Adding 0 turns -0 into 0.
  return Number.isFinite(parsed) ? parsed + 0 : null;
}

/**
 * Reads the group's attributes. A `stepbetween` that is missing, not a number
 * or negative is 0.
 *
 * A `max` below the `min` stays as written here. `resolve()` and
 * `legalRange()` treat it as equal to the `min`.
 */
export function parseGroup(attributes: GroupAttributes): Group {
  return {
    min: parseNumber(attributes.min),
    max: parseNumber(attributes.max),
    gap: Math.max(0, parseNumber(attributes.stepbetween) ?? 0),
  };
}

/**
 * Reads one range input's attributes as the author wrote them.
 *
 * An input that leaves out `min` or `max` takes the group's, and then the
 * usual 0 and 100. Its steps count from its own `min`, then the group's `min`,
 * then its `value` attribute, then 0.
 */
export function parseParticipant(attributes: ParticipantAttributes, group: Group): Participant {
  const ownMin = parseNumber(attributes.min);
  const min = ownMin ?? group.min ?? DEFAULT_MIN;
  const step = parseNumber(attributes.step) ?? DEFAULT_STEP;

  return {
    value: parseNumber(attributes.value) ?? Number.NaN,
    min,
    max: Math.max(min, parseNumber(attributes.max) ?? group.max ?? DEFAULT_MAX),
    step: attributes.step?.toLowerCase() === "any" ? null : step > 0 ? step : DEFAULT_STEP,
    stepBase: ownMin ?? group.min ?? parseNumber(attributes.defaultValue) ?? 0,
  };
}

/**
 * Returns the nearest value to `requested` that the group's rules allow the
 * thumb at `index`, or `null` when the thumb may not move there.
 *
 * The result is `null` in four cases: the rules allow the thumb no value at
 * all, the nearest allowed value lies on the opposite side of the thumb's
 * current value from the request, an argument is not a usable number, or the
 * nearest allowed value has more digits than a JavaScript number holds.
 *
 * A result equal to the thumb's current value means the thumb stays put.
 */
export function resolve(
  requested: number,
  index: number,
  participants: readonly Participant[],
  group: Group,
): number | null {
  const problem = prepare(requested, index, participants, group);

  if (problem === null) {
    return null;
  }

  const nearest = nearestLegalValue(problem);

  if (nearest === null) {
    return null;
  }

  const { current } = problem;
  const movesAgainstTheRequest =
    (problem.requested > current && nearest < current) ||
    (problem.requested < current && nearest > current);

  return movesAgainstTheRequest ? null : fromScaled(nearest, problem.places);
}

/**
 * Returns the range the thumb at `index` may move in now, with both ends on
 * the thumb's steps. The result is `null` when the rules allow the thumb no
 * value, and when an end of the range has more digits than a JavaScript number
 * holds.
 *
 * The range runs from the previous thumb plus the gap to the next thumb minus
 * the gap, inside the thumb's own range and the group's. When the values
 * already break the group's order, a thumb that is not a neighbour can cut a
 * stretch out of this range. `resolve()` accounts for that, and this function
 * does not. The thumb's current value may lie outside the range.
 */
export function legalRange(
  index: number,
  participants: readonly Participant[],
  group: Group,
): LegalRange | null {
  const problem = prepare(0, index, participants, group);

  if (problem === null) {
    return null;
  }

  const ends = alignToSteps([problem.lo, problem.hi], problem);

  if (ends === null) {
    return null;
  }

  const min = fromScaled(ends[0], problem.places);
  const max = fromScaled(ends[1], problem.places);

  return min === null || max === null ? null : { min, max };
}

/** Checks the arguments and turns them into whole numbers of one shared decimal unit. */
function prepare(
  requested: number,
  index: number,
  participants: readonly Participant[],
  group: Group,
): Problem | null {
  const target = participants[index];

  if (target === undefined) {
    return null;
  }

  // A group with no min or max uses the thumb's own, and a max below the min counts as the min.
  const groupMin = group.min ?? target.min;
  const groupMax = Math.max(groupMin, group.max ?? target.max);
  const gap = Math.max(0, group.gap);
  const step = target.step ?? DEFAULT_STEP;
  const numbers = [
    requested,
    gap,
    step,
    target.stepBase,
    groupMin,
    groupMax,
    target.min,
    target.max,
    ...participants.map((participant) => participant.value),
  ];

  if (!numbers.every(Number.isFinite) || step <= 0) {
    return null;
  }

  const places = Math.max(...numbers.map(decimalPlaces));
  const [
    scaledRequested,
    scaledGap,
    scaledStep,
    stepBase,
    scaledGroupMin,
    scaledGroupMax,
    min,
    max,
    ...values
  ] = numbers.map((number) => toScaled(number, places));

  let lo = largest(scaledGroupMin, min);
  let hi = smallest(scaledGroupMax, max);

  if (index > 0) {
    lo = largest(lo, values[index - 1] + scaledGap);
  }

  if (index < values.length - 1) {
    hi = smallest(hi, values[index + 1] - scaledGap);
  }

  return {
    places,
    requested: scaledRequested,
    current: values[index],
    others: values.filter((_, position) => position !== index),
    gap: scaledGap,
    lo,
    hi,
    stepBase,
    step: target.step === null ? null : scaledStep,
  };
}

/**
 * Picks the nearest legal value to the request. Each stretch offers its
 * nearest value. Of two that are equally near, the one that equals the request
 * rounded to the steps wins, and otherwise the lower one wins.
 */
function nearestLegalValue(problem: Problem): bigint | null {
  const { requested, stepBase, step } = problem;
  const rounded =
    step === null ? requested : stepBase + divideAndRound(requested - stepBase, step) * step;
  let best: bigint | null = null;

  // The stretches come lowest first, so `best` is always the lower of two candidates.
  for (const stretch of legalStretches(problem)) {
    const ends = alignToSteps(stretch, problem);

    if (ends === null) {
      continue;
    }

    const candidate = largest(ends[0], smallest(rounded, ends[1]));

    if (best === null) {
      best = candidate;
      continue;
    }

    // No value on the steps is nearer to the request than `rounded`, so a
    // candidate that equals it is at least as near as `best`.
    if (distance(candidate, requested) < distance(best, requested) || candidate === rounded) {
      best = candidate;
    }
  }

  return best;
}

/**
 * Splits the thumb's range into the stretches where it keeps the gap from
 * every other thumb. Each other thumb cuts out the values nearer to it than
 * the gap. The two ends of a cut-out stay legal, because two thumbs may be
 * exactly the gap apart.
 */
function legalStretches({ lo, hi, gap, others }: Problem): Stretch[] {
  const cutOuts = others
    .map((value): Stretch => [value - gap, value + gap])
    .sort((first, second) => Number(first[0] - second[0]));
  const stretches: Stretch[] = [];
  let cursor = lo;

  // A cut-out that starts below the cursor, or a cursor that has passed `hi`,
  // gives a stretch whose start is above its end. alignToSteps() drops those.
  for (const [start, end] of cutOuts) {
    stretches.push([cursor, smallest(start, hi)]);
    cursor = largest(cursor, end);
  }

  stretches.push([cursor, hi]);

  return stretches;
}

/**
 * Moves both ends of a stretch inwards onto the thumb's steps. Returns `null`
 * when the stretch holds no step, or when its start is above its end.
 */
function alignToSteps([lo, hi]: Stretch, { stepBase, step }: Problem): Stretch | null {
  const first = step === null ? lo : stepBase - divideAndFloor(stepBase - lo, step) * step;
  const last = step === null ? hi : stepBase + divideAndFloor(hi - stepBase, step) * step;

  return first > last ? null : [first, last];
}

/** Division that rounds down. BigInt's own division rounds towards zero. The divisor is positive. */
function divideAndFloor(dividend: bigint, divisor: bigint): bigint {
  // BigInt's % takes the sign of the dividend. This turns it into the distance
  // down to the nearest multiple of the divisor.
  const remainder = ((dividend % divisor) + divisor) % divisor;

  return (dividend - remainder) / divisor;
}

/** Division that rounds to the nearest whole number, and a half away from zero. The divisor is positive. */
function divideAndRound(dividend: bigint, divisor: bigint): bigint {
  // BigInt's division drops the fraction, so half a divisor added on the
  // dividend's side of zero rounds the result.
  const half = dividend < 0n ? -divisor : divisor;

  return (dividend * 2n + half) / (divisor * 2n);
}

function distance(first: bigint, second: bigint): bigint {
  return first > second ? first - second : second - first;
}

function largest(first: bigint, second: bigint): bigint {
  return first > second ? first : second;
}

function smallest(first: bigint, second: bigint): bigint {
  return first < second ? first : second;
}

/**
 * Splits a number into its digits and a power of ten, from the shortest text
 * that reads back as the same number: 12.5 is "125" and -1, 1e-7 is "1" and -7.
 */
function decimalParts(number: number): { digits: string; power: number } {
  const [mantissa, exponent] = String(Math.abs(number)).split("e");
  const [whole, fraction = ""] = mantissa.split(".");

  return { digits: whole + fraction, power: Number(exponent ?? 0) - fraction.length };
}

/** The number of digits after the decimal point. */
function decimalPlaces(number: number): number {
  return Math.max(0, -decimalParts(number).power);
}

/** The number as a whole count of 10 to the power of minus `places`. */
function toScaled(number: number, places: number): bigint {
  const { digits, power } = decimalParts(number);

  return BigInt(Math.sign(number)) * BigInt(digits) * 10n ** BigInt(power + places);
}

/**
 * Turns a scaled whole number back into a number, or returns `null` when no
 * JavaScript number holds it. 1000000000000000.03 has 18 digits and becomes
 * 1000000000000000, which is a different value and may lie off the steps, so
 * the result is checked by scaling it again.
 */
function fromScaled(scaled: bigint, places: number): number | null {
  const digits = distance(scaled, 0n)
    .toString()
    .padStart(places + 1, "0");
  const point = digits.length - places;
  const text = `${digits.slice(0, point)}.${digits.slice(point)}`;
  const number = Number(scaled < 0n ? `-${text}` : text);

  // The shortest text for `number` never has more decimal places than `text`
  // has, because `text` is itself one way to write `number`. So toScaled() is
  // never asked for a negative power of ten here.
  return toScaled(number, places) === scaled ? number : null;
}
