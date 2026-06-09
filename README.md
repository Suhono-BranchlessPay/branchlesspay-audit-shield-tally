# BranchlessPay Audit Shield — Tally Prime

Immutable audit trail for Tally Prime vouchers — SHA-256 hash anchored to the BranchlessPay network on save.

| Item | Value |
|------|-------|
| Publisher | Branchlesspay, Inc. |
| Target | Tally Prime 3.x / 4.x |
| Integration | TDL (Tally Definition Language) + HTTP POST |
| API | `POST https://branchlesspay.com/api/v1/anchor` |
| Status | **Development** (skeleton v0.1.0) |
| Hindi guide | [README.hi.md](README.hi.md) |

---

## What this does

When a user **accepts** (saves) a voucher in Tally Prime, the TDL extension:

1. Reads voucher number, amount, party, narration
2. Builds a JSON payload (`event_type: tally_voucher_saved`)
3. POSTs to BranchlessPay API with your license key
4. Shows success/failure message (anchor ID / TX hash via API response — WIP)

### Voucher types hooked (skeleton)

| Tally voucher | Event |
|---------------|-------|
| Sales | `BP.OnVoucherSaved` on form accept |
| Purchase | same |
| Payment | same |
| Receipt | same |
| Journal | same |

---

## Requirements

- Tally Prime 3.x or 4.x (Release 6.4.1+ recommended for HTTP JSON POST)
- Internet access from the Tally workstation
- BranchlessPay license key (Bearer token from [branchlesspay.com](https://branchlesspay.com))
- TDL enabled: **F12 → Configuration → TDL & Add-On**

---

## Quick install

1. Clone this repo or download `BranchlessPay.tdl`
2. Copy `BranchlessPay_Config.tdl` and set your license key (never commit real keys)
3. In Tally Prime: **F12 → TDL Configuration → attach files** (Config loads after main TDL)
4. Restart Tally
5. Gateway of Tally → **BranchlessPay Audit** → **Test Connection**

Detailed steps: [docs/SETUP.md](docs/SETUP.md)

---

## File layout

```
branchlesspay-audit-shield-tally/
├── BranchlessPay.tdl          # Main TDL — voucher hooks + HTTP POST
├── BranchlessPay_Config.tdl   # License key (local copy, gitignored pattern)
├── README.md                  # English
├── README.hi.md               # Hindi
├── docs/
│   ├── SETUP.md
│   ├── SETUP.hi.md
│   └── TESTING_CHECKLIST.md
├── scripts/
│   └── test_anchor.sh         # curl test without Tally
└── config/
    └── license.sample.ini
```

---

## API payload (reference)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SV-001",
  "amount": 150000,
  "currency": "INR",
  "timestamp": "2026-06-09",
  "metadata": {
    "voucher_type": "Sales",
    "party_name": "Acme Traders",
    "narration": "Invoice for goods",
    "erp": "tally"
  }
}
```

Authorization: `Bearer YOUR_LICENSE_KEY`

---

## Testing without Tally

```bash
export BP_LICENSE_KEY="bp_test_verry_..."
bash scripts/test_anchor.sh
```

Expected: HTTP **202**, `"ok": true`, `"status": "queued"`

Full checklist: [docs/TESTING_CHECKLIST.md](docs/TESTING_CHECKLIST.md)

---

## Screenshots required (milestone)

1. Tally voucher **before** anchor (BP fields empty / no message)
2. Tally voucher **after** anchor (success dialog)
3. BranchlessPay confirmation / verify page
4. Tally log or menu showing TX hash / queued status

Save to `docs/screenshots/` when captured.

---

## Roadmap

| Milestone | Deliverable |
|-----------|-------------|
| M0 | Repo + TDL skeleton + README (this commit) |
| M1 | Working HTTP POST + Authorization header |
| M2 | All 5 voucher types tested locally |
| M3 | 4 screenshots + Hindi setup guide verified |
| M4 | Distribution package (.tcp / installer) |

---

## Related repos

| ERP | Repo |
|-----|------|
| Odoo | [branchlesspay-audit-shield](https://github.com/Suhono-BranchlessPay/branchlesspay-audit-shield) |
| ERPNext | [branchlesspay-audit-shield-erpnext](https://github.com/Suhono-BranchlessPay/branchlesspay-audit-shield-erpnext) |
| Tally | this repo |

Shared Python client: `src/branchlesspay_core` (monorepo) — `tally_adapter.py` (planned).

---

## Resources

- TDL docs: https://tdl.tallysolutions.com
- HTTP JSON integration: https://help.tallysolutions.com/tally-prime-integration-using-json-1/
- BranchlessPay API: https://branchlesspay.com/docs

---

## License

OPL-1 — Branchlesspay, Inc.

## Support

suhono@branchlesspay.com · https://branchlesspay.com
