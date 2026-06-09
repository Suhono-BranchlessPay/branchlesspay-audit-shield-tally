# BranchlessPay Audit Shield — Tally Prime (हिंदी)

Tally Prime वाउचर के लिए अपरिवर्तनीय ऑडिट ट्रेल — सेव पर SHA-256 हैश BranchlessPay नेटवर्क पर एंकर।

| विवरण | मान |
|--------|-----|
| प्रकाशक | Branchlesspay, Inc. |
| लक्ष्य | Tally Prime 3.x / 4.x |
| एकीकरण | TDL + HTTP POST |
| API | `POST https://branchlesspay.com/api/v1/anchor` |
| स्थिति | **विकास** (skeleton v0.1.0) |
| English guide | [README.md](README.md) |

---

## यह क्या करता है

जब उपयोगकर्ता Tally में वाउचर **सेव/Accept** करता है:

1. वाउचर नंबर, राशि, पार्टी, नैरेशन पढ़ता है
2. JSON payload बनाता है (`event_type: tally_voucher_saved`)
3. BranchlessPay API पर POST करता है
4. सफलता/विफलता संदेश दिखाता है

### वाउचर प्रकार

| Tally वाउचर | हुक |
|-------------|-----|
| Sales (बिक्री) | फॉर्म Accept पर |
| Purchase (खरीद) | फॉर्म Accept पर |
| Payment (भुगतान) | फॉर्म Accept पर |
| Receipt (प्राप्ति) | फॉर्म Accept पर |
| Journal (जर्नल) | फॉर्म Accept पर |

---

## आवश्यकताएँ

- Tally Prime 3.x या 4.x
- इंटरनेट कनेक्शन
- BranchlessPay लाइसेंस कुंजी ([branchlesspay.com](https://branchlesspay.com))
- TDL सक्षम: **F12 → Configuration → TDL & Add-On**

---

## त्वरित स्थापना

1. `BranchlessPay.tdl` डाउनलोड करें
2. `BranchlessPay_Config.tdl` कॉपी करें और `BPLicenseKey` में अपना टोकन डालें
3. Tally: **F12 → TDL Configuration** — पहले `BranchlessPay.tdl`, फिर Config फ़ाइल
4. Tally रीस्टार्ट करें
5. Gateway of Tally → **BranchlessPay Audit** → **Test Connection**

विस्तृत: [docs/SETUP.hi.md](docs/SETUP.hi.md)

---

## API payload (उदाहरण)

```json
{
  "event_type": "tally_voucher_saved",
  "reference_id": "SV-001",
  "amount": 150000,
  "currency": "INR",
  "timestamp": "2026-06-09",
  "metadata": {
    "voucher_type": "Sales",
    "party_name": "Acme Traders",
    "narration": "माल की बिक्री",
    "erp": "tally"
  }
}
```

Authorization: `Bearer आपकी_लाइसेंस_कुंजी`

---

## Tally के बिना परीक्षण

```bash
export BP_LICENSE_KEY="bp_test_verry_..."
bash scripts/test_anchor.sh
```

अपेक्षित: HTTP **202**, `"status": "queued"`

---

## स्क्रीनशॉट (माइलस्टोन)

1. एंकर से पहले वाउचर
2. एंकर के बाद सफलता संदेश
3. branchlesspay.com/verify पुष्टि
4. TX hash / queued स्थिति

---

## संपर्क

suhono@branchlesspay.com · https://branchlesspay.com

OPL-1 — Branchlesspay, Inc.
