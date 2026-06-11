# Canonical Integrity Model — Option B (single truth)

**Rule:** `content_hash = SHA256(canonical_json)` — one official hash for client, server, and verify page.

Spec: [BP_OPTION_B_HASH.md](BP_OPTION_B_HASH.md)

---

## Auditor question

> "How do I know this voucher was not altered after it was anchored?"

**Answer:** Recompute SHA-256 over the same canonical JSON that was hashed at anchor time. If it matches the stored `content_hash` → **UNTAMPERED**. If not → **TAMPERED**.

---

## Verification flow

```
Tally Voucher (live data)
        │
        ▼
Canonical JSON payload     ◄── frozen anchor_time from manifest
(sorted keys, UTF-8)
        │
        ▼
SHA-256 → content_hash
        │
        ▼
Compare with manifest.content_hash (saved at anchor)
        │
   ┌────┴────┐
   │         │
 MATCH    MISMATCH
   │         │
UNTAMPERED TAMPERED
```

At anchor time the chain is:

```
Voucher → Canonical JSON → SHA256 → POST /anchor → manifest saved → Verify URL
```

---

## Canonical JSON rules (sidecar v2)

Hash input = full payload **excluding** `content_hash`.

| Rule | Detail |
|------|--------|
| Key order | Lexicographic sort at every object level |
| Encoding | UTF-8 |
| Algorithm | SHA-256, lowercase hex |
| Excluded field | `content_hash` |
| Frozen field | `anchor_time` — must match anchor moment for re-verification |
| Business date | `voucher_date` — separate from `anchor_time` |

### Hash input fields

```
event_type, reference_id, voucher_date, anchor_time, amount, currency,
metadata{erp, voucher_type, voucher_no, party_name, company_name, company_id?},
timestamp (= anchor_time, backward compat)
```

Implementation: `scripts/bp_payload.ps1` → `Get-BPCanonicalJson`, `Get-BPContentHash`.

Aligned with `branchlesspay_core.client.BPApiClient.generate_hash` (`json.dumps(sort_keys=True)`).

---

## Three verification layers

| Layer | What it proves | Verdict |
|-------|----------------|---------|
| **Manifest self-check** | Stored snapshot is internally consistent | UNTAMPERED / TAMPERED |
| **Tally live check** | Current Tally data matches anchored snapshot | UNTAMPERED / TAMPERED |
| **Platform alignment** | Client hash = server `content_hash` from API | PLATFORM_ALIGNED / PLATFORM_MISMATCH |

Layer 3 is **open** until BranchlessPay documents server-side canonicalization (today server hash often differs from client hash).

Layers 1–2 are **implemented** and do not require platform changes.

---

## Artifacts

| File | Purpose |
|------|---------|
| `data/integrity_manifests/{anchor_id}.json` | Canonical snapshot at anchor |
| `scripts/verify_integrity.ps1` | Run Tampered/Untampered check |
| `scripts/backfill_integrity_manifests.ps1` | Rebuild manifests for existing anchors |

### Manifest schema

```json
{
  "schema_version": "1",
  "anchor_id": "f4aab930-67e3-49ab-b58d-b5b5fccb31a6",
  "voucher_no": "SAL-000006",
  "canonical_json": "{...}",
  "content_hash": "bd45a0e5...",
  "server_content_hash": "56bc1662...",
  "payload": { "...": "hash input without content_hash" },
  "saved_at_utc": "2026-06-11T..."
}
```

---

## Commands

```powershell
# Backfill manifests for batch-anchored vouchers
powershell -ExecutionPolicy Bypass -File scripts\backfill_integrity_manifests.ps1

# Verify one voucher
powershell -ExecutionPolicy Bypass -File scripts\verify_integrity.ps1 -VoucherNo SAL-000006

# Verify all 10
powershell -ExecutionPolicy Bypass -File scripts\verify_integrity.ps1 -All

# Demo TAMPERED (adds ₹1 to amount)
powershell -ExecutionPolicy Bypass -File scripts\verify_integrity.ps1 -VoucherNo SAL-000006 -SimulateTamper
```

---

## BP platform ask (Layer 3)

For verify page **Tampered / Untampered** badge:

1. Store `canonical_json` or hash input fields server-side at POST.
2. Expose `content_hash` = SHA-256 of that canonical form (same rules as client).
3. Verify page: recompute from stored original data → show UNTAMPERED / TAMPERED.

Until then, Tally sidecar provides local integrity proof via manifest + `verify_integrity.ps1`.

---

## References

- Pilot payload: [BP_PILOT_PAYLOAD.md](BP_PILOT_PAYLOAD.md)
- Core client: `src/branchlesspay_core/branchlesspay_core/client.py`
- M1 proof: https://branchlesspay.com/verify/f4aab930-67e3-49ab-b58d-b5b5fccb31a6
