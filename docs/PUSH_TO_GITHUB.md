# Push to private GitHub (internal review)

**Do not publish ZIP or branchlesspay.com/in until PM approves** — see [REVIEW_WORKFLOW.md](REVIEW_WORKFLOW.md).

Local commit is ready on `main`. GitHub CLI must be logged in once on this machine.

---

## One-time: GitHub login

```powershell
gh auth login
```

Choose: GitHub.com → HTTPS → Login with browser.

---

## Create private repo + push

From repo root:

```powershell
cd "c:\Users\Thinkbook\Downloads\Audit Shield\branchlesspay-audit-shield-tally"

gh repo create Suhono-BranchlessPay/branchlesspay-audit-shield-tally `
  --private `
  --description "BranchlessPay Audit Shield for Tally Prime (internal review — do not publish ZIP/in yet)" `
  --source=. `
  --remote=origin `
  --push
```

If `origin` already exists:

```powershell
git remote set-url origin https://github.com/Suhono-BranchlessPay/branchlesspay-audit-shield-tally.git
git push -u origin main
```

---

## Share with PM

**Repo URL (private):**

https://github.com/Suhono-BranchlessPay/branchlesspay-audit-shield-tally

Invite reviewer: **Settings → Collaborators** (or org access for suhono@branchlesspay.com).

---

## What reviewer should open first

| Doc | Purpose |
|-----|---------|
| [REVIEW_WORKFLOW.md](REVIEW_WORKFLOW.md) | Do-not-publish policy |
| [MILESTONE_TALLY.md](../MILESTONE_TALLY.md) | M0–M4 status |
| [docs/M3_REPORT_EMAIL.md](M3_REPORT_EMAIL.md) | Milestone summary draft |
| [docs/M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md) | TDL blockers |
| `docs/screenshots/` | M3 PNGs |
| `scripts/package_m4_release.ps1` | Build ZIP locally (not uploaded) |

---

## After approval only

1. Upload `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip` to CDN
2. Publish `docs/download/index.html` → branchlesspay.com/in
3. Optional: make repo public or GitHub Release
