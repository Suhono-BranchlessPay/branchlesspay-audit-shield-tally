# Testing Checklist — Tally Prime Audit Shield

## Pre-flight

- [ ] Tally Prime installed (3.x / 4.x)
- [ ] `BranchlessPay.tdl` + `BranchlessPay_Config.tdl` loaded
- [ ] Valid `BPLicenseKey` in config
- [ ] `scripts/test_anchor.sh` returns HTTP 202

## Voucher tests

| # | Voucher | Create & save | BP message | Verify online |
|---|---------|---------------|------------|---------------|
| TC-T01 | Sales | [ ] | [ ] | [ ] |
| TC-T02 | Purchase | [ ] | [ ] | [ ] |
| TC-T03 | Payment | [ ] | [ ] | [ ] |
| TC-T04 | Receipt | [ ] | [ ] | [ ] |
| TC-T05 | Journal | [ ] | [ ] | [ ] |

## Connection

- [ ] TC-T06: Gateway → Test Connection → success
- [ ] TC-T07: Wrong license key → graceful failure (no Tally crash)
- [ ] TC-T08: No internet → failure message, Tally continues

## Screenshots (milestone)

- [ ] `screenshot_voucher_before.png`
- [ ] `screenshot_voucher_after.png`
- [ ] `screenshot_bp_confirm.png`
- [ ] `screenshot_tx_hash.png`

Save to `docs/screenshots/`.

## API reference test (curl)

```bash
export BP_LICENSE_KEY="bp_test_verry_..."
bash scripts/test_anchor.sh
```

Expected JSON fields: `ok`, `anchor_id`, `content_hash`, `tx_hash`, `status`
