# Email Draft — Tally Solutions Support

**To:** support@tallysolutions.com  
**Subject:** TDL Integration Request — Post-Save HTTP JSON Hook Not Firing on Voucher Form (TallyPrime Edit Log)

---

Dear Tally Solutions Support Team,

We are writing on behalf of **Branchlesspay, Inc.** regarding a custom TDL integration we are developing for **TallyPrime Edit Log**. We would appreciate your guidance on the correct form hook and event pattern to execute custom logic (Msg Box + HTTP JSON API call) when a user saves an accounting voucher.

---

## 1. About Our Project

**Product:** BranchlessPay Audit Shield (Tally Prime TDL extension)  
**Publisher:** Branchlesspay, Inc.  
**Developer contact:** Verry  
**Email:** suhono@branchlesspay.com  
**Website:** https://branchlesspay.com  

**Purpose:** When a user saves a voucher (Sales, Purchase, Payment, Receipt, or Journal), our TDL should:

1. Build a JSON payload from voucher fields (reference ID, amount, party, date, voucher type, etc.)
2. POST it to our external REST API: `https://branchlesspay.com/api/v1/anchor`
3. Show a `Msg Box` with the result (success includes verify URL: `branchlesspay.com/verify/[anchor_id]`)

This provides a tamper-evident audit trail for accounting transactions anchored to our cloud service.

**Technical approach:**

- JSON payload built using **JSON Tag** on report fields (not manual string concatenation)
- HTTP call via **Collection** with `Data Source : HTTP JSON` and `Remote Request` report
- Bearer token authentication via `Export Header`
- Custom Gateway menu for **Test Connection** (works correctly)

---

## 2. Environment

| Item | Details |
|------|---------|
| Product | **TallyPrime Edit Log** |
| Install path | `C:\Program Files\TallyPrimeEditLog\` |
| Mode | Educational Mode (selected via **T** on license screen at startup) |
| License note | Startup message: *"Unable to access the configured Tally Gateway Server (localhost:9999)"* |
| Company | Branchlesspay Inc |
| Working date | 1-Apr-2026 |
| Voucher screen | Title bar shows **"Accounting Voucher Creation"** |
| Voucher type | Sales (F8), mode: **Item Invoice** |
| TDL files | 2 files, both **Loaded** in TDL Management (F1 → TDLs & Add-Ons → F4) |

**tally.ini configuration:**

```ini
User TDL=Yes
TDL=C:\Program Files\TallyPrimeEditLog\BranchlessPay_Menu.tdl
TDL=C:\Program Files\TallyPrimeEditLog\BranchlessPay_Config.tdl
```

---

## 3. Issue Summary

**Vouchers save successfully to Day Book, but our TDL post-save logic never executes — no Msg Box, no HTTP API call.**

| Feature | Status |
|---------|--------|
| Custom Gateway menu (BranchlessPay Audit) | Works |
| Test Connection from Gateway (key **T**) | Works — popup + HTTP JSON API call succeeds |
| Voucher save to Day Book | Works — 22+ Sales vouchers saved on 1-Apr-26 |
| Post-save anchor on voucher Accept | **Does not work** — no popup, no API call |

The same `SendAnchorRequest` function (Walk Collection + Msg Box) works when called from the Gateway menu but **not** when invoked from `On : Form Accept` on voucher forms.

---

## 4. Expected vs Actual Behaviour

**Expected:**

1. User completes Sales voucher → **Accept? Yes or No** → presses **Y**
2. TDL runs: prepare JSON → HTTP JSON POST → Msg Box with result
3. Voucher is saved and appears in Day Book

**Actual:**

1. User presses **Y** → voucher **is saved** (confirmed in Day Book)
2. **No** Msg Box, **no** API call, **no** user notification
3. Occasionally, **List of Ledger Accounts** appears after Accept instead of closing the voucher screen

---

## 5. Reproduction Steps

1. Load TDL files as above. Restart TallyPrime Edit Log. Press **T** (Educational Mode).
2. Open company **Branchlesspay Inc**. Set date **1-Apr-2026**.
3. Go to **Vouchers** → press **F8** (Sales). Ensure mode is **Item Invoice** (Ctrl+H if needed).
4. Fill voucher: Party (e.g. Cash), Sales ledger, stock item with qty and rate.
5. Press **Enter** through all fields → **Accept? Yes or No** → press **Y**.
6. Open **Day Book** → voucher is saved (e.g. Sales No. 22, amount 6.00).
7. **Observe:** No BranchlessPay popup at any step.

**Control test (works):** Gateway → **BP Test Connection** → press **T** → popup *"Sending test anchor to API..."* appears, followed by API result popup.

---

## 6. TDL Patterns Attempted

We have tried multiple patterns based on Tally documentation and community examples (including learnwell.com receipt-after-sales pattern and your FAQ on Form Accept override). None successfully execute post-save logic on the voucher form.

### Pattern A — Official recommended order (Call first, Form Accept last)

Per help.tallysolutions.com guidance:

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Call : BP.AfterVoucherSave
    On : Form Accept : Yes : Form Accept

[Function: BP.AfterVoucherSave]
    00 : Call : BP.PrepareAnchorFromVoucher
    10 : Msg Box : "BranchlessPay" : "Anchoring voucher " + $$String:##BPRefId + "..." : Yes
    20 : Call : BP.SendAnchorRequest
```

**Result:** Voucher saves. **No popup.** Function appears not to run.

Same pattern on `[#Form: Voucher]` — same result.

### Pattern B — Learnwell receipt pattern (Form Accept first, Call second)

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Form Accept
    On : Form Accept : Yes : Call : BP.AfterVoucherSave
```

**Result:** Voucher saves. **No popup.** Second line does not run.

### Pattern C — Display report after Form Accept

```tdl
[#Form: Sales Color]
    On : Form Accept : Yes : Call : BP.PrepareAnchorFromVoucher
    On : Form Accept : Yes : Form Accept
    On : Form Accept : Yes : Display : BP.AnchorNotify
```

Report `BP.AnchorNotify` has `On : Form Load : Call` with Msg Box + API.

**Result:** Voucher saves. **Display never opens.**

### Pattern D — Form Accept inside User Defined Function

```tdl
[#Form: Voucher]
    On : Form Accept : Yes : Call : BP.SaveWithAnchor
```

Function contains `Form Accept` at the end.

**Result:** Voucher **does not save** (not in Day Book).

### Pattern E — Duplicate hooks caused double-save errors

When both `[#Form: Voucher]` and `[#Form: Sales Color]` had Form Accept hooks, or when a legacy second TDL file was present:

**Error:** *"Voucher Number X already used! New Number will be Y"*

Resolved by using a single TDL file with one hook source.

### Pattern F — HTTP Post action on form (direct API)

```tdl
On : Form Load : Yes : HTTP Post : @@BPApiUrl : UTF8 : BP.AnchorRequest : ...
```

**Result:** Screen hung on *"Sending test anchor..."* because our API returns JSON (HTTP 202), not Tally XML with `<STATUS>1</STATUS>`.

We switched to **HTTP JSON Collection Walk** (works from Gateway menu function).

---

## 7. Current TDL Hook (Latest Version)

```tdl
[#Form: Voucher]
    On : Form Accept : Yes : Call : BP.AfterVoucherSave
    On : Form Accept : Yes : Form Accept

[Function: BP.AfterVoucherSave]
    ;; Prepare JSON variables from $VoucherNumber, $Amount, $PartyLedgerName, etc.
    ;; Msg Box + Walk Collection HTTP JSON POST
```

We also added a visual marker on `[#Part: VCH Narration]`:

```tdl
Set as : "BranchlessPay active — save will anchor to API"
```

(To verify whether our TDL modifications apply to the voucher entry screen at all.)

---

## 8. API / HTTP Technical Notes

- External API endpoint: `POST https://branchlesspay.com/api/v1/anchor`
- Request: JSON with fields `event_type`, `reference_id`, `amount`, `currency`, `timestamp`, `metadata`
- Response: JSON (`HTTP 202`), e.g. `{"ok":true,"anchor_id":"...","status":"queued"}`
- We use `HTTP JSON` collection (not `HTTP Post` action) to avoid XML response requirement
- `HTTP Post` action hung when API returned JSON instead of Tally XML envelope

---

## 9. Questions for Your Team

1. For **TallyPrime Edit Log**, screen title **"Accounting Voucher Creation"**, Item Invoice Sales (F8): which form definition should we modify — `Sales Color`, `Voucher`, or another?

2. Why does `On : Form Accept : Call : BP.AfterVoucherSave` **not execute** (no Msg Box), while the voucher saves successfully via the subsequent `Form Accept` line?

3. What is the **correct and supported pattern** to run a User Defined Function (with Msg Box + HTTP JSON collection) when a voucher is saved in TallyPrime Edit Log / Educational Mode?

4. Is `Form Accept` inside a UDF supported, or must `Form Accept` always be a direct form-level action?

5. Does **TallyPrime Edit Log** or **Educational Mode** restrict post-accept TDL actions or HTTP calls from voucher context?

6. We were advised that custom actions must come **before** the final `Form Accept` line. We implemented this but the Call still does not run. Are there additional requirements for Edit Log edition?

---

## 10. Attachments

We can provide the following upon request:

1. **BranchlessPay_Menu.tdl** — main TDL (menu + hooks + API)
2. **BranchlessPay_Config.tdl** — configuration (license key redacted)
3. **TALLY_SUPPORT_TICKET.md** — detailed technical write-up
4. **Screenshots:**
   - TDL Management (2 files Loaded)
   - Day Book (Sales vouchers 1–22 saved)
   - Sales voucher entry screen (Accounting Voucher Creation)
   - Test Connection popup (proof Gateway-level TDL + HTTP works)
   - Accept? Yes or No dialog before save

---

## 11. Request

We kindly request:

1. Confirmation of the **correct form name** for voucher save hooks in TallyPrime Edit Log
2. A **working minimal TDL example** that shows Msg Box + optional HTTP JSON call on voucher save
3. Clarification on any **Edit Log / Educational Mode** limitations

This integration is a core milestone for our product launch. Any guidance from your TDL team would be greatly appreciated.

Thank you for your time and support.

Best regards,

**Verry**  
Developer, BranchlessPay Audit Shield  
**Branchlesspay, Inc.**  
Email: suhono@branchlesspay.com  
Web: https://branchlesspay.com  

---

*Project repository (local): branchlesspay-audit-shield-tally*  
*API documentation: https://branchlesspay.com/technology*
