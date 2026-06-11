# Tally Prime Setup Guide — BranchlessPay Audit Shield

Full step-by-step: [PROJECT_GUIDE.md](PROJECT_GUIDE.md)

**TDL version:** v1.3.5 · Deploy path: `C:\TallyTDL\BranchlessPay\`

---

## 1. Prerequisites

| Item | Notes |
|------|-------|
| Tally Prime | 3.x / 4.x standard — **not** Edit Log |
| License key | Bearer token from branchlesspay.com |
| Windows | PowerShell for scripts |

---

## 2. Files (do not load legacy `BranchlessPay.tdl`)

| File | Role |
|------|------|
| `BranchlessPay_Menu.tdl` | Menu, marker, API hooks |
| `BranchlessPay_Config.tdl` | License key + `BPApiUrl` (local only) |

---

## 3. Configure license key

Edit **`C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl`**:

```tdl
[System: Formula]
    BPLicenseKey : "bp_test_verry_YOUR_TOKEN_HERE"
    BPCurrencyDefault : "INR"
    BPApiUrl : "http://127.0.0.1:8787/anchor"
```

Never commit real tokens. Use `config/license.sample.ini` as template.

---

## 4. Install (automated)

**Quit Tally completely**, then:

```powershell
powershell -ExecutionPolicy Bypass -File "path\to\scripts\install_tdl_windows.ps1"
```

This copies TDL to `C:\TallyTDL\BranchlessPay\` and registers paths in `tally.ini`.

---

## 5. Verify

```powershell
powershell -ExecutionPolicy Bypass -File scripts\verify_tally_setup.ps1
```

In Tally: **F1 → TDLs → F4** → 2 files **Loaded**. Gateway shows BranchlessPay menus.

---

## 6. Anchor a voucher (M1 — stable)

After voucher exists in Day Book:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" `
  -Amount 111 `
  -PartyName "Karera AR" `
  -VoucherType "Sales" `
  -Date "2026-04-01"
```

Open printed verify URL.

Optional TDL test: start `scripts\start_json_shim.ps1`, then Gateway → **E** (Test Connection).

---

## 7. Troubleshooting

| Problem | Fix |
|---------|-----|
| TDL error on startup | F1 → Help → TDL; fix syntax; redeploy |
| 401 Invalid API key | New token from BranchlessPay |
| TDL hang on anchor | Use `anchor_manual.ps1` (Path A) |
| Ctrl+A no anchor popup | Ctrl+A = **Save voucher**; use sidecar or Gateway **U** |
| Shortcut Tik only | See [M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md) |

---

## 8. curl test (no Tally)

```bash
export BP_LICENSE_KEY="your_token"
bash scripts/test_anchor.sh
```

Expected: HTTP **202**, `"ok": true`

Contact: suhono@branchlesspay.com
