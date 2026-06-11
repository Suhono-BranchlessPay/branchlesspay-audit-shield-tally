# M4 — Distribution Guide

**Version:** 1.3.5 · **Product:** BranchlessPay Audit Shield for Tally Prime

---

## Release artifacts

| Artifact | Path | Purpose |
|----------|------|---------|
| **ZIP (primary)** | `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` | End-user download |
| Staging folder | `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5/` | Unpacked layout |
| Download page draft | `docs/download/index.html` | Upload to branchlesspay.com/in |
| TCP guide | `docs/M4_TCP_GUIDE.md` | Optional Tally `.tcp` via Tally tools |

Build:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\package_m4_release.ps1
```

---

## ZIP contents

```
BranchlessPay-Audit-Shield-Tally-v1.3.5/
├── BranchlessPay_Menu.tdl
├── BranchlessPay_Config.tdl      ← sample token; user edits locally
├── INSTALL.bat                   ← double-click install (quit Tally first)
├── INSTALL.txt
├── VERSION
├── license.txt
├── README.md / README.hi.md
├── config/license.sample.ini
├── scripts/
│   ├── install_tdl_windows.ps1
│   ├── verify_tally_setup.ps1
│   ├── anchor_manual.ps1
│   └── ...
└── docs/
    ├── SETUP.md
    └── ...
```

**Not included:** real API keys, `new key testing.txt`, local config with secrets.

---

## End-user install (3 steps)

1. Download ZIP from branchlesspay.com/in (or GitHub Releases)
2. Extract → edit `BranchlessPay_Config.tdl` → set `BPLicenseKey`
3. **Quit Tally** → run `INSTALL.bat` → run `scripts\verify_tally_setup.ps1`

Anchor vouchers: `scripts\anchor_manual.ps1` (see SETUP.md).

---

## Deploy to branchlesspay.com/in

1. Upload `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` to CDN / static hosting
2. Publish `docs/download/index.html` (update `DOWNLOAD_URL` constant)
3. Link from main site: **India → Tally Prime → Download**

Coordinate with BranchlessPay web team for HTTPS path, e.g.:

`https://branchlesspay.com/in/downloads/branchlesspay-audit-shield-tally-v1.3.5.zip`

---

## Optional: `.tcp` (Tally Composer Package)

ZIP + `install_tdl_windows.ps1` is the **supported M4 path** for Windows.

For native Tally `.tcp` distribution, see [M4_TCP_GUIDE.md](M4_TCP_GUIDE.md).

---

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File scripts\uninstall_tally_windows.ps1
```

Removes TDL registration from `tally.ini` (does not delete company data).

---

## Version bump checklist

1. Update `VERSION` and menu title in `BranchlessPay_Menu.tdl`
2. Run `package_m4_release.ps1`
3. Update `docs/download/index.html` version + URL
4. Tag git: `tally-v1.3.5`

Contact: suhono@branchlesspay.com
