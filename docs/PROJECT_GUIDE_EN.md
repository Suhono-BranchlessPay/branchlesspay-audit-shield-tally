# BranchlessPay Audit Shield × TallyPrime — Project Guide (Step-by-Step)

English summary. Full Indonesian guide: [PROJECT_GUIDE.md](PROJECT_GUIDE.md)

**TDL version:** v1.3.5  
**M1 status:** **Verified anchor** (Sales #6 → Monad)  
**Example:** https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04

---

## Architecture

| Path | Flow | Use for |
|------|------|---------|
| **A (stable)** | Day Book data → `scripts/anchor_manual.ps1` → BP API → verify URL | **M1 demo & milestone** |
| **B (experimental)** | TDL Gateway / Ctrl+Shift+B → JSON shim :8787 → API | Menu UX, not reliable on Alteration screen |

---

## One-time setup

1. Set token in `C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl` (never commit).
2. Quit Tally → run `scripts\install_tdl_windows.ps1`.
3. Run `scripts\verify_tally_setup.ps1`.
4. Open Tally → F1 → TDLs → F4 → **2 files Loaded**.

---

## Company & masters

- Company: **BranchlessPay Inc**, FY from 1-Apr-2026
- Ledgers: Sales_accounts, parties (Cash, Karera AR, …)
- Stock: Sugars (kg) if using inventory Sales

---

## M1 — Stable anchor (Path A)

After voucher is saved in Day Book:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\anchor_manual.ps1" `
  -ReferenceId "6" `
  -Amount 111 `
  -PartyName "Karera AR" `
  -VoucherType "Sales" `
  -Date "2026-04-01"
```

Open printed verify URL → expect **VERIFIED** / **COMPLETED**.

---

## M1 — Experimental TDL (Path B)

1. `scripts\start_json_shim.ps1`
2. Gateway → **E** (Test Connection)
3. Gateway → **U** (manual form) or voucher **Ctrl+Shift+B**
4. If hang or no popup → use Path A

**Do not use Ctrl+A on voucher screen** — that saves the voucher, not anchor.

---

## Gateway shortcuts (v1.3.5)

| Key | Action |
|-----|--------|
| W | Audit menu |
| E | Test Connection |
| U | Anchor form |
| J | Anchor Sales form |
| Ctrl+Shift+B | Anchor from voucher (experimental) |

---

## Milestones

| Milestone | Status |
|-----------|--------|
| M0 Repo | Done |
| M1 Anchor + verify | Done (Path A); TDL in-voucher still blocked |
| M2 All voucher types | Pending |
| M3 Screenshots + Hindi | Pending |
| M4 Distribution | Pending |

---

## M2 — All voucher types

Same flow as Sales: save in Day Book → run `anchor_manual.ps1` with correct `-VoucherType`:

| Tally | Shortcut | `-VoucherType` |
|-------|----------|----------------|
| Purchase | F9 | `Purchase` |
| Payment | F5 | `Payment` |
| Receipt | F6 | `Receipt` |
| Journal | F7 | `Journal` |

## M3 — Screenshots

Capture `01`–`05` in `docs/screenshots/` (see checklist). Email suhono@branchlesspay.com with verify URLs + blockers doc.

## M4 — Distribution

Package TDL + scripts as `.tcp` or ZIP; coordinate download page on branchlesspay.com/in.

Full steps: [PROJECT_GUIDE.md](PROJECT_GUIDE.md) sections 8b–8e.

---

## Related docs

- [M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md) — technical blockers
- [M1_DEMO_RUNBOOK.md](M1_DEMO_RUNBOOK.md) — demo script
- [TESTING_CHECKLIST.md](TESTING_CHECKLIST.md) — QA checklist

Contact: suhono@branchlesspay.com
