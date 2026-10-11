---
trigger: always_on
---

Viaja Project Introduction

Viaja adalah aplikasi mobile Flutter bertema wisata dan gamifikasi (misi, XP, streak, liga, lencana). Bahasa antarmuka: Indonesia.

Status modul
- Selesai: welcome, splash, login, Home (4 state), Hub Misi, Search dan
  Detail Destinasi (milik teman, sebagian disesuaikan UI), modul Event
  (carousel, list, clue, scan simulasi, kode manual, klasemen, hadiah,
  ketentuan, menu demo).
- Sedang dikerjakan: Feeds-Module.

Keputusan penting
- Event dan misi adalah konsep berbeda.
- Data masih dummy lewat repository berinterface. Backend belum ada.
- Menu demo Event hanya tampil di mode debug (DemoConfig).
- Model memakai kelas Dart immutable biasa, tanpa freezed.

Sumber kebenaran desain
- Projek Figma saya. Jika bisa membaca Figma langsung, gunakan itu. Jika tidak, minta saya mengirim export frame. Jangan menebak desain dari ingatan.

Prioritas aturan
- Jika architecture.md bertentangan dengan rules.md, rules.md menang. Gunakan Riverpod untuk state management dan dependency injection, bukan ChangeNotifier atau Cubit. Prinsip layering MVVM di architecture.md tetap dipakai.
- Aturan warna ada di colors.md dan selalu berlaku.

Cara bekerja
- Jika ada yang kurang jelas, tanya dulu sebelum mengubah apa pun.
- Sebelum mengubah kode, tampilkan tabel: elemen, Figma, kode sekarang, perbaikan. Tunggu persetujuan saya.
- Kerjakan satu modul per sesi.
- Jangan mengubah layout di luar bagian yang disebut dalam tugas.
- Jangan menulis komentar di kode.
- Baca dan perbarui progress.txt sesuai progress.md.