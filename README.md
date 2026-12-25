# SimpleLedger Chemical Reactivity Check API + MCP

Live API: https://cameo-reactivity-api.simulatornfl.workers.dev

Give two or more chemicals by NOAA chemical name or NOAA chemical id. The API returns each chemical's NOAA CAMEO Chemicals reactive groups and, for every pair, the pairwise predicted hazards, quoted **verbatim** from NOAA. It also returns NOAA datasheet reactivity-profile sentences that name the other chemical or one of its reactive groups, labeled "NOAA datasheet excerpt" with the datasheet URL.

**Unofficial. Not affiliated with NOAA or EPA.** Not a substitute for Safety Data Sheets (SDS), professional judgment, or testing. A result with no predicted hazard is labeled "no prediction in NOAA data; not a safety determination". No result means a mixture is safe.

## Plans

| Plan | Price / month | Calls / month | How to get a key |
|---|---:|---:|---|
| Free | $0 | 20 | `POST /v1/keys/free` (no email) |
| Starter | $29 | 5,000 | [Buy Starter](https://buy.stripe.com/cNi9AS3aM2Qf1mxejecbC2p) |
| Pro | $79 | 25,000 | [Buy Pro](https://buy.stripe.com/dRm00i26I3Uj2qB8YUcbC2q) |
| Business | $199 | 100,000 | [Buy Business](https://buy.stripe.com/9B66oGeTubmLghrgrmcbC2r) |

Paid keys are not issued automatically after checkout yet. After you pay, reply to your Stripe receipt and a paid key will be issued.

Pass the key as `Authorization: Bearer <key>` or `X-API-Key: <key>`.

## Endpoints

| Endpoint | Auth | Purpose |
|---|---|---|
| `GET /v1/chemicals?q=` | key | Search by NOAA name or NOAA id |
| `GET /v1/chemicals/{id}` | key | One chemical, its reactive groups and reactivity-profile sentences |
| `POST /v1/reactivity` | key | Body `{"chemicals": ["bleach", "ammonia"]}`, 2 to 10 chemicals |
| `POST /mcp` | key for `tools/call` | MCP tools `search_chemical`, `check_reactivity` |
| `POST /v1/keys/free` | none | Free key, 20 calls/month, no email |
| `GET /v1/key/usage` | key | Usage for the current month |
| `GET /health` | none | Status and dataset counts |
| `GET /openapi.json` | none | OpenAPI 3.1 spec (also in this repo as [openapi.json](openapi.json)) |

Lookups use NOAA names and ids only. **CAS lookup is not offered (CAS data is licensed by the Chemical Abstracts Service).**

## Quick start (curl)

```bash
# 1. Get a free key
curl -X POST https://cameo-reactivity-api.simulatornfl.workers.dev/v1/keys/free

# 2. Check two chemicals
curl -X POST https://cameo-reactivity-api.simulatornfl.workers.dev/v1/reactivity \
  -H "Authorization: Bearer YOUR_KEY" -H "Content-Type: application/json" \
  -d '{"chemicals": ["bleach", "ammonia"]}'
```

Live result for bleach plus ammonia (captured Dec 24, 2026):

- "bleach" matched BLEACHING POWDER (NOAA id 10643), reactive groups Bases, Strong and Oxidizing Agents, Strong.
- "ammonia" matched AMMONIA, ANHYDROUS (NOAA id 4860), reactive group Bases, Weak. Other NOAA names starting with "ammonia" are listed in `other_name_matches`.
- Compatibility: Incompatible.
- Combined hazards, verbatim: "Generates gas: Reaction liberates gaseous products and may cause pressurization" and "Intense or explosive reaction: Reaction may be particularly intense, violent, or explosive".
- Gas products: NH3 (Ammonia), O2 (Oxygen), using NOAA's descriptive names.
- NOAA datasheet excerpt, from both datasheets: "Mixing of bleaching powder (hypochlorite solution) with ammonia solutions produces toxic/explosive ammonia trichloride vapors."

Name matching: an exact NOAA name wins. Otherwise a unique prefix or substring match is used. If several NOAA names match, the shortest name is used and the others are listed in `other_name_matches`, so pass a NOAA id when you need a specific entry.

## MCP

Remote MCP server (streamable HTTP): `https://cameo-reactivity-api.simulatornfl.workers.dev/mcp`

- `initialize`, `tools/list` and `ping` are open.
- `tools/call` needs your API key in `Authorization: Bearer <key>` or `X-API-Key: <key>`.
- Tools: `search_chemical` (`q`, optional `limit`) and `check_reactivity` (`chemicals`, 2 to 10).

```bash
curl -X POST https://cameo-reactivity-api.simulatornfl.workers.dev/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'

curl -X POST https://cameo-reactivity-api.simulatornfl.workers.dev/mcp \
  -H "Content-Type: application/json" -H "Authorization: Bearer YOUR_KEY" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"check_reactivity","arguments":{"chemicals":["bleach","ammonia"]}}}'
```

Client config for MCP clients that support remote HTTP servers with custom headers:

```json
{
  "mcpServers": {
    "chemical-reactivity": {
      "url": "https://cameo-reactivity-api.simulatornfl.workers.dev/mcp",
      "headers": { "Authorization": "Bearer YOUR_KEY" }
    }
  }
}
```

## Examples

- [examples/curl.sh](examples/curl.sh)
- [examples/python_example.py](examples/python_example.py) (standard library only)
- [examples/javascript_example.mjs](examples/javascript_example.mjs) (Node 18+, built-in fetch)

## Data source and license limits

- Source: NOAA/EPA CAMEO Chemicals, https://cameochemicals.noaa.gov/
- Bulk source: the official CAMEO Chemicals 3.1.0 Windows download, https://response.restoration.noaa.gov/sites/default/files/CAMEO_Chemicals_3.1.0_Installer.exe (database version 3.1.0, imported 2024-05-16). No website scraping was used.
- Terms: https://cameochemicals.noaa.gov/help/reference/terms_and_conditions.htm. The terms say CAS registry numbers, CAS synonyms and CAS molecular formulas are the property of the Chemical Abstracts Service and "shall not be duplicated by the recipient, without written permission". DuPont protective clothing data, NFPA ratings, AEGLs and ERPGs are restricted the same way.
- This product therefore excludes all CAS numbers, CAS synonyms and molecular formulas, plus DuPont, NFPA, AEGL and ERPG data.

Dataset served: 5,094 chemicals, 68 reactive groups used for predictions (80 reactive-group records including special alerts), 2,346 reactive-group pair predictions, 12 hazard codes.

NOAA disclaimer, quoted from the CAMEO Chemicals Terms and Conditions: "The United States Government has used its best efforts to deliver complete data incorporated into CAMEO Chemicals. Nevertheless, the United States Government does not warrant accuracy or completeness, is not responsible for errors and omissions, and is not liable for any direct, indirect, or consequential damages flowing from the recipient's use of CAMEO Chemicals. The CAMEO Chemicals software is being distributed "as is" and the United States Government does not make any warranty claims, either expressed or implied, with respect to the CAMEO Chemicals software, its quality, accuracy, completeness, performance, merchantability, or fitness for any intended purpose."

## Operations note

- Dec 25, 2026: the admin data-load endpoint (PUT /admin/seed) now reads the stored value first and skips the write when it is identical, so re-loading unchanged data spends no KV writes. If a KV write fails, the endpoint returns 503 instead of an unhandled error. This follows the account reaching the Workers KV free daily write limit on Dec 24, 2026, while the chemical data was being loaded.

## License

The example code and documentation in this repository are MIT licensed; see [LICENSE](LICENSE). The MIT license covers SimpleLedger's own code and docs only. The NOAA CAMEO Chemicals data served by the API is not part of this repository and stays under NOAA's CAMEO Chemicals terms: https://cameochemicals.noaa.gov/help/reference/terms_and_conditions.htm
