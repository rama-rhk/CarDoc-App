// Run with: node --test supabase/functions/assistant-chat/
import { test } from "node:test";
import assert from "node:assert/strict";
import {
  buildContext,
  buildMessages,
  cleanReply,
  latestPerType,
  MAX_HISTORY,
  OUTPUT_SCHEMA,
  parseInput,
  reminderStatus,
  riyadhToday,
  systemWithContext,
} from "./chat.ts";

const CAR_ID = "3f1c2a4e-1b2c-4d5e-8f90-123456789abc";

test("parseInput keeps a trimmed message, the car and the last 10 turns", () => {
  const history = Array.from({ length: 14 }, (_, i) => ({
    role: i % 2 === 0 ? "user" : "assistant",
    content: ` turn ${i} `,
  }));
  const input = parseInput({ message: "  السيارة تسخن  ", car_id: CAR_ID, history });
  assert.ok(input);
  assert.equal(input.message, "السيارة تسخن");
  assert.equal(input.carId, CAR_ID);
  assert.equal(input.history.length, MAX_HISTORY);
  assert.equal(input.history[0].content, "turn 4");
});

test("parseInput rejects empty or long messages, bad ids and bad history", () => {
  assert.equal(parseInput({ message: "  ", car_id: CAR_ID }), null);
  assert.equal(parseInput({ message: "x".repeat(1001), car_id: CAR_ID }), null);
  assert.equal(parseInput({ message: "hi", car_id: "1 or 1=1" }), null);
  assert.equal(parseInput({ message: "hi", car_id: CAR_ID, history: "x" }), null);
  assert.equal(
    parseInput({ message: "hi", car_id: CAR_ID, history: [{ role: "system", content: "x" }] }),
    null,
  );
  assert.equal(parseInput(null), null);
});

test("reminderStatus: overdue, soon within 30 days, later", () => {
  assert.equal(reminderStatus("2026-12-07", "2026-12-08"), "overdue");
  assert.equal(reminderStatus("2026-12-08", "2026-12-08"), "soon");
  assert.equal(reminderStatus("2027-01-07", "2026-12-08"), "soon");
  assert.equal(reminderStatus("2027-01-08", "2026-12-08"), "later");
});

test("latestPerType keeps the newest record of each type, newest first", () => {
  const out = latestPerType([
    { type: "oil_change", service_date: "2026-03-01", odometer_km: 120000 },
    { type: "tires", service_date: "2026-05-10", odometer_km: null },
    { type: "oil_change", service_date: "2026-10-01", odometer_km: 137000 },
  ]);
  assert.deepEqual(out, [
    { type: "oil_change", date: "2026-10-01", odometer_km: 137000 },
    { type: "tires", date: "2026-05-10", odometer_km: null },
  ]);
});

test("buildContext has no personal data and adds reminder status", () => {
  const car = {
    make: "Kia", model: "K5", year: 2021, odometer_km: 142000,
    body_type: "sedan_mid", relationship: "owner",
    // Not selected by the function, but must not leak even if present.
    owner_name: "سارة", plate_number: "أ ب ج 1234",
  };
  const ctx = buildContext(car, [], [
    { type: "insurance", due_date: "2027-06-01" },
    { type: "registration", due_date: "2026-12-01" },
  ], "ar", "2026-12-08");
  const text = JSON.stringify(ctx);
  assert.ok(!text.includes("سارة"));
  assert.ok(!text.includes("1234"));
  assert.deepEqual(ctx.reminders, [
    { type: "registration", due: "2026-12-01", status: "overdue" },
    { type: "insurance", due: "2027-06-01", status: "later" },
  ]);
  assert.equal(ctx.user_role, "owner");
  assert.ok(systemWithContext(ctx).includes("<car_context>"));
});

test("buildMessages starts with the user and alternates roles", () => {
  const out = buildMessages(
    [
      { role: "assistant", content: "welcome" },
      { role: "user", content: "a" },
      { role: "user", content: "b" },
      { role: "assistant", content: "c" },
    ],
    "d",
  );
  assert.deepEqual(out, [
    { role: "user", content: "a\n\nb" },
    { role: "assistant", content: "c" },
    { role: "user", content: "d" },
  ]);
});

test("cleanReply keeps known fields, fixes bad values and caps causes", () => {
  const out = cleanReply({
    reply: " text ",
    possible_causes: ["a", " ", "b", "c", "d"],
    severity: "extreme",
    next_step: "step",
    needs_workshop: "yes",
    safe_to_drive: "maybe",
    extra: "dropped",
  });
  assert.deepEqual(out, {
    reply: "text",
    possible_causes: ["a", "b", "c"],
    severity: "medium",
    next_step: "step",
    needs_workshop: false,
    safe_to_drive: "caution",
  });
  assert.throws(() => cleanReply({ reply: "" }));
});

test("schema requires every reply field", () => {
  assert.deepEqual(OUTPUT_SCHEMA.required.sort(), Object.keys(OUTPUT_SCHEMA.properties).sort());
});

test("riyadhToday uses Saudi time", () => {
  // 22:30 UTC on 7 Dec is 01:30 on 8 Dec in Riyadh.
  assert.equal(riyadhToday(new Date("2026-12-07T22:30:00Z")), "2026-12-08");
});
