// read-document (SPEC §8, FR-07, FR-11, NFR-09, NFR-13).
// Reads an Istimara photo with Claude and returns whitelisted fields.
// The image is never stored or logged: it lives only in this request's memory.
import Anthropic from "npm:@anthropic-ai/sdk@^1.17.0";
import { createClient } from "npm:@supabase/supabase-js@^2.120.0";
import { cleanResult, OUTPUT_SCHEMA, SYSTEM_PROMPT } from "./istimara.ts";

const DAILY_LIMIT = 5;
const MAX_BASE64_CHARS = 4_500_000; // ≈ 3.3 MB image, under Claude's 5 MB limit.
const MEDIA_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
type MediaType = (typeof MEDIA_TYPES)[number];

const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);

const claude = new Anthropic({
  apiKey: Deno.env.get("ANTHROPIC_API_KEY"),
  timeout: 25_000,
  maxRetries: 1,
});

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  // 1. Session.
  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  if (!token) return json({ error: "unauthorized" }, 401);
  const { data: auth, error: authError } = await admin.auth.getUser(token);
  if (authError || !auth.user) return json({ error: "unauthorized" }, 401);
  const userId = auth.user.id;

  // 2. Input.
  let body: { document_type?: unknown; image_base64?: unknown; media_type?: unknown };
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const image = body.image_base64;
  const mediaType = (body.media_type ?? "image/jpeg") as MediaType;
  if (
    body.document_type !== "istimara" ||
    typeof image !== "string" || image.length === 0 || image.length > MAX_BASE64_CHARS ||
    !MEDIA_TYPES.includes(mediaType)
  ) {
    return json({ error: "bad_request" }, 400);
  }

  // 3. Daily limit (reserved before the call, given back on a technical failure).
  const { data: allowed, error: quotaError } = await admin.rpc("consume_ai_quota", {
    p_user: userId, p_kind: "doc", p_limit: DAILY_LIMIT,
  });
  if (quotaError) {
    console.error("quota check failed:", quotaError.code);
    return json({ error: "server_error" }, 500);
  }
  if (!allowed) return json({ error: "daily_limit" }, 429);

  // 4. Claude.
  try {
    const response = await claude.messages.create({
      model: "claude-haiku-5-5",
      max_tokens: 4000,
      system: SYSTEM_PROMPT,
      output_config: {
        effort: "low",
        format: { type: "json_schema", schema: OUTPUT_SCHEMA },
      },
      messages: [{
        role: "user",
        content: [
          { type: "image", source: { type: "base64", media_type: mediaType, data: image } },
          { type: "text", text: "Read this registration card." },
        ],
      }],
    });

    if (response.stop_reason === "refusal") {
      return json({ status: "unclear", document_type: "istimara" });
    }
    if (response.stop_reason === "max_tokens") throw new Error("max_tokens");

    const textBlock = response.content.find((b) => b.type === "text");
    if (!textBlock || textBlock.type !== "text") throw new Error("no text block");
    return json(cleanResult(JSON.parse(textBlock.text)));
  } catch (error) {
    // Log only the kind of failure: never the image or the model's answer.
    const status = error instanceof Anthropic.APIError ? error.status : undefined;
    console.error("read failed:", error instanceof Error ? error.name : "unknown", status ?? "");
    await admin.rpc("refund_ai_quota", { p_user: userId, p_kind: "doc" });
    return json({ error: "ai_unavailable" }, 502);
  }
});
