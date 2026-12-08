// Run locally with:  node --test supabase/functions/read-document/
import { test } from "node:test";
import assert from "node:assert/strict";
import { cleanResult, hijriToGregorian, OUTPUT_SCHEMA } from "./istimara.ts";

test("Hijri → Gregorian: known Umm al-Qura dates", () => {
  assert.equal(hijriToGregorian(1446, 1, 1), "2024-07-07"); // Islamic new year 1446
  assert.equal(hijriToGregorian(1445, 10, 1), "2024-04-10"); // Eid al-Fitr 1445
});

test("Hijri → Gregorian: round trip over 3 years of days", () => {
  const fmt = new Intl.DateTimeFormat("en-US-u-ca-islamic-umalqura", {
    year: "numeric", month: "numeric", day: "numeric", timeZone: "UTC",
  });
  const start = Date.UTC(2025, 0, 1);
  for (let i = 0; i < 365 * 3; i += 7) {
    const date = new Date(start + i * 86_400_000);
    const p = fmt.formatToParts(date);
    const n = (t: string) => parseInt(p.find((x) => x.type === t)!.value, 10);
    assert.equal(
      hijriToGregorian(n("year"), n("month"), n("day")),
      date.toISOString().slice(0, 10),
    );
  }
});

test("Hijri → Gregorian: impossible dates give null", () => {
  assert.equal(hijriToGregorian(1448, 13, 1), null);
  assert.equal(hijriToGregorian(1448, 1, 31), null);
  assert.equal(hijriToGregorian(999, 1, 1), null);
});

const good = {
  status: "ok",
  owner_name: { value: "محمد  عبدالله", confidence: "high" },
  owner_name_latin: { value: "Mohammed Abdullah", confidence: "high" },
  plate_number: { value: "أ ب ج 1234", confidence: "high" },
  make: { value: "Toyota", confidence: "high" },
  model: { value: "Camry", confidence: "low" },
  year: { value: "٢٠١٩", confidence: "high" },
  registration_expiry: { value: "1446-01-01", calendar: "hijri", confidence: "high" },
  color: { value: "white", confidence: "high" },
  body_type: { value: "sedan_mid", confidence: "high" },
};

test("clean: a good answer keeps every field", () => {
  const r = cleanResult(good);
  assert.equal(r.status, "ok");
  assert.deepEqual(r.fields!.owner_name, { value: "محمد عبدالله", confidence: "high" });
  assert.deepEqual(r.fields!.year, { value: 2019, confidence: "high" });
  assert.deepEqual(r.fields!.model, { value: "Camry", confidence: "low" });
  assert.deepEqual(r.fields!.registration_expiry, { value: "2024-07-07", confidence: "high" });
  assert.equal(r.fields!.color.value, "white");
  assert.equal(r.fields!.body_type.value, "sedan_mid");
});

test("clean: unknown keys are dropped (no ID number gets through)", () => {
  const r = cleanResult({ ...good, national_id: { value: "1012345678", confidence: "high" } });
  assert.equal(JSON.stringify(r).includes("1012345678"), false);
  assert.equal("national_id" in r.fields!, false);
});

test("clean: an ID-like number inside a field is removed", () => {
  const r = cleanResult({ ...good, plate_number: { value: "1012345678", confidence: "high" } });
  assert.deepEqual(r.fields!.plate_number, { value: null, confidence: "low" });
  const r2 = cleanResult({ ...good, owner_name: { value: "محمد ٢٠١٢٣٤٥٦٧٨", confidence: "high" } });
  assert.equal(r2.fields!.owner_name.value, null);
});

test("clean: Gregorian expiry is kept; bad values become null + low", () => {
  const g = cleanResult({ ...good, registration_expiry: { value: "2027-03-14", calendar: "gregorian", confidence: "high" } });
  assert.equal(g.fields!.registration_expiry.value, "2027-03-14");
  const bad = cleanResult({ ...good, registration_expiry: { value: "2027-02-30", calendar: "gregorian", confidence: "high" } });
  assert.deepEqual(bad.fields!.registration_expiry, { value: null, confidence: "low" });
  const old = cleanResult({ ...good, year: { value: "1975", confidence: "high" } });
  assert.deepEqual(old.fields!.year, { value: null, confidence: "low" });
  const color = cleanResult({ ...good, color: { value: "purple", confidence: "high" } });
  assert.deepEqual(color.fields!.color, { value: null, confidence: "low" });
});

test("clean: other statuses carry no fields", () => {
  assert.deepEqual(cleanResult({ status: "wrong_document" }), { status: "wrong_document", document_type: "istimara" });
  assert.deepEqual(cleanResult({ status: "weird" }), { status: "unclear", document_type: "istimara" });
  assert.deepEqual(cleanResult(null), { status: "unclear", document_type: "istimara" });
});

test("schema: every object forbids extra keys and has no ID field", () => {
  const walk = (o: any): void => {
    if (o && typeof o === "object") {
      if (o.type === "object") assert.equal(o.additionalProperties, false);
      Object.values(o).forEach(walk);
    }
  };
  walk(OUTPUT_SCHEMA);
  assert.equal(/id_number|national|iqama/i.test(JSON.stringify(OUTPUT_SCHEMA)), false);
});
