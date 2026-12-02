import { expect, test, vi } from "vite-plus/test";

import { install } from "./index.ts";

vi.mock("./index.ts", () => ({ install: vi.fn(() => () => {}) }));

test("importing the auto entry point installs the polyfill once", async () => {
  expect(install).not.toHaveBeenCalled();

  await import("./auto.ts");

  expect(install).toHaveBeenCalledTimes(1);
});
