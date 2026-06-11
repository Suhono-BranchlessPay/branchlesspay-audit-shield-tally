# BranchlessPay Audit Shield — Tally Prime

Immutable audit trail for Tally Prime vouchers — SHA-256 hash anchored to BranchlessPay and verified on Monad.

| Item | Value |
|------|-------|
| Publisher | Branchlesspay, Inc. |
| Target | Tally Prime 3.x / 4.x (standard, not Edit Log) |
| Integration | TDL menu + **Windows sidecar** (M1 stable) + optional JSON shim |
| API | `POST https://branchlesspay.com/api/v1/anchor` |
| TDL version | **v1.3.5** |
| M1 status | **Verified** — [example verify page](https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04) |
| Hindi guide | [README.hi.md](README.hi.md) |

**Internal review:** Do **not** publish ZIP or branchlesspay.com/in until PM approves — [docs/REVIEW_WORKFLOW.md](docs/REVIEW_WORKFLOW.md)

**Push private repo:** [docs/PUSH_TO_GITHUB.md](docs/PUSH_TO_GITHUB.md)

---

## What this does

1. User saves accounting vouchers in Tally Prime (Day Book).
2. Anchor sends voucher metadata to BranchlessPay API (`tally_voucher_saved`).
3. BranchlessPay records content hash and anchors to Monad.
4. Anyone can verify at `https://branchlesspay.com/verify/[anchor_id]`.

### M1 stable path (recommended)

**Tally Day Book → `scripts/anchor_manual.ps1` → BranchlessPay API → verify URL**

TDL provides Gateway menu, Test Connection, and voucher marker. In-voucher HTTP from TDL is **experimental** (see [M1_BLOCKERS_EN.md](docs/M1_BLOCKERS_EN.md)).

---

## Requirements

- Windows + Tally Prime (Release 6.4.1+ for HTTP JSON in TDL)
- BranchlessPay license key (Bearer token)
- PowerShell for install / anchor scripts

---

## Quick start

```powershell
# 1. Edit C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl — set BPLicenseKey

# 2. Quit Tally, then deploy TDL
powershell -ExecutionPolicy Bypass -File scripts\install_tdl_windows.ps1

# 3. Verify
powershell -ExecutionPolicy Bypass -File scripts\verify_tally_setup.ps1

# 4. After voucher saved in Day Book — anchor (M1)
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" -VoucherType Sales -Date "2026-04-01"
```

Detailed steps: [docs/SETUP.md](docs/SETUP.md) · [docs/M1_DEMO_RUNBOOK.md](docs/M1_DEMO_RUNBOOK.md)

---

## File layout

```
branchlesspay-audit-shield-tally/
├── BranchlessPay_Menu.tdl       # Main TDL (Gateway, marker, API hooks)
├── BranchlessPay_Config.tdl     # Sample config (real key in C:\TallyTDL\ only)
├── BranchlessPay.tdl            # Legacy — do not load alongside Menu
├── MILESTONE_TALLY.md
├── docs/
│   ├── INDEX.md                 # Doc index
│   ├── PROJECT_GUIDE.md         # ★ Step-by-step (ID)
│   ├── PROJECT_GUIDE_EN.md
│   ├── M1_DEMO_RUNBOOK.md
│   ├── M1_BLOCKERS_EN.md
│   ├── TESTING_CHECKLIST.md
│   ├── SETUP.md
│   └── INTEGRATION_OPTIONS.md
└── scripts/
    ├── package_m4_release.ps1   # ★ Build M4 ZIP
    ├── install_tdl_windows.ps1
    ├── verify_tally_setup.ps1
    ├── start_json_shim.ps1
    ├── anchor_manual.ps1        # ★ M1 stable anchor
    └── test_anchor.sh
```

Deployed copy: `C:\TallyTDL\BranchlessPay\`

---

## API payload (reference)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SAL-000006",
  "voucher_date": "2026-04-01",
  "anchor_time": "2026-06-11T12:00:00.000Z",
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

See [docs/BP_PILOT_PAYLOAD.md](docs/BP_PILOT_PAYLOAD.md) for pilot India spec.

Authorization: `Bearer YOUR_LICENSE_KEY`

---

## Roadmap

| Milestone | Status |
|-----------|--------|
| M0 Repo + TDL | ✅ |
| M1 Anchor + verify on Monad | ✅ (sidecar) |
| M2 All 5 voucher types | ✅ (sidecar) |
| M3 Screenshots + Hindi + report draft | ✅ (email pending send) |
| M4 Distribution | ✅ (ZIP + page draft; CDN upload pending) |

See [MILESTONE_TALLY.md](MILESTONE_TALLY.md).

---

## Related repos

| ERP | Repo |
|-----|------|
| Odoo | branchlesspay-audit-shield |
| ERPNext | branchlesspay-audit-shield-erpnext |
| Tally | this repo |

---

## Support

suhono@branchlesspay.com · https://branchlesspay.com

License: OPL-1 — Branchlesspay, Inc.
