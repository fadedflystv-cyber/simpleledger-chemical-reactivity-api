"""SimpleLedger Chemical Reactivity Check API: Python example (standard library only).

Unofficial. Not affiliated with NOAA or EPA. Not a substitute for SDS,
professional judgment, or testing. Never treat any result as meaning a mixture is safe.
"""
import json
import os
import urllib.request

BASE = "https://cameo-reactivity-api.simulatornfl.workers.dev"


def call(method, path, key=None, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method)
    req.add_header("Content-Type", "application/json")
    req.add_header("User-Agent", "simpleledger-examples/1.0")
    if key:
        req.add_header("Authorization", "Bearer " + key)
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


def main():
    key = os.environ.get("SIMPLELEDGER_API_KEY")
    if not key:
        key = call("POST", "/v1/keys/free")["api_key"]

    result = call("POST", "/v1/reactivity", key, {"chemicals": ["bleach", "ammonia"]})
    print(json.dumps(result, indent=2))

    mcp = call("POST", "/mcp", key, {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {"name": "search_chemical", "arguments": {"q": "ammonia", "limit": 5}},
    })
    print(mcp["result"]["content"][0]["text"])


if __name__ == "__main__":
    main()
