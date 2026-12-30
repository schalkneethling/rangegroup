import { readFileSync } from "node:fs";

import { describe, expect, test } from "vite-plus/test";

import {
  legalRange,
  parseGroup,
  parseNumber,
  parseParticipant,
  resolve,
  type Group,
  type Participant,
} from "./resolver.ts";

function group(min: number | null, max: number | null, gap = 0): Group {
  return { min, max, gap };
}

/** A thumb whose own range is 0 to 1000 with steps of 10 from its min, unless `own` says otherwise. */
function thumb(value: number, own: Partial<Omit<Participant, "value">> = {}): Participant {
  const min = own.min ?? 0;
  return {
    value,
    min,
    max: own.max ?? 1000,
    step: own.step === undefined ? 10 : own.step,
    stepBase: own.stepBase ?? min,
  };
}

function thumbs(values: number[], own: Partial<Omit<Participant, "value">> = {}): Participant[] {
  return values.map((value) => thumb(value, own));
}

describe("resolve: a thumb stays the gap away from its neighbours", () => {
  test.each([
    {
      name: "the first thumb stops the gap below the second",
      index: 0,
      requested: 900,
      result: 700,
    },
    { name: "the second thumb stops the gap above the first", index: 1, requested: 0, result: 300 },
    { name: "the first thumb has no neighbour below it", index: 0, requested: 0, result: 0 },
    { name: "the last thumb has no neighbour above it", index: 1, requested: 1000, result: 1000 },
    { name: "a request the rules allow is kept", index: 0, requested: 480, result: 480 },
  ])("$name", ({ index, requested, result }) => {
    expect(resolve(requested, index, thumbs([250, 750]), group(0, 1000, 50))).toBe(result);
  });

  test("with a gap of 0 two thumbs may share a value and may not cross", () => {
    const pair = thumbs([400, 400]);

    expect(resolve(500, 0, pair, group(0, 1000))).toBe(400);
    expect(resolve(300, 1, pair, group(0, 1000))).toBe(400);
  });

  test("a thumb between two others stays the gap away from both", () => {
    const three = thumbs([10, 50, 90], { max: 100, step: 1 });

    expect(resolve(15, 1, three, group(0, 100, 20))).toBe(30);
    expect(resolve(85, 1, three, group(0, 100, 20))).toBe(70);
  });

  test("the one gap applies to every pair of neighbours", () => {
    const three = thumbs([100, 300, 700]);

    expect(resolve(1000, 1, three, group(0, 1000, 50))).toBe(650);
    expect(resolve(0, 1, three, group(0, 1000, 50))).toBe(150);
  });

  test("the gap has no effect on a single thumb", () => {
    expect(resolve(1000, 0, thumbs([250]), group(0, 1000, 50))).toBe(1000);
  });

  test("a decimal gap is subtracted without floating-point drift", () => {
    // 0.3 - 0.1 is 0.19999999999999998 in binary floating point.
    const pair = thumbs([0, 0.3], { max: 1, step: null });

    expect(resolve(1, 0, pair, group(0, 1, 0.1))).toBe(0.2);
  });
});

describe("resolve: a thumb's range is the overlap of its own range and the group's", () => {
  test.each([
    { groupMin: 0, groupMax: 100, min: 0, max: 200, requested: 180, result: 100 },
    { groupMin: 0, groupMax: 100, min: 0, max: 70, requested: 90, result: 70 },
    { groupMin: 10, groupMax: 90, min: 0, max: 100, requested: 5, result: 10 },
    { groupMin: 10, groupMax: 90, min: 40, max: 60, requested: 95, result: 60 },
    { groupMin: 10, groupMax: 90, min: 40, max: 60, requested: 5, result: 40 },
  ])(
    "group $groupMin to $groupMax, thumb $min to $max, request $requested gives $result",
    ({ groupMin, groupMax, min, max, requested, result }) => {
      const one = [thumb(50, { min, max, step: 1 })];

      expect(resolve(requested, 0, one, group(groupMin, groupMax))).toBe(result);
    },
  );

  test.each([250, 0, 1000])(
    "a thumb whose range lies outside the group's has no legal value (request %d)",
    (requested) => {
      const one = [thumb(250, { min: 200, max: 300, step: 1 })];

      expect(resolve(requested, 0, one, group(0, 100))).toBeNull();
    },
  );

  test("a thumb whose range lies below the group's has no legal value", () => {
    expect(resolve(50, 0, [thumb(50, { min: 0, max: 100, step: 1 })], group(200, 300))).toBeNull();
  });

  test("a group with no min or max uses the thumb's own range", () => {
    const one = [thumb(50, { min: 0, max: 100, step: 1 })];

    expect(resolve(150, 0, one, group(null, null))).toBe(100);
    expect(resolve(-5, 0, one, group(null, null))).toBe(0);
  });

  test("a group with only a max, or only a min, limits that end alone", () => {
    const one = [thumb(50, { min: 0, max: 100, step: 1 })];

    expect(resolve(80, 0, one, group(null, 50))).toBe(50);
    expect(resolve(-5, 0, one, group(null, 50))).toBe(0);
    expect(resolve(5, 0, one, group(20, null))).toBe(20);
    expect(resolve(150, 0, one, group(20, null))).toBe(100);
  });

  test("a group max below its min is treated as equal to the min", () => {
    const one = [thumb(500, { step: 1 })];

    expect(resolve(900, 0, one, group(500, 100))).toBe(500);
    expect(resolve(0, 0, one, group(500, 100))).toBe(500);
  });

  test("a group max below the thumb's min, in a group with no min, leaves the thumb its own min", () => {
    // Chromium takes the thumb's min as the group's when the group has none,
    // and then raises the group's max to it. Derived from its code.
    const one = [thumb(250, { min: 200, max: 300, step: 1 })];

    expect(resolve(250, 0, one, group(null, 100))).toBe(200);
  });
});

describe("resolve: each thumb keeps its own steps", () => {
  test("the result is the highest step that does not pass the next thumb", () => {
    const pair = [thumb(3, { min: 3, max: 20, step: 5 }), thumb(12, { max: 20, step: 1 })];

    expect(resolve(20, 0, pair, group(0, 20))).toBe(8);
  });

  test("both ends of a range narrowed by the group line up with the thumb's steps", () => {
    const one = [thumb(13, { min: 3, max: 100, step: 5 })];

    expect(resolve(0, 0, one, group(10, 20))).toBe(13);
    expect(resolve(20, 0, one, group(10, 20))).toBe(18);
  });

  test.each([
    {
      name: "0.30000000000000004 on steps of 0.1",
      step: 0.1,
      requested: 0.30000000000000004,
      result: 0.3,
    },
    { name: "a count of 737 steps of 0.1", step: 0.1, requested: 73.7, result: 73.7 },
    { name: "a request between two steps of 0.1", step: 0.1, requested: 73.74, result: 73.7 },
    { name: "steps of 0.01", step: 0.01, requested: 0.07, result: 0.07 },
    { name: "a step written with an exponent", step: 1e-7, requested: 3.4e-7, result: 3e-7 },
    { name: "a halfway request on such a step", step: 1e-7, requested: 2.5e-7, result: 3e-7 },
  ])("steps are counted in decimal: $name", ({ step, requested, result }) => {
    const one = [thumb(0, { min: 0, max: 100, step })];

    expect(resolve(requested, 0, one, group(null, null))).toBe(result);
  });

  test("a very large step is counted exactly", () => {
    const one = [thumb(0, { min: 0, max: 1e22, step: 1e21 })];

    expect(resolve(1.4e21, 0, one, group(null, null))).toBe(1e21);
    expect(resolve(1.6e21, 0, one, group(null, null))).toBe(2e21);
  });

  test("the result keeps the decimal places of the step base when it has more than the step", () => {
    const one = [thumb(0.05, { min: 0.05, max: 1, step: 0.1 })];

    expect(resolve(0.17, 0, one, group(null, null))).toBe(0.15);
    expect(resolve(0.22, 0, one, group(null, null))).toBe(0.25);
  });

  test("steps count from the step base, which need not be the thumb's min", () => {
    const one = [thumb(5, { min: 0, max: 100, step: 2, stepBase: 5 })];

    expect(resolve(8.4, 0, one, group(null, null))).toBe(9);
    expect(resolve(0.2, 0, one, group(null, null))).toBe(1);
    expect(resolve(100, 0, one, group(null, null))).toBe(99);
  });

  test("steps below zero are counted from a negative min", () => {
    const one = [thumb(-50, { min: -100, max: 0, step: 10 })];

    expect(resolve(-44, 0, one, group(null, null))).toBe(-40);
    expect(resolve(-46, 0, one, group(null, null))).toBe(-50);
    expect(resolve(-300, 0, one, group(null, null))).toBe(-100);
  });

  test("a request below the step base goes to the lowest step in range", () => {
    expect(resolve(-7, 0, [thumb(50, { step: 10 })], group(0, 1000))).toBe(0);
  });

  test("with no step, a request inside the range is kept exactly", () => {
    const one = [thumb(0, { step: null })];

    expect(resolve(33.337, 0, one, group(0, 1000))).toBe(33.337);
    expect(resolve(1200, 0, one, group(0, 1000))).toBe(1000);
    expect(resolve(-3, 0, one, group(0, 1000))).toBe(0);
  });

  test("with no step, a thumb still stops the gap away from its neighbour", () => {
    const pair = [thumb(250, { step: null }), thumb(750)];

    expect(resolve(720.5, 0, pair, group(0, 1000, 50))).toBe(700);
  });

  test("a thumb with no step inside its range has no legal value", () => {
    const one = [thumb(50, { min: 0, max: 100, step: 1000, stepBase: 200 })];

    expect(resolve(50, 0, one, group(0, 100))).toBeNull();
  });
});

describe("resolve: a request exactly halfway between two legal values", () => {
  test.each([
    {
      name: "0.25 on steps of 0.1 from 0",
      min: 0,
      max: 1,
      step: 0.1,
      requested: 0.25,
      result: 0.3,
    },
    // 0.15 / 0.1 is 1.4999999999999998 in binary floating point.
    {
      name: "0.15 on steps of 0.1 from 0",
      min: 0,
      max: 1,
      step: 0.1,
      requested: 0.15,
      result: 0.2,
    },
    { name: "45 on steps of 10 from 0", min: 0, max: 100, step: 10, requested: 45, result: 50 },
    {
      name: "-45 on steps of 10 from -100",
      min: -100,
      max: 0,
      step: 10,
      requested: -45,
      result: -40,
    },
    {
      name: "-0.25 on steps of 0.1 from -1",
      min: -1,
      max: 0,
      step: 0.1,
      requested: -0.25,
      result: -0.2,
    },
  ])(
    "goes to the step further from the step base: $name",
    ({ min, max, step, requested, result }) => {
      const one = [thumb(min, { min, max, step })];

      expect(resolve(requested, 0, one, group(null, null))).toBe(result);
    },
  );

  test("below the step base, a halfway request goes to the lower step", () => {
    // Only a group that reaches below the step base can allow such a value.
    const one = [thumb(0, { min: -100, max: 100, step: 10, stepBase: 0 })];

    expect(resolve(-45, 0, one, group(null, null))).toBe(-50);
  });

  test("between two stretches of legal values, the lower stretch wins", () => {
    // The fourth thumb, at 40, splits the second thumb's range into 10 to 30 and 50 to 90.
    const four = thumbs([0, 40, 100, 40], { max: 100, step: 1 });

    expect(resolve(40, 1, four, group(0, 100, 10))).toBe(30);
  });

  test("between two stretches, the stretch that holds the request rounded to the steps wins first", () => {
    // The fourth thumb, at 45, splits the second thumb's range into 5 to 40 and 50 to 95.
    // On steps of 10 the request 45 rounds to 50, which is the start of the upper stretch.
    const four = thumbs([0, 20, 100, 45], { max: 100, step: 10 });

    expect(resolve(45, 1, four, group(0, 100, 5))).toBe(50);
  });
});

describe("resolve: stretches cut out around thumbs that are not neighbours", () => {
  test("the nearer stretch wins when the request is not halfway", () => {
    const four = thumbs([0, 40, 100, 40], { max: 100, step: 1 });

    expect(resolve(44, 1, four, group(0, 100, 10))).toBe(50);
    expect(resolve(36, 1, four, group(0, 100, 10))).toBe(30);
  });

  test("two thumbs on one value cut out the same stretch", () => {
    const five = thumbs([0, 40, 100, 40, 40], { max: 100, step: 1 });

    expect(resolve(40, 1, five, group(0, 100, 10))).toBe(30);
  });

  test("a stretch may be a single value", () => {
    // The first thumb leaves 10 and up, and the fourth, at 20, cuts out 10 to 30.
    const four = thumbs([0, 15, 100, 20], { max: 100, step: 1 });

    expect(resolve(12, 1, four, group(0, 100, 10))).toBe(10);
    expect(resolve(25, 1, four, group(0, 100, 10))).toBe(30);
  });

  test("the other thumbs may be listed in any order", () => {
    // The stretches for the second thumb are 10 to 20, 40 to 60 and 80 to 90.
    const five = thumbs([0, 50, 100, 70, 30], { max: 100, step: null });

    expect(resolve(50, 1, five, group(0, 100, 10))).toBe(50);
    expect(resolve(25.5, 1, five, group(0, 100, 10))).toBe(20);
    expect(resolve(74.5, 1, five, group(0, 100, 10))).toBe(80);
    expect(resolve(34, 1, five, group(0, 100, 10))).toBe(40);
  });

  test("cut-outs that overlap join into one", () => {
    // 30 cuts out 20 to 40 and 35 cuts out 25 to 45, which leaves 10 to 20 and 45 to 90.
    const five = thumbs([0, 50, 100, 30, 35], { max: 100, step: null });

    expect(resolve(42, 1, five, group(0, 100, 10))).toBe(45);
    expect(resolve(30, 1, five, group(0, 100, 10))).toBe(20);
  });

  test("a cut-out beyond the neighbour's limit adds no stretch", () => {
    // The third thumb, at 50, limits the second to 10 to 40. The fourth, at 80, lies beyond that.
    const four = thumbs([0, 20, 50, 80], { max: 100, step: 1 });

    expect(resolve(65, 1, four, group(0, 100, 10))).toBe(40);
  });

  test("a cut-out that covers the whole range leaves no legal value", () => {
    const three = [thumb(5, { max: 10, step: null }), thumb(20), thumb(5)];

    expect(resolve(5, 0, three, group(0, 10, 6))).toBeNull();
  });

  test("a stretch that holds none of the thumb's steps is passed over", () => {
    // The stretches are 10 to 15 and 35 to 90, and the steps of 20 are 20, 40, 60 and 80.
    const four = thumbs([0, 50, 100, 25], { max: 100, step: 20 });

    expect(resolve(12, 1, four, group(0, 100, 10))).toBe(40);
  });

  test("with a gap of 0 no stretch is cut out, so only the neighbours limit a thumb", () => {
    const four = thumbs([0, 40, 100, 40], { max: 100, step: 1 });

    expect(resolve(40, 1, four, group(0, 100))).toBe(40);
    expect(resolve(70, 1, four, group(0, 100))).toBe(70);
  });
});

describe("resolve: values that already break the group's rules", () => {
  // The first thumb, at 900, may only be 0 to 700. The second, at 750, may only be 950 to 1000.
  // Each row is a key in Chromium's table in docs/behaviour/README.md.
  test.each([
    { name: "first, Arrow Left", index: 0, requested: 890, result: 700 },
    { name: "first, Arrow Right", index: 0, requested: 910, result: 700 },
    { name: "first, Home", index: 0, requested: 0, result: 0 },
    { name: "first, End and Page Up", index: 0, requested: 1000, result: 700 },
    { name: "first, Page Down", index: 0, requested: 800, result: 700 },
    { name: "second, Arrow Left", index: 1, requested: 740, result: 950 },
    { name: "second, Arrow Right", index: 1, requested: 760, result: 950 },
    { name: "second, Home", index: 1, requested: 0, result: 950 },
    { name: "second, End", index: 1, requested: 1000, result: 1000 },
    { name: "second, Page Up", index: 1, requested: 850, result: 950 },
    { name: "second, Page Down", index: 1, requested: 650, result: 950 },
  ])(
    "a thumb moves to its nearest legal value, whichever way the request points: $name",
    ({ index, requested, result }) => {
      expect(resolve(requested, index, thumbs([900, 750]), group(0, 1000, 50))).toBe(result);
    },
  );

  test("a request for the thumb's own value moves it to the nearest legal value", () => {
    expect(resolve(900, 0, thumbs([900, 750]), group(0, 1000, 50))).toBe(700);
    expect(resolve(750, 1, thumbs([900, 750]), group(0, 1000, 50))).toBe(950);
  });

  test("the thumb's own value does not change the answer", () => {
    for (const own of [0, 500, 700, 900, 1000]) {
      expect(resolve(910, 0, thumbs([own, 750]), group(0, 1000, 50))).toBe(700);
    }
  });

  // The steps are 0, 10, 20 and so on, and the thumb sits between two of them.
  test.each([
    { requested: 3.1, result: 0 },
    { requested: 4.9, result: 0 },
    { requested: 5, result: 10 },
    { requested: 2, result: 0 },
  ])("a thumb at 3 on steps of 10 gives $result for a request of $requested", (row) => {
    expect(resolve(row.requested, 0, [thumb(3)], group(0, 1000))).toBe(row.result);
  });

  // The second thumb, at 32, is inside the cut-out from 30 to 50 around the fourth thumb at 40.
  test.each([
    { requested: 33, result: 30 },
    { requested: 39, result: 30 },
    { requested: 41, result: 50 },
    { requested: 31, result: 30 },
  ])(
    "a thumb inside a cut-out gives $result for a request of $requested",
    ({ requested, result }) => {
      const four = thumbs([0, 32, 100, 40], { max: 100, step: 1 });

      expect(resolve(requested, 1, four, group(0, 100, 10))).toBe(result);
    },
  );

  test.each([530, 510, 0, 1000, 520])(
    "a thumb whose neighbours leave it no legal value cannot move (request %d)",
    (requested) => {
      expect(resolve(requested, 1, thumbs([500, 520, 540]), group(0, 1000, 50))).toBeNull();
    },
  );

  test("a thumb that sits at its limit stays there, which is not a refusal", () => {
    expect(resolve(710, 0, thumbs([700, 750]), group(0, 1000, 50))).toBe(700);
    expect(resolve(700, 0, thumbs([700, 750]), group(0, 1000, 50))).toBe(700);
  });
});

describe("an answer that a JavaScript number cannot hold exactly", () => {
  test("a value with 21 digits that a number holds exactly is returned", () => {
    const wideSteps = thumb(0, { max: 1e21, step: 1 });

    expect(resolve(100000000000000000000, 0, [wideSteps], group(0, null))).toBe(1e20);
  });

  // The steps are 0.01, 0.08, 0.15 and so on. The nearest step to the request is 1000000000000000.03.
  const wide = [thumb(0.01, { min: 0.01, max: 2e15, step: 0.07 })];
  // The same steps below zero: -0.01, -0.08, -0.15 and so on.
  const below = [thumb(-0.01, { min: -2e15, max: -0.01, step: 0.07, stepBase: -0.01 })];

  test("resolve refuses it and does not return the nearby number that is off the steps", () => {
    expect(resolve(1e15, 0, wide, group(0, 2e15))).toBeNull();
  });

  test("legalRange has no answer when an end of the range is 1999999999999999.98", () => {
    expect(legalRange(0, wide, group(0, 2e15))).toBeNull();
  });

  test("legalRange has no answer when only the lower end is -1999999999999999.98", () => {
    expect(legalRange(0, below, group(-2e15, 0))).toBeNull();
  });

  test("an answer with 16 digits that a number does hold is returned", () => {
    const whole = [thumb(0, { max: Number.MAX_SAFE_INTEGER, step: 3 })];
    const any = [thumb(0, { step: null })];

    expect(resolve(9007199254740990, 0, whole, group(0, null))).toBe(9007199254740990);
    expect(resolve(0.1234567890123456, 0, any, group(0, 1))).toBe(0.1234567890123456);
  });

  test("a negative answer with too many digits is refused as well", () => {
    expect(resolve(-1e15, 0, below, group(-2e15, 0))).toBeNull();
  });

  // The second thumb may go no lower than 1000000000000000 + 0.03, and it has no steps to round to.
  test("an input without steps is refused too, when the gap puts its limit between two numbers", () => {
    const noSteps = { max: 2e15, step: null };
    const pair = [thumb(1e15, noSteps), thumb(1.5e15, noSteps)];

    expect(resolve(1e15, 1, pair, group(0, 2e15, 0.03))).toBeNull();
    expect(resolve(1.2e15, 1, pair, group(0, 2e15, 0.03))).toBe(1.2e15);
  });
});

describe("resolve: input it cannot work with", () => {
  test.each([-1, 2, 0.5, Number.NaN])("no thumb at position %d", (index) => {
    expect(resolve(500, index, thumbs([250, 750]), group(0, 1000))).toBeNull();
  });

  test.each([Number.NaN, Number.POSITIVE_INFINITY, Number.NEGATIVE_INFINITY])(
    "a request of %d",
    (requested) => {
      expect(resolve(requested, 0, thumbs([250, 750]), group(0, 1000))).toBeNull();
    },
  );

  test("a value that is not a number, on any thumb", () => {
    expect(resolve(500, 0, thumbs([250, 400, Number.NaN]), group(0, 1000))).toBeNull();
    expect(resolve(500, 0, thumbs([Number.NaN, 750]), group(0, 1000))).toBeNull();
  });

  test.each([0, -10, Number.NaN, Number.POSITIVE_INFINITY])("a step of %d", (step) => {
    expect(resolve(500, 0, [thumb(250, { step })], group(0, 1000))).toBeNull();
  });

  test.each([
    { name: "min", own: { min: Number.NaN } },
    { name: "max", own: { max: Number.POSITIVE_INFINITY } },
    { name: "step base", own: { stepBase: Number.NaN } },
  ])("a thumb whose $name is not a finite number", ({ own }) => {
    expect(resolve(500, 0, [thumb(250, own)], group(0, 1000))).toBeNull();
  });

  test("a group range or gap that is not a finite number", () => {
    const pair = thumbs([250, 750]);

    expect(resolve(500, 0, pair, group(Number.NaN, 1000))).toBeNull();
    expect(resolve(500, 0, pair, group(0, Number.POSITIVE_INFINITY))).toBeNull();
    expect(resolve(500, 0, pair, group(0, 1000, Number.NaN))).toBeNull();
    expect(resolve(500, 0, pair, group(0, 1000, Number.POSITIVE_INFINITY))).toBeNull();
  });

  test("a thumb whose max is below its min has no legal value", () => {
    expect(resolve(500, 0, [thumb(250, { min: 600, max: 400 })], group(0, 1000))).toBeNull();
  });

  test("a negative gap counts as 0", () => {
    expect(resolve(500, 0, thumbs([400, 400]), group(0, 1000, -50))).toBe(400);
  });
});

describe("legalRange", () => {
  test("is the stretch between the neighbours, less the gap", () => {
    const pair = thumbs([250, 750]);

    expect(legalRange(0, pair, group(0, 1000, 50))).toEqual({ min: 0, max: 700 });
    expect(legalRange(1, pair, group(0, 1000, 50))).toEqual({ min: 300, max: 1000 });
  });

  test("is the overlap of the thumb's range and the group's for a single thumb", () => {
    expect(legalRange(0, [thumb(50, { min: 40, max: 200, step: 1 })], group(0, 100))).toEqual({
      min: 40,
      max: 100,
    });
  });

  test("has both ends on the thumb's steps", () => {
    const three = [thumb(35), thumb(48, { max: 100, step: 6 }), thumb(65)];

    expect(legalRange(1, three, group(0, 100))).toEqual({ min: 36, max: 60 });
  });

  test("keeps the ends as they are when the thumb has no step", () => {
    const three = [thumb(35), thumb(48, { max: 100, step: null }), thumb(65)];

    expect(legalRange(1, three, group(0, 100))).toEqual({ min: 35, max: 65 });
  });

  test("keeps decimal ends exact", () => {
    const pair = thumbs([0, 0.3], { max: 1, step: 0.1 });

    expect(legalRange(0, pair, group(0, 1, 0.1))).toEqual({ min: 0, max: 0.2 });
  });

  test("describes where a thumb may go, even when its value is outside that range", () => {
    const pair = thumbs([900, 750]);

    expect(legalRange(0, pair, group(0, 1000, 50))).toEqual({ min: 0, max: 700 });
    expect(legalRange(1, pair, group(0, 1000, 50))).toEqual({ min: 950, max: 1000 });
  });

  test("is one value when the neighbours leave exactly one", () => {
    expect(legalRange(1, thumbs([450, 500, 550]), group(0, 1000, 50))).toEqual({
      min: 500,
      max: 500,
    });
  });

  test("is null when no value is legal", () => {
    expect(legalRange(1, thumbs([500, 520, 540]), group(0, 1000, 50))).toBeNull();
    expect(legalRange(0, [thumb(250, { min: 200, max: 300 })], group(0, 100))).toBeNull();
    expect(
      legalRange(0, [thumb(50, { max: 100, step: 1000, stepBase: 200 })], group(0, 100)),
    ).toBeNull();
  });

  test("is null for input it cannot work with", () => {
    expect(legalRange(2, thumbs([250, 750]), group(0, 1000))).toBeNull();
    expect(legalRange(0, thumbs([Number.NaN, 750]), group(0, 1000))).toBeNull();
    expect(legalRange(0, [thumb(250, { step: 0 })], group(0, 1000))).toBeNull();
  });
});

describe("parseNumber", () => {
  test.each([
    ["0", 0],
    ["42", 42],
    ["-12.5", -12.5],
    [".5", 0.5],
    [".55", 0.55],
    ["1e10", 10_000_000_000],
    ["-.5", -0.5],
    ["2.50", 2.5],
    ["1e3", 1000],
    ["1E-2", 0.01],
    ["1.5e+2", 150],
    ["007", 7],
  ])("reads %j as %d", (text, result) => {
    expect(parseNumber(text)).toBe(result);
  });

  test("reads -0 as 0", () => {
    expect(Object.is(parseNumber("-0"), 0)).toBe(true);
  });

  test.each([
    null,
    "",
    " 10",
    "10 ",
    "\n10",
    "+10",
    "10px",
    "px10",
    "10.",
    "5.e1",
    ".",
    "-",
    "--1",
    "abc",
    "1e",
    "1e+",
    "e5",
    "1.5.2",
    "1,5",
    "1 000",
    "0x10",
    "Infinity",
    "-Infinity",
    "NaN",
    "1e400",
  ])("does not read %j as a number", (text) => {
    expect(parseNumber(text)).toBeNull();
  });
});

describe("parseGroup", () => {
  test("reads min, max and stepbetween", () => {
    expect(parseGroup({ min: "0", max: "1000", stepbetween: "50" })).toEqual({
      min: 0,
      max: 1000,
      gap: 50,
    });
    expect(parseGroup({ min: "-1.5", max: "2.5", stepbetween: "0.5" })).toEqual({
      min: -1.5,
      max: 2.5,
      gap: 0.5,
    });
  });

  test("has no min or max when the attributes are missing or not numbers", () => {
    expect(parseGroup({ min: null, max: null, stepbetween: null })).toEqual({
      min: null,
      max: null,
      gap: 0,
    });
    expect(parseGroup({ min: "low", max: "10px", stepbetween: null })).toEqual({
      min: null,
      max: null,
      gap: 0,
    });
  });

  test.each([null, "", "abc", "-5", "-50", "50px", " 50"])(
    "reads a stepbetween of %j as 0",
    (stepbetween) => {
      expect(parseGroup({ min: "0", max: "1000", stepbetween }).gap).toBe(0);
    },
  );

  test("keeps a max below the min as written, because resolve() raises it", () => {
    expect(parseGroup({ min: "500", max: "100", stepbetween: null })).toEqual({
      min: 500,
      max: 100,
      gap: 0,
    });
  });
});

describe("parseParticipant", () => {
  const none = { min: null, max: null, step: null, defaultValue: null, value: "50" };

  test("an input with no attributes of its own takes the group's range", () => {
    expect(parseParticipant({ ...none, value: "750" }, group(0, 1000))).toEqual({
      value: 750,
      min: 0,
      max: 1000,
      step: 1,
      stepBase: 0,
    });
  });

  test("an input with no attributes in a group with no range has the range 0 to 100", () => {
    expect(parseParticipant(none, group(null, null))).toEqual({
      value: 50,
      min: 0,
      max: 100,
      step: 1,
      stepBase: 0,
    });
  });

  test("an input keeps its own min, max and step", () => {
    expect(
      parseParticipant({ ...none, min: "3", max: "2000", step: "5", value: "8" }, group(0, 1000)),
    ).toEqual({ value: 8, min: 3, max: 2000, step: 5, stepBase: 3 });
  });

  test("an attribute that is not a number counts as missing", () => {
    expect(
      parseParticipant({ ...none, min: "low", max: "10px", step: "big" }, group(10, 90)),
    ).toEqual({ value: 50, min: 10, max: 90, step: 1, stepBase: 10 });
  });

  test.each(["any", "ANY", "Any"])("a step of %j is no step", (step) => {
    expect(parseParticipant({ ...none, step }, group(0, 1000)).step).toBeNull();
  });

  test.each(["0", "-1", "abc", "", "anything", "many", " any", "1e400"])(
    "a step of %j is the default step of 1",
    (step) => {
      expect(parseParticipant({ ...none, step }, group(0, 1000)).step).toBe(1);
    },
  );

  test.each([
    ["2.5", 2.5],
    ["0.1", 0.1],
    ["1e-3", 0.001],
  ])("a step of %j is %d", (step, result) => {
    expect(parseParticipant({ ...none, step }, group(0, 1000)).step).toBe(result);
  });

  test("the steps count from the input's own min first", () => {
    expect(parseParticipant({ ...none, min: "3", defaultValue: "7" }, group(5, 15)).stepBase).toBe(
      3,
    );
  });

  test("then from the group's min", () => {
    expect(parseParticipant({ ...none, defaultValue: "7" }, group(5, 15)).stepBase).toBe(5);
  });

  test("then from the value attribute", () => {
    expect(parseParticipant({ ...none, defaultValue: "7" }, group(null, 15)).stepBase).toBe(7);
  });

  test("and from 0 when the value attribute is missing or not a number", () => {
    expect(parseParticipant(none, group(null, null)).stepBase).toBe(0);
    expect(parseParticipant({ ...none, defaultValue: "seven" }, group(null, null)).stepBase).toBe(
      0,
    );
  });

  test("a max below the min is raised to the min", () => {
    expect(parseParticipant({ ...none, min: "80", max: "20" }, group(null, null))).toMatchObject({
      min: 80,
      max: 80,
    });
    expect(parseParticipant({ ...none, min: "80" }, group(null, 50))).toMatchObject({
      min: 80,
      max: 80,
    });
    expect(parseParticipant(none, group(500, 100))).toMatchObject({ min: 500, max: 500 });
  });

  test("a value that is not a number is NaN, which resolve() refuses", () => {
    const broken = parseParticipant({ ...none, value: "" }, group(0, 1000));

    expect(broken.value).toBeNaN();
    expect(resolve(500, 0, [broken], group(0, 1000))).toBeNull();
  });
});

describe("from attributes to a result", () => {
  const none = { min: null, max: null, step: null, defaultValue: null };

  test("a group with no range and an input with none: a request for 150 gives 100", () => {
    const parsed = parseGroup({ min: null, max: null, stepbetween: null });
    const one = [parseParticipant({ ...none, value: "50" }, parsed)];

    expect(resolve(150, 0, one, parsed)).toBe(100);
  });

  test("a group max below its min leaves the group's min as the only value", () => {
    const parsed = parseGroup({ min: "500", max: "100", stepbetween: null });
    const one = [parseParticipant({ ...none, value: "500" }, parsed)];

    expect(resolve(900, 0, one, parsed)).toBe(500);
    expect(resolve(0, 0, one, parsed)).toBe(500);
    expect(legalRange(0, one, parsed)).toEqual({ min: 500, max: 500 });
  });

  test("a negative stepbetween lets two inputs share a value and not cross", () => {
    const parsed = parseGroup({ min: "0", max: "1000", stepbetween: "-50" });
    const pair = ["400", "400"].map((value) =>
      parseParticipant({ ...none, step: "10", value }, parsed),
    );

    expect(resolve(500, 0, pair, parsed)).toBe(400);
  });

  test.each([
    { min: "10", result: 10 },
    { min: "1e1", result: 10 },
    { min: " 10", result: 0 },
    { min: "+10", result: 0 },
    { min: "10px", result: 0 },
    { min: "10.", result: 0 },
  ])("a group min of $min gives $result for a request of 3", ({ min, result }) => {
    const parsed = parseGroup({ min, max: "1000", stepbetween: null });
    const one = [parseParticipant({ ...none, step: "10", value: "500" }, parsed)];

    expect(resolve(3, 0, one, parsed)).toBe(result);
  });

  test.each(["-50", "abc", ""])("a stepbetween of '%s' lets two inputs share a value", (text) => {
    const parsed = parseGroup({ min: "0", max: "1000", stepbetween: text });
    const two = ["400", "400"].map((value) =>
      parseParticipant({ ...none, step: "10", value }, parsed),
    );

    expect(resolve(500, 0, two, parsed)).toBe(400);
  });

  test("an input with step 2 and no min in a group from 5 to 15 allows 5, 7, 9 and so on", () => {
    const parsed = parseGroup({ min: "5", max: "15", stepbetween: null });
    const one = [parseParticipant({ ...none, step: "2", value: "5" }, parsed)];

    expect(resolve(8.2, 0, one, parsed)).toBe(9);
    expect(resolve(100, 0, one, parsed)).toBe(15);
  });
});

describe("the module", () => {
  test("imports nothing and never reads the page", () => {
    const source = readFileSync(new URL("./resolver.ts", import.meta.url), "utf8");
    const code = source.replaceAll(/\/\*[\s\S]*?\*\/|\/\/.*/g, "");

    expect(code).not.toMatch(/\b(?:import|require|document|window|navigator|self)\b/);
    // `export … from "./other.ts"` is an import under another name.
    expect(code).not.toMatch(/\bfrom\s*["']/);
    expect(code.length).toBeGreaterThan(0);
  });
});
