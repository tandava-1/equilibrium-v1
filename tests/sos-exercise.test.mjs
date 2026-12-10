import test from "node:test";
import assert from "node:assert/strict";
import { exerciseStatus, EXERCISE_SECONDS } from "../dist/model.js";

const start = Date.UTC(2026, 11, 10, 18, 0, 0);
const endsAt = (mode) => start + EXERCISE_SECONDS[mode] * 1000;

test("step-away countdown is anchored to its start, not to when it is drawn", () => {
  const end = endsAt("away");
  assert.equal(exerciseStatus("away", end, start).timer, "10:00 remaining");
  // Redrawn 3 minutes later (e.g. after changing the script): still counts down.
  assert.equal(exerciseStatus("away", end, start + 180_000).timer, "7:00 remaining");
  assert.equal(exerciseStatus("away", end, start + 180_000).label, "Give yourself some space");
});

test("breathing alternates 4 s in, 6 s out", () => {
  const end = endsAt("breathing");
  const at = (s) => exerciseStatus("breathing", end, start + s * 1000).label;
  assert.equal(at(0), "Breathe in, gently");
  assert.equal(at(3), "Breathe in, gently");
  assert.equal(at(4), "Breathe out, gently");
  assert.equal(at(9), "Breathe out, gently");
  assert.equal(at(10), "Breathe in, gently");
});

test("finished exercises say so and never go negative", () => {
  const s = exerciseStatus("breathing", endsAt("breathing"), start + 90_000);
  assert.equal(s.done, true);
  assert.equal(s.left, 0);
  assert.equal(s.label, "Done. Choose your next step.");
});

test("no status for other modes or a missing end time", () => {
  assert.equal(exerciseStatus("grounding", endsAt("away"), start), null);
  assert.equal(exerciseStatus("away", undefined, start), null);
});
