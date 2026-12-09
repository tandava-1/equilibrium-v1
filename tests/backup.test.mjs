import test from "node:test";
import assert from "node:assert/strict";
import {
  validateBackup,
  newBackupRecords,
  mergeBackup,
} from "../dist/model.js";

const rec = (id, extra = {}) => ({
  id,
  occurredAt: "2026-12-01",
  createdAt: "2026-12-01T10:00:00.000Z",
  ...extra,
});
const backup = (records, extra = {}) => ({
  version: 1,
  records,
  checkins: [],
  ...extra,
});
const empty = () => ({ records: [], checkins: [], goal: "", practice: "" });

test("an ID repeated within one backup is imported once, first copy wins", () => {
  const b = backup([
    rec("a", { title: "first" }),
    rec("a", { title: "second" }),
    rec("b"),
  ]);
  const merged = mergeBackup(empty(), b);
  assert.deepEqual(
    merged.records.map((r) => [r.id, r.title]),
    [
      ["a", "first"],
      ["b", undefined],
    ],
  );
});

test("existing moments are kept over backup copies with the same ID", () => {
  const data = { ...empty(), records: [rec("a", { title: "mine" })] };
  const merged = mergeBackup(data, backup([rec("a", { title: "old" }), rec("c")]));
  assert.deepEqual(
    merged.records.map((r) => [r.id, r.title]),
    [
      ["a", "mine"],
      ["c", undefined],
    ],
  );
});

test("newBackupRecords counts only what will be added", () => {
  const data = [rec("a")];
  const b = backup([rec("a"), rec("b"), rec("b"), rec("c")]);
  assert.deepEqual(
    newBackupRecords(data, b).map((r) => r.id),
    ["b", "c"],
  );
});

test("importing the same backup twice adds nothing the second time", () => {
  const b = backup([rec("a"), rec("a"), rec("b")], { checkins: ["2026-12-01"] });
  const once = mergeBackup(empty(), b);
  const twice = mergeBackup(once, b);
  assert.equal(twice.records.length, 2);
  assert.deepEqual(twice.checkins, ["2026-12-01"]);
  assert.equal(newBackupRecords(once.records, b).length, 0);
});

test("merge migrates new records and does not mutate the input", () => {
  const data = empty();
  const merged = mergeBackup(data, backup([rec("a", { title: "t" })]));
  assert.equal(data.records.length, 0);
  assert.equal(merged.records[0].schemaVersion, 2);
  assert.equal(merged.records[0].provenance.title, "user_fact");
});

test("notes fill only when empty; check-ins dedupe", () => {
  const data = { ...empty(), goal: "keep", checkins: ["2026-12-01"] };
  const merged = mergeBackup(
    data,
    backup([], {
      goal: "theirs",
      practice: "breathe",
      checkins: ["2026-12-01", "2026-12-02", "2026-12-02"],
    }),
  );
  assert.equal(merged.goal, "keep");
  assert.equal(merged.practice, "breathe");
  assert.deepEqual(merged.checkins, ["2026-12-01", "2026-12-02"]);
});

test("validateBackup rejects malformed exports with clear messages", () => {
  assert.throws(() => validateBackup(null), /Equilibrium JSON export/);
  assert.throws(() => validateBackup({ version: 2, records: [], checkins: [] }), /export/);
  assert.throws(() => validateBackup(backup([rec("")])), /invalid record/);
  assert.throws(() => validateBackup(backup([{ ...rec("a"), occurredAt: "1 Dec" }])), /invalid record/);
  assert.throws(() => validateBackup(backup([rec("a", { intensity: -1 })])), /invalid numbers/);
  assert.throws(() => validateBackup(backup([rec("a", { intensity: Infinity })])), /invalid numbers/);
  assert.throws(() => validateBackup(backup([rec("a", { title: 5 })])), /invalid field/);
  assert.throws(() => validateBackup(backup([], { checkins: ["x"] })), /check-in/);
  assert.doesNotThrow(() => validateBackup(backup([rec("a", { intensity: 0, tags: ["x"] })])));
});
