# Test Viaja

Semua test dikelompokkan per fitur di `test/features/<fitur>/`, sehingga saat mengerjakan satu fitur cukup menjalankan folder fitur itu.

| Folder | Isi |
| --- | --- |
| `app/` | Smoke test aplikasi, Home dasar, izin, navbar (dulu `widget_test.dart`) |
| `auth/` | Login, register, OTP, sesi |
| `event/` | View model event, layar Event/Ekspedisi, scanner, klasemen, hadiah, skenario demo, API event |
| `exploration/` | Peta, sheet detail, misi aktif, repository, API eksplorasi (`presentation/exploration_test_harness.dart` berisi helper bersama) |
| `feeds/` | Modul Feeds, bagikan lencana, API feeds |
| `home/` | Hub Misi, notifikasi, scan QR, hero event, rekomendasi |
| `journey/`, `league/`, `streak/` | Jarak Tempuh, Liga, Streak |
| `mission_history/` | Riwayat Misi, lencana misi, skala pin terhadap zoom |
| `profile/` | Repository, view model, UI profil, pengikut |
| `search/` | Search, detail destinasi, katalog destinasi |

Perintah yang sering dipakai:

```bash
flutter test test/features/event
flutter test test/features/exploration/presentation/exploration_main_view_part03_test.dart
flutter test --plain-name "T156"
flutter test
```

Gunakan `flutter test` penuh sebelum commit atau setelah mengubah kode bersama (`lib/core`, model domain, repository).
