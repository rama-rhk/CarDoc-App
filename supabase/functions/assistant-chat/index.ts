// assistant-chat (SPEC §7, FR-22 to FR-26, NFR-08, NFR-10, NFR-13).
// Answers one message about the user's car with a structured reply.
// The conversation is never stored or logged: it lives only in the app's
// memory and in this request.
import Anthropic from "npm:@anthropic-ai/sdk@^1.17.0";
import { createClient } from "npm:@supabase/supabase-js@^2.120.0";
import {
  buildContext,
  buildMessages,
  cleanReply,
  OUTPUT_SCHEMA,
  parseInput,
  riyadhToday,
  systemWithContext,
} from "./chat.ts";

const DAILY_LIMIT = 30;

const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);

const claude = new Anthropic({
  apiKey: Deno.env.get("ANTHROPIC_API_KEY"),
  timeout: 20_000,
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
  let input;
  try {
    input = parseInput(await req.json());
  } catch {
    input = null;
  }
  if (!input) return json({ error: "bad_request" }, 400);

  // 3. The car must belong to this user. The context is read from the
  //    database, never taken from the phone.
  const today = riyadhToday();
  const [carRes, servicesRes, remindersRes, profileRes] = await Promise.all([
    admin.from("cars")
      .select("make, model, year, odometer_km, body_type, relationship")
      .eq("id", input.carId).eq("user_id", userId).maybeSingle(),
    admin.from("maintenance_records")
      .select("type, service_date, odometer_km") // No notes (approved 8 Dec).
      .eq("car_id", input.carId).eq("user_id", userId),
    admin.from("reminders")
      .select("type, due_date")
      .eq("user_id", userId).eq("is_done", false)
      .or(`car_id.eq.${input.carId},type.eq.driving_license`),
    admin.from("profiles").select("language").eq("id", userId).maybeSingle(),
  ]);
  const dbError = carRes.error ?? servicesRes.error ?? remindersRes.error ?? profileRes.error;
  if (dbError) {
    console.error("context read failed:", dbError.code);
    return json({ error: "server_error" }, 500);
  }
  if (!carRes.data) return json({ error: "car_not_found" }, 404);

  // 4. Daily limit (reserved before the call, given back on a technical failure).
  const { data: allowed, error: quotaError } = await admin.rpc("consume_ai_quota", {
    p_user: userId, p_kind: "chat", p_limit: DAILY_LIMIT,
  });
  if (quotaError) {
    console.error("quota check failed:", quotaError.code);
    return json({ error: "server_error" }, 500);
  }
  if (!allowed) return json({ error: "daily_limit" }, 429);

  const context = buildContext(
    carRes.data,
    servicesRes.data ?? [],
    remindersRes.data ?? [],
    profileRes.data?.language ?? "ar",
    today,
  );

  // 5. Claude.
  try {
    const response = await claude.messages.create({
      model: "claude-haiku-5-5",
      max_tokens: 1500,
      system: systemWithContext(context),
      output_config: {
        effort: "low",
        format: { type: "json_schema", schema: OUTPUT_SCHEMA },
      },
      messages: buildMessages(input.history, input.message),
    });

    if (response.stop_reason === "refusal") {
      await admin.rpc("refund_ai_quota", { p_user: userId, p_kind: "chat" });
      return json({ error: "cannot_answer" }, 422);
    }
    if (response.stop_reason === "max_tokens") throw new Error("max_tokens");

    const textBlock = response.content.find((b) => b.type === "text");
    if (!textBlock || textBlock.type !== "text") throw new Error("no text block");
    return json(cleanReply(JSON.parse(textBlock.text)));
  } catch (error) {
    // Log only the kind of failure: never the messages or the answer.
    const status = error instanceof Anthropic.APIError ? error.status : undefined;
    console.error("chat failed:", error instanceof Error ? error.name : "unknown", status ?? "");
    await admin.rpc("refund_ai_quota", { p_user: userId, p_kind: "chat" });
    return json({ error: "ai_unavailable" }, 502);
  }
});
