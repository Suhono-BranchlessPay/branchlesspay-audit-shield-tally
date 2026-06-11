# Release review workflow — DO NOT publish yet

**Status:** Internal review only (May–June 2026)

---

## Policy

| Item | Now | After PM approval |
|------|-----|-------------------|
| `dist/*.zip` on branchlesspay.com/in | **NO** | Upload to CDN |
| `docs/download/index.html` live | **NO** | Deploy to branchlesspay.com/in |
| GitHub repo | **Private** — share link for review | May go public or stay private |
| GitHub Releases / public download | **NO** | Optional after approval |

---

## Review checklist (PM / suhono)

- [ ] TDL v1.3.5 loads (2 files, Gateway menu)
- [ ] Sidecar anchor path documented (`anchor_manual.ps1`)
- [ ] No real API keys in repo (`BranchlessPay_Config.tdl` = placeholder only)
- [ ] Screenshots M3 acceptable (`docs/screenshots/`)
- [ ] M1 blockers doc accurate (`M1_BLOCKERS_EN.md`)
- [ ] M4 ZIP installs cleanly (`INSTALL.bat` + verify script)
- [ ] Hindi docs OK (`README.hi.md`, `SETUP.hi.md`)

---

## After approval

1. Upload `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` to production CDN
2. Update `DOWNLOAD_URL` in `docs/download/index.html`
3. Publish page at **https://branchlesspay.com/in**
4. Optional: GitHub Release (if repo made public)

Until then: **review via private GitHub repo only.**

Contact: suhono@branchlesspay.com
