# BranchlessPay field requirements — Tally integration (pilot v2)

Reference: BP product feedback + India pilot readiness review.

Spec: [BP_PILOT_PAYLOAD.md](BP_PILOT_PAYLOAD.md)

---

## Sidecar v2 (implemented)

`scripts/bp_payload.ps1` + `scripts/anchor_manual.ps1`:

| Requirement | Implementation | Example |
|-------------|----------------|---------|
| Unique voucher ID | `reference_id` = type prefix + zero-padded number | `SAL-000006` vs `PUR-000001` |
| Voucher date | `voucher_date` (date only) | `2026-04-01` |
| Anchor time | `anchor_time` (ISO UTC at POST) | `2026-06-11T05:39:07.302Z` |
| Amount / currency | top-level | `111`, `INR` |
| Company | `metadata.company_name`, optional `company_id` | `BranchlessPay Inc` |
| Verify Business panel | `business_name`, `business_address`, `pos_system`, `location_id` (+ top-level + `business` object) | See [BP_VERIFY_PAGE_MAPPING.md](BP_VERIFY_PAGE_MAPPING.md) |
| Integrity hash | `content_hash` (client SHA-256) | pre-POST |
| Rich metadata | `voucher_no`, `voucher_type`, `party_name`, `erp` | see pilot doc |

Prefix map: SAL, PUR, PAY, REC, JRN.

Config: `BPCompanyName`, `BPCompanyId` in `BranchlessPay_Config.tdl`.

---

## Still requires BP platform

| Field | Status | Owner |
|-------|--------|-------|
| Verify page: Original Voucher Data | Metadata sent, not rendered | BP |
| Verify page: company, amount INR | Not shown | BP |
| Batch Integrity Score | N/A single-tx; define for batches | BP |
| Tampered / Untampered | Needs hash canonicalization agreement | BP |
| Server vs client `content_hash` | May differ today | BP |

Formal response: [BP_FIELD_RESPONSE_DRAFT.md](BP_FIELD_RESPONSE_DRAFT.md)

---

## Live test (pilot v2, 2026-06-11)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -VoucherType Sales -Amount 111 `
  -PartyName "Karera AR" -Date "2026-04-01"
```

| Field | Value |
|-------|-------|
| reference_id | `SAL-000006` |
| voucher_date | `2026-04-01` |
| anchor_time | `2026-06-11T05:39:07.302Z` |
| client content_hash | `f93459a3…` |
| server content_hash | `be71edbf…` |
| verify URL | https://branchlesspay.com/verify/1e606957-d24a-41b7-b434-8a5dc5efe394 |
