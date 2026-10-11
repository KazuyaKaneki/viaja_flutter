---
trigger: always_on
---

Viaja Color Rules

Aturan ini berlaku di semua modul dan semua sesi. Mockup Figma adalah sumber kebenaran warna, kecuali pengecualian yang tertulis di bagian Pengecualian.

1. Token

- Dilarang menulis Color(0x...) atau Colors.xxx langsung di widget.
- Semua warna diambil dari AppColors atau ThemeExtension. Jika token belum ada, buat token baru lebih dulu, baru dipakai.
- Token bersifat semantik, bukan per halaman: brandBlue, success, reward, streak, social, rarity, info, neutral.
- Token per tier liga: tierBronze, tierSilver, tierGold.
- Token kesulitan: difficultyEasy, difficultyMedium, difficultyHard.
- Token rarity: rarityCommon, rarityRare, rarityEpic, rarityLegendary.
- Nilai hex yang belum dikonfirmasi dari Figma harus ditandai sebagai estimasi di progress.txt dan ditanyakan ke saya.

2. Arti warna (tetap)

- Biru brand: aksi utama, header, tab dan filter aktif, link.
- Hijau: selesai atau berhasil.
- Amber: XP dan reward.
- Oranye: streak.
- Pink: progres sosial (stempel, postingan).
- Ungu: lencana dan rarity.
- Cyan: aksen pada permukaan gelap (hero event).
- Abu-abu: hanya untuk status Common, terkunci, atau netral.

3. Pola chip dan lencana

- Latar pastel (warna 10 sampai 15 persen opacity) dengan teks atau ikon dari rumpun warna yang sama tetapi lebih tua.
- Dilarang teks berwarna polos tanpa chip untuk waypoint, durasi, kesulitan, rarity, XP, dan lencana.
- Semua chip memakai satu widget reusable agar bentuk dan padding seragam.

4. Header

- Header setiap modul utama berwarna biru brand dan memakai widget atau token yang sama dengan modul Home.

5. Hero card

- Home: hero card dipakai untuk status lokasi. Biru gradient untuk "Terdekat darimu", hijau gradient untuk "Di lokasi". Event hanya row putih sekunder.
- Hub Misi: hero card event berlatar navy/indigo gelap (#1B1840 ke #2B2160), aksen cyan (#22D3EE), badge "EVENT AKTIF" outline oranye dengan latar transparan, timer putih, tombol putih dengan teks navy.
- Hero event tidak boleh memakai biru brand, hijau, atau warna kartu liga.

6. Kartu liga

- Warna berbasis tier, diambil dari token tier.
- Liga Perak: gradient perak bernuansa biru-abu, teks slate gelap, border 1px perak lebih gelap, shadow lembut biru-abu.
- Latar halaman #F4F7FB agar kartu tidak kontras keras dengan putih.

7. Pengecualian dari mockup (keputusan desain sengaja)

- Kartu liga memakai warna perak berbasis tier, bukan ungu seperti di Figma. Jangan dikembalikan ke ungu.

8. Misi terkunci

- Foto grayscale dengan ikon gembok, judul diredam, teks syarat level berwarna abu dengan ikon gembok.

9. Verifikasi

- Sebelum selesai, cari Color(0x dan Colors. di folder presentation dan pastikan tidak ada di widget.
- Jalankan flutter analyze tanpa warning.

10. Pengecualian modul Event

- Semua layar modul Event (carousel, list, leaderboard, clue, scan, kode manual, hadiah, ketentuan) memakai tema gelap penuh sesuai Figma. Header tidak memakai biru brand.
- Latar navy gelap, aksen cyan, dan aksen amber dibuat sebagai token AppColors dengan awalan event. Dilarang hardcode.
- Nilai hex dari Figma yang belum dikonfirmasi ditandai estimasi di progress.txt.
- Pengecualian ini hanya berlaku untuk modul Event. Home, Hub Misi, dan Search tetap mengikuti aturan lain di file ini.
- Layar Event dibuka di atas navbar dan status bar memakai ikon terang.