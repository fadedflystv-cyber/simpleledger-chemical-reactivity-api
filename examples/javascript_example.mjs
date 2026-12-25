// SimpleLedger Chemical Reactivity Check API: JavaScript example (Node 18+, built-in fetch).
// Unofficial. Not affiliated with NOAA or EPA. Not a substitute for SDS, professional judgment, or testing.
const BASE = "https://cameo-reactivity-api.simulatornfl.workers.dev";

async function call(method, path, { key, body } = {}) {
  const headers = { "Content-Type": "application/json" };
  if (key) headers.Authorization = `Bearer ${key}`;
  const res = await fetch(BASE + path, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`${method} ${path} -> ${res.status}: ${await res.text()}`);
  return res.json();
}

let key = process.env.SIMPLELEDGER_API_KEY;
if (!key) key = (await call("POST", "/v1/keys/free")).api_key;

const result = await call("POST", "/v1/reactivity", { key, body: { chemicals: ["bleach", "ammonia"] } });
console.log(JSON.stringify(result, null, 2));

const mcp = await call("POST", "/mcp", {
  key,
  body: {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/call",
    params: { name: "check_reactivity", arguments: { chemicals: ["bleach", "ammonia"] } },
  },
});
console.log(mcp.result.content[0].text);
