# Verify URLs — pilot v2 batch re-anchor (2026-06-11)

Payload: `SAL-000006` style `reference_id`, `voucher_date` + `anchor_time`, `content_hash`, company metadata.

| Voucher No | Type | Party | Amount (INR) | Verify |
|------------|------|-------|--------------|--------|
| SAL-000001 | Sales | Cash | 1234 | https://branchlesspay.com/verify/a70236d6-75f7-478f-b884-5174e8011456 |
| SAL-000002 | Sales | ABC Trading | 121 | https://branchlesspay.com/verify/1d809385-4b25-4260-85f6-40370ef88dde |
| SAL-000003 | Sales | ABC Trading | 6 | https://branchlesspay.com/verify/c5d4ff41-ad0e-4ceb-be58-a2526a0beee1 |
| SAL-000004 | Sales | Toyota Motor Mfg | 21 | https://branchlesspay.com/verify/4b3febe5-c462-4242-9d06-4c6836f7fec4 |
| SAL-000005 | Sales | Jamal PVT | 212 | https://branchlesspay.com/verify/27155c98-267b-4b14-a3e0-47f88144e48a |
| SAL-000006 | Sales | Karera AR | 111 | https://branchlesspay.com/verify/f4aab930-67e3-49ab-b58d-b5b5fccb31a6 |
| PAY-000001 | Payment | ABC Trading | 200 | https://branchlesspay.com/verify/927c39b2-58ca-433e-89b1-5188c47a1283 |
| REC-000001 | Receipt | Karera AR | 150 | https://branchlesspay.com/verify/58f58ff7-4d31-4efb-b859-d86671680e5d |
| PUR-000001 | Purchase | ABC Trading | 500 | https://branchlesspay.com/verify/80b6edb6-fcd7-433b-b149-789f3ee3030c |
| JRN-000001 | Journal | Office Expenses | 50 | https://branchlesspay.com/verify/8473f5d8-d6af-460b-8f8f-3fd0a8791bdb |

**M1 primary proof (SAL-000006):** https://branchlesspay.com/verify/f4aab930-67e3-49ab-b58d-b5b5fccb31a6

Sync: `scripts\sync_daybook_from_tally.ps1`  
Re-anchor all: `scripts\anchor_batch.ps1 -IncludeSales6`  
Results JSON: `data\anchor_results.json`
