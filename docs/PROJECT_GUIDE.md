# BranchlessPay Audit Shield × TallyPrime — Panduan Proyek (Step-by-Step)

**Repo:** `branchlesspay-audit-shield-tally`  
**Versi TDL:** v1.3.5  
**Status M1:** **Anchor terverifikasi** (Sales #6 → Monad)  
**Verify contoh:** https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04

---

## 1. Ringkasan proyek

| Item | Keterangan |
|------|------------|
| **Tujuan** | Setiap voucher Tally di-hash dan di-anchor ke BranchlessPay → bukti audit di Monad |
| **API** | `POST https://branchlesspay.com/api/v1/anchor` (Bearer token) |
| **Integrasi** | TDL (menu + marker) + **sidecar Windows** (anchor stabil) + JSON shim (opsional) |
| **ERP test** | TallyPrime EDU, company **BranchlessPay Inc**, date 1-Apr-2026 |

### Arsitektur (M1)

```
[TallyPrime]  voucher di Day Book
      │
      ├─ Path A (STABIL) ──► scripts/anchor_manual.ps1 ──► BranchlessPay API ──► verify URL
      │
      └─ Path B (Eksperimental) ──► TDL Gateway / Ctrl+Shift+B ──► JSON shim :8787 ──► API
```

**Rekomendasi demo & milestone:** gunakan **Path A**. TDL tetap dipasang untuk menu, marker, dan arah produk.

---

## 2. Prasyarat

| # | Item | Detail |
|---|------|--------|
| 1 | **Windows PC** | TallyPrime terinstall |
| 2 | **TallyPrime** | Standard (`C:\Program Files\TallyPrime`) — **bukan** Edit Log |
| 3 | **License key** | Token `bp_test_verry_...` dari BranchlessPay (file lokal, jangan commit) |
| 4 | **Internet** | Akses `branchlesspay.com` |
| 5 | **PowerShell** | ExecutionPolicy Bypass untuk script install/shim/anchor |

---

## 3. Instalasi one-time (Step 1–4)

### Step 1 — Clone / buka repo

```
c:\Users\Thinkbook\Downloads\Audit Shield\branchlesspay-audit-shield-tally\
```

### Step 2 — Set license key (lokal saja)

Edit **`C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl`** (dibuat otomatis saat install):

```tdl
[System: Formula]
    BPLicenseKey : "bp_test_verry_YOUR_TOKEN_HERE"
    BPCurrencyDefault : "INR"
    BPApiUrl : "http://127.0.0.1:8787/anchor"
```

> `BPApiUrl` ke shim hanya untuk Path B (TDL). Path A memanggil API langsung dari PowerShell.

### Step 3 — Deploy TDL ke Tally

**Quit Tally sepenuhnya**, lalu:

```powershell
powershell -ExecutionPolicy Bypass -File "c:\Users\Thinkbook\Downloads\Audit Shield\branchlesspay-audit-shield-tally\scripts\install_tdl_windows.ps1"
```

### Step 4 — Verifikasi instalasi

```powershell
powershell -ExecutionPolicy Bypass -File "...\scripts\verify_tally_setup.ps1"
```

**Buka Tally:**

1. **F1 → TDLs & Add-Ons → F4** → harus **2 files Loaded**
2. Gateway → menu BranchlessPay muncul
3. Baris bawah voucher → **`BP v1.3.5`**

---

## 4. Setup company & master data (Step 5–6)

### Step 5 — Company

| Field | Nilai |
|-------|-------|
| Company | BranchlessPay Inc |
| Financial year | 1-Apr-2026 s/d 31-Mar-2027 |
| Mode | Educational (OK untuk test) |

### Step 6 — Master data (sekali)

| Master | Contoh |
|--------|--------|
| Ledger Sales | Sales_accounts |
| Ledger Party | Cash, ABC Trading, Karera AR, … |
| Unit | kg |
| Stock Group | Groceries |
| Stock Item | Sugars |

Aktifkan **Inventory** (F11) jika pakai item invoice di Sales (F8).

---

## 5. M1 — Anchor voucher (Path A, STABIL)

Gunakan setelah voucher **sudah tersimpan** di Day Book.

### Step 7 — Catat data dari Day Book

Contoh voucher sukses:

| Field | Nilai |
|-------|-------|
| Type | Sales |
| No. | 6 |
| Party | Karera AR |
| Amount | 111.00 |
| Date | 2026-04-01 |

### Step 8 — Jalankan anchor manual (sidecar)

```powershell
cd "c:\Users\Thinkbook\Downloads\Audit Shield\branchlesspay-audit-shield-tally"

powershell -ExecutionPolicy Bypass -File "scripts\anchor_manual.ps1" `
  -ReferenceId "6" `
  -Amount 111 `
  -PartyName "Karera AR" `
  -VoucherType "Sales" `
  -Date "2026-04-01"
```

**Harapan output:**

- `"ok": true`
- `"anchor_id": "..."`
- `Verify: https://branchlesspay.com/verify/...`

### Step 9 — Verifikasi online

1. Buka URL verify dari output script
2. Status: **VERIFIED** / **COMPLETED**
3. Content hash + Monad TX tercatat
4. Screenshot → `docs/screenshots/06_verify_online.png`

**M1 DONE** jika verify page menampilkan voucher reference **6**.

---

## 6. M1 — Path B (TDL + shim, eksperimental)

Hanya untuk uji menu TDL; **jangan andalkan** untuk demo stabil.

### Step 10 — Start JSON shim

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\start_json_shim.ps1"
```

Pesan `already listening` = OK.

### Step 11 — Test Connection dari Gateway

1. Gateway → **BP Test Connection** → **E** (bukan T)
2. Enter di popup → tunggu ~10 detik
3. Harus popup sukses atau Failed (bukan hang)

### Step 12 — Anchor dari voucher (jika popup muncul)

1. Day Book → Sales #N → **Enter** (Alteration)
2. **Ctrl+Shift+B** (bukan Ctrl+A — itu SAVE)
3. Enter di popup konfirmasi → tunggu popup hasil

Jika hanya bunyi **Tik** atau tidak ada popup #2 → **gunakan Path A**.

### Step 13 — Anchor via form Gateway

1. Gateway → **U** (BP Anchor Voucher) — **jangan A** (bentrok Alter)
2. Isi: Sales / No / Party / Amount dari Day Book
3. **Ctrl+Shift+S** atau tombol **Send Anchor**

---

## 7. Shortcut Gateway (v1.3.5)

| Key | Fungsi | Catatan |
|-----|--------|---------|
| **W** | Menu BranchlessPay Audit | |
| **E** | Test Connection | Bukan T |
| **U** | Form anchor manual | Bukan A (Alter) |
| **J** | Form anchor Sales | |
| **Ctrl+Shift+B** | Anchor dari voucher | Eksperimental |
| **Ctrl+A** | — | **SAVE voucher**, bukan anchor |

---

## 8. Milestone checklist

### M0 — Repo & skeleton ✅

- [x] Repo `branchlesspay-audit-shield-tally`
- [x] TDL Menu + Config
- [x] README, SETUP, checklist
- [x] Script install + verify

### M1 — Working anchor ✅ (via Path A)

- [x] API token valid (HTTP 202)
- [x] Sales #6 anchored + **VERIFIED** on Monad
- [x] `scripts/anchor_manual.ps1` sidecar
- [x] JSON shim untuk TDL
- [ ] TDL end-to-end stabil dari voucher screen (masih blocker — lihat `M1_BLOCKERS_EN.md`)

### M2 — Semua tipe voucher

- [ ] Purchase, Payment, Receipt, Journal — anchor via sidecar
- [ ] TC-T02 … TC-T05 pass

### M3 — Dokumentasi & screenshot

- [ ] 6 screenshot di `docs/screenshots/` (lihat `screenshots/README.md`)
- [ ] Hindi setup reviewed
- [ ] Lapor ke suhono@branchlesspay.com

### M4 — Distribusi

- [x] Package ZIP + `INSTALL.bat` — `dist/BranchlessPay-Audit-Shield-Tally-v1.3.5.zip`
- [x] Halaman download draft — `docs/download/index.html`
- [ ] Upload ke branchlesspay.com/in (web team)

---

## 8b. M2 — Anchor semua tipe voucher (Step 14–18)

**Prinsip:** sama seperti Sales — simpan voucher di Day Book, catat field, jalankan `anchor_manual.ps1` dengan `-VoucherType` yang benar.

| Step | Tipe Tally | Shortcut | `-VoucherType` |
|------|------------|----------|----------------|
| 14 | Purchase | F9 | `Purchase` |
| 15 | Payment | F5 | `Payment` |
| 16 | Receipt | F6 | `Receipt` |
| 17 | Journal | F7 | `Journal` |
| 18 | Sales (ulang jika perlu) | F8 | `Sales` |

### Step 14 — Purchase

1. **F9** → supplier party → amount → **Accept** (simpan)
2. Day Book → catat **No., Party, Amount, Date**
3. Anchor:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts\anchor_manual.ps1" `
  -ReferenceId "1" -Amount 500 -PartyName "ABC Trading" `
  -VoucherType "Purchase" -Date "2026-04-01"
```

4. Buka verify URL → **VERIFIED** → centang TC-T02

### Step 15 — Payment

1. **F5** → party + bank/cash ledger → amount → simpan
2. Anchor dengan `-VoucherType "Payment"` (party = penerima/pembayar)

### Step 16 — Receipt

1. **F6** → party + ledger → amount → simpan
2. Anchor dengan `-VoucherType "Receipt"`

### Step 17 — Journal

1. **F7** → debit/credit entries → simpan
2. `-PartyName` bisa nama ledger utama atau `"Journal"`
3. `-VoucherType "Journal"`

### Step 18 — Checklist M2

Centang di [TESTING_CHECKLIST.md](TESTING_CHECKLIST.md) bagian **5. Other voucher types**.

> **Catatan:** `reference_id` harus cocok dengan nomor voucher di Day Book agar verify page mudah dicocokkan.

---

## 8c. M3 — Screenshot & laporan (Step 19–21)

### Step 19 — Ambil 5 screenshot Tally (sisanya sudah ada)

Urutan disarankan — simpan ke `docs/screenshots/`:

| # | File | Cara ambil |
|---|------|------------|
| 1 | `01_gateway_menu.png` | Gateway → menu BranchlessPay terlihat |
| 2 | `02_tdl_loaded.png` | F1 → TDLs & Add-Ons → F4 → **2 Loaded** |
| 3 | `03_daybook_voucher.png` | Day Book → daftar voucher test |
| 4 | `04_voucher_marker_v135.png` | Alteration voucher → baris **BP v1.3.5** |
| 5 | `05_anchor_script_output.png` | Terminal setelah `anchor_manual.ps1` |

`06_verify_online.png` — sudah contoh dari Sales #6 (bisa ganti dengan verify terbaru).

### Step 20 — Review Hindi

- Baca [README.hi.md](../README.hi.md) dan [SETUP.hi.md](SETUP.hi.md)
- Pastikan path script & shortcut v1.3.5 konsisten dengan panduan ini

### Step 21 — Lapor milestone

Email ke **suhono@branchlesspay.com** dengan:

- Link verify Sales #6 (bukti M1)
- Daftar voucher M2 + verify URL masing-masing
- Lampiran screenshot dari `docs/screenshots/`
- Catatan blocker TDL: [M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md)

---

## 8d. M4 — Distribusi (Step 22–23)

### Step 22 — Package TDL

1. Pastikan repo bersih (tanpa API key di file yang di-commit)
2. Siapkan bundle: `BranchlessPay_Menu.tdl`, `BranchlessPay_Config.tdl` (sample token), `scripts/`
3. Format distribusi: `.tcp` Tally atau ZIP + `install_tdl_windows.ps1`

### Step 23 — Halaman download

- Koordinasi dengan BranchlessPay untuk halaman **branchlesspay.com/in**
- Sertakan: quick start, license request, link repo/docs

---

## 8e. Urutan kerja yang disarankan (ringkas)

```
M0 ✅ → M1 ✅ (Sales #6 verified)
  ↓
M2: Purchase → Payment → Receipt → Journal (anchor_manual.ps1 masing-masing)
  ↓
M3: Screenshot 01–05 → review Hindi → email laporan
  ↓
M4: .tcp / installer + halaman download
  ↓
Paralel: diskusi Monad/DeltaV (M1_BLOCKERS_EN.md) + tiket Tally support
```

---

## 9. Known issues (ringkas)

| Issue | Workaround |
|-------|------------|
| TDL hang pada `Walk Collection` | Path A: `anchor_manual.ps1` |
| Ctrl+A = Save voucher | Jangan pakai untuk anchor |
| Alt+A = Alter Masters | Pakai **U** di Gateway |
| Form BP tidak buka dari Alteration | Path A atau Gateway **U** |
| Popup #2 tidak muncul setelah Ctrl+Shift+B | Path A |

Detail teknis (English): [`M1_BLOCKERS_EN.md`](M1_BLOCKERS_EN.md)

---

## 10. Peta dokumentasi

| File | Isi |
|------|-----|
| **[INDEX.md](INDEX.md)** | Daftar semua dokumen |
| **PROJECT_GUIDE.md** (ini) | Panduan step-by-step utama |
| [PROJECT_GUIDE_EN.md](PROJECT_GUIDE_EN.md) | English summary |
| [M1_DEMO_RUNBOOK.md](M1_DEMO_RUNBOOK.md) | Demo runbook singkat |
| [M1_BLOCKERS_EN.md](M1_BLOCKERS_EN.md) | Blocker + ask ke Monad/DeltaV |
| [TESTING_CHECKLIST.md](TESTING_CHECKLIST.md) | Checklist QA |
| [SETUP.md](SETUP.md) | Setup detail |
| [INTEGRATION_OPTIONS.md](INTEGRATION_OPTIONS.md) | Opsi A / B / C |
| [TALLY_SUPPORT_TICKET.md](TALLY_SUPPORT_TICKET.md) | Draft tiket Tally |
| [EMAIL_TALLY_SUPPORT_DRAFT.md](EMAIL_TALLY_SUPPORT_DRAFT.md) | Email draft |

---

## 11. Script reference

| Script | Fungsi |
|--------|--------|
| `package_m4_release.ps1` | Build M4 ZIP release |
| `install_tdl_windows.ps1` | Deploy TDL + patch `tally.ini` |
| `verify_tally_setup.ps1` | Cek Tally + TDL + API |
| `start_json_shim.ps1` | JSON shim port 8787 |
| `anchor_manual.ps1` | **Anchor stabil (M1)** |
| `anchor_batch.ps1` | Batch anchor from `data/daybook_vouchers.json` |
| `capture_m3_assets.ps1` | Generate screenshot 05/06 |
| `capture_tally_window.ps1` | Capture Tally screens 01-04 |
| `test_anchor.sh` | Test API tanpa Tally (Git Bash/WSL) |

---

## 12. Kontak

- **BranchlessPay:** suhono@branchlesspay.com · support@branchlesspay.com
- **API docs:** https://branchlesspay.com/docs
- **Verify:** https://branchlesspay.com/verify/[anchor_id]

---

*Terakhir diperbarui: Juni 2026 — setelah verify Sales #6 on Monad Testnet*
