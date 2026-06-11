# Tally Prime स्थापना — BranchlessPay Audit Shield (हिंदी)

पूर्ण मार्गदर्शिका: [PROJECT_GUIDE.md](PROJECT_GUIDE.md) (English/Indonesian)

**TDL:** v1.3.5 · पथ: `C:\TallyTDL\BranchlessPay\`

---

## 1. आवश्यकताएँ

| वस्तु | नोट |
|-------|-----|
| Tally Prime | 3.x / 4.x standard — **Edit Log नहीं** |
| Windows | PowerShell scripts के लिए |
| लाइसेंस कुंजी | branchlesspay.com Bearer टोकन |
| TDL | F1 → TDLs → 2 फ़ाइल Loaded |

---

## 2. फ़ाइलें (पुराना `BranchlessPay.tdl` लोड न करें)

| फ़ाइल | भूमिका |
|-------|--------|
| `BranchlessPay_Menu.tdl` | मेनू, marker, hooks |
| `BranchlessPay_Config.tdl` | License key (केवल स्थानीय) |

---

## 3. लाइसेंस कुंजी

`C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl` संपादित करें:

```tdl
[System: Formula]
    BPLicenseKey : "bp_test_verry_YOUR_TOKEN_HERE"
    BPCurrencyDefault : "INR"
    BPApiUrl : "http://127.0.0.1:8787/anchor"
```

वास्तविक टोकन Git में न डालें।

---

## 4. स्थापना (स्वचालित)

Tally **पूरी तरह बंद** करें:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install_tdl_windows.ps1
powershell -ExecutionPolicy Bypass -File scripts\verify_tally_setup.ps1
```

---

## 5. Tally में जाँच

1. **F1 → TDLs & Add-Ons → F4** → **2 files Loaded**
2. Gateway → BranchlessPay Audit, BP Test Connection
3. वाउचर पर **BP v1.3.5** marker

---

## 6. वाउचर एंकर (स्थिर — M1/M2)

Day Book में वाउचर सेव के बाद:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\anchor_manual.ps1 `
  -ReferenceId "6" -Amount 111 -PartyName "Karera AR" `
  -VoucherType Sales -Date "2026-04-01"
```

सभी प्रकार batch: `scripts\anchor_batch.ps1`  
Tally से sync: `scripts\sync_daybook_from_tally.ps1`

---

## 7. समस्या निवारण

| समस्या | समाधान |
|--------|--------|
| TDL hang / popup नहीं | Sidecar `anchor_manual.ps1` उपयोग करें |
| Ctrl+A = सेव | एंकर के लिए sidecar |
| 401 API | नया token BranchlessPay से |
| Menu नहीं दिखता | `install_tdl_windows.ps1` + Tally restart |

---

## 8. Gateway शॉर्टकट

| कुंजी | कार्य |
|-------|--------|
| W | Audit मेनू |
| E | Test Connection |
| U | Anchor फॉर्म |
| J | Sales anchor |

संपर्क: suhono@branchlesspay.com
