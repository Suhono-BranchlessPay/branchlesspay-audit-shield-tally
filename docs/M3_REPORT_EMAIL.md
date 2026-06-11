# M3 Milestone Report — Email Draft

**To:** suhono@branchlesspay.com  
**Cc:** support@branchlesspay.com (optional)  
**Subject:** Tally Prime Audit Shield — M1–M3 milestone report (BranchlessPay Inc test company)

---

Hi Suhono,

Please find our **Tally Prime Audit Shield** milestone report for the BranchlessPay Inc test environment (TallyPrime EDU, FY from 1-Apr-2026).

## Summary

| Milestone | Status | Notes |
|-----------|--------|-------|
| **M0** Repo + TDL v1.3.5 | Done | `branchlesspay-audit-shield-tally` |
| **M1** Anchor + Monad verify | Done | Sales #6 VERIFIED on Monad Testnet |
| **M2** All 5 voucher types | Done | Sidecar path; vouchers in Day Book |
| **M3** Screenshots + docs | Done | 6 PNGs + Hindi guides updated |

**Stable integration path:** Tally Day Book → `scripts/anchor_manual.ps1` / `anchor_batch.ps1` → BranchlessPay API → verify URL.

TDL provides Gateway menu, Test Connection, and voucher marker. In-voucher HTTP from TDL remains **blocked** — see attached blocker doc for Monad/DeltaV discussion.

## Primary verify proof (M1)

**Sales #6 — Karera AR — INR 111.00 — 1-Apr-2026**

https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04

Status: **VERIFIED / COMPLETED** on Monad Testnet.

## All anchored vouchers (latest run)

| Type | Ref | Party | Amount (INR) | Verify URL |
|------|-----|-------|--------------|------------|
| Sales | 1 | Cash | 1234 | https://branchlesspay.com/verify/dbc42d99-3e6c-46e6-8c9f-36951c3dd47d |
| Sales | 2 | ABC Trading | 121 | https://branchlesspay.com/verify/36132e24-edb6-43aa-b52b-5895dd635554 |
| Sales | 3 | ABC Trading | 6 | https://branchlesspay.com/verify/77741af2-f006-46b0-b2e8-d8a8f5031092 |
| Sales | 4 | Toyota Motor Mfg | 21 | https://branchlesspay.com/verify/c3b48ac5-85b2-4ba4-aa74-3892aa59955c |
| Sales | 5 | Jamal PVT | 212 | https://branchlesspay.com/verify/04448f18-d69e-4525-a44c-a93258b675e0 |
| Sales | 6 | Karera AR | 111 | https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04 |
| Purchase | 1 | ABC Trading | 500 | https://branchlesspay.com/verify/52309e6b-5ee4-4b45-8fcc-aa6a1f0abbbe |
| Payment | 1 | ABC Trading | 200 | https://branchlesspay.com/verify/3f3e6afb-fe0d-4f5e-9c25-b4780d68a771 |
| Receipt | 1 | Karera AR | 150 | https://branchlesspay.com/verify/e5c2f50d-067c-4b04-a5dd-72f28142015a |
| Journal | 1 | Office Expenses | 50 | https://branchlesspay.com/verify/9c7a0daf-16f0-4ccd-b400-e382dae6ba3e |

Full list: `docs/M2_ANCHOR_COMMANDS.md`

## Attachments (repo paths)

- `docs/screenshots/` — 01–06 (Gateway, TDL loaded, Day Book, voucher screen, batch output, verify page)
- `docs/M1_BLOCKERS_EN.md` — TDL technical blockers + community asks
- `docs/PROJECT_GUIDE.md` — step-by-step project guide
- `README.hi.md` / `docs/SETUP.hi.md` — Hindi setup (M3)

## Environment

- **Tally:** TallyPrime standard, Educational Mode
- **Company:** BranchlessPay Inc
- **TDL deploy:** `C:\TallyTDL\BranchlessPay\`
- **Test date:** 1-Apr-2026

## Next (M4)

- Package as `.tcp` or Windows installer
- Download page on branchlesspay.com/in

Please confirm receipt and advise on M4 packaging priority and Frappe App Store timing.

Best regards,  
Verry  
BranchlessPay Audit Shield — Tally integration

---

**Send checklist**

- [ ] Attach `docs/M3_screenshots.zip` (6 PNGs)
- [ ] Attach or link `docs/M1_BLOCKERS_EN.md`
- [ ] Send from your email client (this file is draft only)
