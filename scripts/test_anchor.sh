#!/usr/bin/env bash
# Test BranchlessPay anchor API (same payload as Tally TDL) — no Tally required.
set -euo pipefail

API_URL="${BP_API_URL:-https://branchlesspay.com/api/v1/anchor}"
LICENSE_KEY="${BP_LICENSE_KEY:-}"

if [ -z "${LICENSE_KEY}" ]; then
  echo "ERROR: Set BP_LICENSE_KEY environment variable"
  echo "  export BP_LICENSE_KEY=\"bp_test_verry_...\""
  exit 1
fi

TIMESTAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
REFERENCE_ID="TALLY-TEST-$(date +%s)"

PAYLOAD=$(cat <<EOF
{
  "event_type": "tally_voucher_saved",
  "reference_id": "${REFERENCE_ID}",
  "amount": 150000,
  "currency": "INR",
  "timestamp": "${TIMESTAMP}",
  "metadata": {
    "voucher_type": "Sales",
    "party_name": "Test Party",
    "narration": "BranchlessPay Tally connection test",
    "erp": "tally",
    "test": true
  }
}
EOF
)

echo "POST ${API_URL}"
echo "Reference: ${REFERENCE_ID}"
echo ""

HTTP_CODE=$(curl -sS -w "%{http_code}" -o /tmp/bp_tally_test.json \
  -X POST "${API_URL}" \
  -H "Authorization: Bearer ${LICENSE_KEY}" \
  -H "Content-Type: application/json" \
  -d "${PAYLOAD}")

echo "HTTP ${HTTP_CODE}"
cat /tmp/bp_tally_test.json
echo ""

if [ "${HTTP_CODE}" = "202" ] || [ "${HTTP_CODE}" = "200" ]; then
  ANCHOR_ID=$(python -c "import json; print(json.load(open('/tmp/bp_tally_test.json')).get('anchor_id',''))" 2>/dev/null || echo "")
  if [ -n "${ANCHOR_ID}" ]; then
    echo "OK — anchor queued. Verify: https://branchlesspay.com/verify/${ANCHOR_ID}"
  else
    echo "OK — anchor queued. Verify: https://branchlesspay.com/verify/[anchor_id]"
  fi
  exit 0
fi

echo "FAILED — check license key and API status"
exit 1
