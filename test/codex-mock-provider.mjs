// Deterministic Responses SSE fixture for real Codex CLI protocol testing.
// This service never contacts a model vendor. It binds loopback only and has no credentials.
import http from "node:http";
const port = Number(process.env.MOCK_PORT || 17301);
let calls = 0;
const answer = "BIFROST_CODEX_SMOKE_OK";
const sendJSON = (res, code, payload) => {
  res.writeHead(code, { "content-type": "application/json" });
  res.end(JSON.stringify(payload));
};
http.createServer(async (req, res) => {
  const pathname = new URL(req.url, "http://127.0.0.1").pathname;
  if (pathname === "/healthz") return sendJSON(res, 200, { calls });
  if (pathname.endsWith("/models")) return sendJSON(res, 200, { object: "list", data: [{ id: "gpt-4o-mini", object: "model", owned_by: "fixture" }] });
  if (req.method !== "POST" || !pathname.endsWith("/responses")) return sendJSON(res, 404, { error: { message: "fixture: unsupported endpoint" } });
  let raw = "";
  for await (const chunk of req) {
    raw += chunk;
    if (raw.length > 2_000_000) return sendJSON(res, 413, { error: { message: "fixture: body too large" } });
  }
  let body;
  try { body = JSON.parse(raw); } catch { return sendJSON(res, 400, { error: { message: "fixture: invalid JSON" } }); }
  const i = ++calls;
  const msg = { type: "message", id: "msg_fixture_" + i, status: "completed", role: "assistant", content: [{ type: "output_text", text: answer, annotations: [] }] };
  const response = { id: "resp_fixture_" + i, object: "response", created_at: Math.floor(Date.now() / 1000), model: body.model || "gpt-4o-mini", status: "completed", output: [msg], usage: { input_tokens: 31, output_tokens: 8, total_tokens: 39, input_tokens_details: { cached_tokens: 0 }, output_tokens_details: { reasoning_tokens: 0 } } };
  if (!body.stream) return sendJSON(res, 200, response);
  res.writeHead(200, { "content-type": "text/event-stream", "cache-control": "no-cache" });
  let seq = 0;
  const emit = (type, props) => res.write("event: " + type + "\ndata: " + JSON.stringify({ type, sequence_number: seq++, ...props }) + "\n\n");
  emit("response.created", { response: { ...response, status: "in_progress", output: [], usage: null } });
  emit("response.output_item.added", { output_index: 0, item: { ...msg, status: "in_progress", content: [] } });
  emit("response.content_part.added", { output_index: 0, item_id: msg.id, content_index: 0, part: { type: "output_text", text: "", annotations: [] } });
  emit("response.output_text.delta", { output_index: 0, item_id: msg.id, content_index: 0, delta: answer });
  emit("response.output_text.done", { output_index: 0, item_id: msg.id, content_index: 0, text: answer });
  emit("response.content_part.done", { output_index: 0, item_id: msg.id, content_index: 0, part: msg.content[0] });
  emit("response.output_item.done", { output_index: 0, item: msg });
  emit("response.completed", { response });
  res.end();
}).listen(port, "127.0.0.1", () => console.log("fixture listening on " + port));
