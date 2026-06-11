# BranchlessPay Tally M1 Demo Runbook

Use this runbook when TallyPrime voucher-screen hooks or `Walk Collection` are unstable.

## Path A: stable sidecar demo

1. Confirm the voucher exists in Tally Day Book.
   - Demo voucher: Sales #6, Karera AR, INR 111.00, 2026-04-01.
2. Run the manual anchor helper:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\anchor_manual.ps1" `
  -ReferenceId "6" `
  -Amount 111 `
  -PartyName "Karera AR" `
  -VoucherType "Sales" `
  -Date "2026-04-01"
```

3. Expected result:
   - API response includes `ok: true`.
   - API response includes `anchor_id`.
   - Script prints `https://branchlesspay.com/verify/[anchor_id]`.

If the token is not in `C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl`, pass it explicitly:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\anchor_manual.ps1" `
  -ReferenceId "6" `
  -Amount 111 `
  -PartyName "Karera AR" `
  -VoucherType "Sales" `
  -Date "2026-04-01" `
  -Token "bp_test_..."
```

## Path B: Tally menu test

This path is still experimental because TallyPrime EDU can hang around HTTP JSON collection walking.

1. Start the local JSON shim:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\start_json_shim.ps1"
```

2. Confirm `BranchlessPay_Config.tdl` points to:

```tdl
BPApiUrl : "http://127.0.0.1:8787/anchor"
```

3. In Tally Gateway, use:
   - `BP Test Connection`
   - `BP Anchor Voucher`

4. If Tally hangs or no second popup appears, stop using the TDL HTTP path for the demo and use Path A.

## M1 recommendation

Ship M1 with Path A as the stable proof:

Tally Day Book voucher -> Windows sidecar -> BranchlessPay API -> verify URL.

Keep the TDL menu loaded for screenshots and product direction, but do not rely on voucher alteration shortcuts or auto-anchor-on-save for the milestone demo.
