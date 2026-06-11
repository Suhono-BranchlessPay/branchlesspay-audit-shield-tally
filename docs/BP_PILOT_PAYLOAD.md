# BranchlessPay pilot payload — Tally India (sidecar v2)

Target: audit-ready anchors for Tally multi-company India pilots (not PoC-only).

---

## Design decisions

| Issue (PoC) | Pilot fix |
|-------------|-----------|
| `reference_id: "6"` collides across voucher types | `SAL-000006`, `PUR-000001`, `PAY-000001`, … |
| `timestamp` date-only blurs voucher vs anchor time | `voucher_date` + `anchor_time` (ISO UTC) |
| No company context | `metadata.company_name` + verify-page keys (`business_name`, `business_address`, `pos_system`, `location_id`) |
| No integrity proof | Client `content_hash` (SHA-256, canonical JSON) |
| Thin metadata | `voucher_no`, `voucher_type`, `party_name`, `erp` |

Prefix map: Sales `SAL`, Purchase `PUR`, Payment `PAY`, Receipt `REC`, Journal `JRN`.

---

## Request (POST `/api/v1/anchor`)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SAL-000006",
  "voucher_date": "2026-04-01",
  "anchor_time": "2026-06-11T05:48:37.000Z",
  "amount": 111,
  "currency": "INR",
  "content_hash": "<sha256-hex>",
  "business_name": "BranchlessPay Inc",
  "business_address": "123 MG Road, Bengaluru, India",
  "pos_system": "Tally Prime",
  "location_id": "29ABCDE1234F1Z5",
  "business": {
    "name": "BranchlessPay Inc",
    "address": "123 MG Road, Bengaluru, India",
    "pos_system": "Tally Prime",
    "location_id": "29ABCDE1234F1Z5"
  },
  "metadata": {
    "erp": "tally",
    "voucher_type": "Sales",
    "voucher_no": "SAL-000006",
    "party_name": "Karera AR",
    "business_name": "BranchlessPay Inc",
    "business_address": "123 MG Road, Bengaluru, India",
    "pos_system": "Tally Prime",
    "location_id": "29ABCDE1234F1Z5",
    "company_name": "BranchlessPay Inc",
    "company_id": "29ABCDE1234F1Z5"
  },
  "timestamp": "2026-06-11T05:48:37.000Z"
}
```

Notes:

- `reference_id` === `metadata.voucher_no` (auditor-friendly).
- `voucher_date` = business date from Tally (date only).
- `anchor_time` = UTC moment of POST (audit delay visible vs voucher date).
- `timestamp` = same as `anchor_time` for API backward compatibility (deprecated alias).
- `company_id` omitted when empty (e.g. EDU company without GSTIN).
- `content_hash` computed over payload **excluding** `content_hash` (sorted keys).

---

## Expected response (platform target)

```json
{
  "ok": true,
  "anchor_id": "4178fbde-c39a-4969-b5b0-7c4120e22e80",
  "content_hash": "9f73aab4f82d...",
  "anchored_at": "2026-06-11T05:48:37.957Z",
  "status": "queued",
  "verify_url": "https://branchlesspay.com/verify/4178fbde-c39a-4969-b5b0-7c4120e22e80"
}
```

**Open item:** Server `content_hash` may differ from client hash until BP confirms canonicalization rules.

---

## Config (`BranchlessPay_Config.tdl`)

```
BPCompanyName    : "ABC Trading Pvt Ltd"
BPCompanyId      : "29ABCDE1234F1Z5"
BPCompanyAddress : "123 MG Road, Bengaluru, Karnataka, India"
BPPosSystem      : "Tally Prime"
BPLocationId     : ""
BPCurrencyDefault : "INR"
```

---

## CLI

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -VoucherType Sales -Amount 111 `
  -PartyName "Karera AR" -Date "2026-04-01"
```

CLI accepts Tally voucher number (`6`); sidecar formats `SAL-000006` automatically.

---

## Implementation

- `scripts/bp_payload.ps1` — formatting, hash, payload builder
- `scripts/anchor_manual.ps1` — single voucher POST
- `scripts/anchor_batch.ps1` — batch from `data/daybook_vouchers.json`
