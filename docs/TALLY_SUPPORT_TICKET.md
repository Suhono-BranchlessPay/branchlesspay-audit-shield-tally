# Tally Support — BranchlessPay TDL Integration Issue

**Date:** 29 May 2026  
**Reporter:** Branchlesspay Inc / Verry  
**Product:** TallyPrime Edit Log (Educational Mode)  
**Integration:** BranchlessPay Audit Shield (custom TDL + HTTP JSON API)

---

## 1. Summary

We are building a TDL extension that **anchors accounting vouchers** to an external API (`POST` JSON to `https://branchlesspay.com/api/v1/anchor`) when the user saves a Sales/Purchase/Payment/Receipt/Journal voucher.

**What works:** Custom menu, Test Connection, JSON payload via `JSON Tag` + `HTTP JSON` collection `Walk`, and **voucher save** via `On : Form Accept : Form Accept` on `[#Form: Sales Color]`.

**What does not work:** Any action **after** `Form Accept` on the voucher form — `Call` to a function, `Display` of a report, or `Msg Box` — **never runs**, so the user sees no post-save notification and our API anchor step does not execute.

---

## 2. Environment

| Item | Value |
|------|--------|
| Product | **TallyPrime Edit Log** (not `C:\Program Files\TallyPrime`) |
| Install path | `C:\Program Files\TallyPrimeEditLog\` |
| Mode | Educational Mode (`T` on license screen) |
| License note | `Unable to access Tally Gateway Server (localhost:9999)` on startup |
| Company | Branchlesspay Inc |
| Working date | 1-Apr-2026 |
| Voucher screen title | **Accounting Voucher Creation** |
| Voucher mode | **Item Invoice** (Sales F8) |
| TDL files loaded | 2 only — both **Loaded** in TDL Management (F1 → F4) |

**tally.ini:**
```ini
User TDL=Yes
TDL=C:\Program Files\TallyPrimeEditLog\BranchlessPay_Menu.tdl
TDL=C:\Program Files\TallyPrimeEditLog\BranchlessPay_Config.tdl
```

---

## 3. Expected vs Actual Behaviour

### Expected (on Sales voucher save)

1. User completes Sales voucher → **Accept? Yes or No** → presses **Y**
2. Voucher is saved (appears in Day Book)
3. TDL runs: prepare JSON payload → `HTTP JSON` POST → `Msg Box` with result  
   e.g. *"Voucher saved. Anchoring 21..."* then API success/failure

### Actual

1. User presses **Y** on Accept → voucher **is saved** (confirmed in Day Book, vouchers 1–21)
2. **No** `Msg Box`, **no** `Display` report, **no** API anchor popup
3. Sometimes after **Y**, UI shows **List of Ledger Accounts** (party selection) instead of closing the voucher screen
4. **Test Connection** from Gateway (**T** key) **does** show popups and runs the same `SendAnchorRequest` function successfully

---

## 4. Reproduction Steps

1. Load TDL files (see above). Restart Tally. Press **T** (Educational Mode).
2. Open company **Branchlesspay Inc**. Set date **1-Apr-2026**.
3. **Vouchers** → **F8** (Sales). Mode: **Item Invoice** (Ctrl+H if needed).
4. Fill: Party (e.g. Cash), Sales ledger, item + qty + rate.
5. Press **Enter** through fields → **Accept? Yes or No** → press **Y**.
6. Open **Day Book** → voucher is saved (e.g. No. 21, amount 12.00).
7. **Observe:** No BranchlessPay popup at any step.

**Control test (works):** Gateway → **BP Test Connection** → **T** → popup *"Sending test anchor to API..."* appears.

---

## 5. TDL Patterns Tried

### A. Works — voucher save only (learnwell-style)

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Form Accept
```

Voucher saves. No post-save action.

### B. Fails — Call after Form Accept (learnwell receipt pattern)

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Form Accept
    On : Form Accept : Yes : Call : BP.AfterVoucherSave
```

- Voucher saves  
- `BP.AfterVoucherSave` (contains `Msg Box` + `Walk Collection` HTTP JSON) **never runs** — no popup

### C. Fails — Display report after Form Accept

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Call : BP.PrepareAnchorFromVoucher
    On : Form Accept : Yes : Form Accept
    On : Form Accept : Yes : Display : BP.AnchorNotify
```

`BP.AnchorNotify` form has `On : Form Load : Call : BP.OnAnchorNotifyLoad` (Msg Box + API).  
Voucher saves. **Display / Form Load never runs** — no popup.

### D. Fails — Form Accept inside User Defined Function

```tdl
[#Form: Voucher]
    On : Form Accept : Yes : Call : BP.SaveWithAnchor
```

Function ends with `Form Accept`. Voucher **does not save** (not in Day Book).

### E. Fails — `#Form: Voucher` with Form Accept + Call

```tdl
[#Form: Voucher]
    On : Form Accept : Yes : Form Accept
    On : Form Accept : Yes : Call : BP.AfterVoucherSave
```

Voucher saves (e.g. No. 18). Second line **does not run**.

### G. Caused duplicate voucher numbers

- `#Form: Voucher` **and** `#Form: Sales Color` both with `Form Accept`  
- Legacy second TDL file `BranchlessPay.tdl` also hooking forms  
→ Error: *"Voucher Number X already used! New Number will be Y"*

Resolved by: single hook file only; removed duplicate `Form Accept` sources.

### H. Works — Test Connection (not on voucher form)

```tdl
[Function: BPTestConnection]
    Call : BP.PrepareTest
    Call : BP.SendAnchorRequest   ;; Walk Collection HTTP JSON + Msg Box
```

Same `SendAnchorRequest` works from Gateway menu; **not** when invoked from `On : Form Accept` after save.

---

## 6. API / HTTP Notes (for context)

- External API returns **JSON** (`HTTP 202`), not Tally XML `<STATUS>1</STATUS>`.
- `HTTP Post` action on Form Load hung when posting directly to API (waiting for Tally XML response).
- Current approach uses **Collection** `Data Source : HTTP JSON` + `Remote Request` report with `JSON Tag` fields — works from **function** when called from menu, not after voucher `Form Accept`.

---

## 7. Questions for Tally Support

1. On **TallyPrime Edit Log** + **Item Invoice** Sales screen (`Accounting Voucher Creation`), which form definition should we alter for `On : Form Accept` — `Sales Color`, `Voucher`, or another?

2. Why does the **second** `On : Form Accept` action (`Call` or `Display`) **not execute** after `Form Accept`, while the voucher is saved successfully?

3. Is `Form Accept` inside a **User Defined Function** supported? Our voucher does not save when accept is only inside the function.

4. What is the **recommended pattern** to run `Msg Box` + `HTTP JSON` collection POST **immediately after** a voucher is saved in TallyPrime 7 / Edit Log?

5. Does **Educational Mode** or **Edit Log** edition restrict `On : Form Accept` follow-up actions or HTTP from voucher context?

6. After user confirms **Accept? Yes or No** with **Y**, why does **List of Ledger Accounts** sometimes appear instead of closing the voucher — is this related to TDL `Form Accept` overrides?

---

## 8. Evidence

- **Day Book:** Sales vouchers 1–21 saved on 1-Apr-26 (save path works).
- **TDL Management:** Only `BranchlessPay_Menu.tdl` + `BranchlessPay_Config.tdl` loaded.
- **Gateway:** BranchlessPay menu + Test Connection visible; Test popup works.
- **Voucher save:** No BranchlessPay popup after Accept **Y**.

---

## 9. Attachments to include when opening ticket

1. This document  
2. `BranchlessPay_Menu.tdl` (from repo or `C:\Program Files\TallyPrimeEditLog\`)  
3. `BranchlessPay_Config.tdl` (redact license key)  
4. Screenshot: TDL Management (2 files Loaded)  
5. Screenshot: Day Book showing saved vouchers  
6. Screenshot: Sales voucher before Accept  
7. Optional: screenshot of Test Connection popup (proves TDL + HTTP works)

---

## 10. Contact

- **Publisher:** Branchlesspay, Inc.  
- **Developer:** Verry  
- **Email:** suhono@branchlesspay.com  

---

*Repository path (local):* `branchlesspay-audit-shield-tally\`  
*API docs:* https://branchlesspay.com/technology
