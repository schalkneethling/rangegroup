// The config that `vp run test:mutation` gives to Stryker: the settings in
// stryker.config.json, plus the score a run must reach.
//
// The threshold lives here because .calavera/state.json lists
// stryker.config.json as a file Calavera manages, and nobody edits those by
// hand.
import settings from "./stryker.config.json" with { type: "json" };

export default {
  ...settings,
  // A run fails when fewer than 90% of the changes Stryker makes are caught.
  thresholds: { high: 95, low: 90, break: 90 },
};
