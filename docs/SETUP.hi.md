# Tally Prime स्थापना मार्गदर्शिका — BranchlessPay Audit Shield (हिंदी)

## 1. आवश्यकताएँ

| वस्तु | नोट |
|-------|-----|
| Tally Prime | 3.x या 4.x |
| लाइसेंस कुंजी | branchlesspay.com से Bearer टोकन |
| TDL | F12 में TDL सक्षम होना चाहिए |

## 2. फ़ाइलें डाउनलोड करें

- `BranchlessPay.tdl` — मुख्य एक्सटेंशन
- `BranchlessPay_Config.tdl` — आपकी लाइसेंस कुंजी (केवल स्थानीय)

## 3. लाइसेंस कुंजी सेट करें

1. `BranchlessPay_Config.tdl` को स्थानीय फ़ोल्डर में कॉपी करें
2. संपादित करें:

```
BPLicenseKey : "आपका_टोकन_यहाँ"
```

3. वास्तविक टोकन कभी Git में न डालें।

## 4. Tally में TDL लोड करें

1. Tally Prime खोलें
2. **F12** → **Configure**
3. **TDL & Add-On** → **Load TDL on startup** = **Yes**
4. क्रम में जोड़ें:
   - `BranchlessPay.tdl`
   - `BranchlessPay_Config.tdl`
5. सेव करें और Tally **रीस्टार्ट** करें

## 5. जाँच

1. Gateway of Tally → **BranchlessPay Audit**
2. **Test Connection** क्लिक करें
3. सफलता पर https://branchlesspay.com/verify पर जाँचें

## 6. वाउचर परीक्षण

1. **Sales Voucher** बनाएं
2. पार्टी, राशि भरें, Accept (सेव) करें
3. BranchlessPay स्वचालित POST करेगा

## 7. समस्या निवारण

| समस्या | समाधान |
|--------|--------|
| license key not configured | Config फ़ाइल संपादित करें |
| HTTP विफल | इंटरनेट जाँचें; `scripts/test_anchor.sh` चलाएं |
| 401 Invalid API key | BranchlessPay से नया टोकन लें |

संपर्क: suhono@branchlesspay.com
