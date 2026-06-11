# Verify page field mapping — Tally → Business Information

The verify page **Business Information** panel was built for Square/POS merchants. Tally must send the same logical keys so auditors see a complete record.

---

## UI → metadata keys (sidecar sends)

| Verify page label | metadata field | Tally source | Example |
|-------------------|----------------|--------------|---------|
| **Business** | `business_name` | Company name | `BranchlessPay Inc` |
| **Address** | `business_address` | `BPCompanyAddress` in config | `Mumbai, Maharashtra, India` |
| **POS System** | `pos_system` | Fixed / config | `Tally Prime` |
| **Location ID** | `location_id` | GSTIN → `BPCompanyId`, else company name | `29ABCDE1234F1Z5` |

Aliases kept for Tally / India panel:

| Field | Purpose |
|-------|---------|
| `company_name` | Same as `business_name` |
| `company_id` | GSTIN (optional) |
| `erp` | `tally` |

---

## Config (`BranchlessPay_Config.tdl`)

```
BPCompanyName    : "ABC Trading Pvt Ltd"
BPCompanyId      : "29ABCDE1234F1Z5"
BPCompanyAddress : "123 MG Road, Bengaluru, Karnataka, India"
BPPosSystem      : "Tally Prime"
BPLocationId     : ""
```

`BPLocationId` empty → uses `BPCompanyId` (GSTIN), else `BPCompanyName`.

---

## BP platform (if panel still empty)

Server verify renderer should map:

```javascript
business: metadata.business_name || metadata.company_name
address: metadata.business_address
pos_system: metadata.pos_system || metadata.erp
location_id: metadata.location_id || metadata.company_id
```

POST **without** these keys (Odoo / Square legacy) must remain unchanged.

---

## Test

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" `
  -VoucherType Sales -Date "2026-04-01"
```

Confirm verify page Business Information is populated.
