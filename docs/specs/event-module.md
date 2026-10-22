# Spesifikasi & Analisis Modul Event: Jejak Nusantara — Berburu Cahaya Timur

Dokumen ini berisi analisis mendalam, inventaris frame, pemetaan user flow, identifikasi celah, penyelesaian inkonsistensi data, mitigasi konflik aturan, inventaris komponen, dan rekomendasi urutan pembangunan untuk modul Event "Berburu Cahaya Timur".

---

## 1. Inventaris Frame Figma & Aset PNG

Berdasarkan pemeriksaan visual terhadap 10 file ekspor resolusi tinggi di folder `docs/figma/Event-Module/`:

| No | File PNG | Nama Layar / Komponen | Fungsi Utama | Jenis Tampilan | State yang Ditampilkan |
|---|---|---|---|---|---|
| 1 | `Event carousel-2.png` | **Event Carousel (Halaman 1: Kawah Ijen)** | Menampilkan kartu pos event Kawah Ijen dalam format kartu carousel mengambang bergeser horizontal (01/03). | Layar Penuh (*Full Screen*) | Normal / Aktif. Kartu Kawah Ijen di tengah dengan tombol "SCAN CODE" aktif di bawah. |
| 2 | `Event carousel-1.png` | **Event Carousel (Halaman 2: Ranu Kumbolo)** | Menampilkan kartu pos event Ranu Kumbolo (02/03) pada carousel. | Layar Penuh (Varian halaman kedua) | Normal / Aktif. Kartu Ranu Kumbolo di tengah. |
| 3 | `Event carousel.png` | **Event Carousel (Halaman 3: Candi Borobudur)** | Menampilkan kartu pos event Candi Borobudur (03/03) pada carousel. | Layar Penuh (Varian halaman ketiga) | Normal / Aktif. Kartu Candi Borobudur di tengah. |
| 4 | `Event carousel list.png` | **Event List View** | Menampilkan daftar vertikal seluruh pos lokasi event dengan status ketersediaan kunci, tombol scan individual, dan baris profil/peringkat di bawah. | Layar Penuh (*Full Screen*) | Campuran: Pos 1 & 2 "Kunci Tersedia" (tombol cyan aktif), Pos 3 "Kunci Diklaim" (tombol disabled abu-abu). Bawah: Baris "Nadira Putri #1". |
| 5 | `Event leaderboard.png` | **Event Leaderboard (Papan Peringkat)** | Menampilkan klasemen peserta event, podium visual peringkat 1-3, daftar penjelajah posisi 4+, dan baris fixed pengguna di posisi bawah. | Layar Penuh (*Full Screen* dengan header lanskap & sheet container) | Normal / Terisi (128 penjelajah, top 3 podium, pengguna "Kamu" di peringkat #18). |
| 6 | `Clue.png` | **Petunjuk Kode Rahasia (Clue)** | Memberikan 3 petunjuk taktis lapangan untuk menemukan QR fisik (Titik Acuan Landmark, Posisi QR Fisik, Waktu Terbaik). | Modal Card / Bottom Sheet | Normal (3 petunjuk terisi lengkap). |
| 7 | `Scan.png` | **Event Scanner (Kamera Scanner)** | Antarmuka pemindai QR kamera di lokasi pos, dilengkapi kartu informasi pos aktif, tombol alih ke kode manual, dan tombol validasi. | Layar Penuh (*Full Screen*) | Normal / Siap memindai (Pos Kawah Ijen, status "Kunci Tersedia"). |
| 8 | `Kode manual.png` | **Input Kode Manual** | Formulir input 6 karakter alfanumerik jika kamera terkendala kabut lapangan, tombol tempel clipboard, dan verifikasi kode. | Modal Card / Bottom Sheet (dengan tombol 'X' kiri atas) | Input sedang diisi (3/6 karakter terisi: 'A', 'R', 'K'). |
| 9 | `Event Prize.png` | **Hadiah & Menu Event** | Menampilkan Grand Prize babak ini, status pemuncak klasemen, serta daftar menu navigasi event (Ketentuan, Lokasi, Periode). | Layar Penuh (*Full Screen*) | Normal / Aktif (Grand Prize Jersey Real Madrid, Nadira Putri memimpin). |
| 10 | `Ketentuan.png` | **Ketentuan & Mekanisme Event** | Informasi resmi syarat, mekanisme 1 kunci per destinasi, periode countdown, dan penentuan pemenang grand prize. | Modal Card / Bottom Sheet (dengan tombol 'X' kanan atas) | Normal (3 butir regulasi tertera lengkap). |

---

## 2. Peta User Flow (Alur Pengguna)

*Catatan: Koneksi panah prototype Figma tidak dapat diakses langsung via API/MCP karena limit plan Figma, sehingga alur di bawah merupakan pemetaan logis komprehensif berdasarkan elemen UI dan status diverifikasi.*

| Layar Asal | Titik Masuk / Aksi Pengguna | Layar / Modal Tujuan | Ada di Figma? | Terverifikasi Prototype? |
|---|---|---|---|---|
| Hub Misi (`HubMisiView`) | Tap "Lanjutkan" pada Hero Event Card | **Event Carousel** (atau Event List) | Tidak (Entry point eksternal) | Belum Terverifikasi (Dugaan Logis) |
| Home (`HomeEventBannerWidget`) | Tap tombol "Lanjutkan" / banner | **Event Carousel** (atau Event List) | Tidak (Entry point eksternal) | Belum Terverifikasi (Dugaan Logis) |
| **Event Carousel** | Geser horizontal (Swipe Left / Right) | Berganti kartu pos (Ijen / Kumbolo / Borobudur) | Ya (`Event carousel-*.png`) | Ya (Varian PageView) |
| **Event Carousel** | Tap "SCAN CODE" pada kartu aktif | **Event Scanner (`Scan.png`)** membawa konteks lokasi terpilih | Ya | Belum Terverifikasi |
| **Event Carousel** | Tap tombol Back (lingkaran kiri atas) | Kembali ke Hub Misi / Home | Ya | Belum Terverifikasi |
| **Event Carousel** | Tap beralih ke tampilan list (diusulkan ikon list di header) | **Event List View (`Event carousel list.png`)** | Tidak ada tombol eksplisit di frame carousel | Belum Terverifikasi (Celah Desain) |
| **Event Carousel** | Tap teks petunjuk / tombol bantuan | **Petunjuk Kode Rahasia (`Clue.png`)** | Tidak ada tombol eksplisit di frame carousel | Belum Terverifikasi (Celah Desain) |
| **Event List View** | Tap tombol "SCAN" pada kartu aktif | **Event Scanner (`Scan.png`)** untuk lokasi tersebut | Ya | Belum Terverifikasi |
| **Event List View** | Tap kartu disabled ("Kunci Diklaim") | Dialog info "Kunci di lokasi ini sudah diklaim" | Tidak ada di Figma | Belum Terverifikasi (Celah Desain) |
| **Event List View** | Tap tombol "Klasemen >" di bottom bar | **Event Leaderboard (`Event leaderboard.png`)** | Ya | Belum Terverifikasi |
| **Event List View** | Tap tombol Back (lingkaran kiri atas) | Kembali ke Event Carousel (atau Home/Hub Misi) | Ya | Belum Terverifikasi |
| **Event Scanner** | Tap tombol "Kode Manual" di panel info | **Modal Input Kode Manual (`Kode manual.png`)** | Ya | Belum Terverifikasi |
| **Event Scanner** | Tap "Validasi QR Code Sekarang" / Pindai Otomatis | Memproses kode QR fisik -> Dialog Feedback Sukses/Gagal | Ya (Tombol ada di `Scan.png`, dialog feedback tidak ada di Figma) | Belum Terverifikasi (Celah Desain) |
| **Event Scanner** | Tap tombol Back | Kembali ke Carousel / List | Ya | Belum Terverifikasi |
| **Input Kode Manual** | Tap tombol 'X' atau "Kembali ke Kamera Scanner" | Menutup modal, kembali ke **Event Scanner** | Ya | Belum Terverifikasi |
| **Input Kode Manual** | Tap "Tempel Kode" | Mengisi nilai input dari clipboard perangkat | Ya | Belum Terverifikasi |
| **Input Kode Manual** | Tap "Verifikasi Kode" (6 digit terisi) | Memvalidasi kode -> Dialog Feedback Sukses/Gagal | Ya (Tombol ada di frame, dialog feedback tidak ada di Figma) | Belum Terverifikasi (Celah Desain) |
| **Event Prize** | Tap tombol Back | Kembali ke Event Carousel / List | Ya | Belum Terverifikasi |
| **Event Prize** | Tap tombol "Klasemen" di kartu pemuncak | **Event Leaderboard (`Event leaderboard.png`)** | Ya | Belum Terverifikasi |
| **Event Prize** | Tap menu "Ketentuan Event" | **Modal Ketentuan (`Ketentuan.png`)** | Ya | Belum Terverifikasi |
| **Event Prize** | Tap menu "Tempat & Lokasi Event" | Kembali / menuju ke **Event Carousel** atau **Event List** | Tidak ada frame terpisah di Figma | Belum Terverifikasi (Celah Desain) |
| **Event Prize** | Tap menu "Periode Event" | Hanya baris informasi statis (atau dialog batas waktu) | Ya (Tanpa chevron panah kanan di Figma) | Belum Terverifikasi |
| **Modal Ketentuan** | Tap tombol 'X' kanan atas | Menutup modal, kembali ke **Event Prize** | Ya | Belum Terverifikasi |
| **Modal Clue** | Tap area luar / drag down | Menutup modal, kembali ke layar pemanggil | Ya | Belum Terverifikasi |
| **Event Leaderboard** | Tap tombol Back | Kembali ke layar pemanggil (List atau Prize) | Ya | Belum Terverifikasi |

---

## 3. Analisis Celah & Pertanyaan Kritis

### a. Struktur Tampilan Carousel vs List
- **Temuan**: `Event carousel.png` (3 varian) adalah 1 layar `PageView` yang bergeser horizontal, sedangkan `Event carousel list.png` adalah layar daftar vertikal dengan informasi yang serupa ditambah status kunci & bottom bar peringkat. Di kedua layar ini, tidak ada tombol navigasi eksplisit di Figma untuk berpindah di antara keduanya!
- **Solusi Rekomendasi**: Jadikan `EventCarouselView` sebagai tampilan visual utama default. Sediakan tombol toggle view (ikon List/Grid di header kanan atau tab pengalih) yang memungkinkan pengguna berganti ke tampilan `EventListView`.

### b. Titik Masuk (Entry Points) di Kode Saat Ini
Pemeriksaan kode (`grep`) menunjukkan 4 titik masuk yang saat ini belum memiliki aksi:
1. `lib/features/home/presentation/widgets/home_event_banner_widget.dart` (dipakai di `HomeMainView` dan `HomeMissingPermissionView`): `ElevatedButton` pada baris 267 memanggil callback `onAction` yang bernilai `null`.
2. `lib/features/home/presentation/views/hub_misi_view.dart:494`: `ElevatedButton.icon(onPressed: () {}, label: Text('Lanjutkan'))` berupa callback kosong.
3. `lib/features/home/presentation/views/home_states/home_secondary_view.dart:289`: `OutlinedButton(onPressed: () {}, child: Text('Ingatkan Saya'))` berupa callback kosong.
4. `lib/features/home/presentation/views/home_states/home_secondary_v2_view.dart:241`: Teks `'Lanjutkan →'` belum dibungkus aksi interaktif (`InkWell`/`GestureDetector`).
- **Solusi**: Titik masuk 1, 2, dan 4 harus mengarahkan pengguna (`Navigator.push`) ke layar utama modul Event (`EventCarouselView`).

### c. Feedback States Hasil Scan / Kode Manual (Tidak Ada di Figma)
- **Temuan**: Figma hanya menyediakan layar kamera pemindai (`Scan.png`) dan dialog input kode (`Kode manual.png`). Tidak ada frame untuk hasil setelah tombol "Validasi QR Code Sekarang" atau "Verifikasi Kode" ditekan.
- **Daftar State yang Dibutuhkan**:
  1. *Klaim Berhasil*: Muncul modal sukses gelap: Ikon kunci emas bersinar, judul "Kunci Kawah Ijen Berhasil Diklaim!", perolehan PTS/XP, dan tombol "Lihat Papan Peringkat".
  2. *Kode Salah / Tidak Cocok*: Pesan error merah/oranye "Kode rahasia tidak cocok dengan pos lokasi ini."
  3. *Kunci Sudah Diklaim*: Pesan peringatan "Kunci pos ini telah diklaim oleh penjelajah lain." (sesuai aturan 1 kunci per destinasi).
  4. *Di Luar Radius*: Pesan jika validasi gagal karena jarak GPS terlalu jauh dari koordinat fisik (jika diterapkan mock geo-fencing).
  5. *Izin Kamera Ditolak*: Fallback tampilan pemindai yang menyarankan penggunaan "Input Kode Manual".
- **Solusi Rekomendasi**: Gunakan modal dialog bergaya gelap (konsisten dengan tema navy/cyan) untuk menampilkan feedback ini tanpa menciptakan navigasi rute yang rumit.

### d. Item Menu di Event Prize Tanpa Frame Tujuan
- **Temuan**: Di `Event Prize.png` terdapat menu:
  - "Ketentuan Event" -> memiliki frame tujuan `Ketentuan.png`.
  - "Tempat & Lokasi Event" ("3 Titik Pos Jalur Jawa Timur") -> **TIDAK ADA frame di Figma**.
  - "Periode Event" ("14 Okt – 28 Okt 2026") -> **TIDAK ADA frame di Figma**.
- **Solusi Rekomendasi**:
  - "Tempat & Lokasi Event" diarahkan kembali ke `EventCarouselView` atau `EventListView` (karena layar itulah yang merepresentasikan seluruh pos lokasi event).
  - "Periode Event" diperlakukan sebagai baris informasi (tanpa tanda panah chevron kanan di mockup Figma), atau jika ditekan memunculkan modal singkat berisi hitung mundur batas babak.

### e. Pemicu Petunjuk Rahasia (`Clue.png`)
- **Temuan**: Frame `Clue.png` menyajikan 3 petunjuk spesifik ("Titik Acuan Landmark", "Posisi QR Fisik", "Waktu Terbaik"), namun di layar Carousel maupun Scan tidak ada tombol bertuliskan "Clue".
- **Solusi Rekomendasi**: Tambahkan tombol/chip kecil atau ikon petunjuk (misal: "3 Clue" atau ikon lampu/kaca pembesar) pada kartu carousel dan pada panel informasi bawah scanner, yang membuka `Clue.png` sebagai bottom sheet.

### f. State Sistem yang Hilang (Edge Cases)
- *Lokasi Terkunci*: Perlu status visual jika pos tertentu belum dibuka.
- *Semua Kunci Diklaim*: Status saat 3/3 kunci babak aktif sudah diklaim penjelajah lain.
- *Event Selesai*: Status saat countdown babak berakhir (menampilkan pemenang akhir dan grand prize).
- *Loading State*: Indikator saat proses memverifikasi kode atau mengambil leaderboard.
- *Empty State*: Tampilan leaderboard jika belum ada penjelajah yang berhasil mengklaim kunci.

### g. Inkonsistensi Data Lintas Frame & Modul Lain

| Data | Carousel (`01/03`) | List (`01/04`) | Prize (`01/01`) | Leaderboard | Hub Misi / Home | Usulan Standar Tunggal (SSOT) |
|---|---|---|---|---|---|---|
| **Nomor Babak** | Babak 01 | Babak 02 | Babak 01 | Babak 01 | Babak 01 / Babak 03 | **Jejak Nusantara · Babak 01** |
| **Jumlah Pos Lokasi** | 3 Lokasi (`01/03`) | 4 Pos (`01/04`), tapi Ranu Kumbolo `03/03` | 3 Titik Pos | 3 Lokasi (`0 dari 3 Lokasi`) | `3/8 lokasi (38%)` | **3 Lokasi** (Kawah Ijen, Ranu Kumbolo, Candi Borobudur) |
| **Lokasi Ranu Kumbolo** | TN Bromo / Semeru | Banyuwangi (typo) | - | - | - | **Taman Nasional Bromo / Semeru, Jawa Timur** |
| **Teks Petunjuk (Hint)** | Copy-paste Ijen di 3 kartu | Copy-paste Ijen | - | - | - | **Teks unik per destinasi** (Ijen: api biru kaldera, Kumbolo: danau & cemoro kandang, Borobudur: relief & stupa fajar) |
| **Peringkat Pengguna** | - | Nadira Putri #1 | Nadira Putri #1 | Kamu: Peringkat #18 (0 Kunci) | Peringkat #18 | **Pengguna = "Kamu" (Peringkat #18)**; Nadira Putri = Peringkat 1 (Juara bertahan) |
| **Sisa Waktu** | - | - | 14-28 Okt 2026 | - | Sisa 02:30:00 | **Periode: 14 – 28 Okt 2026** (Countdown babak) |

### h. Perilaku Interaktif Leaderboard
- Tap baris penjelajah: Tidak ada frame detail profil penjelajah di Figma. Cukup berikan feedback haptic atau biarkan baris bersifat display-only.
- Baris pengguna "Kamu" dirancang sebagai *Sticky Bottom Bar* (posisi fixed di bawah viewport) dengan border aksen cyan dan avatar inisial pengguna agar pengguna selalu mengetahui posisinya saat menggulir daftar penjelajah lain.

---

## 4. Analisis Konflik Aturan & Pengecualian Desain

| Aturan Proyek | Isi Aturan di `.agents/rules` | Kondisi di Modul Event Figma | Analisis & Usulan Pengecualian |
|---|---|---|---|
| `colors.md` (Aturan 4) | "Header setiap modul utama berwarna biru brand dan memakai widget atau token yang sama dengan modul Home." | Modul Event di seluruh 10 frame Figma berlatar navy/indigo gelap penuh (`#0F0C20` / `#1B1840`) dengan header gelap transparan dan tombol kembali melingkar hitam. | **Pengecualian Desain Khusus**: Modul Event adalah pengalaman visual imersif bertema gelap (*Dark Event Experience*). Menggunakan header biru brand akan merusak estetika malam/fajar event. Diusulkan header gelap transparan dengan tombol back melingkar. |
| `colors.md` (Aturan 5) | "Hero event tidak boleh memakai biru brand, hijau, atau warna kartu liga." | Modul Event memakai latar navy/indigo gelap dengan aksen cyan (`#22D3EE`) dan amber (`#F59E0B`). | **Sesuai**: Modul Event mematuhi aturan warna gelap, cyan, dan amber untuk event khusus. |
| Layout / Bottom Bar | Aplikasi memiliki floating bottom navigation pill pada rute tab utama. | Modul Event merupakan alur petualangan terpisah (*sub-flow*) dengan tombol navigasi sendiri di tiap layar. | **Usulan Layout**: Modul Event dibuka melalui `Navigator.push` sebagai rute independen (tanpa menampilkan floating bottom navbar) agar area pandang kamera scanner dan kartu carousel maksimal. |
| Status Bar System | Status bar standar memiliki ikon gelap pada latar putih/biru muda. | Modul Event berlatar navy pekat. | **Usulan Layout**: Mengatur `SystemUiOverlayStyle.light` (ikon status bar putih) saat pengguna berada di dalam modul Event. |

---

## 5. Inventaris Komponen Reusable & Komponen Baru

### a. Komponen yang Dapat Dipakai Ulang (Reused)
1. `ViajaChip` (`lib/core/widgets/viaja_chip.dart`): Digunakan untuk badge status (`Kunci Tersedia`, `01/03`, `3 Clue`, `Peringkat 1`).
2. Token Semantik `AppColors`:
   - `AppColors.eventNavyStart` (`0xFF1B1840`), `AppColors.eventNavyEnd` (`0xFF2B2160`).
   - `AppColors.infoCyan` (`0xFF22D3EE`), `AppColors.infoCyanDark` (`0xFF0891B2`), `AppColors.infoCyanPastel` (`0xFFECFEFF`).
   - `AppColors.rewardAmber` (`0xFFF59E0B`), `AppColors.goldPillText` (`0xFFFDE047`), `AppColors.cardWhite`.
3. Aset Gambar Destinasi yang Sudah Ada:
   - `assets/images/search/thumb_kawah_ijen.jpg`
   - `assets/images/search/thumb_ranu_kumbolo.jpg`
   - `assets/images/thumb_candi_borobudur.png`
4. Pola Simulasi Pemindai dari `ScanQrView` (`lib/features/home/presentation/views/scan_qr_view.dart`):
   - Pendekatan simulated camera background (`assets/images/scan_qr_camera_bg.png`) dan laser scanner line.

### b. Komponen Baru yang Harus Dibuat
1. **Token Warna Spesifik Modul Event** di `AppColors`:
   - `eventBackgroundDark` (`Color(0xFF0D0B1E)`): Latar belakang utama seluruh modul Event.
   - `eventSurfaceDark` (`Color(0xFF151233)`): Kontainer kartu list dan kartu prize.
   - `eventSurfaceCard` (`Color(0xFF1E1945)`): Permukaan kartu di dalam list/podium.
   - `eventCardBorder` (`Color(0xFF2E2666)`): Garis batas halus kartu gelap.
2. `EventHeader`: Header gelap kustom dengan tombol kembali melingkar, subtitle cyan babak, dan judul putih tebal.
3. `EventCarouselCard`: Kartu besar PageView dengan foto landscape, gradien gelap, pin lokasi, judul destinasi, dan teks petunjuk.
4. `EventPodium`: Komponen podium 3 besar pada leaderboard (peringkat 2 di kiri, peringkat 1 lebih tinggi di tengah dengan border emas, peringkat 3 di kanan).
5. `EventManualCodeInput`: Kotak input 6 sel alfanumerik interaktif dengan status pengisian (misal: 3/6 terisi) dan paste helper.
6. `EventScannerOverlay`: Viewfinder kotak dengan siku sudut cyan bercahaya dan garis laser pemindai.
7. `EventPrizeCard`: Kartu Grand Prize berlatar gradien dengan glow cyan dan gambar produk Jersey Real Madrid.

---

## 6. Pertimbangan Dependensi: Scanner Kamera & Validasi

### a. Analisis Kebutuhan Package Kamera
- `pubspec.yaml` saat ini **tidak memiliki dependensi pemindai kamera hardware** (`mobile_scanner` atau `camera`).
- **Pilihan Pendekatan**:
  - **Opsi 1 (Simulasi Mock Interaktif — Sangat Direkomendasikan)**:
    - Memanfaatkan antarmuka kamera simulasi berkualitas tinggi (seperti implementasi `ScanQrView` yang sudah ada pada proyek).
    - Menyediakan tombol cepat simulasi ("Simulasikan Scan Berhasil" dan "Input Kode Manual").
    - **Keuntungan**: Tidak memerlukan penambahan native library eksternal, tidak membutuhkan izin hardware Android (`CAMERA`) atau iOS (`NSCameraUsageDescription`), bebas dari bug crash emulator/desktop, dan 100% kompatibel dengan test otomatis (`flutter test`).
  - **Opsi 2 (Integrasi Hardware Nyata `mobile_scanner`)**:
    - Memerlukan izin ke pengguna dan penambahan package `mobile_scanner: ^6.0.0`.
    - Berisiko menyebabkan kegagalan build pada environment tanpa hardware kamera aktif.

### b. Skema Aturan Validasi Dummy (Mock Validation Rules)
Agar modul dapat diuji secara menyeluruh tanpa backend:
1. **Kode Pos Kawah Ijen**:
   - Kode benar: `IJEN01` atau `PULANG` (sesuai contoh di mockup Figma).
   - Efek: Berhasil mengklaim kunci! Peringkat pengguna naik dari #18 menjadi peringkat yang lebih baik, status pos menjadi "Kunci Diklaim", jumlah kunci pengguna bertambah menjadi 1.
2. **Kode Pos Ranu Kumbolo**:
   - Kode: `RANU02`
   - Efek: "Kunci di lokasi ini telah diklaim oleh penjelajah lain." (menguji skenario perebutan 1 kunci per destinasi).
3. **Kode Pos Candi Borobudur**:
   - Kode benar: `BORO03`
   - Efek: Berhasil mengklaim kunci Borobudur.
4. **Kode Sembarang / Salah**:
   - Efek: Menampilkan notifikasi error "Kode tidak valid atau tidak cocok dengan pos lokasi ini."

---

## 7. Rekomendasi Urutan Pembangunan (Build Order)

1. **Tahap 1: Fondasi Model, Repository, dan State Management (MVVM + Riverpod)**:
   - Buat model domain immutable: `EventBabak`, `EventLocation`, `EventLeaderboardEntry`, `EventClue`, `EventPrize`.
   - Buat interface `EventRepository` dan implementasi dummy `MockEventRepository`.
   - Buat `EventViewModel` (Riverpod Notifier) untuk mengelola babak aktif, status kunci per lokasi, validasi kode, dan peringkat pengguna.
2. **Tahap 2: Komponen UI Bersama & Layar Utama**:
   - Tambahkan token warna gelap event di `AppColors`.
   - Bangun `EventCarouselView` (PageView geser horizontal + indikator + tombol "SCAN CODE").
   - Bangun `EventListView` (tampilan vertikal dengan status kunci per pos dan sticky bottom bar).
3. **Tahap 3: Pemindai & Input Kode Manual**:
   - Bangun `EventScannerView` (nama layar resmi: tampilan viewfinder, status lokasi aktif "Kunci Tersedia" / "Kunci Diperoleh", chip "3 Clue", dan tombol "Kode Manual").
   - Bangun dialog `EventManualCodeDialog` (`Kode manual.png`) centered floating dialog dengan interaksi 6 sel alfanumerik, proteksi keyboard, paste helper, dan verifikasi.
   - Bangun bottom sheet `EventValidationResultSheet` untuk feedback 4 status validasi (Sukses dengan "Kunci X dari 3 diperoleh" & durasi untuk kunci ke-3, alreadyClaimed, invalidCode, outOfRange).
4. **Tahap 4: Layar Leaderboard & Hadiah**:
   - Bangun `EventLeaderboardView` (podium 3 besar + list peringkat penjelajah + sticky bottom bar pengguna #18).
   - Bangun `EventPrizeView` (kartu grand prize jersey, pemuncak klasemen, dan menu navigasi).
   - Bangun modal `Clue.png` dan `Ketentuan.png`.
5. **Tahap 5: Integrasi Alur Navigasi & Uji Otomatis**:
   - Sambungkan entry points di `hub_misi_view.dart`, `home_event_banner_widget.dart`, `home_secondary_view.dart`, dan `home_secondary_v2_view.dart`.
   - Sediakan toggle peralihan antara `EventCarouselView` dan `EventListView`.
   - Tambahkan widget test komprehensif di `test/features/event/` (dipecah per area, mis. `event_view_ui_test.dart`) dan validasi nol error pada `dart analyze`.

---

## 8. Keputusan Terkonfirmasi (Hasil Wawancara / Grill-Me)

Berdasarkan kesepakatan langsung dengan pengguna:

1. **Pendekatan Scanner**: **Simulasi Interaktif (Mock Scanner)** — Mengikuti pola `ScanQrView` (kamera simulasi + aksi validasi cepat & modal kode manual). Tanpa dependensi eksternal baru, tanpa izin OS native, 100% kompatibel dengan widget test.
2. **Navigasi Carousel vs List**: **Tombol Toggle Ikon di Header** — Sediakan tombol ikon (List / Carousel) di kanan atas header untuk beralih secara bebas dan mulus antara tampilan kartu besar (Carousel) dan tampilan daftar vertikal (List).
3. **Pemicu Clue (`Clue.png`)**: **Dapat Diakses dari Carousel dan Scanner** — Tambahkan ikon/tombol petunjuk pada kartu Carousel (misal tombol '3 Clue') dan tombol kecil 'Petunjuk' di panel bawah layar Scanner, membuka modal `Clue.png` sebagai bottom sheet.
4. **Pengecualian Aturan Warna (`colors.md`)**: **Setuju Pengecualian Tema Gelap Penuh** — Seluruh layar modul Event (Carousel, List, Scan, Leaderboard, Prize) menggunakan tema gelap imersif (navy pekat `#0D0B1E`, header gelap transparan, tombol back bulat hitam, aksen cyan dan amber) sesuai 10 frame Figma, dicatat sebagai pengecualian resmi dari aturan header biru di `colors.md`.
5. **Standarisasi SSOT Data Event**: **Babak 01, 3 Pos Lokasi, Pengguna Peringkat #18** — Babak aktif: 'Babak 01', 3 Pos: Kawah Ijen (Tersedia), Ranu Kumbolo (Telah Diklaim oleh Nadira Putri #1), Candi Borobudur (Tersedia). Pengguna yang login adalah 'Kamu' (#18, 0 Kunci). Petunjuk teks dibuat unik untuk tiap destinasi.
6. **Bentuk Feedback Validasi**: **Modal Bottom Sheet Gelap (Sederhana & Tanpa Navigasi Panjang)** — Menampilkan modal interaktif berlatar gelap: Sukses menampilkan kunci emas bersinar, perolehan PTS, dan tombol ke Klasemen; Gagal/Sudah Diklaim menampilkan pesan peringatan yang jelas dengan tombol coba lagi.
7. **Menu Event Prize**: **Arahkan ke Event Carousel / List & Jadikan Periode Statis** — Mengetuk 'Tempat & Lokasi Event' membawa pengguna ke Event Carousel / List (karena layar tersebut adalah representasi 3 pos lokasi), sedangkan 'Periode Event' bersifat baris informasi statis (tanpa rute baru).

---

## 9. Aturan Penetapan Pemenang & Bonus XP Event

### a. Penetapan Pemenang Grand Prize (Durasi Penyelesaian Tercepat)
1. **Kepemilikan Kunci**: Setiap peserta dapat mengklaim hingga 3 kunci (1 kunci per pos per peserta). Status pos bersifat per-pengguna, bukan global.
2. **Pemenang Grand Prize**: Peserta yang berhasil mengumpulkan ketiga kunci dengan durasi penyelesaian terpendek.
   - `Durasi = waktu klaim kunci ketiga - waktu klaim kunci pertama`.
   - Tie-break durasi sama: Peserta yang mengklaim kunci ketiga lebih awal menang.
3. **Waktu Penetapan**: Pemenang resmi ditetapkan saat periode event berakhir (`EventStatus.completed`). Jika event berakhir tanpa ada peserta yang mengumpulkan 3 kunci, maka **tidak ada pemenang Grand Prize** (status chip: "Tidak Ada Pemenang").
4. **Urutan Klasemen (Deterministik)**:
   - Jumlah kunci terbanyak.
   - Peserta 3 kunci: durasi penyelesaian tercepat, lalu waktu klaim ke-3 lebih awal.
   - Peserta 1-2 kunci: waktu klaim kunci terakhir lebih awal.
   - Peserta 0 kunci: urutan pendaftaran/aktivitas deterministik (`explorerOrder`), dengan pengguna "Kamu" tetap di peringkat #18.

### b. Butir Ketentuan & Mekanisme Event (`EventKetentuanDialog`)
Dialog ketentuan modal menampilkan 4 butir resmi:
1. **Butir 1: Sistem 1 Kunci per Destinasi** (Figma) — Setiap pos destinasi menyediakan 1 kunci digital unik setelah pemindaian QR fisik atau input kode manual.
2. **Butir 2: Batas Waktu Babak** (Figma) — Periode babak berlangsung dari 10 Okt s.d. 24 Okt 2026. Semua klaim di luar batas waktu tidak dihitung.
3. **Butir 3: Penentuan Pemenang Grand Prize** (Figma) — Peserta dengan 3 kunci dan durasi penyelesaian tercepat berhak atas Jersey Real Madrid bertanda tangan.
4. **Butir 4: Hadiah Hiburan untuk Pemegang Kunci** (**Catatan: Tidak ada di Figma — Keputusan Desain Tambahan**) — Peserta pemegang kunci yang belum meraih Grand Prize tetap mendapatkan hadiah hiburan penjelajah serta bonus XP spesial.

### c. Tombol & Antarmuka Klaim XP (`EventPrizeView`)
- **Status Desain**: (**Catatan: Tidak ada di Figma — Keputusan Desain Tambahan**)
- **Satu Istilah Tombol**: Tombol menggunakan satu istilah tetap **"Klaim XP"** (bukan "Klaim Bonus XP").
- **4 Status Tombol**:
  1. *Non-Peserta*: Dinonaktifkan (`disabled`) dengan label "Hanya untuk peserta event".
  2. *Event Berjalan*: Dinonaktifkan (`disabled`) dengan label "Tersedia setelah event berakhir".
  3. *Event Selesai & Berhak*: Aktif (`enabled`) dengan label "Klaim XP" bergradien cyan-biru.
  4. *Sudah Diklaim*: Dinonaktifkan (`disabled`) dengan label "XP Sudah Diklaim".
- **Skema Perolehan Bonus XP**:
  - **Pemenang Grand Prize** (`winner`): **+500 XP**
  - **Pemegang Kunci Lainnya** (`keyHolder`): **+300 XP**
  - **Peserta Biasa** (`participant`): **+100 XP** (terbentuk dari percobaan memindai pos walau tanpa kunci)
  - **Non-Peserta** (`nonParticipant`): **0 XP**
- **Umpan Balik Dialog**: Menampilkan modal dialog dengan ikon bolt amber, judul "Bonus XP Berhasil Diklaim!", dan pesan spesifik nilai XP (misal: "Selamat! Kamu mendapatkan bonus +300 XP.").

### d. Titik Sambung `addXp` untuk Tahap 5
Ketika penjelajah mengetuk tombol "Klaim XP", `viewModel.claimEventXpBonus()` mengembalikan objek `EventBonusClaimResult(xpAwarded: int, isSuccess: true, ...)`.
- **Nama Method / Provider Titik Sambung**:
  Pada Tahap 5, nilai `result.xpAwarded` akan diteruskan ke provider profil pengguna / Home state:
  ```dart
  // Contoh titik sambung di Tahap 5:
  ref.read(userProfileProvider.notifier).addXp(result.xpAwarded);
  // Atau callback antar-layar:
  onXpClaimed?.call(result.xpAwarded);
  ```
  Titik ini akan memperbarui tampilan XP di `HomeHeaderWidget` (yang saat ini berstatus statis `4.200/5.000 XP`) dan widget misi harian di Home serta Hub Misi.

### e. Sistem Menu Demo Interaktif (`EventDemoScenario`)
Untuk memfasilitasi presentasi langsung tanpa memerlukan kompilasi ulang (*hot restart*) maupun modifikasi baris kode, modul Event dilengkapi sistem skenario demo terprogram:

- **Lokasi Menu**: Menyatu pada widget pill pemilih state di pojok kanan bawah layar Home (`main_navigation_scaffold.dart`).
- **Cara Membuka & Menggunakan**:
  1. Buka tab Home (ikon rumah).
  2. Ketuk pill melayang di kanan bawah untuk membuka menu dropdown.
  3. Bagian bawah dropdown memuat **"DEMO EVENT"** dengan 9 pilihan skenario dan 1 aksi reset.
  4. Ketuk salah satu skenario; seluruh tampilan modul Event (`EventView`, `EventLeaderboardView`, `EventPrizeView`) langsung memperbarui diri secara instan dan reaktif.
  5. Ketuk **"↺ Reset Event ke Awal"** untuk mengembalikan semua data ke skenario permulaan.

### f. Inventaris 9 Skenario Demo Event

| No | Skenario (`EventDemoScenario`) | Status Babak | Kondisi Kunci "Kamu" | Peringkat "Kamu" | Peran Peserta | Tombol "Klaim XP" | Puncak Klasemen |
|---|---|---|---|---|---|---|---|
| 1 | `awal` | Berjalan | 0 Kunci (semua pos tersedia) | #18 | `nonParticipant` | Dinonaktifkan ("Tersedia setelah event berakhir") | Nadira Putri (#1, Peluang Tertinggi) |
| 2 | `satuKunci` | Berjalan | 1 Kunci (Ijen diklaim) | #2 | `keyHolder` | Dinonaktifkan ("Tersedia setelah event berakhir") | Nadira Putri (#1, Peluang Tertinggi) |
| 3 | `duaKunci` | Berjalan | 2 Kunci (Ijen & Kumbolo diklaim) | #1 | `keyHolder` | Dinonaktifkan ("Tersedia setelah event berakhir") | Kamu (#1, Peluang Tertinggi) |
| 4 | `tigaKunci` | Berjalan | 3 Kunci (semua pos diklaim) | #1 (durasi 9 jam) | `winner` | Dinonaktifkan ("Tersedia setelah event berakhir") | Kamu (#1, Peluang Tertinggi) |
| 5 | `selesaiPeserta` | Selesai | 0 Kunci (mencoba scan tanpa kunci) | #18 | `participant` | Aktif (+100 XP) | Nadira Putri (#1, Tidak Ada Pemenang) |
| 6 | `selesaiPemegangKunci` | Selesai | 1 Kunci (Ijen diklaim) | #2 | `keyHolder` | Aktif (+300 XP) | Nadira Putri (#1, Tidak Ada Pemenang) |
| 7 | `selesaiPemenang` | Selesai | 3 Kunci (semua pos diklaim) | #1 (durasi 9 jam) | `winner` | Aktif (+500 XP) | Kamu (#1, Pemenang Grand Prize) |
| 8 | `selesaiTanpaPemenang` | Selesai | 0 Kunci (tidak ada peserta 3 kunci) | #18 | `nonParticipant` | Dinonaktifkan ("Hanya untuk peserta event") | Nadira Putri (#1, Tidak Ada Pemenang) |
| 9 | `selesaiXpSudahDiklaim` | Selesai | 3 Kunci | #1 | `winner` | Dinonaktifkan ("XP Sudah Diklaim") | Kamu (#1, Pemenang Grand Prize) |

### g. Pengendalian Visibilitas Menu Saat Presentasi & Mode Rilis
- **File Konfigurasi**: `lib/core/config/demo_config.dart`.
- **Perilaku di Mode Rilis**: Menggunakan pengecekan `kDebugMode`. Pada build rilis (`flutter run --release` atau `flutter build apk --release`), menu demo secara otomatis **100% tidak ada dan tidak dirender**.
- **Cara Menyembunyikan Saat Presentasi Bersih**:
  Jika presenter menginginkan tampilan layar yang bersih tanpa pill melayang saat mendemokan alur normal, cukup ubah satu konstanta di `demo_config.dart`:
  ```dart
  static const bool enableDemoMenu = false;
  ```
  Pill akan langsung hilang dari tampilan antarmuka. Ubah kembali ke `true` untuk memunculkannya kembali.

### h. Penolakan Klaim Saat Event Selesai & Tampilan Waktu di Klasemen
1. **Penolakan Klaim Saat Event Berakhir**:
   - Status validasi baru: `EventValidationStatus.eventEnded`.
   - Ketika status event adalah `EventStatus.completed`, pemanggilan `validateCode` maupun `simulateQrScan` langsung ditolak di awal sebelum pengecekan kode, sehingga kode yang valid sekalipun ditolak.
   - Percobaan memindai setelah event berakhir **TIDAK** menandai peran pengguna sebagai `participant` dan tidak mengubah state apa pun.
   - Tombol "SCAN CODE" pada Carousel dan tombol "SCAN" pada List otomatis dinonaktifkan (`disabled`) dengan label teks **"Event Berakhir"**.
   - Jika pemindai atau dialog kode manual dibuka sebelum event selesai lalu divalidasi setelah selesai, modal sheet menampilkan ikon `Icons.event_busy_rounded`, judul "Event Sudah Berakhir", serta tombol "Kembali ke Daftar Pos" yang menutup modal dan scanner kembali ke daftar pos.
   - Skenario demo `selesaiPeserta` tetap menghasilkan peran `participant` karena peran tersebut disiapkan langsung oleh skenario demo, bukan dari percobaan scan pasca-event.

2. **Tampilan Waktu Penyelesaian & Klaim di Klasemen**:
   - Format durasi distandarisasi menggunakan format ringkas `"${hours}j ${minutes}m"` (misal: `"9j 12m"`).
   - Format waktu klaim terakhir untuk 1–2 kunci menggunakan `"${day} ${month} ${hour}:${minute}"` (misal: `"10 Okt 06:15"`).
   - Penjelajah dengan 0 kunci tidak menampilkan waktu (tanpa subtitle waktu).
   - Ketentuan ini diterapkan seragam pada 3 tempat:
     - **Podium 3 Besar** (`EventLeaderboardPodiumWidget`): Teks durasi/waktu muncul di bawah jumlah kunci.
     - **Baris Klasemen** (`EventLeaderboardRowWidget`): Ditampilkan pada kolom kanan bersama progres kunci (misal: `3/3 · 9j 12m` atau `1/3 · 10 Okt 06:15`).
     - **Baris Melayang "Kamu"** (`EventLeaderboardView._buildStickyUserBar`): Ditampilkan di bawah jumlah kunci "Kamu".

### i. Tahap 5: Provider XP Bersama & Sinkronisasi Modul Event di Home dan Hub Misi

1. **Provider XP Bersama (Single Source of Truth)**:
   - File model domain: `lib/features/home/domain/models/user_progress.dart`.
   - File state management: `lib/features/home/presentation/view_models/user_progress_view_model.dart` (`userProgressProvider`).
   - Konstanta bernama sentral:
     - `initialUserLevel = 14`
     - `initialCurrentXp = 4200`
     - `initialNextLevelXp = 5000`
     - `initialWeeklyXp = 880`
     - `xpPerLevelIncrement = 1000`
     - `weeklyTierTargetXp = 1200`
     - `xpPerKey = 400`
   - Formula kenaikan level: `nextLevelXp = 5000 + (level - 14) * 1000`. Jika `currentXp` melampaui `nextLevelXp`, level naik bertahap dan sisa XP terbawa ke level baru.
   - Poin XP mingguan (`weeklyXp`) bertambah serentak dengan total XP.
   - Teks pencapaian target liga mingguan (>= 1.200 XP): `"Promosi ke Liga Emas tercapai! · reset 3 hari lagi"`. (Catatan: Liga di kartu tidak berpindah otomatis selama babak berjalan; ditandai sebagai keputusan desain terkonfirmasi).

2. **Jalur Mutasi XP Tunggal**:
   - Seluruh mutasi XP event berasal secara eksklusif dari `EventViewModel` memanggil `ref.read(userProgressProvider.notifier).addXp(...)`:
     - Pemindaian/validasi kunci sukses: menambahkan `+400 XP` (`xpPerKey`).
     - Klaim bonus event di `EventPrizeView`: menambahkan bonus sesuai peran (`+500 XP` winner, `+300 XP` keyHolder, `+100 XP` participant).
     - Percobaan klaim berulang pada pos yang sama atau bonus yang sudah diklaim menghasilkan 0 XP tambahan.

3. **Sinkronisasi Tampilan Home**:
   - **Header Home** (`HomeHeaderWidget`):
     - Badge avatar: dinamis mengikuti level (`Lvl ${userProgress.level}`).
     - Progress bar XP: dinamis dari rasio level (`userProgress.levelProgressRatio`).
     - Ringkasan XP: dinamis (`userProgress.formattedXpSummary`, misal `"4.200/5.000 XP"`).
   - **Banner Hero Event** (`HomeEventBannerWidget`):
     - Badge status: `"EVENT AKTIF"` (saat berjalan) atau `"EVENT SELESAI"` (saat berakhir).
     - Timer label dan nilai: `"SISA WAKTU: 13h 13j"` / `"STATUS: Berakhir"`.
     - Progres kunci: dinamis `N/3 kunci (N%)` dengan 3 segmen indikator.
     - Tombol aksi: `"Lanjutkan Event"` (aktif) atau `"Lihat Hasil"` (selesai) membuka `EventView`.
   - **Row Variasi Home Secondary V2** (`HomeSecondaryV2View`):
     - Subtitle event dinamis: `"${eventState.userKeysCount}/3 kunci · sisa ${eventState.remainingTimeFormatted}"` atau `"${eventState.userKeysCount}/3 kunci · Event berakhir"`.

4. **Sinkronisasi Tampilan Hub Misi** (`HubMisiView`):
   - **Kartu Liga Gabungan**:
     - Subtitle avatar: dinamis (`Level ${userProgress.level} Wanderer · ${userProgress.formattedXpSummary}`).
     - Progress bar liga: dinamis (`userProgress.tierProgressRatio`).
     - Teks status target liga: dinamis (`"${userProgress.formattedXpToNextTier} XP lagi ke Liga Emas · reset 3 hari lagi"` atau `"Promosi ke Liga Emas tercapai! · reset 3 hari lagi"`).
     - Chip XP mingguan: dinamis (`"${userProgress.formattedWeeklyXp} XP minggu ini"`).
   - **Kartu Hero Event Aktif**:
     - Badge status: `"EVENT AKTIF"` atau `"EVENT SELESAI"`.
     - Timer: dinamis dari `remainingTimeFormatted` (`"13h 13j"` atau `"Berakhir"`).
     - Subtitle: `Eksplorasi sunrise point eksotis · N/3 kunci (N%)` atau `Eksplorasi sunrise point eksotis · N/3 kunci · Event berakhir`.
     - Segmen progres: dinamis 3 segmen.
     - Chip peringkat: dinamis `Peringkat #${eventState.currentUserEntry.rank}`.
     - Tombol aksi: `"Lanjutkan Event"` atau `"Lihat Hasil"` terhubung langsung ke `openEventView(context)`.


