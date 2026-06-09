# Tally Prime Setup Guide — BranchlessPay Audit Shield

## 1. Prerequisites

| Item | Notes |
|------|-------|
| Tally Prime | 3.x or 4.x, Release 6.4.1+ for HTTP JSON POST |
| License key | From branchlesspay.com (Bearer token) |
| TDL access | Company admin / Tally with TDL enabled |

## 2. Download files

From this repository:

- `BranchlessPay.tdl` — main extension
- `BranchlessPay_Config.tdl` — your license key (local only)

## 3. Configure license key

1. Copy `BranchlessPay_Config.tdl` to a local folder (e.g. `C:\TallyTDL\`)
2. Edit the file:

```
[System: Formula]
    BPLicenseKey : "bp_test_verry_YOUR_TOKEN_HERE"
```

3. **Never** commit or share this file with a real token.

## 4. Load TDL in Tally Prime

1. Open Tally Prime
2. Press **F12** → **Configure**
3. Go to **TDL & Add-On** (or **TDL Configuration**)
4. Set **Load TDL files on startup** = **Yes**
5. Add files in order:
   - `BranchlessPay.tdl`
   - `BranchlessPay_Config.tdl` (must load after main file)
6. Save and **restart Tally**

## 5. Verify installation

1. Gateway of Tally → menu item **BranchlessPay Audit**
2. Click **Test Connection**
3. Expected: success message; verify at https://branchlesspay.com/verify

## 6. Test a voucher

1. Create a **Sales Voucher**
2. Fill party, amount, save (Accept)
3. BranchlessPay should POST automatically
4. Note voucher number for verification

## 7. Troubleshooting

| Problem | Fix |
|---------|-----|
| "license key not configured" | Edit `BranchlessPay_Config.tdl`, restart Tally |
| HTTP POST fails | Check internet; test with `scripts/test_anchor.sh` |
| TDL not loading | F12 → confirm file paths; check TDL error log |
| 401 Invalid API key | Request new token from BranchlessPay |

## 8. Optional: curl test (no Tally)

```bash
cd scripts
export BP_LICENSE_KEY="your_token"
bash test_anchor.sh
```

Contact: suhono@branchlesspay.com
