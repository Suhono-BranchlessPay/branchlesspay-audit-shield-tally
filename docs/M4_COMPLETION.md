# M4 Completion — Distribution

**Version:** 1.3.5 · **Build:** `scripts/package_m4_release.ps1`

---

## Deliverables

| Item | Path |
|------|------|
| Release ZIP | `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` |
| Staging folder | `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5/` |
| One-click install | `INSTALL.bat` (inside ZIP) |
| Distribution guide | `docs/M4_DISTRIBUTION.md` |
| Download page | `docs/download/index.html` |
| Optional TCP | `docs/M4_TCP_GUIDE.md` |

---

## Rebuild release

```powershell
powershell -ExecutionPolicy Bypass -File scripts\package_m4_release.ps1
```

---

## Publish (web team) — **WAIT FOR PM APPROVAL**

See [REVIEW_WORKFLOW.md](REVIEW_WORKFLOW.md). **Do not** upload ZIP or publish `/in` until approved.

1. Upload `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` to CDN
2. Set URL in `docs/download/index.html` (`DOWNLOAD_URL`)
3. Deploy HTML to **https://branchlesspay.com/in**

---

## Test install from ZIP

1. Extract to temp folder
2. Edit `BranchlessPay_Config.tdl`
3. Quit Tally → `INSTALL.bat`
4. `scripts\verify_tally_setup.ps1`

All milestones M0–M4 complete (pending production upload + M3 email send).
