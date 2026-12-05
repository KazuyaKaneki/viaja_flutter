# Rilis APK Viaja

Identitas app:

| Item | Nilai |
|---|---|
| Package | `com.vivid.viaja` |
| Nama | Viaja |
| Ikon | dibuat dari `assets/images/logo.png` (logo v-pin), termasuk ikon adaptive Android 8+ |

## Build APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.domainmu.id
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

- `API_BASE_URL` **wajib** dan harus `https`. Tanpa itu, APK rilis hanya menampilkan layar "Konfigurasi server belum lengkap".
- Versi diambil dari `version:` di `pubspec.yaml` (misalnya `1.0.1+2`). Naikkan angka setelah `+` setiap kali merilis, supaya APK baru bisa memperbarui yang lama.

## Kunci tanda tangan

APK rilis ditandatangani dengan `android/viaja-release.jks`. Password-nya ada di `android/key.properties`:

```
storePassword=...
keyPassword=...
keyAlias=viaja
storeFile=viaja-release.jks
```

Kedua file **tidak masuk git**. Simpan cadangannya di tempat aman (misalnya password manager atau drive pribadi). Kalau hilang, APK berikutnya tidak bisa memperbarui APK yang sudah terpasang, sehingga pengguna harus menghapus app dulu.

Kalau `key.properties` tidak ada, build rilis tetap jalan tetapi memakai kunci debug, dan Gradle menampilkan peringatan.

## Data contoh

Build rilis tidak menampilkan data contoh apa pun:
- tidak ada event demo, feed, profil contoh, rating karangan, atau waypoint bawaan;
- layar menampilkan data server, atau keadaan kosong seperti "Belum ada event yang berjalan".

Untuk melihat perilaku itu saat debug dengan server lokal:

```bash
flutter run --dart-define=SAMPLE_DATA=false
```

## Cek sebelum membagikan APK

1. Buka app, lalu daftar atau login ke server produksi.
2. Pastikan foto dan ulasan tampil dengan URL `https`.
3. Coba ubah password dari Profil → Ubah Password. Sekarang ini benar-benar mengubah password di server.
