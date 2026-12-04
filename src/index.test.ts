import { expect, test } from "vite-plus/test";

import { install } from "./index.ts";

test("install returns a function that undoes it", () => {
  const uninstall = install();

  expect(typeof uninstall).toBe("function");
  expect(uninstall()).toBeUndefined();
});
