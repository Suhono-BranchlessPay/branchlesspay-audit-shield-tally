# Optional — Tally `.tcp` package (native TDL distribution)

The **primary M4 deliverable** is the Windows ZIP built by `scripts/package_m4_release.ps1`.

Tally `.tcp` (Tally Composer / TCP) packages are optional for users who install TDL only through Tally's Add-On manager without running PowerShell.

---

## When to use `.tcp`

| Method | Best for |
|--------|----------|
| **ZIP + INSTALL.bat** | Windows admins, full scripts (anchor sidecar, verify) |
| **`.tcp`** | TDL-only install via Tally UI (F1 → Add-On) |

Both load the same two files:

- `BranchlessPay_Menu.tdl`
- `BranchlessPay_Config.tdl`

---

## Create `.tcp` (manual — Tally tools)

1. Install **TallyPrime** with TDL development access (or Tally Developer if available).
2. Place TDL files in a folder, e.g. `C:\TallyTDL\BranchlessPay\`.
3. Open **TallyPrime → F1 → TDLs & Add-Ons → F3: Manage Local TDLs** (or TCP workflow per your Tally version).
4. Use **Export / Create TCP** (wording varies by release) to bundle:
   - `BranchlessPay_Menu.tdl`
   - `BranchlessPay_Config.tdl` (with `YOUR_TOKEN_HERE` placeholder)
5. Name output: `BranchlessPay-Audit-Shield-v1.3.5.tcp`
6. Copy to `dist/` and link from download page.

> Exact menu labels differ between TallyPrime 4.x / 5.x / 7.x. If **Export TCP** is not visible in Educational Mode, build `.tcp` on a licensed Tally workstation or ship ZIP-only for M4.

---

## After `.tcp` install

User must still:

1. Edit config with real `BPLicenseKey` (Config TDL path shown in TDL Management).
2. Use **`scripts/anchor_manual.ps1`** from the ZIP for stable M1/M2 anchor (sidecar).

In-voucher HTTP anchor remains experimental — see [M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md).

---

## Placeholder in repo

After creating `.tcp` locally:

```
dist/BranchlessPay-Audit-Shield-v1.3.5.tcp
```

Add download link in `docs/download/index.html` next to the ZIP.
