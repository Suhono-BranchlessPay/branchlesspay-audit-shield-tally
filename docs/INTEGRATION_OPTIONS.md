# BranchlessPay × Tally — Integration Options (A / B / C)

**M1 shipped with:** **Option B2** (manual sidecar) + TDL menu for UX.  
**Guide:** [PROJECT_GUIDE.md](PROJECT_GUIDE.md)

---

## Option A — Auto anchor on Form Accept (TDL)

**Goal:** POST to API when user saves voucher (Accept / Y).

| Pros | Cons |
|------|------|
| Fully automatic UX | **Blocks save** on standard TallyPrime in our tests |
| Best long-term | Disabled in v1.2.2+ |

**Status:** ❌ Not used for M1. Awaiting Tally support guidance.

---

## Option B — Manual from Tally UI (TDL)

**Goal:** User triggers anchor via Gateway or voucher shortcut.

Implemented: Gateway **W / E / U / J**, marker **Ctrl+Shift+B**, form **Ctrl+Shift+S**.

| Pros | Cons |
|------|------|
| Inside Tally | **Unreliable** on Voucher Alteration screen |
| Same API payload | Walk Collection / HTTP JSON hang |

**Status:** ⚠️ Experimental for M1 demo. Use B2 for proof.

---

## Option B2 — Windows sidecar (M1 stable) ★

**Goal:** After voucher saved in Day Book, run PowerShell script → BP API.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" `
  -VoucherType Sales -Date "2026-04-01"
```

| Pros | Cons |
|------|------|
| **Proven** — Sales #6 VERIFIED on Monad | Extra step outside Tally UI |
| No TDL Walk hang | Not “one-click” inside voucher |
| Same JSON as ERPNext/Odoo | |

**Status:** ✅ **Active for M1 milestone.**

Verified: https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04

---

## Option C — Export / batch (M2)

**Goal:** Day Book export → BranchlessPay batch import.

| Pros | Cons |
|------|------|
| Most stable at scale | Not real-time |
| Good for backfill | M2 scope |

**Status:** Planned.

---

## Decision matrix

| Need | Use |
|------|-----|
| Demo / M1 proof today | **B2** `anchor_manual.ps1` |
| Show Tally menu integration | **B** TDL + shim |
| Production India (future) | B2 agent service or **C** + Tally partner |

---

## JSON shim (supports Option B only)

`scripts/start_json_shim.ps1` → `http://127.0.0.1:8787/anchor`

Set in config:

```tdl
BPApiUrl : "http://127.0.0.1:8787/anchor"
```

Direct API URL in TDL often causes Tally UI hang without shim.

Contact: suhono@branchlesspay.com
