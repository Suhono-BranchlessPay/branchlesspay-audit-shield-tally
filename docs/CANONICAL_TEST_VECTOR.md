# Canonical test vector (Option B)

Use this fixed vector to verify **Python**, **Node.js**, and **PowerShell** produce the same hash.

Machine-readable: [`data/canonical_test_vector.json`](../data/canonical_test_vector.json)

---

## Official vector (SAL-000006)

**canonical_json** (single line, UTF-8):

```
{"amount": 111.0, "anchor_time": "2026-06-11T05:40:56.017Z", "currency": "INR", "event_type": "tally_voucher_saved", "metadata": {"company_name": "BranchlessPay Inc", "erp": "tally", "party_name": "Karera AR", "voucher_no": "SAL-000006", "voucher_type": "Sales"}, "reference_id": "SAL-000006", "timestamp": "2026-06-11T05:40:56.017Z", "voucher_date": "2026-04-01"}
```

**SHA256** (lowercase hex):

```
da4502b0ebb1d360db7a303b18c84746bfc2fba5b61f6398842a2f57ad12ed2a
```

**Rules:**

- Hash input = `canonical_json` string bytes (UTF-8)
- Do **not** hash the POST body; hash this exact string
- JSON object keys sorted lexicographically at every level
- Separators: `", "` and `": "` (space after comma and colon)
- Amounts as JSON floats: `111.0`

---

## Python

```python
import hashlib
import json

CANONICAL_JSON = (
    '{"amount": 111.0, "anchor_time": "2026-06-11T05:40:56.017Z", '
    '"currency": "INR", "event_type": "tally_voucher_saved", '
    '"metadata": {"company_name": "BranchlessPay Inc", "erp": "tally", '
    '"party_name": "Karera AR", "voucher_no": "SAL-000006", '
    '"voucher_type": "Sales"}, "reference_id": "SAL-000006", '
    '"timestamp": "2026-06-11T05:40:56.017Z", '
    '"voucher_date": "2026-04-01"}'
)
EXPECTED = "da4502b0ebb1d360db7a303b18c84746bfc2fba5b61f6398842a2f57ad12ed2a"

assert hashlib.sha256(CANONICAL_JSON.encode("utf-8")).hexdigest() == EXPECTED
```

Or from object (must reproduce same string):

```python
from branchlesspay_core.canonical import canonical_json, content_hash_from_canonical_json

obj = { ... }  # see canonical_test_vector.json source_voucher + event fields
cj = canonical_json(obj)
assert cj == CANONICAL_JSON
assert content_hash_from_canonical_json(cj) == EXPECTED
```

---

## Node.js

```javascript
import { createHash } from "node:crypto";

const canonicalJson =
  '{"amount": 111.0, "anchor_time": "2026-06-11T05:40:56.017Z", "currency": "INR", "event_type": "tally_voucher_saved", "metadata": {"company_name": "BranchlessPay Inc", "erp": "tally", "party_name": "Karera AR", "voucher_no": "SAL-000006", "voucher_type": "Sales"}, "reference_id": "SAL-000006", "timestamp": "2026-06-11T05:40:56.017Z", "voucher_date": "2026-04-01"}';

const expected = "da4502b0ebb1d360db7a303b18c84746bfc2fba5b61f6398842a2f57ad12ed2a";

const sha256 = createHash("sha256").update(canonicalJson, "utf8").digest("hex");
if (sha256 !== expected) throw new Error(`got ${sha256}`);
```

Run: `node scripts/verify_canonical_test_vector.mjs`

---

## PowerShell (Tally sidecar)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\test_canonical_selftest.ps1
```

---

## Additive routing (Square / Odoo / legacy)

| POST contains `canonical_json`? | Server path |
|---------------------------------|-------------|
| **No** | Legacy handler — existing Square/Odoo records unchanged |
| **Yes** | Option B — verify `SHA256(canonical_json) == content_hash`, store as official hash |

Clients that do **not** send `canonical_json` behave exactly as before.
