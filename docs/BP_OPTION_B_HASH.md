# Option B — Single canonical truth (compliance-grade, **additive**)

**Decision:** One official hash when `canonical_json` is present. Legacy clients unchanged.

```
POST without canonical_json  →  Legacy handler (Square, Odoo, ERPNext)
POST with canonical_json     →  Option B: SHA256(canonical_json) = content_hash
```

---

## Additive routing (server)

| Request has `canonical_json`? | Handler | Affected integrations |
|------------------------------|---------|------------------------|
| **No** | Legacy — existing hash logic | Square, Odoo, ERPNext, all prior anchors |
| **Yes** | Option B — validate & store `canonical_json` | Tally pilot, new compliance clients only |

**Rule:** Never require `canonical_json` on existing integrations. Never change stored hashes for records created without Option B.

---

## POST `/api/v1/anchor` (client → server)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SAL-000006",
  "voucher_date": "2026-04-01",
  "anchor_time": "2026-06-11T05:40:56.017Z",
  "amount": 111.0,
  "currency": "INR",
  "metadata": {
    "company_name": "BranchlessPay Inc",
    "erp": "tally",
    "party_name": "Karera AR",
    "voucher_no": "SAL-000006",
    "voucher_type": "Sales"
  },
  "timestamp": "2026-06-11T05:40:56.017Z",
  "canonical_json": "{\"amount\": 111.0, \"anchor_time\": \"2026-06-11T05:40:56.017Z\", ...}",
  "content_hash": "da4502b0ebb1d360db7a303b18c84746bfc2fba5b61f6398842a2f57ad12ed2a",
  "hash_algorithm": "SHA256"
}
```

### Server MUST (Option B)

1. Read `canonical_json` (string) and `content_hash` from request.
2. Recompute `SHA256(canonical_json.encode('utf-8'))`.
3. **Reject** with HTTP 400 if recompute ≠ `content_hash`.
4. Parse `canonical_json` to object; verify it matches denormalized POST fields (reference_id, amount, etc.).
5. **Store** `canonical_json` + `content_hash` as the official record (do not invent a second hash).
6. Return response with **same** `content_hash` as client sent.
7. Verify page displays **same** `content_hash` + Tampered/Untampered from stored `canonical_json`.

### Server MUST NOT

- Recompute hash from a different field set or JSON serializer.
- Return a different `content_hash` than the client proved.

---

## Canonical JSON rules

| Rule | Value |
|------|-------|
| Algorithm | SHA-256, lowercase hex |
| Encoding | UTF-8 |
| Serialization | `json.dumps(obj, sort_keys=True, ensure_ascii=False, separators=(', ', ': '))` |
| Hash input | All POST fields **except** `content_hash`, `canonical_json`, `hash_algorithm` |
| Amounts | JSON floats (`111.0`, `1234.0`) |

Reference: `src/branchlesspay_core/branchlesspay_core/canonical.py`  
Test vector: [CANONICAL_TEST_VECTOR.md](CANONICAL_TEST_VECTOR.md)

---

## Server reference (Python)

```python
def handle_anchor_post(body: dict) -> dict:
    if body.get("canonical_json"):
        return handle_option_b(body)   # Tally pilot / new clients
    return handle_legacy(body)       # Square, Odoo, ERPNext — unchanged


def handle_option_b(request_body: dict) -> dict:
    import hashlib
    import json

    cj = request_body["canonical_json"]
    claimed = request_body["content_hash"]
    if hashlib.sha256(cj.encode("utf-8")).hexdigest() != claimed:
        raise ValueError("content_hash does not match canonical_json")

    obj = json.loads(cj)
    anchor_id = create_anchor(
        canonical_json=cj,
        content_hash=claimed,
        hash_algorithm=request_body.get("hash_algorithm", "SHA256"),
        payload=obj,
    )
    return {
        "ok": True,
        "anchor_id": anchor_id,
        "content_hash": claimed,
        "status": "queued",
    }
```

---

## Tampered / Untampered (verify page)

```python
def integrity_verdict(stored_canonical_json: str, stored_hash: str, live_canonical_json: str) -> str:
    if hashlib.sha256(stored_canonical_json.encode()).hexdigest() != stored_hash:
        return "TAMPERED"  # archive corrupted
    if live_canonical_json != stored_canonical_json:
        return "TAMPERED"  # voucher changed after anchor
    return "UNTAMPERED"
```

---

## Client implementations (ready)

| Component | Path |
|-----------|------|
| Tally sidecar | `branchlesspay-audit-shield-tally/scripts/bp_payload.ps1` |
| ERP core | `src/branchlesspay_core/branchlesspay_core/canonical.py` |
| Integrity verify | `scripts/verify_integrity.ps1` |
| Alignment test | `scripts/test_hash_alignment.ps1` |

---

## Migration from legacy (dual hash)

1. Deploy server Option B handler.
2. Re-anchor pilot vouchers OR backfill `canonical_json` for existing anchors.
3. Sidecar `-AllowPlatformMismatch` flag removed after server live.

Current production API (June 2026) still returns `PLATFORM_MISMATCH` — deploy this spec to close the gap.
