# Formal Response Draft — BP Field Requirements (Tally Integration)

**To:** BranchlessPay Product / Engineering (suhono@branchlesspay.com)  
**From:** Verry — Tally Prime Audit Shield integration  
**Date:** June 2026 (live test 2026-06-11)  
**Re:** Voucher Number, Hash, Timestamp UTC, Batch Integrity Score, Verify Page fields  
**Repo:** branchlesspay-audit-shield-tally (private review)

---

## Summary

Thank you for the field requirements and pilot-readiness review. We upgraded the Tally sidecar to **pilot v2** (`scripts/bp_payload.ps1`). **Several verify-page items still require BranchlessPay platform changes** to render metadata we now send.

---

## 1. What we implemented (Tally sidecar v2 — done)

| Your concern | Implementation |
|--------------|----------------|
| Weak `reference_id` | `SAL-000006`, `PUR-000001`, … (type prefix + 6-digit number) |
| Date-only timestamp | `voucher_date` + `anchor_time` (ISO UTC) |
| No company info | `metadata.company_name` + verify-page keys (`business_name`, `business_address`, `pos_system`, `location_id`) + top-level `business` object |
| No hash | Client `content_hash` (SHA-256, canonical JSON) |
| Thin metadata | `voucher_no`, `voucher_type`, `party_name`, `erp`, `company_name` |

### Example payload (Sales #6)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SAL-000006",
  "voucher_date": "2026-04-01",
  "anchor_time": "2026-06-11T05:39:07.302Z",
  "amount": 111,
  "currency": "INR",
  "content_hash": "<sha256-hex>",
  "metadata": {
    "erp": "tally",
    "voucher_type": "Sales",
    "voucher_no": "SAL-000006",
    "party_name": "Karera AR",
    "company_name": "BranchlessPay Inc"
  }
}
```

**Live proof:** https://branchlesspay.com/verify/1e606957-d24a-41b7-b434-8a5dc5efe394 — verify page now shows Transaction ID `SAL-000006`.

---

## 2. What already exists on BranchlessPay verify (platform)

| Requirement | Current verify page (e.g. Sales #6) |
|-------------|-------------------------------------|
| **Hash** | Yes — Content Hash (SHA-256) |
| **Anchor Time** | Yes — Anchored At (UTC), Time |
| **Status** | Yes — VERIFIED / COMPLETED |
| **Voucher reference** | Partial — shown as Transaction ID `6`, not labelled Voucher Number |

---

## 3. Gaps requiring BranchlessPay platform work

| Requirement | Gap | Request |
|-------------|-----|---------|
| **Original Voucher Data** | Business Information panel may still be empty until BP maps Tally keys (see [BP_VERIFY_PAGE_MAPPING.md](BP_VERIFY_PAGE_MAPPING.md)) | Map `business_name`, `business_address`, `pos_system`, `location_id` from POST payload to verify UI |
| **Batch Integrity Score** | Not present; Merkle shows single TX | Define API field + verify UI for Tally (non-batched) anchors |
| **Tampered / Untampered** | No explicit label; only VERIFIED badge | Implement using canonical model in [CANONICAL_INTEGRITY.md](CANONICAL_INTEGRITY.md) — Tally sidecar now provides local proof via `verify_integrity.ps1` |
| **Hash / dual truth** | Client `canonical_json` hash ≠ server hash (PLATFORM_MISMATCH) | **Deploy Option B** — `docs/BP_OPTION_B_HASH.md`: server validates `SHA256(canonical_json)`, stores same hash, no recompute |
| **Voucher Number label** | Transaction ID used instead | Label as Voucher Number + Voucher Type (Sales #6) |

We are **not** publishing the public ZIP or `/in` download until PM approval. This payload upgrade is in the private repo for your review.

---

## 4. Option B canonical integrity (client ready — server deploy pending)

**One official hash** — no dual truth:

```
canonical_json  →  SHA256  →  content_hash
Client = Server = Verify page
```

| Item | Status |
|------|--------|
| POST includes `canonical_json`, `content_hash`, `hash_algorithm: SHA256` | ✅ sidecar v3 |
| `branchlesspay_core/canonical.py` | ✅ |
| Server handler spec | ✅ `docs/BP_OPTION_B_HASH.md` |
| `verify_integrity.ps1` → UNTAMPERED/TAMPERED | ✅ 10/10 live Tally |
| Server validates client canonical_json | ⏳ **BP engineering** |

Tampered demo: `scripts/verify_integrity.ps1 -VoucherNo SAL-000006 -SimulateTamper`

---

## 5. Proposed joint test plan

1. ~~We POST one voucher with the new payload (Sales #6 or fresh test ID).~~ **Done**
2. **BP deploy Option B** — accept `canonical_json`, return same `content_hash` (see `BP_OPTION_B_HASH.md`)
3. Run `scripts/test_hash_alignment.ps1` → must show `PLATFORM_ALIGNED`
4. BP verify page: metadata + Tampered/Untampered badge
5. Sign-off → M4 public distribution

---

## 6. References

- Option B spec: `docs/BP_OPTION_B_HASH.md`
- Integrity model: `docs/CANONICAL_INTEGRITY.md`
- M1 proof verify URL: https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04
- Blockers / TDL notes: `docs/M1_BLOCKERS_EN.md`

Please advise on verify-page ETA for metadata rendering and Batch Integrity / Tampered fields.

Best regards,  
Verry  
BranchlessPay Audit Shield — Tally Prime

---

**Internal:** Send after PM reviews private repo. Do not publish ZIP or branchlesspay.com/in until approved.
