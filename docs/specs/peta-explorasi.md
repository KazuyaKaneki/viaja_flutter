# Spesifikasi & Analisis Teknis Modul: Peta Explorasi (Exploration Map)

Dokumen ini berisi spesifikasi arsitektur teknis, inventaris frame visual, pemetaan perilaku, sistem token warna, katalog komponen, formula jarak matematis, dan rencana pengujian komprehensif untuk modul **Peta Explorasi** di aplikasi Viaja.

---

## 1. Konteks Arsitektur & Ruang Lingkup

1. **Penggantian Tab Index 1**:
   - Peta Explorasi menggantikan layar `SearchMainView` pada tab bar navigasi bawah (index 1) di `MainNavigationScaffold`.
   - Entry point search bar di header Home (`HomeHeaderWidget`) **tetap membuka `SearchEntryView`** milik teman; hanya navigasi tab index 1 yang dialihkan ke `ExplorationMainView`.
2. **Prinsip Isolasi Modul & Perlindungan File Teman**:
   - File milik teman (`SearchRepository`, `SearchViewModel`, `DestinationDetailView`, `filter_search_modal.dart`, dll.) **tidak disentuh sama sekali**.
   - Model `Destination` milik teman **tidak disentuh**. Modul ini membuat model mandiri `ExplorationDestination` di `lib/features/exploration/domain/models/exploration_destination.dart`.
   - Seluruh logika bisnis, repository, view model, state filter, dan widget UI Peta Explorasi dibangun di dalam folder terisolasi: `lib/features/exploration/`.
   - Favorit dikelola melalui provider tersendiri di modul Eksplorasi (`explorationFavoritesProvider`), bukan meminjam `favorites` milik Search.
3. **Repository Baru (`ExplorationRepository`)**:
   - Isi `SearchRepository` teman sebenarnya adalah: **Ranu Kumbolo, Kawah Ijen, Candi Borobudur, Pantai Pink, Coban Rondo, Lawang Sewu** (destinasi nasional lintas wilayah).
   - Data eksplorasi dikelola melalui interface `ExplorationRepository` dan implementasi `MockExplorationRepository` yang menyediakan tepat **8 destinasi dummy di sekitar Magelang, Jawa Tengah**, semuanya berada dalam radius default 10 km.

---

## 2. Inventaris Frame Figma & Visual Breakdown (`docs/figma/peta-explorasi/`)

### G1a: `Explorasi page main..png` (Mode Peta — Sheet Ciut)
- **Header Biru Brand**: Judul "Eksplorasi", chip XP dinamis ("4,2k XP"), card Wilayah statis "Magelang, Jawa Tengah", input search di tempat, tombol filter berpenanda titik amber (`rewardAmber`), chip filter aktif "Wisata Budaya x".
- **Canvas Peta**: Peta interaktif CartoDB/OSM dengan kontrol kanan atas (My Location dan Layers) dan chip "GPS aktif · akurasi 5 m".
- **Marker Pin Peta**:
  - Lokasi Pengguna: Titik biru dengan lingkaran pendar halo (`gpsHaloBlue`).
  - Pin Candi/Budaya: Lingkaran outline amber (`rewardAmber`) dengan ikon candi.
  - Pin Alam: Lingkaran hijau (`successGreen`) dengan ikon gunung — *bukan tombol terrain*.
  - Pin Klaster: Lingkaran biru (`brandBlue`) bertuliskan `+3`.
  - Pin Misi: Lingkaran ungu (`mapPinMission`) dengan ikon bendera.
  - Pin Terpilih: Teardrop amber berbayang dengan lencana kunci/gembok (`Icons.vpn_key`) di kanan atas.
  - Popup Label Pin: Bubble tooltip putih mengambang: "Candi Borobudur ★4,9 · 350 m".
- **Bottom Sheet Ciut**: Judul "Destinasi di sekitar 8", tombol "Daftar", tabs Terdekat & Populer, dropdown "Urutkan: Jarak". Snap height ciut diestimasi **≈ 0.20** dari tinggi layar (mengambang tepat di atas floating navbar).
- **Navbar**: 5 tab icon-only melayang (ikon peta aktif).

### G1b: `Terdekat.png` (Mode Peta — Sheet Setengah Tab Terdekat)
- Sheet terbentang ke snap setengah diestimasi **≈ 0.45**.
- Sub-filter chips horizontal: "❤ Favorit", "✓ Sudah Dikunjungi", "✨ Hidden Gems".
- Daftar kartu sheet varian Terdekat:
  - Candi Borobudur (Kab. Magelang, ★ 4,9 (1,2k), +350 XP, teks jarak biru tebal `350 m` di atas dan dot hijau + `Buka` di bawah).
  - Candi Pawon (Kab. Magelang, ★ 4,5 (340), +200 XP, teks jarak biru tebal `1,6 km` di atas dan dot hijau + `Buka` di bawah).
- Kartu memuat thumbnail rounded kecil (berfilter grayscale jika destinasi tutup), nama destinasi, chip rating, chip XP, dan di kolom kanan memuat teks jarak tebal di atas serta dot dan indikator status "Buka" (hijau) / "Tutup" (abu) di bawah.

### G1c: `Populer.png` (Mode Peta — Sheet Setengah Tab Populer)
- Sheet snap setengah diestimasi **≈ 0.45** dengan tab aktif "Populer".
- Peta menampilkan pin trending dengan foto bulat dan badge angka ranking (1 merah, 2 amber, 3 ungu).
- Daftar kartu sheet varian Populer:
  - #1 Trending: Candi Borobudur (Kab. Magelang, ★ 4,9 (1,2k), ⚡ +350 XP).
  - #2 Trending: Punthuk Setumbu (Kab. Magelang, ★ 4,8 (850), ⚡ +250 XP).
  - #3 Trending: Candi Pawon (Kab. Magelang, ★ 4,5 (340), ⚡ +200 XP).
- Kartu memuat thumbnail rounded kecil (berfilter grayscale jika destinasi tutup), nama destinasi, chip rating, chip XP, dan di kolom kanan memuat tombol hati favorit di atas, teks jarak tebal di tengah, serta dot dan indikator status "Buka" (hijau) / "Tutup" (abu) di bawah.

### G2a: `Destinasi Terdekat.png` (Mode Daftar — Tab Terdekat)
- Layar penuh menggantikan canvas peta saat tombol "Daftar" ditekan.
- Header tetap sama (judul "Eksplorasi", chip "4,2k XP", input search, tombol filter).
- Sub-header: Judul "Destinasi di sekitar 8" + tombol "Peta" (kembali ke peta) + toggle Terdekat/Populer + dropdown "Urutkan: Jarak".
- Baris sub-filter chips horizontal: "❤ Favorit", "✓ Sudah Dikunjungi", "✨ Hidden Gems" (penyimpangan/penyesuaian sengaja atas permintaan user agar sinkron dengan sheet peta).
- Kartu daftar vertikal besar:
  - Foto lanskap penuh (berfilter grayscale jika destinasi tutup) dengan chip rating ("★ 4,9 (1,2k)"), tombol favorit hati putih di kanan atas, dan overlay gelap jarak di pojok kiri bawah foto ("350 m dari lokasimu").
  - Judul destinasi, badge status Buka (`AppColors.successGreenPastel`), alamat "Kab. Magelang, Jawa Tengah".
  - Chips kategori: "Wisata Budaya", "Cagar Budaya", chip XP ("+350 XP").
  - Tombol aksi: **"Lihat Detail →"** (solid brandBlue) — *satu-satunya pintu pembuka G5 dari mode daftar*. Tap badan kartu tidak membuka apa pun.
- Tombol floating di bawah: Pil biru **"Lihat di Peta"** di atas navbar.

### G2b: `Destinasi Populer.png` (Mode Daftar — Tab Populer)
- Sama dengan G2a, tetapi menampilkan kartu berurutan trending dengan badge ranking gradient solid:
  - #1 Trending: Candi Borobudur.
  - #2 Trending: Punthuk Setumbu.
  - #3 Trending: Candi Pawon.

### G2c: `Filter Destinasi.png` (Modal Filter Destinasi)
- Drag handle atas, header modal "Filter Destinasi", badge biru `"N Aktif"`, tombol tutup bulat `✕`.
- **Kategori** (label "Pilih multi"): Chips multi-pilih:
  - `Semua` (dot abu-abu)
  - `Gunung & Alam` (dot hijau, tanda centang ✓)
  - `Wisata Budaya` (dot amber, tanda centang ✓)
  - `Kuliner` (dot oranye)
  - `Bahari` (dot cyan)
- **Radius Jarak**: Target icon, badge biru `"10 km"`, slider 1 km – 20 km (default 10 km, subtitle "Rekomendasi jalan santai").
- **Buka Sekarang**: Card container dengan icon jam, deskripsi "Hanya tampilkan tempat yang sedang beroperasi", switch toggle ON/OFF.
- **Rating Minimum**: Icon bintang, subtitle "Berdasarkan ulasan traveler", selector horizontal: `Semua`, `3+ ★`, `4+ ★` (aktif), `4.5+ ★`.
- **Kartu Misi Harian Tersedia!**: Banner info oranye-amber statis: icon medali, judul "Misi Harian Tersedia!", teks "Kunjungi 1 destinasi alam sekitar untuk klaim +50 XP."
- **Tombol Bawah**: Tombol `↺ Reset` (kiri, text button) dan `Terapkan Filter (N Hasil)` (kanan, solid brandBlue).

### G3a: `Lokasi Dinonaktifkan.png` (State GPS Mati)
- Muncul saat `HomeState.isGpsEnabled == false`.
- Header memuat chip "GPS mati • Menggunakan area default" (ikon GPS dicoret) dan chip "Radius: 10 km".
- **Modal Melayang di Tengah Peta** (bukan di sheet):
  - Lingkaran merah dengan pin lokasi dicoret + badge petir oranye.
  - Judul: "Lokasi Dinonaktifkan".
  - Body: "Aktifkan sensor GPS untuk membuka rute rahasia, klaim +150 XP waypoint terdekat, dan radar jelajah secara otomatis." *(catatan: teks +150 XP adalah teks statis)*.
  - Tombol utama: "Aktifkan Lokasi Sekarang" (solid brandBlue).
  - Tombol sekunder: "Atur manual di Pengaturan" (flat grey button).
- Pil melayang di bawah modal: `"↗ Lihat Rekomendasi di Borobudur >"`.
- Bottom sheet ciut bawah: Pil putih `"8 destinasi tersimpan di Magelang"` dengan ikon kompas dan panah ke atas.

### G3b: `Tidak ada destinasi.png` (State Filter Kosong)
- Muncul saat kombinasi filter menghasilkan 0 destinasi (misal filter Bahari atau Kuliner).
- Header memuat chip "GPS aktif · akurasi 5 m" dan chip "Radius: 10 km".
- **Modal Melayang di Tengah Peta** (bukan di sheet):
  - Kotak biru rounded dengan ikon bola dunia & kaca pembesar + badge kaca pembesar silang.
  - Judul: "Tidak ada destinasi untuk filter ini".
  - Body: "Coba ubah filter kategori, perluas radius pencarian, atau reset filter untuk menjelajahi keajaiban budaya di sekitarmu."
  - Tombol utama: "↺ Reset Semua Filter" (solid brandBlue).
  - Tombol sekunder: "◎ Perluas Radius (+15 km)" (light blue button; menggeser radius ke 20 km; disembunyikan jika radius sudah 20 km).
  - Teks pembantu: Bintang amber + "Dapatkan +150 XP saat temukan spot baru!" (teks statis).
- Pil melayang di bawah modal: `"↗ Lihat Rekomendasi di Borobudur >"`.

### G4: `Section - Compact bottom sheet...png` (Sheet Pratinjau Pin Terpilih — Snap ~0.35)
- Muncul saat pin di peta di-tap. Menutupi floating navbar.
- Drag handle abu-abu di atas.
- Baris atas:
  - Thumbnail foto rounded 72px (Candi Borobudur).
  - Kolom teks: Judul "Candi Borobudur" + **centang verified biru** (`isVerified == true`).
  - Subtitle: "Magelang, Jawa Tengah".
  - Baris chip: Chip rating "★ 4,9 (1,2k)" dan chip jarak "350 m".
- Baris status: Dot hijau + teks "Buka · Tutup 17:00", pil abu-abu "Jalan kaki ±5 mnt".
- **Kartu "MISI TERSEDIA"** (latar biru solid `brandBlue` rounded):
  - Baris atas kartu: Pil transparan berikon bendera "MISI TERSEDIA" dan badge amber "+1.200 XP".
  - Judul misi: "Tantangan Borobudur" (teks putih tebal).
  - Subtitle misi: "5 waypoint · ±1j 20m · Tingkat Sedang" (teks putih).
  - Pil kunci: Pil biru muda dengan ikon gembok "🔒 Terbuka setelah check-in di lokasi".
- Baris tombol aksi:
  - Tombol kiri: "↗ Rute" (solid brandBlue, teks putih).
  - Tombol kanan: "🔒 Mulai Misi" (disabled grey button).
- Teks info pembantu: Icon info + "Misi terbuka saat kamu tiba di lokasi (350 m lagi)".
- Link bawah: Teks biru "Lihat detail selengkapnya ^".

### G5: `Tentang Destinasi.png` (Sheet Detail Diperluas — Snap ~0.85)
- Sheet membentang tinggi menutupi peta dan navbar. Header dan peta di belakang sheet terlihat memudar secara natural **tanpa scrim gelap pekat**.
- Drag handle abu-abu di atas.
- **Hero Photo**:
  - Chip rating "★ 4,9 (1,2k)" dan chip kategori "Cagar Budaya" di kiri atas.
  - Tombol bulat gelap share dan tombol bookmark/hati di kanan atas (**tanpa tombol kembali**).
  - Badge "24 Foto" di kiri bawah foto.
- **Info Utama Destinasi**:
  - Judul "Candi Borobudur" + centang verified biru.
  - Lokasi "Magelang, Jawa Tengah".
  - Status "● Buka · Tutup 17:00".
  - Kanan: Teks jarak besar tebal **"350 m"** dengan label "JARAK" kecil di bawahnya.
- **3 Kartu Metrik**:
  - Jalan Kaki: Ikon orang jalan kaki, "5 mnt", "Jalan Kaki".
  - Jam Buka: Ikon jam, "06:30–17:00", "Jam Buka".
  - Tiket Masuk: Ikon tiket, "Rp 50.000", "Tiket Masuk".
- **Kartu "Rute ke Gerbang Utama"**:
  - Ilustrasi rute peta, teks "Rute ke Gerbang Utama", subtitle "350 m · ±5 mnt jalan kaki", tombol outline "Lihat Rute >".
- **Kartu "MISI TERSEDIA"**:
  - Identik dengan G4: Flag "MISI TERSEDIA", badge "+1.200 XP", "Tantangan Borobudur", "5 waypoint · ±1j 20m · Tingkat Sedang", pil "🔒 Terbuka setelah check-in di lokasi".
- **Kartu "Info Keselamatan & Aturan"**:
  - Icon perisai oranye, 3 poin: "Gunakan alas kaki yang disediakan", "Dilarang menyentuh relief", "Jaga jarak di tangga curam".
- **Kartu Cuaca**:
  - Icon awan, "26°C · Cerah Berawan", "Waktu terbaik: 06:30 – 09:00 WIB", pil amber "Indeks UV Rendah (2)".
- **Kartu "Tentang Destinasi"**:
  - Paragraf deskripsi sejarah Dinasti Syailendra, tombol "Baca Selengkapnya v" (expand in-place), row hashtag chips: `#Sejarah`, `#Budaya`, `#FotoSpot`.
- **Banner Info GPS**:
  - Banner biru muda dengan icon info: "Aktifkan GPS presisi tinggi untuk check-in dan verifikasi misi saat tiba di lokasi."
- **Sticky Action Bar Bawah**:
  - Tombol "✈ Rute" (solid brandBlue) dan tombol "🔒 Mulai Misi" (disabled grey) + teks bantu "Misi terbuka saat kamu tiba di lokasi".

---

## 3. Peta Alur Pengguna (User Flow)

```mermaid
flowchart TD
    Nav[Tab 2 Navbar: Ikon Peta] --> G1[G1a: Mode Peta - Sheet Ciut ~0.20]
    
    subgraph Mode Peta
        G1 -->|Drag Sheet Up| G1b[G1b: Sheet Setengah - Terdekat ~0.45]
        G1b -->|Tab Populer| G1c[G1c: Sheet Setengah - Populer ~0.45]
        G1c -->|Tab Terdekat| G1b
        G1b -->|Drag Down| G1
        G1c -->|Drag Down| G1
        G1 -->|Tap Pin di Peta| G4[G4: Sheet Pratinjau Pin - Snap ~0.35]
        G1b -->|Tap Kartu di Sheet| G4
        G1c -->|Tap Kartu di Sheet| G4
    end

    subgraph Sheet Detail Terintegrasi
        G4 -->|Drag Up / Tap Lihat detail selengkapnya| G5[G5: Sheet Detail Diperluas - Snap ~0.85]
        G5 -->|Drag Down| G4
        G4 -->|Drag Down ke bawah / Tap area luar| G1
        G5 -->|Drag Down Penuh / Tutup| G1
    end

    subgraph Mode Daftar
        G1 -->|Tap Tombol Daftar| G2a[G2a: Mode Daftar - Terdekat]
        G1b -->|Tap Tombol Daftar| G2a
        G2a -->|Tab Populer| G2b[G2b: Mode Daftar - Populer]
        G2b -->|Tab Terdekat| G2a
        G2a -->|Tap Tombol Lihat Detail| G5
        G2b -->|Tap Tombol Lihat Detail| G5
        G2a -->|Tap Pil Floating Lihat di Peta / Tombol Peta| G1
        G2b -->|Tap Pil Floating Lihat di Peta / Tombol Peta| G1
        G5 -.->|Kembali ke Daftar ASUMSI| G2a
    end

    subgraph Modal Filter
        G1 & G2a -->|Tap Tombol Filter Header| G2c[G2c: Modal Filter Destinasi]
        G2c -->|Tap Terapkan Filter| G1
        G2c -->|Tap Terapkan Filter di Mode Daftar| G2a
        G2c -->|Tap Tutup X| G1
    end

    subgraph State Khusus
        G1 -->|GPS Mati / missingPermission| G3a[G3a: State GPS Mati]
        G3a -->|Tap Aktifkan Lokasi Sekarang| G1
        G3a -->|Tap Lihat Rekomendasi di Borobudur| G4
        G1 & G2a -->|Hasil Filter Kosong| G3b[G3b: State Filter Kosong]
        G3b -->|Tap Reset Semua Filter| G1
        G3b -->|Tap Perluas Radius| G1
        G3b -->|Tap Lihat Rekomendasi di Borobudur| G4
    end
```

---

## 4. Formula Jarak Haversine & 8 Destinasi Magelang

### A. Titik Simulasi Pengguna
- **Koordinat Pengguna Dummy**: `lat: -7.609500, lon: 110.206500` (Jl. Medang Kamulan, tenggara Borobudur). Koordinat dummy ini sengaja disetel agar perhitungan Haversine presisi mencocoki jarak target visual Figma.
- Formula Haversine:
  $$d = 2R \arcsin\left(\sqrt{\sin^2\left(\frac{\Delta\phi}{2}\right) + \cos(\phi_1)\cos(\phi_2)\sin^2\left(\frac{\Delta\lambda}{2}\right)}\right)$$
  dengan $R = 6.371.000\text{ m}$.
- **Aturan Pembulatan Format Jarak**:
  - Jarak $< 1.000\text{ m}$: Dibulatkan ke kelipatan 10 m terdekat: `(meters / 10).round() * 10` $\rightarrow$ `"350 m"` untuk 353 m.
  - Jarak $\ge 1.000\text{ m}$: Satu desimal dengan pemisah koma: `(meters / 1000).toStringAsFixed(1).replaceAll('.', ',') + ' km'` $\rightarrow$ `"1,6 km"`, `"3,5 km"`, `"3,8 km"`.

### B. Tabel 8 Destinasi & Verifikasi Jarak Haversine
Semua 8 destinasi berada di bawah radius default 10 km dari pengguna (`lat: -7.609500, lon: 110.206500`):

| No | Nama Destinasi | Kategori Enum | Koordinat (`lat`, `lon`) | Jarak Hitung | Format String | Status / Trending |
|---|---|---|---|---|---|---|
| 1 | **Candi Borobudur** | `wisataBudaya` | `-7.607874, 110.203751` | **353 m** (0,353 km) | `350 m` | #1 Trending (4,9 · 1,2k · +350 XP) · Misi |
| 2 | **Candi Pawon** | `wisataBudaya` | `-7.603400, 110.219600` | **1.595 m** (1,60 km) | `1,6 km` | #3 Trending (4,5 · 340 · +200 XP) |
| 3 | **Svargabumi Borobudur** | `gunungAlam` | `-7.591000, 110.202500` | **2.104 m** (2,10 km) | `2,1 km` | 4,5 (520 ulasan) · +150 XP |
| 4 | **Bukit Dagi** | `gunungAlam` | `-7.588000, 110.199800` | **2.502 m** (2,50 km) | `2,5 km` | 4,7 (280 ulasan) · +200 XP · Hidden Gem |
| 5 | **Desa Wisata Candirejo** | `wisataBudaya` | `-7.618000, 110.233300` | **3.101 m** (3,10 km) | `3,1 km` | 4,6 (410 ulasan) · +200 XP |
| 6 | **Candi Mendut** | `wisataBudaya` | `-7.604500, 110.237800` | **3.494 m** (3,49 km) | `3,5 km` | 4,6 (310 ulasan) · +200 XP |
| 7 | **Punthuk Setumbu** | `gunungAlam` | `-7.606200, 110.172200` | **3.798 m** (3,80 km) | `3,8 km` | #2 Trending (4,8 · 850 · +250 XP) · Hidden Gem |
| 8 | **Bukit Rhema (Gereja Ayam)** | `wisataBudaya` | `-7.606000, 110.165800` | **4.503 m** (4,50 km) | `4,5 km` | 4,7 (640 ulasan) · +250 XP |

*Hasil Urutan Terdekat*: Dua posisi teratas terdekat dipastikan strictly **Candi Borobudur** (350 m) kemudian **Candi Pawon** (1,6 km), persis sesuai dengan dua kartu Terdekat pada frame G1b.

*Catatan Demo Kategori*: Kategori `kuliner` dan `bahari` sengaja dibuat 0 data agar demo G3b dapat diuji secara instan.

---

## 5. Token Warna & Sistem Desain

### A. Token yang Terkonfirmasi ADA di `AppColors`
- `brandBlue` (`#0286C9`): Latar header, tombol rute, tab aktif, pin klaster, tombol terapkan filter.
- `brandBluePastel` (`#E0F2FE`): Chip kategori aktif, chip jarak terdekat.
- `rewardAmber` (`#F59E0B`): Bintang rating, outline pin candi, titik penanda filter aktif.
- `rewardAmberDark` (`#D97706`): Teks chip XP amber.
- `rewardAmberPastel` (`#FEF3C7`): Latar chip XP reward.
- `successGreen` (`#10B981`): Pin alam, status GPS aktif.
- `successGreenPastel` (`#DCFCE7`): Latar chip status "Buka".
- `successGreenDark` (`#059669`): Teks status "Buka".
- `statMintText` (`#065F46`): Teks chip durasi & waypoint.
- `slateTextDark` (`#0F172A`): Teks judul hitam slate.
- `transparent` (`Colors.transparent`): Latar belakang overlay modal transparan.
- `cardWhite` (`#FFFFFF`), `slateBorder` (`#E2E8F0`), `slateDivider` (`#F1F5F9`), `slateTextMuted` (`#64748B`), `pageBackground` (`#F4F7FB`).

### B. Daftar 7 Token Baru yang Ditambahkan ke `AppColors` di Tahap A
1. **Badge Trending Gradient Solid**:
   - `trendingFirstStart` (`#EF4444`) & `trendingFirstEnd` (`#E11D48`) untuk #1.
   - `trendingSecondStart` (`#F59E0B`) & `trendingSecondEnd` (`#E6AA42`) untuk #2.
   - `trendingThirdStart` (`#453DCD`) & `trendingThirdEnd` (`#2C277F`) untuk #3.
2. **Pin Bendera Misi**:
   - `mapPinMission` (`#8B5CF6`, estimasi visual dari Figma G1a/G4).
3. **Pendar Halo Lokasi Pengguna**:
   - **TIDAK membuat token baru `gpsHaloBlue`**. Cukup gunakan `AppColors.brandBlue.withValues(alpha: 0.15)` sesuai aturan semantik `colors.md`.

---

## 6. Penyimpangan Sengaja dari Figma & Elemen [TIDAK ADA DI FIGMA]

### A. Penyimpangan Sengaja dari Figma
1. **Kondisi Awal Tanpa Filter Aktif**: Saat modul pertama kali dibuka, semua 8 destinasi ditampilkan tanpa filter kategori aktif (bukan filter "Wisata Budaya" seperti di G1a/G3). Header tidak memuat chip filter aktif, dan tombol filter tidak memiliki titik amber. Chip filter "Wisata Budaya x" dan titik amber hanya muncul setelah filter diterapkan secara eksplisit dari modal filter.
2. **Chip "Spot Pagi" Dihapus**: Seluruh destinasi hanya menampilkan status Buka atau Tutup secara konsisten.
3. **Chip "Ada Event" & "Sunrise Spot" Dihapus**: Dihapus demi keseragaman chip berbasis kategori tunggal.
4. **Chip "ID" di Header G2 Dihapus**: Pill kecil "ID" di samping judul "Eksplorasi" di G2 dihapus.
5. **Urutan Kartu Terdekat di G2a**: Mockup G2a menampilkan Setumbu (3,8 km) sebelum Pawon (1,6 km). Sistem kode mengurutkan murni berdasarkan jarak fisik: Borobudur (350 m) → Pawon (1,6 km) → Svargabumi (2,1 km) → Bukit Dagi (2,5 km) → Candirejo (3,1 km) → Mendut (3,5 km) → Setumbu (3,8 km) → Rhema (4,5 km).
6. **Klem Tombol "Perluas Radius"**: Teks tombol Figma bertuliskan `"+15 km"`. Karena batas slider maksimum adalah 20 km (default 10 km), tombol menggeser radius ke 20 km (selisih +10 km). Tombol disembunyikan jika radius sudah 20 km.
7. **Badge Trending Gradient Solid (`#1`–`#3` Saja)**: Menggunakan gradient pekat (bukan chip pastel) dengan `#3` memakai indigo-ungu sebagai token peringkat khusus. Sesuai keputusan Tahap A dan Figma G1c, badge ranking hanya ditampilkan untuk peringkat `#1` sampai `#3` (`#1 Trending`, `#2 Trending`, `#3 Trending`); kartu peringkat `#4` ke atas di tab `Populer` tampil **tanpa badge ranking**.
8. **Pin Bendera Misi Ungu**: Menggunakan token khusus `mapPinMission` sebagai pengecualian warna ungu.
9. **Status Buka di Kartu Mode Daftar G2 vs Sheet Detail G4/G5**: Pada sheet detail G4/G5, status buka ditampilkan sesuai PNG berupa titik hijau (`AppColors.successGreen`) + teks `"Buka"` (`AppColors.successGreenDark`) + `" · Tutup 17:00"` (`AppColors.slateTextMuted`) **tanpa chip** (dan saat tutup: titik abu + `"Tutup · Buka 06:30"` [TIDAK ADA DI FIGMA]). Penyimpangan pemakaian chip hijau pastel (`successGreenPastel`) hanya berlaku untuk kartu mode Daftar G2 (Tahap C).
10. **Ikon Hati Menggantikan Bookmark**: Seluruh tombol bookmark (di G1c, G2, dan G5) menggunakan ikon hati (`Icons.favorite_rounded` / `Icons.favorite_border_rounded`).
11. **Ikon Navbar Tanpa Label Teks**: Mengikuti keputusan icon-only 5 tab.
12. **Injeksi Clock Deterministik**: Jam sistem diinjeksi via `currentTimeProvider` (default 10:00 WIB) [TIDAK ADA DI FIGMA].
13. **Gaya Tile Peta OpenStreetMap Standar & Kontras Elemen**: Peta menggunakan tile publik OpenStreetMap (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`, tanpa `{s}`, tanpa API key, `maxZoom: 18`, `userAgentPackageName: 'com.example.viaja_app'`). **Koreksi Deskripsi Mockup**: Pada mockup Figma, peta menggunakan peta bergaya Google Maps berlabel jalan & POI (bukan "vektor abu minimalis"). Namun di implementasi aplikasi, kita menggunakan OpenStreetMap Carto yang memiliki perbedaan visual kartografi (warna jalan, vegetasi hijau, dan label jalan/POI OSM). Seluruh elemen overlay di atas peta dirancang dengan permukaan kontras tinggi terhadap tile OSM:
    - **Pin Kategori & Pin Trending**: Memiliki latar putih solid (`AppColors.cardWhite`), border tegas 2–3px (`rewardAmber`, `successGreen`, atau warna ranking), serta `BoxShadow` (`AppColors.shadowMedium` / `AppColors.shadowLight`).
    - **Pin Waypoint Misi**: Lingkaran ungu pekat (`AppColors.mapPinMission`) dengan border putih 2px dan `BoxShadow`.
    - **Popup Pin (`ExplorationPinPopup`)**: Bubble putih solid (`AppColors.cardWhite`) dengan `AppColors.shadowMedium` dan teks gelap (`AppColors.slateTextDark`).
    - **Chip GPS (`ExplorationGpsStatusChip`) & Kontrol Peta (`ExplorationMapControls`)**: Kontainer putih solid (`AppColors.cardWhite`) dengan `AppColors.shadowLight`.
    - **Atribusi OSM**: Pil semi-transparan putih (`AppColors.cardWhite.withValues(alpha: 0.85)`) dengan teks `AppColors.slateTextMuted` (9px, `FontWeight.w500`).
14. **Dropdown Urutkan & Sub-filter Antar Tab**: Dropdown `Urutkan` tampil di tab `Terdekat` pada semua posisi snap (dan disembunyikan di tab `Populer` karena `Populer` memiliki urutan ranking tetap), sedangkan baris chip sub-filter (`Favorit`, `Sudah Dikunjungi`, `Hidden Gems`) ditampilkan di kedua tab (`Terdekat` maupun `Populer`).
15. **Penyeragaman Ukuran Kartu Sheet Terdekat & Populer (`80x80`)**: Di Figma, thumbnail kartu Terdekat (G1b) berukuran `72x72` (radius `12`) dan kartu Populer (G1c) berukuran `90x90` (radius `14`). Di kode, kedua kartu (`ExplorationSheetCardNear` dan `ExplorationSheetCardPopular`) diseragamkan menggunakan konstanta bernama `ExplorationSheetCardDimensions` (`thumbnailSize = 80.0`, `thumbnailRadius = 12.0`, `placeholderIconSize = 26.0`, `cardRadius = 16.0`, `cardPadding = 10.0`, `cardBottomMargin = 10.0`, `contentGap = 12.0`, `titleFontSize = 14.0`, `subtitleFontSize = 11.0`, `chipFontSize = 10.0`, `titleSubtitleGap = 2.0`, `subtitleChipsGap = 6.0`, `chipGap = 6.0`, `chipHorizontalPadding = 6.0`, `chipVerticalPadding = 2.0`). Kartu `Populer` tetap menampilkan badge ranking (`#1` sampai `#3` saja) dan ikon hati, sedangkan kartu `Terdekat` tetap menampilkan teks jarak biru di kanan. Placeholder foto pada kedua kartu memakai ukuran `80x80` yang sama.
16. **Posisi `ExplorationDetailSheet` di Bawah `ExplorationHeaderWidget` & Handle Drag Terbuka**: Pada PNG G5, header memiliki urutan elemen yang berbeda dari G1 dan tinggi frame sekitar 1600 px sehingga rasio 0,86–0,88 tidak valid. Di kode, `ExplorationDetailSheet` diletakkan **di bawah** `ExplorationHeaderWidget` pada `Stack` (urutan lapisan yang sama dengan `ExplorationBottomSheet`), dan saat diperluas berhenti tepat di bawah tinggi header terukur (`_cachedHeaderHeight`), sehingga drag handle tetap terlihat jelas dan menerima gesture sentuh.
17. **Stabilitas Zoom & Titik Tengah Kamera Antar-Tab**: Beralih antara tab `Terdekat` dan `Populer` mempertahankan tingkat zoom (`zoom`) dan titik tengah peta (`center`) secara identik tanpa `fitCamera` otomatis, menjaga kenyamanan eksplorasi pengguna.
18. **Interaksi Multi-Tahap Marker Pin**:
    - **Single Tap (1x)**: Menampilkan bubble label tooltip (`ExplorationPinPopup`) tanpa membuka sheet detail.
    - **Double Tap (2x) / Tap Popup**: Membuka `ExplorationDetailSheet` pada snap kompak.
    - **Tap Pin saat Sheet Terbuka**: Mengganti destinasi in-place dan menjaga sheet detail tetap terbuka.
    - **Tap Area Peta Kosong**: Menutup sheet detail dan popup pin.
    - **Tap Marker**: Tidak memicu `MapOptions.onTap` sehingga sheet tidak tertutup secara tidak sengaja.
19. **Aspek Rasio Foto Kartu Mode Daftar G2**: Foto kartu mode daftar menggunakan `AspectRatio(aspectRatio: 2.2)` [ESTIMASI] (menggantikan tinggi absolut statis 180 dp/150 dp) agar proporsional dan responsif di berbagai lebar layar.
20. **Sub-filter Kosong**: Jika filter sub-chip (seperti `Favorit`) menghasilkan 0 hasil, ditampilkan teks satu baris (`"Belum ada destinasi favorit"` atau `"Tidak ada destinasi untuk filter ini"`) tanpa modal card G3b. Jika GPS mati dan filter kosong terjadi bersamaan, state G3a (GPS mati) tetap menjadi prioritas utama.
21. **Penghapusan Baris Pil Moda Transportasi pada Layar Navigasi Rute (`ExplorationNavigationView`)**: Baris pil moda transportasi (`Jalan Kaki`, `Motor`, `Mobil`) dihapus sesuai keputusan user. Kartu header putih melayang hanya memuat tombol kembali `<`, judul `"Menuju ${destination.name}"`, dan subjudul alamat. Estimasi durasi waktu tempuh secara konsisten menggunakan waktu jalan kaki destinasi (`destination.walkingMinutes`).
22. **Draggable Scrollable Sheet pada Layar Navigasi Rute**: Sheet instruksi rute (`!_hasArrivedInRoute`) menggunakan `DraggableScrollableSheet` yang dapat diciutkan secara mulus ke snap minimal (`_collapsedSnap`, 100 dp) hanya menampilkan drag handle dan ringkasan waktu & jarak tempuh, atau ditarik naik ke snap normal (`_expandedSnap`, 390 dp) untuk melihat instruksi belokan lengkap.
23. **Alur Kedatangan Rute Mandiri untuk Destinasi Tanpa Misi**: Destinasi tanpa misi (seperti Svargabumi Borobudur dan Candi Pawon) memiliki alur kedatangan rute mandiri (`_hasArrivedInRoute`) yang tidak mengaktifkan `HomeVariation.secondaryV2` (tidak mengubah simulasi check-in Borobudur). Saat user mengetuk kapsul jarak rute, kanvas peta menampilkan kapsul `'✓ 40 m'` dan memunculkan sheet `'Kamu sudah tiba!'` khusus tanpa misi dengan tombol `'Selesai Navigasi'` dan `'Tetap di Rute'`. Menekan `'Selesai Navigasi'` mengembalikan pengguna ke sheet detail destinasi standar tanpa check-in.

### B. Elemen & Interaksi [TIDAK ADA DI FIGMA] & [ASUMSI]
1. Tap wilayah "Magelang, Jawa Tengah", tombol "Daftar", tombol "Filter", dan tombol "Layers" pada Tahap B1–B2a (serta tautan `"Lihat detail selengkapnya ^"` pada B2a) = SnackBar info: `"Tersedia di tahap berikutnya"` [TIDAK ADA DI FIGMA].
2. Tap badge "24 Foto" = SnackBar info: `"Galeri 24 foto Candi Borobudur segera hadir."` [TIDAK ADA DI FIGMA].
3. Tap tombol Share, Rute (`"Panduan navigasi rute sedang disiapkan."` di G4/G5), Lihat Rute (di G5) = SnackBar placeholder [TIDAK ADA DI FIGMA].
4. Tombol "Baca Selengkapnya v" pada Tentang Destinasi = Mengembang di tempat (*expand in-place*) [TIDAK ADA DI FIGMA].
5. Mode Daftar saat hasil filter kosong = Memakai ulang kartu G3b di dalam daftar [TIDAK ADA DI FIGMA].
6. Mode Daftar saat GPS mati = Memakai ulang kartu G3a di dalam daftar [TIDAK ADA DI FIGMA].
7. Tombol "Mulai Misi" hanya aktif ketika `isAtLocationProvider == true` (`HomeVariation.secondaryV2`). Saat terkunci (`!isAtLocation`), kartu misi menampilkan bar kunci `"🔒 Terbuka setelah check-in di lokasi"`, tombol `Mulai Misi` berwarna abu dengan ikon gembok, dan di bawah tombol tampil teks bantu dinamis `"Misi terbuka saat kamu tiba di lokasi (X lagi)"`. Saat di lokasi (`isAtLocation == true`), bar kunci di dalam kartu misi dan teks bantu di bawah tombol disembunyikan, chip `"MISI TERSEDIA"` tetap tampil, dan tap tombol `Mulai Misi` memunculkan SnackBar `"Misi dimulai (simulasi)"` tanpa membuka dialog dan tanpa mengkredit XP [TIDAK ADA DI FIGMA]. Untuk destinasi tanpa misi (`destination.mission == null`), kartu misi, tombol `Mulai Misi`, dan teks bantu disembunyikan, sedangkan tombol `Rute` melebar penuh [TIDAK ADA DI FIGMA].
8. **Snap Penuh Bottom Sheet (`maxChildSize` Dinamis) & Stabilitas `snapSizes`**: Selain snap ciut (`0.20`) dan setengah (`0.45`), bottom sheet mendukung snap ke-3 (penuh) hingga tepat di bawah bagian bawah header biru (`maxChildSize = (screenHeight - headerHeight) / screenHeight`), sehingga header tetap terlihat dan sheet menutupi kontrol mengambang di peta [TIDAK ADA DI FIGMA]. Tinggi header diukur melalui `GlobalKey` dan hanya meng-update state jika berubah `> 0.5 px`. Di dalam `ExplorationBottomSheet` (`ConsumerStatefulWidget`), referensi list `_snapSizes = List<double>.unmodifiable([0.20, 0.45, _effectiveMaxSize])` disimpan pada state dan hanya dibuat ulang jika `(nextMaxSize - _effectiveMaxSize).abs() > 0.0005`, sehingga `DraggableScrollableSheet` tidak pernah memicu `_replaceExtent` / `goBallistic(0)` yang membatalkan gesture drag multi-frame.
9. **Atribusi OpenStreetMap Mengikuti Sheet Aktif Tanpa Rebuild `ExplorationMainView` & Urutan Lapisan (`z-order`)**: Pil `"© OpenStreetMap contributors"` (`ExplorationOsmAttribution`) ditempatkan di `ExplorationMainView` di dalam `Positioned(bottom: 0, right: 8)` (tanpa `Positioned.fill`), dibungkus `IgnorePointer`, dan digerakkan hanya menggunakan `AnimatedBuilder(animation: activeSheetController)` (mengikuti `_sheetController` saat sheet daftar aktif atau controller detail saat `ExplorationDetailSheet` aktif) tanpa pernah memanggil `setState` di `ExplorationMainView`. Urutan anak `Stack` di `ExplorationMainView` dari bawah ke atas adalah:
   1. `ExplorationMapView` (`showAttribution: false`, peta + marker + popup) — lapisan paling bawah (index 0).
   2. Kontrol mengambang peta (`ExplorationGpsStatusChip` & `ExplorationMapControls`) — lapisan ke-2 (index 1).
   3. Sheet aktif (`ExplorationDetailSheet` saat `selectedDestination != null`, atau `ExplorationBottomSheet` saat `selectedDestination == null`) — lapisan ke-3 (index 2).
   4. `Positioned(bottom: 0, right: 8)` berisi `IgnorePointer` + `AnimatedBuilder` + `ExplorationOsmAttribution` — lapisan ke-4 (index 3, di atas sheet dan di bawah header).
   5. `ExplorationHeaderWidget` — lapisan teratas (index 4).
10. **Sebaran 5 Waypoint Misi Borobudur**: Kelima titik `ExplorationGeoPoint` untuk misi `mgl-borobudur-challenge` (Gerbang Utama, Relief Karmawibhangga, Rupadhatu, Arupadhatu, Stupa Induk) disebar berjarak 165–330 m mengelilingi koordinat Candi Borobudur agar pin bendera misi ungu tidak menumpuk di atas pin utama Candi Borobudur [ASUMSI].
11. **Preservasi Zoom & Pemusatan Kamera di Area Peta Terlihat**: Zoom awal pada tab `Terdekat` adalah `15.0` (`ExplorationMapView.initialMapZoom = 15.0`), dan aksi `fitCamera` ke bounds 3 pin trending hanya dijalankan saat berpindah ke tab `Populer`. Saat destinasi dipilih (tap pin atau tap kartu), kamera memusatkan pin pada **area peta yang terlihat di atas sheet kompak** (antara batas bawah header dan batas atas sheet kompak) dengan mempertahankan zoom yang sedang aktif (`mapController.camera.zoom`). Perubahan state lain (toggle favorit, filter, pencarian, sub-filter, urutkan) tidak menggerakkan kamera.
12. **Transisi Sheet Daftar ↔ Sheet Detail (`ExplorationDetailSheet`) & Snap Diperluas (G5)**:
    - `ExplorationDetailSheet` menggunakan konstanta tinggi kompak `compactHeightWithMissionDp = 440.0` (dengan misi) dan `compactHeightWithoutMissionDp = 232.0` (tanpa misi [TIDAK ADA DI FIGMA]), dikonversi ke rasio tinggi layar `(targetHeightDp / screenHeight).clamp(0.25, 0.58)` dan disimpan stabil di luar `build`.
    - `ExplorationDetailSheet` diberi `ValueKey('detail-sheet-${destination.id}')` sehingga memilih destinasi lain saat sheet detail terbuka langsung mengganti isi sheet detail tanpa menutup ke sheet daftar.
    - Menutup sheet detail dapat dilakukan dengan menarik sheet ke bawah sampai mendekati `0` (`size <= 0.05`), menekan tombol kembali sistem (`PopScope`), atau mengetuk area peta kosong (`MapOptions.onTap` [TIDAK ADA DI FIGMA]). Saat ditutup, `selectedDestination` dikosongkan dan `ExplorationBottomSheet` kembali pada ukuran snap terakhir (`_lastListSheetSize` yang disimpan di `_ExplorationMainViewState`).
    - Snap diperluas G5 (`_expandedSnap = (screenHeight - headerHeight) / screenHeight`) menampilkan:
      - Foto Hero dengan chip kategori (`Cagar Budaya` untuk Borobudur, label kategori untuk yang lain), badge `24 Foto` (SnackBar [TIDAK ADA DI FIGMA]), tombol Share (SnackBar [TIDAK ADA DI FIGMA]), dan tombol favorit hati/bookmark yang menyinkronkan state tanpa mereset UI.
      - Tiga kartu metrik: `Jalan Kaki`, `Jam Buka`, dan `Tiket Masuk`.
      - Kartu rute statis dengan mini route painter (`_MiniRoutePainter`) dan tautan `Lihat Rute >` memicu `ExplorationRouteLauncher`.
      - Kartu misi interaktif dengan status terkunci (bantuan jarak via `HaversineDistanceCalculator.formatDistance`) vs aktif saat tiba di lokasi (`HomeVariation.secondaryV2`), memicu `ExplorationMissionLauncher`.
      - Kartu aturan keselamatan (`Info Keselamatan & Aturan`), kartu cuaca & indeks UV, kartu `Tentang Destinasi` dengan tautan kembang-kempes di tempat (`Baca Selengkapnya` / `Sembunyikan`), banner status GPS, dan bilah bawah lekat (`StickyBottomBar`) dengan tombol `Rute` dan `Mulai Misi`.
      - Abstraksi domain antarmuka `ExplorationRouteLauncher` dan `ExplorationMissionLauncher` di `lib/features/exploration/domain/services/` dengan implementasi default SnackBar dan Riverpod provider yang dapat di-override pada pengujian.
      - 7 destinasi selain Borobudur di `ExplorationRepositoryImpl` dibersihkan dari fakta/angka karangan dan diisi teks dummy netral `[DUMMY]` (`ticketPrice: 'Info di lokasi'`, aturan keselamatan netral, cuaca, UV, dan hashtag).

---

## 7. Nilai Hex Pasti & Hex Estimasi

| Nama Token / Elemen | Nilai Hex / Format | Status | Sumber / Keterangan |
|---|---|---|---|
| `brandBlue` | `#0286C9` | **Pasti** | `AppColors.brandBlue` |
| `rewardAmber` | `#F59E0B` | **Pasti** | `AppColors.rewardAmber` (bintang rating, outline pin candi, titik filter aktif) |
| `successGreen` | `#10B981` | **Pasti** | `AppColors.successGreen` (pin alam, status GPS aktif) |
| `successGreenPastel` | `#DCFCE7` | **Pasti** | `AppColors.successGreenPastel` (chip status Buka di G2) |
| `trendingFirstStart` | `#EF4444` | **Pasti** | Dikonfirmasi User |
| `trendingFirstEnd` | `#E11D48` | **Pasti** | Dikonfirmasi User |
| `trendingSecondStart` | `#F59E0B` | **Pasti** | Dikonfirmasi User |
| `trendingSecondEnd` | `#E6AA42` | **Pasti** | Dikonfirmasi User |
| `trendingThirdStart` | `#453DCD` | **Pasti** | Dikonfirmasi User |
| `trendingThirdEnd` | `#2C277F` | **Pasti** | Dikonfirmasi User |
| `badgeRed` | `#EF4444` | **Pasti** | `AppColors.badgeRed` (dipakai untuk status bahaya/peringatan, menggantikan `errorRed` yang dihapus karena duplikat nilai) |
| `errorRedPastel` | `#FEE2E2` | **Estimasi** | Estimasi visual latar merah pastel pada modal G3a (`AppColors.errorRedPastel`, sumber: G3a) |
| `mapDimmedOverlay` | `#59FFFFFF` (`rgba(255, 255, 255, 0.35)`) | **Estimasi** | Estimasi visual lapisan redup kanvas peta saat GPS dinonaktifkan (`AppColors.mapDimmedOverlay`, sumber: G3a) |
| `mapPinMission` | `#8B5CF6` | **Estimasi** | Estimasi visual warna ungu bendera misi di G1a/G4 (Dikonfirmasi User) |
| `mapPhotoOverlay` | `#99000000` (`rgba(0, 0, 0, 0.60)`) | **Estimasi** | Satu token bernama di `AppColors` untuk overlay gelap di atas foto (badge foto/tombol di G5 dan pil jarak di G2) |

*Catatan Sanitasi Token*: Token `AppColors.errorRed` dihapus dari kode karena memiliki nilai heksadesimal yang identik dengan `AppColors.badgeRed` (`#EF4444`). Seluruh komponen menggunakan `AppColors.badgeRed`.

*Latar Canvas Offline*: Peta saat offline atau tile gagal dimuat menggunakan warna `AppColors.pageBackground` (`#F4F7FB`) polos, **tanpa grid**.

---

## 8. Arsitektur Teknis & Bukti Simbol Kode Aktual

### A. Investigasi Simbol dari Kode Aktual
1. **Provider XP untuk chip "4,2k XP"**:
   - File: `lib/features/home/presentation/view_models/user_progress_view_model.dart` baris 66:
     ```dart
     final userProgressProvider = NotifierProvider<UserProgressNotifier, UserProgress>(UserProgressNotifier.new);
     ```
   - Model: `UserProgress` (field `currentXp`).
   - Tampilan: membaca `userProgress.currentXp` dan diformat `Text('${(userProgress.currentXp / 1000).toStringAsFixed(1).replaceAll('.', ',')}k XP')`.
2. **Penanda "di lokasi" milik Home**:
   - File: `lib/features/home/domain/models/home_state.dart` (baris 1-6) dan `lib/features/home/presentation/view_models/home_view_model.dart` (baris 4-30).
   - Simbol `HomeVariation`:
     - `main`: Home default (kartu rekomendasi wisata, banner event standar).
     - `secondary`: Hero card gradient biru dengan badge "Terdekat darimu" (`_buildActiveDestinationCard`).
     - `secondaryV2`: Hero card gradient hijau dengan badge "Di lokasi" (`_buildArrivedDestinationCard`, sesuai `colors.md` butir 5!).
     - `missingPermission`: Home saat izin GPS belum aktif (`home_missing_permission_view.dart`, `isGpsEnabled = false`).
   - **Keputusan Penanda "di lokasi"**: Karena `HomeVariation.secondaryV2` mewakili kondisi hero hijau "Di lokasi", `isAtLocationProvider` **diturunkan langsung (read-only) dari `homeViewModelProvider`**:
     ```dart
     final isAtLocationProvider = Provider<bool>((ref) {
       final homeState = ref.watch(homeViewModelProvider);
       return homeState.variation == HomeVariation.secondaryV2;
     });
     ```
     Tidak ada provider lokal duplikat; SSOT terjamin 100%.
3. **Provider Penyembunyian Navbar (`isDetailSheetOpenProvider`)**:
   - File: `lib/features/exploration/presentation/providers/exploration_providers.dart`:
     ```dart
     final isDetailSheetOpenProvider = Provider<bool>((ref) {
       return ref.watch(
         explorationViewModelProvider.select((s) => s.selectedDestination != null),
       );
     });
     ```
   - `MainNavigationScaffold` menyembunyikan navbar hanya ketika `homeState.selectedNavIndex == 1 && ref.watch(isDetailSheetOpenProvider)`.
4. **Application ID untuk `userAgentPackageName`**:
   - File: `android/app/build.gradle.kts` baris 19:
     ```kotlin
     applicationId = "com.example.viaja_app"
     ```
   - Konfigurasi `TileLayer`: `userAgentPackageName: 'com.example.viaja_app'`.

### B. Mekanisme Status Jam Buka yang Dapat Diinjeksi
Status Buka/Tutup dihitung melalui `currentTimeProvider` bertipe `Provider<DateTime Function()>` (default: `() => DateTime(2026, 10, 13, 10, 0)`). Pada test, provider dapat dioverride secara bersih tanpa memodifikasi kode produksi [TIDAK ADA DI FIGMA].

### C. Daftar File di Luar Modul yang Tersentuh (Tahap A vs B vs C)
- **Tahap A (Fondasi Data & State)**:
  - `lib/core/theme/app_colors.dart`: Menambahkan token `trendingFirst*`, `trendingSecond*`, `trendingThird*`, `mapPinMission`.
- **Tahap B1, B1.1, B1.2 & B1.3 (UI Canvas Peta, Header & Sheet G1)**:
  - `pubspec.yaml` & `pubspec.lock`: Menambahkan `flutter_map: ^8.1.1` dan `latlong2: ^0.9.1`.
  - `android/app/src/main/AndroidManifest.xml`: Menambahkan izin `android.permission.INTERNET` agar tile OSM dapat dimuat.
  - `lib/features/home/presentation/views/main_navigation_scaffold.dart`: Mengganti `SearchMainView` di tab index 1 dengan `ExplorationMainView` dan menonaktifkan pembungkus `SafeArea` pada index 1 agar `ExplorationHeaderWidget` mengelola inset status bar sendiri.
- **Tahap B2a (Sheet Detail Kompak G4, Penyembunyian Navbar, Kunci Misi)**:
  - `lib/core/theme/app_colors.dart`: Menambahkan satu token bernama `mapPhotoOverlay = Color(0x99000000)` (60% hitam, **ESTIMASI**).
  - `lib/features/home/presentation/views/main_navigation_scaffold.dart`: Menyembunyikan navbar bawah dengan animasi geser (`AnimatedSlide`) dan pudar (`AnimatedOpacity`) ketika `selectedNavIndex == 1 && ref.watch(isDetailSheetOpenProvider)`.

---

## 9. Model Domain, Formatter Presentation & Enum

1. **Enum Kategori**:
   - `ExplorationCategory`: `gunungAlam`, `wisataBudaya`, `kuliner`, `bahari`. Label teks ditampilkan via getter `.label`.
2. **Enum Navigasi & Urutan**:
   - `ExplorationTab`: `nearest`, `popular` (tab Terdekat vs Populer).
   - `ExplorationSortBy`: `distance`, `rating`, `xp` (dropdown Urutkan: Jarak, Rating, XP).
   - `ExplorationViewMode`: `map`, `list` (toggle mode Peta vs Mode Daftar).
   - `ExplorationSubFilter`: `favorite`, `visited`, `hiddenGems`.
3. **Model `ExplorationDestination`**:
   - `id` (`String`), `name` (`String`), `category` (`ExplorationCategory`), `latitude` (`double`), `longitude` (`double`), `rating` (`double`), `reviewCount` (`int`), `xpReward` (`int`), `isOpen` (`bool`), `openingHours` (`String`), `ticketPrice` (`String`), `isVerified` (`bool`), `trendingRank` (`int?`), `photosCount` (`int`), `address` (`String`), `description` (`String`), `safetyRules` (`List<String>`), `weatherText` (`String`), `uvIndexText` (`String`), `bestTimeText` (`String`), `hashtags` (`List<String>`), `assetPath` (`String?`), `mission` (`ExplorationMission?`), `distanceMeters` (`double?`).
   - Getter dinamis `walkingMinutes` (`int`): dihitung dari `distanceMeters` dengan rumus `((distanceMeters ?? 0.0) / 80.0).ceil()` (minimal `1`; untuk Borobudur `353,39 m` menghasilkan `5` mnt sesuai Figma). Tidak disimpan sebagai field di `ExplorationDestination` atau `ExplorationRepositoryImpl`.
   - Tidak ada field `isFavorite` (dikelola oleh `explorationFavoritesProvider`).
   - Tidak ada field `isTrending` (cukup membaca `trendingRank != null`).
   - Pemformatan UI jumlah ulasan (`reviewCountFormatted`) serta konstanta dimensi kartu sheet (`ExplorationSheetCardDimensions`) ditempatkan di layer presentation (`lib/features/exploration/presentation/utils/exploration_formatters.dart`), bukan di model domain.
4. **Model `ExplorationMission` & `ExplorationGeoPoint`**:
   - `ExplorationGeoPoint`: `latitude`, `longitude`, `label`.
   - `ExplorationMission`: `id`, `title`, `xpReward`, `waypointCount`, `durationMinutes`, `difficulty`, `unlockedOnlyAtLocation`, `waypoints: List<ExplorationGeoPoint>`.

---

## 10. Matriks Rencana Pengujian (Tahap A, B1, B1.1, B1.2, B1.3 & B2a — 77 Pengujian)

Berikut adalah matriks pengujian lengkap di `test/features/exploration/`:

| ID Tes | Nama Pengujian | Target Komponen | Ekspektasi |
|---|---|---|---|
| **T01** | `ExplorationDestination equality and immutable fields test` | Model `ExplorationDestination` | Memverifikasi instansiasi objek, kesetaraan nilai, integritas field immutable, dan getter dinamis `walkingMinutes`. |
| **T02** | `ExplorationDestination copyWith creates updated instance with verified badge` | Model `ExplorationDestination` | Memverifikasi method `copyWith` memperbarui field tanpa memutasi objek lama. |
| **T03** | `ExplorationMission waypoints and immutability validation` | Model `ExplorationMission` | Memverifikasi field misi Borobudur, daftar waypoint `ExplorationGeoPoint`, dan immutabilitasnya. |
| **T04** | `ExplorationFilters default state has 0 active filters and 10km radius` | Model `ExplorationFilters` | Memverifikasi state awal: semua kategori (kosong), radius 10 km, buka sekarang false, rating 0.0. |
| **T05** | `ExplorationFilters activeFilterCount calculates categories, radius, open, and rating` | Model `ExplorationFilters` | Menghitung tepat bobot filter aktif: kategori = 1, switch buka = 1, rating non-0 = 1, radius != 10 = 1. |
| **T06** | `HaversineDistanceCalculator calculates distances within ±0.01 km for all 8 destinations` | Util Haversine | Memverifikasi seluruh 8 destinasi berada dalam toleransi $\pm 0,01\text{ km}$ dari target hitung. |
| **T07** | `HaversineDistanceCalculator formats distance under 1km to nearest 10m (Borobudur 350 m)` | Util Haversine | Jarak 353 m dibulatkan ke kelipatan 10 m terdekat menghasilkan `"350 m"`. |
| **T08** | `HaversineDistanceCalculator formats distance over 1km with comma decimal (Pawon 1,6 km, Mendut 3,5 km, Setumbu 3,8 km)` | Util Haversine | Jarak $> 1\text{ km}$ diformat satu desimal dengan koma (`"1,6 km"`, `"3,5 km"`, `"3,8 km"`). |
| **T09** | `ExplorationRepository returns exactly 8 destinations in Magelang all within 10km` | `ExplorationRepository` | Repository mengembalikan unmodifiable list tepat berisi 8 destinasi Magelang $\le 10\text{ km}$. |
| **T10** | `ExplorationRepository sort nearest ranks Borobudur first (350 m) and Pawon second (1,6 km)` | `ExplorationRepository` | Urutan Terdekat menempatkan Borobudur di posisi #1 dan Pawon di posisi #2. |
| **T11** | `ExplorationRepository sort nearest ranks all 8 destinations in strict physical distance order` | `ExplorationRepository` | Urutan Terdekat strictly mengurutkan ke-8 destinasi dari jarak terpendek ke terpanjang. |
| **T12** | `ExplorationRepository sort popular ranks Borobudur #1, Setumbu #2, Pawon #3 according to Figma` | `ExplorationRepository` | Peringkat popularitas mengembalikan Borobudur (#1), Setumbu (#2), Pawon (#3) sesuai trending Figma. |
| **T13** | `ExplorationRepository sort by rating ranks highest rated destinations first` | `ExplorationRepository` | Dropdown urutkan rating mengurutkan dari rating 4,9 ke bawah. |
| **T14** | `ExplorationRepository sort by XP ranks highest XP reward first` | `ExplorationRepository` | Dropdown urutkan XP mengurutkan dari XP 350 ke bawah. |
| **T15** | `ExplorationRepository category filter Wisata Budaya returns 5 cultural destinations` | `ExplorationRepository` | Filter kategori Wisata Budaya mengembalikan 5 destinasi ber-tag Wisata Budaya. |
| **T16** | `ExplorationRepository category filter Gunung & Alam returns 3 nature destinations` | `ExplorationRepository` | Filter kategori Gunung & Alam mengembalikan 3 destinasi ber-tag Gunung & Alam. |
| **T17** | `ExplorationRepository category filter Kuliner and Bahari returns empty list for G3b demo` | `ExplorationRepository` | Filter Kuliner dan Bahari menghasilkan list kosong (0 hasil) untuk menguji state G3b. |
| **T18** | `ExplorationRepository radius filter 2km returns only Borobudur and Pawon` | `ExplorationRepository` | Filter radius 2.0 km menyaring dan hanya menyisakan Borobudur (353m) dan Pawon (1.6km). |
| **T19** | `ExplorationRepository radius filter 1km returns only Borobudur` | `ExplorationRepository` | Filter radius 1.0 km menyaring dan hanya menyisakan Borobudur (353m). |
| **T20** | `ExplorationRepository opening status respects injected Clock at 10:00 as open` | `ExplorationRepository` | Injeksi Clock pukul 10:00 WIB menghasilkan status Buka untuk destinasi jam operasional normal. |
| **T21** | `ExplorationRepository opening status respects injected Clock at 21:00 as closed` | `ExplorationRepository` | Injeksi Clock pukul 21:00 WIB menghasilkan status Tutup untuk destinasi jam operasional normal. |
| **T22** | `ExplorationRepository text search query filters by destination name case-insensitively` | `ExplorationRepository` | Query pencarian teks `"borobudur"` menyaring nama secara case-insensitive. |
| **T23** | `ExplorationFavoritesNotifier toggles destination favorite and persists in memory` | Provider Favorit | Toggle favorit menambah/menghapus id dari set unmodifiable tanpa menyentuh modul Search teman. |
| **T24** | `ExplorationViewModel initial state has 8 destinations, no active filter, and map view mode` | `ExplorationViewModel` | State awal Notifier: 8 destinasi terurut jarak, 0 filter aktif, tab Terdekat, view mode map. |
| **T25** | `ExplorationViewModel selectDestination sets selected destination and opens compact preview state` | `ExplorationViewModel` | Memilih pin/kartu Borobudur mengisi `selectedDestination` dan mengaktifkan status sheet pratinjau. |
| **T26** | `ExplorationViewModel clearSelectedDestination resets selection` | `ExplorationViewModel` | Menghapus destinasi terpilih mengembalikan state `selectedDestination` ke null. |
| **T27** | `ExplorationViewModel setTab switches between nearest and popular` | `ExplorationViewModel` | Mengganti tab ke Popular mengubah susunan destinasi menjadi ranking trending. |
| **T28** | `ExplorationViewModel setSortBy switches sorting between distance, rating, and XP` | `ExplorationViewModel` | Mengganti sort dropdown memperbarui urutan destinasi. |
| **T29** | `ExplorationViewModel setViewMode switches between map and list` | `ExplorationViewModel` | Mengganti view mode mengubah enum `ExplorationViewMode`. |
| **T30** | `ExplorationViewModel sub-filter filters by favorite, visited, and hidden gems` | `ExplorationViewModel` | Menerapkan sub-filter menyaring list destinasi sesuai kriteria chip sub-filter. |
| **T31** | `ExplorationViewModel resetFilters and expandRadius clamp to 20km and manage expand flag` | `ExplorationViewModel` | Perluas radius menggeser slider ke 20 km dan menyembunyikan tombol (`canExpandRadius = false`). Reset mengembalikan 10 km dan menampilkan tombol kembali. |
| **T32** | `ExplorationViewModel delegates GPS to homeViewModelProvider and tests isAtLocationProvider` | `ExplorationViewModel` | Memverifikasi delegasi `isGpsEnabled`/`enableGps()` ke `homeViewModelProvider` dan `isAtLocationProvider`. |
| **T33** | `ExplorationHeaderWidget renders title, XP bolt chip, wilayah card, and search field` | `ExplorationHeaderWidget` | Merender judul, chip XP petir, kartu Wilayah putih, dan hint `'Cari destinasi, waypoint, atau event...'`. |
| **T34** | `ExplorationHeaderWidget displays active category filter chip and amber dot, removes on tap` | `ExplorationHeaderWidget` | Merender chip kategori aktif dan menghapus filter saat chip di-tap. |
| **T35** | `ExplorationGpsStatusChip renders active GPS indicator and text` | `ExplorationGpsStatusChip` | Merender indikator status GPS aktif dan akurasi 5 m. |
| **T36** | `ExplorationMapControls renders My Location and Layers action buttons` | `ExplorationMapControls` | Merender dan merespons tap tombol My Location dan Layers. |
| **T37** | `ExplorationMapView renders user marker and category markers in Nearest tab` | `ExplorationMapView` | Merender `FlutterMap`, marker user, marker kategori, waypoint misi, dan atribusi OSM. |
| **T38** | `ExplorationMapView renders trending markers (#1, #2, #3) in Popular tab` | `ExplorationMapView` | Merender `ExplorationTrendingMarker` untuk destinasi trending di tab Populer. |
| **T39** | `ExplorationMapView renders ExplorationPinPopup tooltip when a destination pin is selected` | `ExplorationMapView` | Menampilkan bubble `ExplorationPinPopup` saat destinasi dipilih. |
| **T40** | `ExplorationBottomSheet renders Nearest and Popular tabs with destination count chip` | `ExplorationBottomSheet` | Merender judul `'Destinasi di sekitar'`, chip angka `'8'`, tab, Urutkan, dan sub-filter. |
| **T41** | `ExplorationBottomSheet hides sort dropdown when Popular tab is selected` | `ExplorationBottomSheet` | Menyembunyikan dropdown `Urutkan` saat tab `Populer` aktif. |
| **T42** | `ExplorationSheetCardPopular toggles destination favorite on heart button tap` | `ExplorationSheetCardPopular` | Menekan tombol hati pada kartu Populer memperbarui `explorationFavoritesProvider`. |
| **T43** | `ExplorationMainView renders on 360dp narrow width screen without overflow` | `ExplorationMainView` | Merender layar penuh pada lebar sempit 360dp tanpa error layout/overflow. |
| **T44** | `MainNavigationScaffold tab index 1 mounts and displays ExplorationMainView` | `MainNavigationScaffold` | Menekan ikon peta (index 1) pada navbar menampilkan `ExplorationMainView`. |
| **T45** | `Tapping sheet card selects destination pin and displays ExplorationPinPopup tooltip` | `ExplorationMainView` | Tap kartu di sheet memilih destinasi dan menampilkan `ExplorationPinPopup`. |
| **T46** | `Sorting by rating and XP in Nearest tab updates the order of sheet destination cards` | `ExplorationBottomSheet` | Urutan judul widget kartu di sheet benar-benar berubah saat diurutkan menurut Rating dan XP. |
| **T47** | `Toggling sub-filter updates active subFilters and filters destinations in sheet` | `ExplorationBottomSheet` | Tap chip sub-filter menyaring daftar kartu dan memperbarui chip jumlah destinasi. |
| **T48** | `Temporary buttons (Daftar, Filter, Layers, Wilayah) trigger SnackBar feedback` | `ExplorationMainView` | Keempat tombol sementara menampilkan SnackBar `'Tersedia di tahap berikutnya'`. |
| **T49** | `Initial sort order in Nearest tab is Jarak (ExplorationSortBy.distance)` | `ExplorationMainView` | Urutan awal adalah `Jarak` dengan Borobudur lalu Pawon di posisi teratas. |
| **T50** | `ExplorationPinPopup disappears when filter or search query removes selectedDestination` | `ExplorationViewModel` / UI | `selectedDestination` direset ke `null` dan popup hilang jika tersaring oleh query/filter. |
| **T51** | `Tab pill position (getTopLeft) does not shift when switching between Terdekat and Populer` | `ExplorationBottomSheet` | Koordinat `getTopLeft` pil tab `Terdekat` dan `Populer` identik saat berpindah tab. |
| **T52** | `Sheet drags to full snap and its top edge stays at or below header bottom without overlapping header` | `ExplorationMainView` | Saat di-drag ke snap penuh, bagian atas sheet tepat berada di bawah bagian bawah header biru. |
| **T53** | `All non-null assetPath entries in ExplorationRepositoryImpl load successfully via rootBundle.load` | `ExplorationRepositoryImpl` | Semua `assetPath` non-null di repository berhasil dimuat lewat `rootBundle.load`. |
| **T54** | `ExplorationPinPopup bubble is positioned above the selected destination pin` | `ExplorationMapView` | Posisi `Rect` bubble popup berada di atas `Rect` pin terpilih tanpa menimpa pin. |
| **T55** | `Popular tab tapping a non-trending card (#4+) selects its pin and displays ExplorationPinPopup` | `ExplorationMainView` | Di tab Populer, kartu #4+ tampil tanpa badge ranking (hanya #1–#3 yang memiliki badge), dan tap kartu #4 (Bukit Dagi) memilih pin serta memunculkan popup. |
| **T56** | `Sub-filter chips (Favorit, Sudah Dikunjungi, Hidden Gems) render in Popular tab` | `ExplorationBottomSheet` | Chip sub-filter tetap tampil dan dapat diakses di tab Populer. |
| **T57** | `Default tileLayerBuilderProvider produces TileLayer with OpenStreetMap URL, maxZoom 18, and userAgentPackageName com.example.viaja_app` | `tileLayerBuilderProvider` | Menghasilkan `TileLayer` dengan URL OSM tanpa `{s}`, `maxZoom: 18`, dan `User-Agent: flutter_map (com.example.viaja_app)`. |
| **T58** | `UI state remains intact after favoriting a destination in Popular tab (tab, sortBy, searchQuery, filters, subFilters, selectedDestination, viewMode)` | `ExplorationViewModel` | Memfavoritkan destinasi tidak mereset `tab`, `sortBy`, `searchQuery`, `filters`, `subFilters`, `selectedDestination`, maupun `viewMode`. |
| **T59** | `UI state remains intact after Home state changes (variation and XP) while isGpsEnabled tracks Home` | `ExplorationViewModel` | Perubahan `HomeVariation` dan XP memperbarui `isGpsEnabled` tanpa mereset state UI sementara di `ExplorationViewModel`. |
| **T60** | `Favorit sub-filter updates the destination list and re-validates selectedDestination after toggling heart button` | `ExplorationMainView` / `ExplorationViewModel` | Saat sub-filter `Favorit` aktif, menekan tombol hati langsung memperbarui daftar destinasi dan mereset `selectedDestination` jika destinasi terpilih dihapus dari favorit. |
| **T61** | `ExplorationSheetCardNear and ExplorationSheetCardPopular thumbnails and placeholders have identical size (80x80)` | `ExplorationSheetCardNear` & `ExplorationSheetCardPopular` | Thumbnail gambar maupun placeholder foto pada kartu `Terdekat` dan `Populer` berukuran identik `80x80` (`ExplorationSheetCardDimensions.thumbnailSize`). |
| **T62** | `My Location button preserves current zoom (set zoom 13.0, tap button, zoom stays 13.0 and center is simulatedUserLocation)` | `ExplorationMainView` | Menekan tombol `My Location` saat zoom `13.0` memusatkan kamera ke `simulatedUserLocation` dengan zoom tetap `13.0`. |
| **T63** | `Tapping a sheet card centers the camera on the destination in the visible map area above compact sheet while preserving current zoom` | `ExplorationMainView` | Mengetuk kartu destinasi di sheet memusatkan pin pada area peta yang terlihat di atas sheet kompak dengan mempertahankan zoom aktif saat ini. |
| **T64** | `Toggling favorite does not move the camera (center and zoom remain unchanged)` | `ExplorationMainView` | Menekan tombol hati untuk memfavoritkan destinasi tidak mengubah posisi tengah (`center`) maupun `zoom` kamera. |
| **T65** | `OSM attribution remains visible (follows sheet top edge and does not cross header bottom) at ciut, setengah, and penuh snaps` | `ExplorationMainView` | Pil atribusi OSM mengikuti tepi atas sheet pada snap ciut (`0.20`) dan setengah (`0.45`), serta tertahan di bawah batas bawah header pada snap penuh (`maxChildSize`). |
| **T66** | `Multi-frame finger drag from handle expands sheet from ciut (0.20) to setengah (0.45) and penuh (maxChildSize) via controller.size` | `ExplorationMainView` / `ExplorationBottomSheet` | Menarik sheet dengan `timedDrag` (multi-frame) dari handle memperluas `controller.size` dari `0.20` ke `0.45` dan `maxChildSize`. |
| **T67** | `Multi-frame finger drag from card list content area expands sheet to setengah (0.45) and penuh (maxChildSize) via controller.size` | `ExplorationMainView` / `ExplorationBottomSheet` | Menarik sheet dengan `timedDrag` dari area daftar kartu (`ExplorationSheetCardNear`) memperluas `controller.size` ke `0.45` dan `maxChildSize`. |
| **T68** | `Multi-frame finger drag down collapses sheet from penuh back to setengah (0.45) and ciut (0.20) via controller.size` | `ExplorationMainView` / `ExplorationBottomSheet` | Menarik sheet ke bawah dengan `timedDrag` menciutkan `controller.size` dari `maxChildSize` kembali ke `0.45` dan `0.20`. |
| **T69** | `ExplorationBottomSheet and DraggableScrollableSheet do not rebuild during sheet drag` | `ExplorationMainView` / `ExplorationBottomSheet` | Instance `ExplorationBottomSheet`, `DraggableScrollableSheet`, dan `snapSizes` tetap `identical` selama gesture drag multi-frame berlangsung. |
| **T70** | `ExplorationOsmAttribution does not absorb tap or drag gestures on the sheet handle area` | `ExplorationOsmAttribution` / `ExplorationMainView` | Atribusi dibungkus `IgnorePointer` tanpa `Positioned.fill` sehingga tidak menghalangi tap atau drag pada area handle sheet. |
| **T71** | `ExplorationOsmAttribution renders safely before DraggableScrollableController is attached` | `ExplorationOsmAttribution` | Merender dan menghitung offset bawah dengan aman saat `controller.isAttached == false` tanpa crash. |
| **T72** | `isDetailSheetOpenProvider derives from selectedDestination != null and walkingMinutes computes dynamically from distanceMeters` | `isDetailSheetOpenProvider` & `ExplorationDestination` | Memverifikasi `isDetailSheetOpenProvider` bernilai `true` saat `selectedDestination != null` dan `walkingMinutes` dihitung dinamis `ceil(distanceMeters / 80)` (`5` mnt untuk Borobudur, `20` mnt untuk Pawon). |
| **T73** | `Selecting destination opens ExplorationDetailSheet in compact snap with G4 contents and hides MainNavigationScaffold navbar` | `ExplorationMainView` / `ExplorationDetailSheet` / `MainNavigationScaffold` | Memilih destinasi menampilkan `ExplorationDetailSheet` pada snap kompak dengan isi G4 (thumbnail 72x72, badge terverifikasi, chip rating & jarak, titik hijau + `Buka · Tutup 17:00` tanpa chip, pil jalan kaki, kartu misi, popup pin tetap tampil) dan menyembunyikan navbar bawah. |
| **T74** | `Closing ExplorationDetailSheet via timedDrag down or system back restores ExplorationBottomSheet at its previous snap and restores navbar` | `ExplorationMainView` / `ExplorationDetailSheet` | Menarik `ExplorationDetailSheet` ke bawah dengan `timedDrag` atau menekan tombol kembali sistem menutup sheet detail, mengosongkan `selectedDestination`, dan mengembalikan `ExplorationBottomSheet` pada ukuran snap sebelumnya (`0.45`). |
| **T75** | `Selecting another pin while ExplorationDetailSheet is open replaces destination content in place without closing to list sheet` | `ExplorationMainView` / `ExplorationDetailSheet` | Mengetuk pin destinasi lain saat `ExplorationDetailSheet` terbuka mengganti isi sheet detail (`ValueKey('detail-sheet-${destination.id}')`) tanpa menutup kembali ke sheet daftar. |
| **T76** | `Tapping Lihat detail selengkapnya link expands ExplorationDetailSheet to G5 snap, rendering full G5 header and components` | `ExplorationDetailSheet` | Mengetuk tautan `'Lihat detail selengkapnya'` memperluas sheet detail langsung ke snap G5. |
| **T77** | `ExplorationDetailSheet mission lock states (locked vs at-location HomeVariation.secondaryV2) and destination without mission` | `ExplorationDetailSheet` / `ExplorationMissionCard` | Menguji 3 kondisi: (1) terkunci (`!isAtLocation`) menampilkan bar kunci di kartu misi, tombol `Mulai Misi` abu terkunci, dan teks bantu jarak; (2) di lokasi (`HomeVariation.secondaryV2`) menyembunyikan bar kunci dan teks bantu serta mengaktifkan `Mulai Misi` (`'Misi dimulai (simulasi)'`); (3) destinasi tanpa misi (`Candi Pawon`) menyembunyikan kartu misi, tombol `Mulai Misi`, dan teks bantu dengan tombol `Rute` penuh. |
| **T78** | `Multi-frame timedDrag down from G5 snap collapses to compact snap and then to closed (0.0), restoring ExplorationBottomSheet` | `ExplorationMainView` / `ExplorationDetailSheet` | Menarik sheet detail dari snap diperluas G5 ke bawah secara bertahap berhenti di snap kompak terlebih dahulu sebelum menutup ke `0.0`. |
| **T79** | `ExplorationDetailSheet and DraggableScrollableSheet do not rebuild during drag between compact and G5 snaps` | `ExplorationDetailSheet` | Instance `DraggableScrollableSheet` tidak di-rebuild ulang saat drag berlangsung antara snap kompak dan G5. |
| **T80** | `All G5 expanded components render for Borobudur and destination without mission hides appropriate sections` | `ExplorationDetailSheet` | Merender komponen lengkap G5 (hero banner, bookmark hati, share, 4 foto horizontal, Tentang Destinasi, Fasilitas, Jam Buka, Tips Traveler, bottom actions) dan menyembunyikan misi untuk Pawon. |
| **T81** | `Baca Selengkapnya link in Tentang Destinasi card toggles expansion in place` | `ExplorationDetailSheet` | Mengetuk `'Baca Selengkapnya'` memperluas deskripsi di tempat menjadi `'Sembunyikan'`. |
| **T82** | `Hero bookmark/heart button toggles favorite without resetting UI state and synchronizes with sheet card favorite state` | `ExplorationDetailSheet` | Mengetuk tombol hati di hero G5 memperbarui `explorationFavoritesProvider` dan sinkron dengan kartu sheet tanpa reset state. |
| **T83** | `Hero Share button and photos badge show expected SnackBars` | `ExplorationDetailSheet` | Tombol Share dan badge foto menampilkan umpan balik SnackBar sesuai spec. |
| **T84** | `ExplorationRouteLauncher and ExplorationMissionLauncher are called via providers and can be overridden in tests` | `ExplorationDetailSheet` | Aksi navigasi eksternal didelegasikan ke provider interface launcher sehingga aman di-override pada unit/widget test. |
| **T85** | `ExplorationDetailSheet renders without RenderFlex overflow on short and narrow screen (360x640) in both compact and expanded snaps` | `ExplorationDetailSheet` | Merender sheet detail pada resolusi sempit dan pendek (360x640) tanpa error `RenderFlex overflowed`. |
| **T86** | `Tapping map markers (category pin, trending pin, mission waypoint flag, user location dot) does not trigger MapOptions.onTap to clear selected destination` | `ExplorationMapView` | `HitTestBehavior.opaque` pada marker mencegah MapOptions.onTap terpembus dan menutup sheet saat marker diketuk. |
| **T87** | `Switching between Map mode and List mode via Daftar, Peta, and floating buttons` | `ExplorationMainView` / `ExplorationListView` | Beralih mulus antara Mode Peta dan Mode Daftar G2 melalui tombol `'Daftar'`, `'Peta'`, dan pil floating `'Lihat di Peta'`. |
| **T88** | `List mode renders tabs, hides sort on Popular tab, and contains no sub-filters` | `ExplorationListView` | Mode Daftar merender tab Terdekat/Populer, menyembunyikan Urutkan pada tab Populer, dan tidak memiliki baris sub-filter. |
| **T89** | `ExplorationListCard displays distance overlay, rating, category, and toggles favorite` | `ExplorationListCard` | Kartu G2 menampilkan foto 180dp, overlay jarak, rating, kategori, badge trending (`#1`–`#3`), dan tombol hati favorit. |
| **T90** | `Lihat Detail button in List Mode opens detail sheet at G5 and closing returns to List Mode` | `ExplorationMainView` / `ExplorationDetailSheet` | Tombol `'Lihat Detail →'` pada kartu G2 membuka sheet detail langsung di snap G5; menutup sheet detail mengembalikan ke Mode Daftar. |
| **T91** | `ExplorationFilterModal updates draft counts, resets, and applies category filters` | `ExplorationFilterModal` / `ExplorationMainView` | Modal filter G2c mendukung draft state interaktif, hitungan dinamis `'Terapkan Filter (N Hasil)'`, tombol `Reset`, dan penerapan filter ke daftar/peta. |
| **T92** | `List Mode and Filter Modal render on narrow 360x640 screen without overflow` | `ExplorationListView` / `ExplorationFilterModal` | Memverifikasi tampilan Mode Daftar dan Modal Filter bebas dari overflow pada resolusi sempit 360x640. |
| **T93** | `Pin popup on narrow screen adapts width to avoid overlapping map controls` | `ExplorationMapView` / `ExplorationPinPopup` | Lebar popup pin dihitung secara responsif menjamin tidak menabrak kontrol peta kanan atas pada layar 360dp. |
| **T94** | `Dragging down gently from G5 expanded snap settles at compact snap before closing` | `ExplorationDetailSheet` / `ExplorationMainView` | Menarik perlahan ke bawah dari G5 dengan kecepatan rendah (`timedDrag`) berhenti di snap kompak (`0.55`) sebelum ditarik lebih lanjut hingga tertutup. |
| **T95** | `Tapping card body in List Mode does nothing (does not select destination)` | `ExplorationListView` / `ExplorationListCard` | Mengetuk badan kartu di Mode Daftar tidak melakukan apa-apa (`selectedDestination` tetap `null`, mode tetap `list`). |
| **T96** | `Tapping Lihat Detail button in List Mode opens detail sheet without MapController error` | `ExplorationListView` / `ExplorationDetailSheet` | Mengetuk tombol `'Lihat Detail →'` di Mode Daftar membuka sheet detail langsung di snap G5 tanpa memicu error `MapController` saat peta tertutup/tidak aktif. |
| **T97** | `High velocity downward flick from G5 drag handle settles at compact snap first before closing on second drag` | `ExplorationDetailSheet` / `ExplorationMainView` | Flick cepat ke bawah dengan kecepatan tinggi dari handle G5 mengendap di snap kompak terlebih dahulu (`0.55`) sebelum ditarik kembali ke `0.0` pada gesture drag kedua untuk menutup sheet. |
| **T98** | `State G3a renders on map when isGpsEnabled is false along with chips and actions` | `ExplorationMainView` / `ExplorationGpsDisabledCard` | State G3a aktif saat `isGpsEnabled == false`: chip `'GPS mati'` & `'Radius: 10 km'`, overlay kanvas peta redup, modal kartu tengah dengan teks `+150 XP`, tombol `'Aktifkan Lokasi Sekarang'`, tombol pengaturan izin lokasi dengan SnackBar, pil rekomendasi Borobudur, dan pil status 8 destinasi tersimpan di Magelang. |
| **T99** | `State G3b renders for empty filter results (Bahari and Kuliner) with Reset button` | `ExplorationMainView` / `ExplorationEmptyFilterCard` | State G3b aktif saat filter menghasilkan 0 destinasi (kategori Bahari/Kuliner): modal kartu tengah `'Tidak ada destinasi untuk filter ini'`, tombol `'Reset Semua Filter'`, tombol `'Perluas Radius (+10 km)'`, teks `+150 XP`, dan pil rekomendasi Borobudur. |
| **T100** | `Perluas Radius button in G3b updates radius to 20 km and is hidden at 20 km` | `ExplorationEmptyFilterCard` / `ExplorationViewModel` | Mengetuk tombol `'Perluas Radius'` menaikkan radius dari 10 km ke 20 km; saat radius mencapai 20 km, tombol tersebut otomatis disembunyikan. |
| **T101** | `States G3a and G3b render in List Mode when GPS is disabled or destinations empty` | `ExplorationListView` | State G3a (GPS dinonaktifkan) dan G3b (filter kosong) dirender dengan benar di Mode Daftar menggantikan daftar kartu destinasi. |
| **T102** | `Calling enableGps from G3a button switches Home variation to main and restores map without resetting UI state` | `ExplorationGpsDisabledCard` / `HomeViewModel` / `ExplorationViewModel` | Mengetuk tombol `'Aktifkan Lokasi Sekarang'` mengaktifkan GPS, mengembalikan Home variation ke `main`, memulihkan peta aktif, dan mempertahankan state UI Eksplorasi (tab, sort, query, filter). |
| **T103** | `States G3a and G3b do not obscure header and allow touches outside modal card without absorption` | `ExplorationMainView` / `ExplorationHeaderWidget` | Overlay kartu G3a/G3b tidak menutupi area header G1, dan gestur sentuh di area header tetap berfungsi normal. |
| **T104** | `States G3a and G3b render on narrow 360x640 screen without overflow` | `ExplorationMainView` / `ExplorationGpsDisabledCard` / `ExplorationEmptyFilterCard` | State G3a dan G3b dapat di-scroll dengan `SingleChildScrollView` dan pas tanpa overflow pada viewport sempit dan pendek (360x640). |
| **T105** | `Toggling filter tab between Terdekat and Populer preserves exact map zoom level and camera center` | `ExplorationMainView` / `ExplorationMapView` | Berpindah tab Terdekat <-> Populer tidak mengubah zoom level maupun camera center peta (`fitCamera` otomatis ditiadakan). |
| **T106** | `Single-tap on map marker displays ExplorationPinPopup without opening detail sheet; double-tap on marker or tapping popup label opens detail sheet` | `ExplorationMapView` / `ExplorationPinPopup` / `ExplorationDetailSheet` | Single-tap marker menampilkan popup tooltip tanpa sheet; double-tap marker atau tap label popup membuka detail sheet. |
| **T107** | `Tapping map pin while detail sheet is open updates destination and keeps sheet open, tapping empty map area closes sheet and popup, but tapping marker does not close sheet` | `ExplorationMapView` / `ExplorationDetailSheet` | Tap pin saat sheet terbuka mengganti destinasi in-place dan menjaga sheet tetap terbuka; tap area kosong menutup sheet & popup; tap marker tidak menutup sheet. |
| **T108** | `Sub-filter empty result displays single-line text without modal card in bottom sheet and list view; GPS disabled takes priority over empty results` | `ExplorationBottomSheet` / `ExplorationListView` | Sub-filter 0 hasil menampilkan teks satu baris tanpa kartu modal; saat GPS mati, kartu G3a tetap diutamakan. |
| **T109** | `ExplorationDetailSheet hero favorite button renders favorite_border_rounded when not favorited and favorite_rounded when favorited` | `ExplorationDetailSheet` | Tombol hero favorit merender ikon hati outline (`favorite_border_rounded`) saat belum favorit dan hati solid (`favorite_rounded`) saat terfavoritkan. |
| **T110** | `Sub-filter chips render in List Mode (ExplorationListView) and filtering updates displayed cards` | `ExplorationListView` | Chip sub-filter (Favorit, Sudah Dikunjungi, Hidden Gems) dirender di Mode Daftar dan interaksi tap memperbarui daftar kartu yang tampil. |
| **T111** | `Both Near and Popular sheet cards render distance text and open or closed status indicator` | `ExplorationSheetCardNear` & `ExplorationSheetCardPopular` | Kartu sheet varian Terdekat dan Populer sama-sama merender teks jarak dan indikator operasional Buka/Tutup di kolom kanan. |
| **T112** | `Closed destination renders grayscale filter on thumbnail in sheet cards and list card` | `ExplorationGrayscaleFilter` / UI | Destinasi yang berstatus tutup menerapkan filter warna grayscale pada thumbnail kartu sheet (Terdekat & Populer) dan foto kartu Mode Daftar. |
| **T113** | `ExplorationNearDestinationsPill renders on map above navbar with destination count when list sheet is closed` | `ExplorationNearDestinationsPill` / `ExplorationMainView` | Menampilkan pil melayang `'Lihat Destinasi terdekat (N) >'` di atas navbar pada posisi `bottom: 96` ketika sheet destinasi tertutup. |
| **T114** | `Tapping ExplorationNearDestinationsPill opens ExplorationBottomSheet and hides MainNavigationScaffold navbar; closing sheet restores navbar and pill` | `ExplorationMainView` / `MainNavigationScaffold` | Mengetuk pil melayang membuka `ExplorationBottomSheet` ke snap 0.45 dan menyembunyikan floating navbar; menutup sheet (drag ke 0.0 atau tap kanvas peta) memunculkan navbar dan pil kembali. |
| **T115** | `In List Mode, closing ExplorationDetailSheet snaps directly to 0.0 and returns cleanly without rendering G4 compact preview sheet` | `ExplorationDetailSheet` / `ExplorationListView` | Di Mode Daftar, menutup `ExplorationDetailSheet` (drag ke bawah) langsung meluncur ke snap 0.0 tanpa mampir atau memunculkan sheet pratinjau G4 di bagian bawah layar. |
| **T116** | `ExplorationSheetCardNear renders favorite heart button in right column and tapping it toggles favorite` | `ExplorationSheetCardNear` / Provider Favorit | Kartu destinasi terdekat merender tombol hati favorit di kolom kanan atas dan interaksi tap mengubah status favorit secara reaktif seragam dengan kartu populer. |
| **T117** | `isAtLocation updates Borobudur distance to 40 m, GPS chip to Di lokasi, and draws 100 m radius circle` | `ExplorationRepositoryImpl` / `ExplorationGpsStatusChip` / `ExplorationMapView` | `isAtLocation == true` (`HomeVariation.secondaryV2`) memindahkan simulasi posisi user ke koordinat 40 m dari Borobudur (-7.608220, 110.203850), memperbarui chip GPS menjadi `'Di lokasi · akurasi 5 m'`, dan menggambar lingkaran hijau putus-putus radius 100 m di sekitar Borobudur beserta badge `'Radius check-in 100 m'`. |
| **T118** | `Tapping locked Mulai Misi button displays dark toast` | `ExplorationDetailSheet` | Mengetuk tombol `'Mulai Misi (check-in dulu)'` saat misi terkunci (`!isAtLocation || !isCheckedIn`) memunculkan floating SnackBar gelap berlatar `slateTextDark`, ikon gembok `rewardAmber`, dan pesan `'Tiba di lokasi dan check-in dulu untuk membuka misi'`. |
| **T119** | `Tapping Rute opens ExplorationNavigationView and pops on cancel` | `ExplorationRouteLauncher` / `ExplorationNavigationView` | Mengetuk tombol `'Rute'` membuka layar rute `ExplorationNavigationView`, dan tombol `'Batalkan Navigasi'` atau tombol kembali `<` mem-pop layar rute kembali ke peta. |
| **T120** | `Transport mode pills are removed and route instruction sheet uses DraggableScrollableSheet which collapses and expands smoothly` | `ExplorationNavigationView` | Memverifikasi pil moda transportasi (`Jalan Kaki`, `Motor`, `Mobil`) telah dihapus dari header layar navigasi rute dan sheet instruksi rute menggunakan `DraggableScrollableSheet` yang dapat diciutkan ke snap minimal (100 dp ringkasan waktu & jarak) dan diperluas kembali secara mulus. |
| **T121** | `Tapping distance pill triggers arrived state in ExplorationNavigationView` | `ExplorationNavigationView` / `HomeViewModel` | Mengetuk pil jarak gelap (`'→ 350 m'`) atau marker destinasi di layar navigasi mengaktifkan status tiba di lokasi (`HomeVariation.secondaryV2`), beralih ke state Sudah Tiba (`40 m`), dan menampilkan sheet kedatangan `'Kamu sudah tiba!'`. |
| **T122** | `Tapping Lanjut ke Check-in closes navigation and shows compact arrival sheet` | `ExplorationNavigationView` / `ExplorationDetailSheet` | Mengetuk tombol `'Lanjut ke Check-in'` pada sheet kedatangan menutup layar navigasi dan membuka `ExplorationDetailSheet` kompak berstatus kedatangan di lokasi. |
| **T123** | `Tapping Check-in Sekarang records check-in, adds 50 XP, and unlocks Mulai Misi` | `ExplorationDetailSheet` / `CheckedInDestinationsNotifier` / `UserProgressNotifier` | Mengetuk `'Check-in Sekarang'` menyimpan timestamp check-in, menambah `+50 XP`, menandai destinasi sebagai `'Sudah Dikunjungi'`, dan membuka tombol aktif `'Mulai Misi'`. |
| **T124** | `ExplorationNavigationView and arrival detail sheet render on 360x640 screen without overflow` | `ExplorationNavigationView` / `ExplorationDetailSheet` | Layar navigasi rute dan sheet kedatangan kompak maupun diperluas bebas dari RenderFlex overflow pada viewport sempit 360x640. |
| **T125** | `Tapping Tetap di Rute preserves full FlutterMap and positions floating button at bottom (dy > screenHeight * 0.70)` | `ExplorationNavigationView` | Menekan `'Tetap di Rute'` menghilangkan sheet kedatangan tanpa membuat layar putih; peta `FlutterMap` tetap render penuh dan pil tombol `'Lanjut ke Check-in (40 m)'` mengambang di bawah layar (`dy > 0.70 * height`). |
| **T126** | `Destinations without mission (Candi Pawon, Svargabumi) at isAtLocation == true do not show check-in or 40m arrival` | `ExplorationDetailSheet` / `ExplorationNavigationView` | Destinasi tanpa misi (`destination.mission == null`) saat user di dekat Borobudur tetap menampilkan rute navigasi normal dan sheet detail standar tanpa badge/alur kedatangan check-in 40 m atau lingkaran radius 100 m. |
| **T127** | `Radius check-in 100 m and distance pills in ExplorationNavigationView are compactly sized` | `ExplorationNavigationView` / `ExplorationMapView` | Kapsul `'Radius check-in 100 m'` dan kapsul jarak berukuran rapat membungkus kontennya dengan `UnconstrainedBox` dan `Row(mainAxisSize: min)` tanpa melar mengikuti marker. |
| **T128** | `When isAtLocation && !isCheckedIn for Borobudur, compact sheet hides MISI TERSEDIA card and displays arrival check-in buttons` | `ExplorationDetailSheet` | Pada snap kompak G4 saat di lokasi dan belum check-in, kartu biru `MISI TERSEDIA` disembunyikan; menampilkan banner kedatangan `'Kamu sudah tiba di Candi Borobudur'`, info destinasi, tombol `'Check-in Sekarang'`, dan `'Mulai Misi (check-in dulu)'`. |
| **T129** | `Tapping Check-in Sekarang opens ExplorationCheckInSuccessSheet modal with all metrics and info` | `ExplorationDetailSheet` / `ExplorationCheckInSuccessSheet` | Mengetuk `'Check-in Sekarang'` membuka modal sheet `'Check-in Berhasil!'` yang menampilkan ikon centang, 3 kartu metrik (`+50 XP`, `Stempel`, `550 XP`), jam check-in, kartu misi tersedia, tombol `'Mulai Misi'`, dan `'Nanti saja'`. |
| **T130** | `Tapping Nanti saja on check-in sheet closes modal and renders Check In Tercatat compact sheet` | `ExplorationCheckInSuccessSheet` / `ExplorationDetailSheet` | Mengetuk `'Nanti saja'` menutup modal sukses dan memperbarui snap kompak G4 ke state `'Check In Tercatat'`: banner hijau `'Check-in tercatat 09:12'` dengan pil `+50 XP`, info destinasi, tombol aktif biru `'Mulai Misi'`, dan subteks spesifikasi misi. |
| **T131** | `Tapping Mulai Misi opens ExplorationMissionBriefingView with all briefing elements` | `ExplorationMissionLauncher` / `ExplorationMissionBriefingView` | Mengetuk `'Mulai Misi'` (baik dari modal sukses check-in maupun sheet check-in tercatat) membuka layar `ExplorationMissionBriefingView` dengan header biru, kartu hero 3 chip, pilihan mode bermain, 3 langkah tindakan bernomor, aturan keselamatan, dan 3 pil kesiapan hijau. |
| **T132** | `Default playMode is Tantangan, and tapping Santai switches mode and dynamic subtext` | `ExplorationMissionBriefingView` | Mode bermain default adalah `Tantangan` (`ExplorationMissionPlayMode.challenge`); memilih `Santai` beralih opsi secara interaktif dan mengubah subteks sticky bottom bar secara dinamis. |
| **T133** | `Tapping Mulai Misi in ExplorationMissionBriefingView calls ExplorationActiveMissionLauncher with selected mode` | `ExplorationMissionBriefingView` / `ExplorationActiveMissionLauncher` | Mengetuk tombol `'Mulai Misi'` di sticky bottom bar briefing memanggil `launchActiveMission` pada `ExplorationActiveMissionLauncher` dengan moda permainan yang dipilih. |
| **T134** | `ExplorationCheckInSuccessSheet, Check In Tercatat sheet, and ExplorationMissionBriefingView render on 360x640 screen without overflow` | UI Components | Modal check-in berhasil, sheet kompak check-in tercatat, dan layar briefing misi bebas dari error `RenderFlex overflow` pada layar sempit dan pendek (360x640). |
| **T135** | `Tapping distance pill on destination without mission triggers arrival sheet with Selesai Navigasi and Tetap di Rute` | `ExplorationNavigationView` | Mengetuk kapsul jarak destinasi tanpa misi (Svargabumi) memicu state kedatangan rute mandiri (`_hasArrivedInRoute = true`) tanpa mengubah `HomeVariation` global, merender kapsul `✓ 40 m`, dan memunculkan sheet `'Kamu sudah tiba!'` khusus tanpa misi dengan tombol `'Selesai Navigasi'` dan `'Tetap di Rute'`. |
| **T136** | `Tapping Selesai Navigasi closes ExplorationNavigationView and returns to standard detail sheet without check-in` | `ExplorationNavigationView` / `ExplorationMainView` | Mengetuk `'Selesai Navigasi'` menutup layar navigasi dan mengembalikan user ke tampilan peta dengan `ExplorationDetailSheet` standar tanpa alur check-in atau status di lokasi. |
| **T137** | `ExplorationRoadGraph BFS and DFS produce valid paths for all 8 destinations, with BFS returning optimal path length` | `ExplorationRoadGraph` | Memverifikasi seluruh 8 destinasi Magelang terhubung dalam graf jalan, path BFS dan DFS tidak kosong, diawali dari simpul awal user (`user-start`), diakhiri di destinasi tujuan, serta panjang langkah BFS selalu $\le$ DFS. |
| **T138** | `ExplorationNavigationView renders multi-node PolylineLayer from BFS and displays dynamic route steps` | `ExplorationNavigationView` / `ExplorationRoadGraph` | Memverifikasi `PolylineLayer` merender minimal 4 simpul jalan dari algoritma BFS untuk setiap destinasi, dan sheet instruksi rute menampilkan langkah jalan dinamis (`buildRouteSteps`) sesuai koridor jalan. |
| **T139** | `navigation-step-forward-button advances user along BFS path, updates remaining distance, and triggers arrival at destination` | `ExplorationNavigationView` / `ExplorationRoadGraph` | Mengetuk tombol simulasi langkah maju (`navigation-step-forward-button`) menggerakkan penanda user ke simpul persimpangan jalan berikutnya, mengurangi sisa jarak dan waktu jalan secara proporsional, dan saat mencapai simpul terakhir otomatis memicu kedatangan di lokasi (sheet `'Kamu sudah tiba!'` dan kapsul `'✓ 40 m'`). |
| **T140** | `ExplorationRoadGraph fetchOsrmOrBfsPath returns valid road nodes with fallback to BFS in test environment` | `ExplorationRoadGraph` | Memverifikasi pemanggilan asinkron `fetchOsrmOrBfsPath` mengembalikan daftar simpul jalan valid yang diawali `user-start` dan diakhiri destinasi tujuan, dengan fallback deterministik ke BFS lokal di lingkungan pengujian. |
| **T141** | `Inisialisasi misi Borobudur 5 waypoint, stage awal preparingRoute, skip menyiapkan rute menjadi navigating` | `ExplorationActiveMissionViewModel` / `ExplorationActiveMissionView` | Memverifikasi inisialisasi state misi aktif Borobudur dengan 5 waypoint SSOT, stage awal `preparingRoute` dengan indikator rute dan tombol `'Lewati'`, serta transisi ke stage `navigating` dengan instruksi jalan WP #1. |
| **T142** | `Render header aktif (tombol pause, judul misi Borobudur, avatar), bar progres 5 segmen, pil live, timer, dan XP` | `ExplorationActiveMissionView` | Memverifikasi header biru dengan tombol jeda (`active-mission-pause-button`), judul `'Misi Borobudur'`, avatar `'AP'`, kartu progres live dengan pil `'● LIVE'`, trigger timer `'14:59'`, pill reward `'+0 XP'`, rasio `'0/5 Waypoint'`, dan 5 segmen bar progres. |
| **T143** | `Render canvas peta skematik Borobudur, marker 5 waypoint, label orientasi kardinal, kontrol peta, dan skala 50 m` | `ExplorationBorobudurSchematicMap` | Memverifikasi canvas skematik Borobudur merender teras bertingkat, stupa utama, orientasi kardinal 4 arah mata angin, marker interaktif 5 waypoint, kontrol peta (My Location, Layers, Waypoint List badge `'5'`), status `'● GPS ±3 m'`, dan skala `'50 m'`. |
| **T144** | `Tap marker aktif atau kapsul jarak memicu geofence aktif (stage = nearWaypoint), render kartu target identifikasi dan stempel paspor` | `ExplorationActiveMissionView` / `ExplorationBorobudurSchematicMap` | Mengetuk kapsul jarak melayang atau marker aktif memicu status tiba di waypoint (`stage = nearWaypoint`), merender chip radius `'● 8 Meter'`, banner kehati-hatian, kartu `'TARGET IDENTIFIKASI'`, kartu `'STEMPEL PASPOR'`, dan tombol `'Scan QR Plakat'`. |
| **T145** | `Tap tombol Scan QR Plakat menyelesaikan waypoint saat ini, menambah XP (+150 XP ke userProgress), dan memajukan navigasi ke WP #2` | `ExplorationActiveMissionViewModel` / `ExplorationActiveMissionView` | Mengetuk `'Scan QR Plakat'` menyelesaikan waypoint aktif, mengkredit `+150 XP` ke `userProgressProvider`, memperbarui progress live ke `'+150 XP'`, `'1/5 Waypoint'`, `'20%'`, dan memajukan navigasi ke WP #2 (`'Belok kiri di Selasar Barat'`). |
| **T146** | `Tap tombol daftar waypoint membuka sheet ExplorationWaypointListSheet menampilkan ringkasan 5 waypoint dengan status selesai, aktif, terkunci` | `ExplorationWaypointListSheet` / `ExplorationActiveMissionView` | Mengetuk tombol daftar waypoint membuka modal sheet ringkasan 5 checkpoint Borobudur dengan status visual `'0 Selesai'`, `'1 Aktif'`, `'4 Terkunci'`, kartu detail masing-masing waypoint, dan tombol `'Navigasi ke Waypoint Aktif'`. |
| **T147** | `Tap tombol jeda di header membuka dialog jeda misi (Jeda Misi?), serta tombol batalkan misi membuka dialog batal misi dengan peringatan reset progres` | `ExplorationMissionDialogs` / `ExplorationActiveMissionView` | Mengetuk tombol jeda membuka dialog `'Jeda Misi?'`, dan memilih opsi batal membuka dialog `'Batalkan Misi?'` yang merinci jumlah waypoint dan XP yang akan direset serta peringatan pengulangan dari WP #1. |
| **T148** | `Tap trigger waktu habis menampilkan dialog waktu habis (Waktu Habis) dengan opsi lanjutkan tanpa timer atau keluar misi` | `ExplorationMissionDialogs` / `ExplorationActiveMissionView` | Mengetuk trigger timer memunculkan dialog `'Waktu Habis'` dengan opsi `'Lanjutkan Tanpa Timer'` (menonaktifkan timer pada sesi aktif) atau `'Keluar Misi'`. |

---

## 11. Spesifikasi Teknis Algoritma Graf Jalan & Routing Tracker (Fase 3 Tahap D2.2)

1. **Model Graf Jalan Mandiri (`ExplorationRoadGraph`)**:
   - Ditempatkan di domain layer: `lib/features/exploration/domain/services/exploration_road_graph.dart`.
   - Menggunakan kelas immutable murni tanpa dependensi `freezed`: `ExplorationRoadNode`, `ExplorationRoadEdge`, dan `ExplorationRouteStep`.
   - Merepresentasikan jaringan jalan aktual OpenStreetMap kawasan Borobudur–Magelang dengan 34 simpul jalan yang menghubungkan titik awal user (`user-start` di Jl. Medang Kamulan `-7.609500, 110.206500`) ke 8 destinasi wisata (Candi Borobudur, Candi Pawon, Candi Mendut, Punthuk Setumbu, Gereja Ayam Rhema, Bukit Rhema, Svargabumi Borobudur, dan Bukit Dagi).
   - Setiap rute menuju destinasi memiliki minimal 4 hingga 8 simpul persimpangan jalan nyata (misal: Jl. Badrawati, Jl. Balaputradewa, Jl. Syailendra Raya, Jl. Brojonalan, Jl. Raya Borobudur–Mendut, Jl. Karangrejo) sehingga garis rute pada peta mengikuti koridor jalan dan tidak menembus bangunan atau persawahan.

2. **Algoritma Pencarian Rute (BFS vs DFS)**:
   - `findPathBfs(String startNodeId, String targetDestinationId)`:
     - Menggunakan antrian FIFO (`Queue<String>`), struktur penelusuran `visited` (`Set<String>`), dan `parentMap` (`Map<String, String>`) untuk merekonstruksi jalur terpendek berbobot simpul secara optimal.
   - `findPathDfs(String startNodeId, String targetDestinationId)`:
     - Menggunakan tumpukan LIFO / rekursi dengan `visited` set untuk pembuktian algoritma dan pengujian komparatif (panjang BFS selalu $\le$ panjang DFS).

3. **Routing Tracker & Visualisasi 2-Layer Polyline (`ExplorationNavigationView`)**:
   - State pelacakan pergerakan: `_currentPathIndex` (dimulai dari `0` di titik awal user dan berakhir di `path.length - 1` saat tiba di destinasi).
   - Render `PolylineLayer` dua lapis:
     - Lapis lintasan yang sudah dilewati: `path.sublist(0, _currentPathIndex + 1)` menggunakan warna `AppColors.slateBorder` dengan ketebalan 4.0.
     - Lapis sisa rute aktif: `path.sublist(_currentPathIndex)` menggunakan warna `AppColors.brandBlue` dengan ketebalan 5.0.
   - Tombol simulasi pergerakan langkah maju (`ValueKey('navigation-step-forward-button')`):
     - Ditempatkan pada kontrol kanan peta navigasi dengan ikon `Icons.directions_walk_rounded`.
     - Setiap ketukan menggeser marker user ke simpul jalan berikutnya, memperbarui sisa jarak dan durasi waktu jalan secara real-time, dan memicu kedatangan di lokasi ketika user mencapai simpul akhir.
   - Pintasan instan kedatangan:
     - Mengetuk kapsul jarak rute atau mengetuk pin destinasi langsung memajukan progress pelacakan ke simpul terakhir (`_currentPathIndex = path.length - 1`) dan memicu kedatangan secara instan.

---

## 12. Spesifikasi Teknis OSRM Hybrid & Koridor Timur Manohara (Fase 3 Tahap D2.3)

1. **Perbaikan Snap Ciut Sheet Rute (`ExplorationNavigationView`)**:
   - Nilai snap ciut `_collapsedSnap` dikurangi menjadi `(76.0 / screenHeight).clamp(0.08, 0.105)`.
   - Menggunakan `ListenableBuilder` pada `_sheetController`: ketika ukuran sheet berada di dekat snap ciut (`size <= _collapsedSnap + 0.03`), widget instruksi jalan dan tombol tindakan disembunyikan (`SizedBox.shrink()`).
   - Pada snap ciut, dijamin 100% hanya menampilkan drag handle abu-abu dan ringkasan waktu & jarak (`"5 mnt  350 m · tiba 09:12"`), tanpa ada teks instruksi yang mengintip di viewport.

2. **Koreksi Koridor Jalan Timur Manohara (`ExplorationRoadGraph`)**:
   - Titik awal `user-start` (`-7.609500, 110.206500`) keluar ke timur menuju jalan lingkar timur Manohara:
     - `node-manohara-gate`: `-7.609650, 110.207280` (*Jl. Medang Kamulan*)
     - `node-east-park-south`: `-7.608300, 110.207220` (*Jl. Medang Kamulan*)
     - `node-east-park-north`: `-7.606350, 110.206750` (*Jl. Medang Kamulan*)
     - `node-kenari-junction`: `-7.604850, 110.206350` (*Jl. Badrawati*)
   - Dari persimpangan tersebut, rute bercabang menyusuri jalan raya nyata di luar area hijau taman candi (`lat: -7.6090 s/d -7.6050, lon: 110.2015 s/d 110.2060`), kecuali segmen terakhir yang memasuki Gerbang Utama Borobudur.

3. **Hybrid OSRM Fetching dengan Fallback BFS Lokal**:
   - Layanan asinkron `fetchOsrmOrBfsPath(ExplorationDestination destination)`:
     - Di mode produksi/run: memanggil endpoint publik OSRM foot routing (`https://router.project-osrm.org/route/v1/foot/...`) dengan timeout 3 detik via `HttpClient`.
     - Mengonversi geometri GeoJSON rute menjadi daftar simpul jalan `ExplorationRoadNode` yang menempel pada aspal jalan OpenStreetMap.
     - Di lingkungan test (`Platform.environment.containsKey('FLUTTER_TEST')`) atau saat offline/timeout, langsung menggunakan hasil BFS sinkron dari graf jalan lokal.

---

## 13. Spesifikasi Teknis Misi Berjalan & Peta Skematik Borobudur (Fase 4 Tahap E1)

1. **Model Data SSOT 5 Waypoint & State Sesi Misi Aktif**:
   - Model immutable mandiri: `ExplorationWaypointTask` dan `ExplorationActiveMissionStage` (`preparingRoute`, `navigating`, `nearWaypoint`) di `lib/features/exploration/domain/models/exploration_waypoint_task.dart`.
   - 5 Waypoint SSOT Misi Borobudur (Total XP Waypoint = 800 XP):
     1) WP #1 (`wp-1`): Gerbang Utama (+150 XP, Gerbang Kenari Selatan).
     2) WP #2 (`wp-2`): Relief Barat (+250 XP, Selasar Barat).
     3) WP #3 (`wp-3`): Relief Karmawibhangga (+150 XP, Dinding Sisi Selatan).
     4) WP #4 (`wp-4`): Stupa Utama (+150 XP, Teras Atas).
     5) WP #5 (`wp-5`): Taman Aksobya (+100 XP, Titik Terakhir).
   - View model Notifier: `ExplorationActiveMissionViewModel` (`explorationActiveMissionViewModelProvider`) mengelola transisi stage, indeks waypoint aktif, himpunan `completedWaypointIds`, dan mengkredit XP langsung ke `userProgressProvider`.

2. **Layar Utama `ExplorationActiveMissionView` & Peta Skematik Candi Borobudur**:
   - Header biru brand (`AppColors.brandBlue`) dengan tombol jeda (`active-mission-pause-button`), judul "Misi Borobudur", label mode permainan dinamis, dan avatar pengguna.
   - Kartu progres live: pil status (`● LIVE` / `● Santai`), trigger modal waktu habis (`active-mission-timer-trigger`), perolehan XP akumulatif, rasio waypoint dan persentase, serta bar progres horizontal 5 segmen.
   - `ExplorationBorobudurSchematicMap`: CustomPainter berlatar grid 2D yang menggambarkan teras konsentris candi, stupa utama, orientasi kardinal 4 mata angin, skala peta 50 m, pil akurasi GPS ±3 m, serta kontrol peta melayang (My Location, Layers, Daftar Waypoint ber-badge).
   - Marker waypoint interaktif: marker selesai (lingkaran hijau centang), marker aktif (lingkaran ungu nomor dengan kapsul jarak melayang `active-waypoint-distance-pill`), dan marker terkunci (lingkaran abu gembok). Mengetuk marker aktif atau kapsul jarak memicu geofence aktif (`stage = nearWaypoint`).

3. **Bottom Sheet Kontekstual Sesuai Stage**:
   - Stage `preparingRoute`: indikator penyiapan rute, keterangan WP tujuan, dan tombol `'Lewati'` (`skip-preparing-route-button`).
   - Stage `navigating`: instruksi belokan dan jarak/durasi, chip nomor waypoint & radius scan 10 m (chip `TITIK TERAKHIR` di WP #5), bar info auto-open pemindai QR, tombol daftar waypoint, dan tombol petunjuk arah.
   - Stage `nearWaypoint`: chip jarak terdekat (`● X Meter`), banner peringatan keamanan, kartu `TARGET IDENTIFIKASI`, kartu `STEMPEL PASPOR`, metrik mini akurasi, dan tombol aksi utama `'Scan QR Plakat'` (`scan-qr-plakat-button`) yang memverifikasi checkpoint dan memajukan sesi.

4. **Dialog Kontrol & Sheet Daftar Checkpoint**:
   - `ExplorationWaypointListSheet`: modal sheet menampilkan ringkasan status 3 pil (Selesai, Aktif, Terkunci), daftar 5 kartu waypoint dengan indikator visual status, dan tombol `'Navigasi ke Waypoint Aktif'`.
   - `showExplorationPauseMissionDialog`: modal jeda dengan opsi `'Lanjutkan Misi'`, `'Simpan & Keluar Sementara'`, dan `'Batalkan Misi'`.
   - `showExplorationCancelMissionDialog`: dialog konfirmasi pembatalan dengan rincian dinamis jumlah waypoint/XP yang akan direset serta peringatan pengulangan dari WP #1.
   - `showExplorationTimeUpDialog`: dialog berakhirnya batas waktu mode tantangan dengan opsi `'Lanjutkan Tanpa Timer'` atau `'Keluar Misi'`.

---

## 14. Spesifikasi Teknis Verifikasi Foto AI Vision, Waypoint Terverifikasi & Layar Misi Selesai (Fase 4 Tahap E2)

1. **Layar Verifikasi Foto AI Vision (`ExplorationWaypointVerificationView`)**:
   - Header biru brand (`AppColors.brandBlue`) dengan tombol kembali `<` (`verification-back-button`), judul "Verifikasi Foto", dan subjudul "WP #X · [Nama Waypoint]".
   - Frame foto rasio 1.05 (`destination_borobudur.png`) dengan 4 siku sudut L-bracket (panjang 24, tebal 3):
     - Berwarna cyan (`AppColors.infoCyan`) pada status `analyzing` dan `matched`.
     - Berwarna merah (`AppColors.badgeRed`) pada status `mismatched`.
   - Pil status di kiri atas foto:
     - `analyzing`: Latar gelap dengan spinner progress dan teks "Menganalisis".
     - `matched`: Pil hijau pastel dengan centang "✓ Akurasi 98,4%".
     - `mismatched`: Pil merah pastel dengan silang "✕ Tidak cocok".
   - Pil interaktif di kanan bawah: "✦ AI Vision · Borobudur" (`ai-vision-badge-trigger`) yang dapat di-tap untuk beralih antara status matched dan mismatched.
   - Status `analyzing`: 3 baris checklist (GPS sesuai radius, analisis foto dinamis `waypoint.aiAnalyzingText`, penyelesaian ekspedisi), tombol "Mohon tunggu..." (`verification-wait-button`), dan tombol "Batalkan". Tapping foto frame atau tombol wait mempercepat transisi ke matched.
   - Status `matched`: Centang hijau besar, judul "Foto Cocok!", subjudul `waypoint.aiMatchedSubtitle`, kotak info "Foto otomatis tersimpan ke Jurnal Perjalanan", dan tombol utama "Lihat Hasil →" (`verification-see-result-button`) yang memanggil `markCurrentWaypointVerified()` dan kembali ke layar aktif.
   - Status `mismatched`: Ikon seru merah, judul "Foto Belum Cocok", kotak 2 tips pengambilan foto, tombol utama "↻ Ambil Ulang" (`verification-retake-button`), dan tombol sekunder outline "Masukkan Kode Plakat" (`verification-manual-code-button`).

2. **Sheet Waypoint Terverifikasi di `ExplorationActiveMissionView`**:
   - Stage `ExplorationActiveMissionStage.waypointVerified`.
   - Subtitle header berubah menjadi "Jejak Nusantara · Babak 02".
   - Sheet memuat:
     - Ikon centang hijau besar di lingkaran hijau pastel.
     - Judul "Waypoint #X Terverifikasi!".
     - Subjudul: WP #1 menampilkan chip "QR terverifikasi" + "Gerbang Utama · Candi Borobudur", sedangkan WP #2–5 menampilkan `currentWp.verifiedLocationSubtitle`.
     - 3 kartu metriks ringkasan: Reward waypoint (+X XP), Progres waypoint (X/5), dan Total XP (label "Total misi" untuk WP #1–4, "Total waypoint" untuk WP #5).
     - Kartu pratinjau langkah berikutnya:
       - WP #1–4: Kartu ungu pastel memuat `nextPreviewText` ("Berikutnya: WP #X [Nama]") dan `nextDistanceDurationText`.
       - WP #5: Kartu hijau pastel dengan piala emas memuat "Semua waypoint selesai!" dan "Selesaikan misi untuk klaim hadiah".
     - Tombol aksi:
       - WP #1–4: Tombol utama "Lanjut ke Waypoint #X →" (`next-waypoint-button`) yang memanggil `advanceToNextWaypoint()` (beralih ke stage `navigating`), serta baris link teks "Daftar Waypoint" dan "Jeda Misi".
       - WP #5: Tombol utama "🏆 Selesaikan Misi" (`finish-mission-button`) yang membuka layar `ExplorationMissionCompletedView`.

3. **Layar Misi Selesai (`ExplorationMissionCompletedView`)**:
   - Header biru brand dengan tombol tutup ✕ (`close-mission-completed-button`), judul "Misi Selesai", subjudul "Tantangan Borobudur".
   - Medali piala emas besar bertabur bintang/lingkaran amber.
   - Pil status "● Misi Selesai · 5/5 Waypoint".
   - Judul apresiasi "Tantangan Borobudur Tuntas!" dan keterangan ucapan selamat penjelajahan.
   - Kartu reward amber:
     - Total XP: "+1.200 XP" (mode tantangan) atau "+1.000 XP" (mode santai).
     - Rincian breakdown 3 baris: 5 Waypoint Terverifikasi (+800 XP), Bonus Penyelesaian (+200 XP), Bonus Mode Tantangan (+200 XP / +0 XP).
   - Kartu lencana eksklusif: "Lencana: Borobudur Master" dengan badge chip ungu "Legendary".
   - Dua kartu statistik: Waktu Tempuh ("01:40:30" atau "Tanpa Timer") dan Akurasi Waypoint ("5/5 (100%)").
   - Dua kartu aksi opsional: "Lihat di Profil" dan "Bagikan ke Feeds" (`share-to-feeds-button`) dengan badge chip "+50 XP" yang mengkreditkan 50 XP sekali ke user progress.
   - Sticky bottom bar:
     - Tombol utama "Klaim Hadiah & Lihat Lencana →" (`claim-mission-reward-button`): mengkreditkan sisa bonus penyelesaian & mode tantangan ke user progress dan kembali ke beranda.
     - Tombol sekunder "Kembali ke Beranda" (`back-to-home-button`).

4. **Perbaikan Dialog Batal Misi**:
   - Teks subjudul dialog: `"Progres X/5 waypoint akan direset. XP waypoint yang sudah kamu raih (Y XP) tetap aman."`
   - Teks kotak peringatan merah muda: `"Bonus penyelesaian dan Mode Tantangan tidak bisa didapat jika misi dibatalkan."`


---

## 15. Spesifikasi Teknis Perbaikan Video Chrome, Penyambungan User Flow & Standarisasi DB-Ready (Fase 4 Tahap E3)

1. **Perbaikan 8 Temuan Video Flutter Run Chrome**:
   - **Kamera Peta Rute Tiba di Tujuan (`ExplorationNavigationView`)**: Simpul terakhir jalur rute diselaraskan presisi ke koordinat destinasi (`LatLng(destination.latitude, destination.longitude)`). Saat tiba di tujuan (`_hasArrivedInRoute = true`), kamera berpindah terkontrol (`_mapController.move(..., 16.5)`) tanpa zoom-out atau terlempar ke luar kompleks candi.
   - **Paruh Bawah Layar Utuh Frame Pertama (`ExplorationActiveMissionView`)**: Seluruh bottom sheet stage (`preparingRoute`, `navigating`, `nearWaypoint`, `waypointVerified`) dibungkus dalam `Positioned(left: 0, right: 0, bottom: 0)` di `Stack` utama. Ditambahkan auto-advance timer 1.000 ms yang berpindah otomatis dari `preparingRoute` ke `navigating` jika user tidak menekan tombol `Lewati`.
   - **Kartu Progres Atas & Skala Peta Skematik (`ExplorationActiveMissionView`, `ExplorationBorobudurSchematicMap`)**:
     - Format timer dinamis: `"02:00:00"` pada penyiapan rute, `"01:59:45"` pada WP #1, `"01:58:10"` pada WP #2 & #3, `"01:48:00"` pada WP #4, dan `"01:43:30"` pada WP #5.
     - Chip kanan atas: `"$totalWaypoints waypoint"` pada penyiapan rute, `⚡ +${currentWp.xpReward} XP` pada stage navigasi dan geofence.
     - Bar progres 5 segmen: 5 kontainer terpisah dengan radius 999 dan warna status (`AppColors.brandBlue`, 45% opacity untuk aktif, `slateDivider` untuk belum).
     - Denah skematik diperkecil ke skala ~75% (`outerRect` 142dp, `middleRect` 98dp, `innerCircleRadius` 27dp, stupa 12dp) dengan ketebalan garis rute 3.5dp dan nomor indeks waypoint pada tombol `'Daftar Waypoint'`.
   - **Sheet Geofence Dekat Waypoint (`ExplorationActiveMissionView`)**:
     - Dibagi menjadi upper body yang dapat digulir (`SingleChildScrollView`) dengan batas tinggi maksimal `0.52 * screenHeight` dan sticky bottom bar yang selalu terlihat (`Scan QR Plakat` dan `Petunjuk`).
   - **Frame Foto AI Vision (`ExplorationWaypointVerificationView`)**:
     - Foto berukuran penuh `width: double.infinity, height: 220` dengan `BoxFit.cover` dan siku L-bracket berjarak 14dp dari tepi.
   - **Responsivitas Layar Misi Selesai (`ExplorationMissionCompletedView`)**:
     - Rincian reward kartu amber, kartu statistik waktu/foto, kartu lencana, dan tombol aksi dibungkus dengan `Expanded` dan `Flexible` untuk rendering aman tanpa overflow pada layar 360dp.

2. **Penyambungan User Flow Sesi Misi**:
   - **Simpan & Keluar Sementara**: Memanggil `pauseAndSaveMission()` di `ExplorationActiveMissionViewModel` (`isPaused = true`). Layar briefing menampilkan tombol `"Lanjutkan Misi (X/5 Waypoint)"` dan membuka sesi aktif langsung pada checkpoint yang tersimpan tanpa mengulang dari awal.
   - **Konfirmasi Batal Misi**: Memanggil `cancelMission()` di `ExplorationActiveMissionViewModel` yang mereset state ke initial (`isMissionActive = false`, `destination: null`, progres 0/5) dan menutup layar ke beranda / detail destinasi.
   - **Pencegahan Eksploit Duplikasi XP**: `ExplorationActiveMissionViewModel` menyimpan `_creditedWaypointIds` dan `_isFinalBonusCredited` yang persisten sepanjang sesi berjalan sehingga pembatalan, pengulangan, atau reset misi tidak menduplikasi kredit XP pengguna.
   - **Status Misi Tuntas & Replay**:
     - Saat misi selesai (`isMissionCompleted = true`), kartu misi di detail sheet menampilkan badge hijau `"✓ Misi Tuntas (+1.200 XP)"`.
     - Tombol aksi utama berubah menjadi `"Ulangi Misi"` yang memungkinkan pengguna menjelajah ulang rute ekspedisi.

3. **Standarisasi Model DB-Ready (`fromJson` / `toJson`)**:
   - `ExplorationGeoPoint`: `fromJson` dan `toJson`.
   - `ExplorationMission`: `fromJson` dan `toJson`.
   - `ExplorationDestination`: `fromJson` dan `toJson` dengan dukungan enum deserializer `ExplorationCategory`.
   - `ExplorationWaypointTask`: Menambahkan field database `missionId`, `distanceMeters`, `estimatedMinutes`, `scanRadiusMeters`, `verificationType` beserta serialisasi lengkap `fromJson` dan `toJson`.
   - `ExplorationCheckInRecord`: Model entitas immutable baru (`id`, `destinationId`, `userId`, `checkedInAt`, `xpEarned`, `latitude`, `longitude`) lengkap dengan `fromJson`, `toJson`, `copyWith`, dan kesetaraan nilai.
   - `ExplorationRepository`: Menambahkan method kontrak `List<ExplorationWaypointTask> getMissionWaypoints(String missionId)` yang diimplementasikan di `ExplorationRepositoryImpl`.

---

## 16. Spesifikasi Teknis Sheet Misi Diciutkan, Peta OSM Misi Berjalan, Kapsul Radius Check-in Menempel Presisi, dan Transisi Tiba Destinasi Lain (Fase 4 Tahap E3.1)

1. **Bottom Sheet Misi Berjalan Dapat Diciutkan via Drag ke Bawah & Ditutup (`ExplorationActiveMissionView`)**:
   - Bottom sheet pada stage `navigating`, `nearWaypoint`, dan `waypointVerified` dibungkus dengan `DraggableScrollableSheet` menggunakan controller stabil yang dipertahankan antar-build.
   - Snap sizes: `const [0.0, 0.16, 0.50, 0.72]`.
   - Menggunakan drag handle native (`ValueKey('active-mission-drag-handle')`, dimensi 36x4, margin `top: 8, bottom: 8`) yang ditempatkan langsung di dalam `SingleChildScrollView(controller: scrollController)` pada setiap stage sehingga tarikan jari menggerakkan sheet secara native tanpa perlu tombol aksi tambahan.
   - Dua tingkat ciut:
     - Tarik turun moderat menuju snap `0.16` merender bar ringkas ter-minimize (`_buildMinimizedSheetBody`) yang memuat drag handle, ikon stage, judul `WP #X · Judul`, indikator jarak/status, serta chevron atas, yang jika diketuk akan menganimasikan sheet kembali ke ukuran normal (`0.50` / `0.72`).
     - Tarik turun penuh hingga dasar (`0.0`) atau tap kanvas peta menutup sheet sepenuhnya (`_isMissionSheetOpen = false`), memunculkan pil melayang kompak di bagian bawah layar (`ValueKey('reopen-mission-sheet-pill')`) bertuliskan `"Lihat Waypoint #${currentWp.number}: ${currentWp.title} ^"`.
   - Sheet otomatis dibuka kembali (`_isMissionSheetOpen = true`) saat berganti waypoint atau berganti stage misi.
   - Konten sheet `nearWaypoint` dan `waypointVerified` menggunakan layout yang fleksibel dan bebas overflow dengan tombol utama yang selalu responsif.
   - Gesture overlay transparan `Positioned.fill` yang sebelumnya memblokir interaksi peta telah dihapus, sehingga kanvas peta OSM di belakang sheet bebas digeser (pan) dan di-zoom (pinch).
   - Jarak elevated button / pil "Lihat Destinasi terdekat" (`ExplorationNearDestinationsPill`) dan atribusi OSM dinaikkan ke `bottom: 114` sehingga memberikan jarak visual yang nyaman dan rapi di atas floating navbar.

2. **Penggantian Peta Misi ke OSM (`FlutterMap`) dengan 5 Koordinat Waypoint Borobudur**:
   - `ExplorationBorobudurSchematicMap` dikonfigurasi menggunakan `FlutterMap` dengan `tileLayerBuilderProvider` (OpenStreetMap Carto standar) dan atribusi `'© OpenStreetMap contributors'`.
   - Mengambil langsung 5 koordinat waypoint Borobudur SSOT:
     - WP #1 (`Gerbang Utama`): `-7.607874, 110.205500`
     - WP #2 (`Relief Barat`): `-7.609400, 110.203751`
     - WP #3 (`Relief Karmawibhangga`): `-7.607874, 110.201800`
     - WP #4 (`Stupa Utama`): `-7.606300, 110.203751`
     - WP #5 (`Taman Aksobya`): `-7.607200, 110.203100`
   - `PolylineLayer` 3 warna:
     - Garis hijau (`AppColors.successGreen`, lebar 4.5) menghubungkan segmen waypoint yang telah selesai.
     - Garis biru (`AppColors.brandBlue`, lebar 4.5) menghubungkan lokasi pengguna ke waypoint aktif.
     - Garis abu-abu (`AppColors.slateBorder`, lebar 3.5) menghubungkan waypoint aktif ke waypoint berikutnya yang masih terkunci.
   - `MarkerLayer` merender:
     - Waypoint selesai: lingkaran hijau `AppColors.successGreen` dengan centang putih + pil nama putih.
     - Waypoint aktif: lingkaran ungu `AppColors.mapPinMission` dengan bendera putih (`active-waypoint-marker-${wp.number}`) + pil ungu + kapsul jarak gelap (`active-waypoint-distance-pill`) menempel di bawah pin.
     - Waypoint terkunci: lingkaran putih berborder abu dengan ikon gembok `Icons.lock_outline_rounded`.
     - Marker lokasi pengguna (`ExplorationUserMarker`).
     - Tiga tombol kontrol melayang di kanan atas: `schematic-my-location-button`, `schematic-layers-button`, dan `active-mission-waypoint-list-button` ber-badge angka waypoint aktif.
   - Mengetuk marker waypoint aktif atau kapsul jarak memicu transisi geofence ke stage `nearWaypoint`.
   - Interaksi peta mendukung gestur geser (pan) dan zoom (pinch) secara penuh via `InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate)` dengan rentang `minZoom: 13.0` dan `maxZoom: 19.0`.

3. **Kapsul Radius Check-in 100 m & Kapsul Jarak Menempel Presisi**:
   - Pada `ExplorationMapView` dan `ExplorationNavigationView`, marker lingkaran radius check-in 100 m ditempatkan *sebelum* pin destinasi di dalam daftar marker dan dibungkus `IgnorePointer` agar tidak menghalangi event sentuhan pada pin maupun kanvas peta.
   - Pin destinasi dan kapsul jarak (`"✓ 40 m"` / `"100 m"`) disatukan ke dalam satu `Marker` terpadu menggunakan penataan pixel-based vertikal (`top: 70`), sehingga posisi kapsul selalu menempel presisi di bawah pin destinasi pada semua tingkat zoom tanpa drift koordinat.

4. **Logika Transisi State saat Tiba di Destinasi Lain**:
   - Field `activeArrivedDestinationId` ditambahkan ke `ExplorationState` untuk melacak destinasi aktif tempat kedatangan pengguna.
   - Method `markArrivedAtDestination(destinationId)` di `ExplorationViewModel` mencatat ID destinasi yang dikunjungi dan jika destinasi tersebut bukan Candi Borobudur, variasi beranda diatur kembali ke `HomeVariation.main`.
   - `ExplorationDetailSheet` memeriksa `activeArrivedDestinationId == destination.id`: jika pengguna tiba di destinasi lain (seperti Candi Pawon), banner tiba Candi Borobudur tidak muncul dan tombol utama menampilkan `"Mulai Rute"` standar.

5. **Matriks Pengujian Tambahan (Tahap E3.1 — T163 s/d T166)**:

| ID Tes | Nama Pengujian | Target Komponen | Ekspektasi |
|---|---|---|---|
| **T163** | `Bottom sheet Misi Berjalan dapat diciutkan/ditutup via gestur drag ke bawah atau tap peta, dan reopened via pil melayang` | `ExplorationActiveMissionView` | Memverifikasi bottom sheet misi aktif dibungkus `DraggableScrollableSheet` dengan drag handle native, dapat diciutkan ke bawah via drag atau tap kanvas peta, memunculkan pil melayang `"Lihat Waypoint #1: Gerbang Utama ^"`, dan membuka kembali sheet saat pil diketuk tanpa perlu tombol aksi terpisah. |
| **T164** | `Kanvas peta Misi Berjalan menggunakan FlutterMap dengan tile layer dan 5 marker waypoint di koordinat Borobudur` | `ExplorationBorobudurSchematicMap` | Memverifikasi kanvas peta misi berjalan menggunakan `FlutterMap` dengan tile layer OSM, pan/zoom interaktif, dan merender 5 marker waypoint (`mission-schematic-waypoint-marker-1` s/d `5`) pada koordinat Borobudur yang valid. |
| **T165** | `Kapsul radius check-in 100 m dan kapsul jarak pada pin destinasi ter-anchor pixel-based dalam satu marker terpadu` | `ExplorationNavigationView` / `ExplorationMapView` | Memverifikasi lingkaran radius 100 m dibungkus `IgnorePointer` dan kapsul jarak serta pin destinasi disatukan secara pixel-based (`top: 70`) dalam satu marker kompak tanpa pergeseran posisi. |
| **T166** | `Transisi activeArrivedDestinationId saat tiba di destinasi lain mengatur HomeVariation.main dan menyembunyikan banner tiba Borobudur` | `ExplorationViewModel` / `ExplorationDetailSheet` | Memverifikasi kedatangan di destinasi lain (Candi Pawon) mencatat `activeArrivedDestinationId = 'candi-pawon'`, mengembalikan `HomeVariation.main`, menyembunyikan banner tiba Borobudur, dan merender tombol `'Mulai Rute'`. |

