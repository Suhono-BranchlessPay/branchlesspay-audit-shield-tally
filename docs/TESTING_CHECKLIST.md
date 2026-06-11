# Testing Checklist — TallyPrime BranchlessPay Audit Shield

**Target:** TallyPrime standard (`C:\Program Files\TallyPrime`) — not Edit Log  
**TDL version:** v1.3.5  
**M1 stable path:** `scripts/anchor_manual.ps1`  
**Guide:** [PROJECT_GUIDE.md](PROJECT_GUIDE.md)

---

## 0. Pre-flight

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\verify_tally_setup.ps1"
```

- [ ] TallyPrime detected
- [ ] 2 TDL files in `tally.ini`
- [ ] Marker shows **BP v1.3.5**
- [ ] License key in `C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl`
- [ ] API returns HTTP 202 (script test)

---

## 1. TDL load

1. Quit Tally fully
2. Run `scripts\install_tdl_windows.ps1`
3. Open Tally → **F1 → TDLs → F4** → **2 files Loaded**
4. Gateway: BranchlessPay Audit, BP Test Connection, BP Anchor Voucher, BP Anchor Sales

| Check | Pass |
|-------|------|
| TC-T00: Gateway menu visible | [ ] |
| TC-T00b: **W** opens audit menu v1.3.5 | [ ] |

---

## 2. Master data (once)

Company **BranchlessPay Inc**, date **1-Apr-2026**.

| Master | Example |
|--------|---------|
| Sales ledger | Sales_accounts |
| Party | Cash, Karera AR |
| Stock | Sugars (kg) |

---

## 3. M1 — Stable anchor (Path A) ★

| Step | Action | Pass |
|------|--------|------|
| TC-M1A | Save Sales voucher in Day Book | [x] #6 Karera AR 111 |
| TC-M1B | Run `anchor_manual.ps1` with voucher fields | [x] |
| TC-M1C | Output `ok: true` + `anchor_id` | [x] |
| TC-M1D | Open verify URL → **VERIFIED** | [x] 160646d2-… |

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" `
  -VoucherType Sales -Date "2026-04-01"
```

---

## 4. M1 — TDL path (Path B, experimental)

Start shim: `scripts\start_json_shim.ps1`

| Step | Action | Pass |
|------|--------|------|
| TC-T06 | Gateway → **E** Test Connection | [ ] |
| TC-T06b | Popup result (not hang) | [ ] |
| TC-T07 | Gateway → **U** → fill form → Ctrl+Shift+S | [ ] |
| TC-T08 | Voucher Alteration → Ctrl+Shift+B | [ ] |

If hang or Tik only → document and use Path A.

---

## 5. Other voucher types (M2)

| # | Type | Sidecar anchor | Pass |
|---|------|----------------|------|
| TC-T02 | Purchase | [x] sidecar | [x] VERIFIED |
| TC-T03 | Payment | [x] sidecar | [x] queued/verify |
| TC-T04 | Receipt | [x] sidecar | [x] queued/verify |
| TC-T05 | Journal | [x] sidecar | [x] queued/verify |

---

## 6. Verify online

- [ ] https://branchlesspay.com/verify/[anchor_id]
- [ ] Reference ID = voucher number
- [ ] Status VERIFIED / COMPLETED
- [ ] Monad TX visible

---

## 7. Screenshots (M3) — done

All in `docs/screenshots/` · Zip: `docs/M3_screenshots.zip`

- [x] `01_gateway_menu.png` … `06_verify_online.png`

---

## 8. M3 docs + report

- [x] Hindi guides updated (`README.hi.md`, `SETUP.hi.md`)
- [x] Email draft: [M3_REPORT_EMAIL.md](M3_REPORT_EMAIL.md)
- [ ] **Send email** to suhono@branchlesspay.com (attach zip + blocker doc)

---

## 9. M4 distribution

- [x] `scripts/package_m4_release.ps1` builds ZIP
- [x] `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip`
- [x] `docs/download/index.html` draft
- [ ] Upload ZIP + publish page on branchlesspay.com/in — **blocked until PM approval** ([REVIEW_WORKFLOW.md](REVIEW_WORKFLOW.md))

---

## Gateway shortcuts (v1.3.5)

| Key | Action |
|-----|--------|
| **W** | BranchlessPay Audit menu |
| **E** | Test Connection |
| **U** | Anchor form (not **A** = Alter) |
| **J** | Anchor Sales form |

Voucher screen: **Ctrl+Shift+B** (experimental). **Ctrl+A = Save only.**

---

## Re-deploy

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install_tdl_windows.ps1
```

Quit Tally → reopen → confirm **v1.3.5**.
