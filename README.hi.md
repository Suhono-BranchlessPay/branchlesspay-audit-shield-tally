# BranchlessPay Audit Shield — Tally Prime (हिंदी)

Tally Prime वाउचर के लिए अपरिवर्तनीय ऑडिट ट्रेल — BranchlessPay + Monad पर सत्यापन।

| विवरण | मान |
|--------|-----|
| प्रकाशक | Branchlesspay, Inc. |
| लक्ष्य | Tally Prime 3.x / 4.x (standard, Edit Log नहीं) |
| TDL संस्करण | **v1.3.5** |
| स्थिर एंकर (M1/M2) | Windows sidecar `scripts/anchor_manual.ps1` |
| API | `POST https://branchlesspay.com/api/v1/anchor` |
| English guide | [README.md](README.md) · [PROJECT_GUIDE.md](docs/PROJECT_GUIDE.md) |

---

## यह क्या करता है

1. Tally में वाउचर Day Book में सेव होता है।
2. Sidecar script metadata BranchlessPay API पर भेजता है।
3. हैश Monad पर एंकर होता है।
4. `https://branchlesspay.com/verify/[anchor_id]` पर सत्यापित करें।

TDL Gateway मेनू, Test Connection, और voucher marker (BP v1.3.5) देता है। In-voucher HTTP TDL **प्रयोगात्मक** है — [M1_BLOCKERS_EN.md](docs/M1_BLOCKERS_EN.md) देखें।

---

## त्वरित प्रारंभ (Windows)

```powershell
# 1. C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl — BPLicenseKey सेट करें

# 2. Tally बंद करें, फिर deploy
powershell -ExecutionPolicy Bypass -File scripts\install_tdl_windows.ps1

# 3. जाँच
powershell -ExecutionPolicy Bypass -File scripts\verify_tally_setup.ps1

# 4. Day Book के बाद — एंकर (स्थिर)
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" `
  -VoucherType Sales -Date "2026-04-01"
```

विस्तृत: [docs/SETUP.hi.md](docs/SETUP.hi.md)

---

## Gateway शॉर्टकट (v1.3.5)

| कुंजी | कार्य |
|-------|--------|
| **W** | BranchlessPay Audit मेनू |
| **E** | Test Connection |
| **U** | Manual anchor फॉर्म |
| **J** | Sales anchor फॉर्म |

**Ctrl+A** = वाउचर सेव (एंकर नहीं)।

---

## वाउचर प्रकार (M2)

Sales, Purchase, Payment, Receipt, Journal — सभी sidecar से एंकर। Batch: `scripts\anchor_batch.ps1`

---

## संपर्क

suhono@branchlesspay.com · https://branchlesspay.com

OPL-1 — Branchlesspay, Inc.
