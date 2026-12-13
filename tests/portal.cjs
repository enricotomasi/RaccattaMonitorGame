const assert = require("node:assert/strict");
const events = [];
let script, listener;
const values = new Map([["rm.best.v1", "200"]]);
global.document = {createElement: () => ({}), head: {appendChild(s) {script = s}}};
global.window = {CrazyGames: {SDK: {
  init: async () => {}, environment: "local",
  data: { getItem: key => values.get(key), setItem: (k,v) => values.set(k,v) },
  game: {
    gameplayStart: () => events.push("start"),
    gameplayStop: () => events.push("stop"),
    settings: {muteAudio: true},
    addSettingsChangeListener: fn => listener = fn,
    happytime: () => events.push("happy")
  }
}}};
require("../crazygames.js");
(async () => {
  const bridge = window.rmPortal;
  assert.equal(bridge.musicReady, false);
  bridge.play(true);
  assert.equal(bridge.musicReady, false);
  bridge.save(100);
  await script.onload();
  assert.equal(bridge.musicReady, true);
  assert.equal(bridge.best, 200);
  assert.equal(bridge.muted, true);
  listener({muteAudio:false});
  assert.equal(bridge.muted, false);
  bridge.play(true);
  bridge.play(false);
  bridge.play(false);
  bridge.play(true);
  bridge.celebrate();
  bridge.save(500);
  bridge.play(false);
  assert.equal(values.get("rm.best.v1"), "500");
  assert.deepEqual(events, ["start","stop","start","happy","stop"]);
  console.log("Portal mock passed");
})();
