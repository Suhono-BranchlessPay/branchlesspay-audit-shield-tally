# Milestone — Tally Prime Audit Shield

Repo: `branchlesspay-audit-shield-tally`  
Target: Q3 2026 · Priority: **HIGHEST**  
TDL: **v1.3.5** · Guide: [docs/PROJECT_GUIDE.md](docs/PROJECT_GUIDE.md)

---

## M0 — Repo skeleton ✅

| Item | Status |
|------|--------|
| `BranchlessPay_Menu.tdl` + `BranchlessPay_Config.tdl` | ✅ |
| README EN + HI, SETUP guides | ✅ |
| `scripts/install_tdl_windows.ps1` | ✅ |
| `scripts/verify_tally_setup.ps1` | ✅ |
| `scripts/anchor_manual.ps1` (sidecar) | ✅ |
| Testing checklist + project guide | ✅ |

---

## M1 — Working anchor ✅ (Path A)

| Item | Status |
|------|--------|
| Valid API token (HTTP 202) | ✅ |
| JSON shim localhost:8787 | ✅ |
| TDL Gateway menu + voucher marker | ✅ |
| **Sales #6 anchored + VERIFIED on Monad** | ✅ |
| Verify: [160646d2-…](https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04) | ✅ |
| TDL end-to-end from voucher Alteration | ❌ blocked — see [M1_BLOCKERS_EN.md](docs/M1_BLOCKERS_EN.md) |
| Stable demo path | ✅ `scripts/anchor_manual.ps1` |

---

## M2 — All voucher types ✅ (Path A sidecar)

Guide: [PROJECT_GUIDE.md §8b](docs/PROJECT_GUIDE.md) · Results: [data/anchor_results.json](data/anchor_results.json)

- [x] Sales #1–#5 anchored via sidecar
- [x] Purchase #1 — [verify](https://branchlesspay.com/verify/4b094b33-b699-4fa6-a22d-1dd40da2598b) **VERIFIED**
- [x] Payment #1 — [verify](https://branchlesspay.com/verify/069d1197-f9ed-485c-9d9e-e41fa3fd9525)
- [x] Receipt #1 — [verify](https://branchlesspay.com/verify/dda48867-a385-4dbb-9609-50861b45bbec)
- [x] Journal #1 — [verify](https://branchlesspay.com/verify/a6d94c56-1a90-46ac-b4c7-731c0b665523)
- [x] 10 vouchers in Tally Day Book (6 Sales + 4 M2 types)

---

## M3 — Screenshots + docs ✅

Guide: [M3_COMPLETION.md](docs/M3_COMPLETION.md) · Email: [M3_REPORT_EMAIL.md](docs/M3_REPORT_EMAIL.md)

- [x] Screenshots `01`–`06` in `docs/screenshots/`
- [x] Hindi setup updated ([README.hi.md](README.hi.md), [SETUP.hi.md](docs/SETUP.hi.md))
- [x] Report draft for suhono@branchlesspay.com — **send email from draft**

---

## M4 — Distribution ✅

Guide: [M4_DISTRIBUTION.md](docs/M4_DISTRIBUTION.md) · Page: [docs/download/index.html](docs/download/index.html)

- [x] Release ZIP: `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip`
- [x] `INSTALL.bat` + `scripts/package_m4_release.ps1`
- [x] Download page draft (branchlesspay.com/in)
- [x] Optional `.tcp` guide: [M4_TCP_GUIDE.md](docs/M4_TCP_GUIDE.md)
- [ ] Upload ZIP to production CDN + publish HTML (**wait for PM approval** — [REVIEW_WORKFLOW.md](docs/REVIEW_WORKFLOW.md))

---

## Quick commands

```powershell
# Deploy TDL (quit Tally first)
powershell -ExecutionPolicy Bypass -File scripts\install_tdl_windows.ps1

# M1 anchor (stable)
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" -VoucherType Sales -Date "2026-04-01"
```

Contact: suhono@branchlesspay.com
