# BranchlessPay Audit Shield × TallyPrime — M1 Status & Support Needs

> **Update (Jun 2026):** M1 anchor **achieved** via Windows sidecar (`scripts/anchor_manual.ps1`).  
> Sales #6 verified on Monad: https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04  
> TDL in-voucher flow remains blocked; sidecar is the stable M1 path.

**Project guide:** [PROJECT_GUIDE_EN.md](PROJECT_GUIDE_EN.md)  
**API:** `POST https://branchlesspay.com/api/v1/anchor` (Bearer token)  
**Test company:** BranchlessPay Inc (TallyPrime EDU, standard edition)  
**Repo:** `branchlesspay-audit-shield-tally` (TDL v1.3.5)  
**Context:** Discussion with Monad / [DeltaV](https://deltav.monad.xyz) community

---

## 1. M1 goal (not yet complete end-to-end in Tally)

| Step | Target |
|------|--------|
| 1 | Sales voucher saved in Day Book |
| 2 | User triggers anchor (manual) |
| 3 | BranchlessPay API returns `ok: true` + `anchor_id` |
| 4 | Verify at `https://branchlesspay.com/verify/[anchor_id]` |

**Test voucher:** Sales #6 — Karera AR — INR 111.00 (1-Apr-2026)

---

## 2. What works today

| Component | Status |
|-----------|--------|
| TDL load in TallyPrime | 2 files **Loaded** (`BranchlessPay_Menu.tdl`, `BranchlessPay_Config.tdl`) |
| Custom Gateway menu | BranchlessPay Audit, Test Connection (E), Anchor Voucher (U), Anchor Sales (J) |
| API token | **Valid** — HTTP 202, `ok: true`, `anchor_id` from PowerShell/curl |
| Local JSON shim | `http://127.0.0.1:8787/anchor` → forwards to BP API (PowerShell test OK) |
| Voucher screen marker | `BP v1.3.5` visible on narration line |
| Ctrl+Shift+B (intermittent) | First popup appeared once (*"Anchor voucher dimulai..."*) |
| Day Book | 6+ Sales vouchers saved |

---

## 3. Main blockers

### A. TDL behavior is inconsistent on **Voucher Alteration** screen

- User opens voucher via **Day Book → Enter** = **Accounting Voucher Alteration (Secondary)**.
- Shortcuts **Alt+B / Ctrl+Shift+B** sometimes show a popup, sometimes only a **"Tik"** sound (no action).
- After popup #1 (*"Anchor voucher dimulai..."*), **popup #2 never appears** — TDL function likely hangs or fails silently when reading voucher fields (`$Amount`, `$PartyLedgerName`, `$VoucherNumber`, etc.).

**Hypothesis:** `Key` hooks on `[#Form: Voucher]` / `[#Form: Sales Color]` are not reliably active in **Alteration** mode; marker-line keys are more reliable but post-`Msg Box` execution still fails.

### B. `Walk Collection` on vouchers → Tally hang

- Scanning Day Book / last Sales via `Type : Voucher` **freezes** Tally with no popup.
- Tried: Sort, filters, full voucher scan — same result.
- **Workaround attempted:** manual form input (no Walk) — form often fails to open from voucher context.

### C. `Walk Collection` HTTP JSON → hang without shim

- Direct call to `https://branchlesspay.com/api/v1/anchor` from Tally → UI hang, no result popup.
- **Local JSON shim** (PowerShell, port 8787) fixes this **outside** Tally, but Tally still hangs if the function never reaches `SendAnchorRequest`.

### D. Shortcut conflicts with native Tally

| Our shortcut | Tally conflict |
|--------------|----------------|
| **A** | **Alter** (Masters) |
| **Ctrl+A** | **Accept / Save** voucher |
| **Alt+S** | **Stock Query** |
| **T** | Other Gateway items |

### E. Auto-anchor on save — disabled

- `On : Form Accept` on voucher form → save failed (Y flash, voucher not saved).
- Option A (auto anchor on save) is **not feasible** on TallyPrime EDU for M1.

### F. Reproducibility

- Same flow (Ctrl+Shift+B → Enter) sometimes works, sometimes not — hard to demo a stable milestone.

---

## 4. Current architecture

```
[TallyPrime TDL]
    → (target) HTTP JSON POST + Bearer token
    → [JSON shim localhost:8787]   ← workaround for Tally HTTP hang
    → [branchlesspay.com/api/v1/anchor]
    → anchor_id → verify URL (monad_block: often null / pending in API response)
```

**Sample payload (validated via curl):**

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "6",
  "amount": 111,
  "currency": "INR",
  "timestamp": "2026-04-01",
  "metadata": {
    "voucher_type": "Sales",
    "party_name": "Karera AR",
    "erp": "tally"
  }
}
```

**Sample API response:**

```json
{
  "ok": true,
  "anchor_id": "uuid",
  "status": "queued",
  "tx_hash": "pending",
  "monad_block": null
}
```

---

## 5. Support needs (by priority)

### From BranchlessPay (engineering / product)

1. **Official M1 integration path for Tally** — pure TDL vs Windows middleware vs batch export (Option C in roadmap).
2. **Windows agent / SDK** — small service Tally can call (HTTP/file) so we do not depend on fragile TDL `Walk Collection`.
3. **Stable test token** — single valid key for Verry’s environment + expiry documentation.
4. **Verify flow docs** — when `monad_block` is populated vs `pending`; what `branchlesspay.com/verify/` shows end users.
5. **Tally payload review** — required fields for `tally_voucher_saved` vs Odoo/ERPNext.

### From Tally / TDL community (if available)

1. Which **form definition** is active for *Accounting Voucher Alteration (Secondary)* for `Key` / `Button` hooks?
2. **Recommended pattern** for HTTP JSON POST + user popup from voucher screen (not Gateway only).
3. Does **TallyPrime EDU** restrict HTTP / `Walk Collection`?
4. Alternatives: **Tally.NET**, ODBC, export sync to middleware.

### From Monad / DeltaV community

1. **Verifier UX** — after `anchor_id` is queued, what should users see on-chain vs off-chain?
2. **Pending state SLA** — API returns `tx_hash: pending`, `monad_block: null` — what is normal latency?
3. **Sidecar patterns** — any recommended Windows agent (Go/Rust/Node) for desktop ERP → anchor API without in-process TDL?
4. **Architecture review** — TDL-only vs sidecar for Audit Shield production.

---

## 6. Path forward options (for discussion)

| Option | Description | Pros | Cons |
|--------|-------------|------|------|
| **B — Manual TDL (current)** | Gateway / shortcut → API | No Tally core changes | Unstable on Alteration screen |
| **B2 — Windows sidecar** | Tally export / local HTTP → PowerShell agent → BP API | API proven working | Extra install; not “inside Tally” |
| **C — Day Book batch** | Daily export → batch anchor | Stable; M2-like | Not real-time per voucher |
| **D — Tally partner / server** | Official integrator path | Production-grade | License / partner required |

**Recommendation for discussion:** ship **M1 demo** with **Option B2 (sidecar)** while keeping TDL for menu/test UX; decide Tally partner vs export pipeline for India production.

---

## 7. Concrete asks for Monad / DeltaV friends

1. *“Has anyone integrated a desktop ERP (non-web) to an anchor API via sidecar — what pattern worked?”*
2. *“For `status: queued` + `monad_block: null`, what’s normal time-to-verified?”*
3. *“Minimal Windows agent stack you’d recommend for Tally export → BranchlessPay anchor?”*
4. *“30-min architecture review: TDL vs sidecar for Audit Shield?”*

---

## 8. Evidence available

- Screenshots: TDL 2 files Loaded, Gateway menu, voucher #6, BP v1.3.5 marker
- PowerShell/curl: API HTTP 202 + `anchor_id`
- Shim test: `200 [{"ok":true,"anchor_id":"..."}]`
- Repo docs: `docs/TESTING_CHECKLIST.md`, `docs/INTEGRATION_OPTIONS.md`, `docs/EMAIL_TALLY_SUPPORT_DRAFT.md`

---

## 9. One-line summary

> **BranchlessPay API and local shim work; TallyPrime TDL cannot complete anchor flow reliably from Voucher Alteration — Walk Collection hangs, shortcuts conflict, forms fail to open. We need a decision: pursue TDL with Tally expert help, or pivot M1 to a Windows sidecar while keeping TDL for Gateway/test only.**

---

## 10. Contact / repo

- **Integration repo:** `branchlesspay-audit-shield-tally`
- **Deploy path:** `C:\TallyTDL\BranchlessPay\`
- **Shim:** `scripts/start_json_shim.ps1` (port 8787)
- **Config (local only):** `BranchlessPay_Config.tdl` — `BPLicenseKey`, `BPApiUrl`

*Last updated: May 2026 — TDL v1.3.5*
