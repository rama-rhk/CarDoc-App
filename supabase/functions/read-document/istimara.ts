// Pure logic for the Istimara reader (SPEC §8): the output schema sent to
// Claude, the field whitelist, and Hijri → Gregorian conversion.
// No Deno or npm imports here, so the file runs under Deno (deployed) and
// Node (local tests) alike.

export const COLORS = [
  "white", "silver", "black", "red", "blue", "grey", "beige", "green",
] as const;

export const BODY_TYPES = [
  "sedan_small", "sedan_mid", "suv_mid", "suv_large", "pickup", "hatchback", "van",
] as const;

export type Confidence = "high" | "low";
export type Status = "ok" | "unclear" | "wrong_document";

const nullableString = { anyOf: [{ type: "string" }, { type: "null" }] };
const confidence = { type: "string", enum: ["high", "low"] };

function field(value: object) {
  return {
    type: "object",
    properties: { value, confidence },
    required: ["value", "confidence"],
    additionalProperties: false,
  };
}

/** JSON schema for `output_config.format`. There is no ID-number field (FR-11). */
export const OUTPUT_SCHEMA = {
  type: "object",
  properties: {
    status: { type: "string", enum: ["ok", "unclear", "wrong_document"] },
    owner_name: field(nullableString),
    owner_name_latin: field(nullableString),
    plate_number: field(nullableString),
    make: field(nullableString),
    model: field(nullableString),
    year: field(nullableString),
    registration_expiry: {
      type: "object",
      properties: {
        value: nullableString,
        calendar: { anyOf: [{ type: "string", enum: ["hijri", "gregorian"] }, { type: "null" }] },
        confidence,
      },
      required: ["value", "calendar", "confidence"],
      additionalProperties: false,
    },
    color: field({ anyOf: [{ type: "string", enum: [...COLORS] }, { type: "null" }] }),
    body_type: field({ anyOf: [{ type: "string", enum: [...BODY_TYPES] }, { type: "null" }] }),
  },
  required: [
    "status", "owner_name", "owner_name_latin", "plate_number", "make", "model",
    "year", "registration_expiry", "color", "body_type",
  ],
  additionalProperties: false,
};

export const SYSTEM_PROMPT = `You read documents for the CarDoc app. The attached image should be a Saudi vehicle registration card (استمارة / رخصة سير).

Extract only these fields:
- owner_name: the owner's name exactly as written on the card.
- owner_name_latin: the same name written in English letters (transliteration), e.g. "محمد عبدالله" → "Mohammed Abdullah".
- plate_number: letters and digits as written, e.g. "أ ب ج 1234".
- make: the manufacturer in English, e.g. "Toyota".
- model: the model in English, e.g. "Camry".
- year: the manufacturing year as 4 digits, e.g. "2019".
- registration_expiry: the card's expiry date as YYYY-MM-DD in the calendar printed on the card, with calendar = "hijri" or "gregorian". Do not convert between calendars.
- color: the closest of: white, silver, black, red, blue, grey, beige, green. Gold or champagne counts as beige; dark grey counts as grey.
- body_type: suggest from the make and model, one of: sedan_small (Yaris, Accent, Sunny), sedan_mid (Camry, Sonata, Altima), suv_mid (RAV4, Tucson, CX-5), suv_large (Land Cruiser, Tahoe, Patrol), pickup (Hilux, F-150), hatchback, van (Hiace, H-1).

Never extract the national ID / iqama number or any other personal number.
Use confidence = "low" when you are not sure of a value; use value = null when it is not on the card.
If the image is not a vehicle registration card, return status = "wrong_document". If it cannot be read, return status = "unclear". Otherwise status = "ok".`;

// ───────────── Hijri (Umm al-Qura) → Gregorian ─────────────

const hijriFormat = new Intl.DateTimeFormat("en-US-u-ca-islamic-umalqura", {
  year: "numeric", month: "numeric", day: "numeric", timeZone: "UTC",
});

function hijriParts(date: Date): [number, number, number] {
  const parts = hijriFormat.formatToParts(date);
  const get = (t: string) => parseInt(parts.find((p) => p.type === t)?.value ?? "", 10);
  return [get("year"), get("month"), get("day")];
}

/** Returns YYYY-MM-DD, or null when the Hijri date does not exist. */
export function hijriToGregorian(y: number, m: number, d: number): string | null {
  if (!(y >= 1300 && y <= 1600 && m >= 1 && m <= 12 && d >= 1 && d <= 30)) return null;
  // Estimate, then search nearby days for the exact Umm al-Qura match.
  const daysSinceEpoch = (y - 1) * 354.367 + (m - 1) * 29.5306 + (d - 1);
  const epoch = Date.UTC(622, 6, 19);
  const guess = epoch + Math.round(daysSinceEpoch) * 86_400_000;
  for (let off = 0; off <= 40; off++) {
    for (const sign of off === 0 ? [0] : [-1, 1]) {
      const date = new Date(guess + sign * off * 86_400_000);
      const [hy, hm, hd] = hijriParts(date);
      if (hy === y && hm === m && hd === d) return date.toISOString().slice(0, 10);
    }
  }
  return null;
}

// ───────────── Cleaning the model's answer ─────────────

type Field<T> = { value: T | null; confidence: Confidence };

export interface ReadResult {
  status: Status;
  document_type: "istimara";
  fields?: {
    owner_name: Field<string>;
    owner_name_latin: Field<string>;
    plate_number: Field<string>;
    make: Field<string>;
    model: Field<string>;
    year: Field<number>;
    registration_expiry: Field<string>;
    color: Field<string>;
    body_type: Field<string>;
  };
}

// A 10-digit number starting with 1 or 2 looks like a national ID or iqama.
const ID_LIKE = /(^|\D)[12]\d{9}(\D|$)/;
const DIGITS = /[٠-٩]/g;

function latinDigits(s: string): string {
  return s.replace(DIGITS, (c) => String(c.charCodeAt(0) - 0x0660));
}

function conf(v: unknown): Confidence {
  return v === "high" ? "high" : "low";
}

function text(raw: unknown, maxLen = 80): Field<string> {
  const f = (raw ?? {}) as { value?: unknown; confidence?: unknown };
  if (typeof f.value !== "string") return { value: null, confidence: "low" };
  const v = f.value.trim().replace(/\s+/g, " ");
  if (!v || v.length > maxLen || ID_LIKE.test(latinDigits(v))) {
    return { value: null, confidence: "low" };
  }
  return { value: v, confidence: conf(f.confidence) };
}

function oneOf(raw: unknown, allowed: readonly string[]): Field<string> {
  const f = (raw ?? {}) as { value?: unknown; confidence?: unknown };
  return typeof f.value === "string" && allowed.includes(f.value)
    ? { value: f.value, confidence: conf(f.confidence) }
    : { value: null, confidence: "low" };
}

function year(raw: unknown, now = new Date()): Field<number> {
  const f = text(raw, 4);
  const y = f.value === null ? NaN : parseInt(latinDigits(f.value), 10);
  if (!(y >= 1980 && y <= now.getUTCFullYear() + 1)) return { value: null, confidence: "low" };
  return { value: y, confidence: f.confidence };
}

function expiry(raw: unknown): Field<string> {
  const f = (raw ?? {}) as { value?: unknown; calendar?: unknown; confidence?: unknown };
  if (typeof f.value !== "string") return { value: null, confidence: "low" };
  const m = latinDigits(f.value).match(/^(\d{4})-(\d{1,2})-(\d{1,2})$/);
  if (!m) return { value: null, confidence: "low" };
  const [y, mo, d] = [+m[1], +m[2], +m[3]];

  let iso: string | null;
  if (f.calendar === "hijri" || (f.calendar !== "gregorian" && y < 1600)) {
    iso = hijriToGregorian(y, mo, d);
  } else {
    const date = new Date(Date.UTC(y, mo - 1, d));
    const valid = date.getUTCFullYear() === y && date.getUTCMonth() === mo - 1 && date.getUTCDate() === d;
    iso = valid && y >= 2000 && y <= 2100 ? date.toISOString().slice(0, 10) : null;
  }
  return iso ? { value: iso, confidence: conf(f.confidence) } : { value: null, confidence: "low" };
}

/**
 * Keeps only the whitelisted fields, in the shape the app expects (SPEC §8).
 * Anything else the model returned is dropped here (FR-11, NFR-09).
 */
export function cleanResult(raw: unknown): ReadResult {
  const r = (raw ?? {}) as Record<string, unknown>;
  const status: Status =
    r.status === "ok" || r.status === "wrong_document" ? r.status : "unclear";
  if (status !== "ok") return { status, document_type: "istimara" };

  return {
    status,
    document_type: "istimara",
    fields: {
      owner_name: text(r.owner_name),
      owner_name_latin: text(r.owner_name_latin),
      plate_number: text(r.plate_number, 20),
      make: text(r.make, 40),
      model: text(r.model, 40),
      year: year(r.year),
      registration_expiry: expiry(r.registration_expiry),
      color: oneOf(r.color, COLORS),
      body_type: oneOf(r.body_type, BODY_TYPES),
    },
  };
}
