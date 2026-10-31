# Clickable & Ripple Interaction Rules

Aturan interaksi elemen yang dapat diklik (clickable) pada seluruh modul aplikasi:

1. **Efek Ripple Wajib untuk Elemen Clickable**
   - Setiap elemen yang dapat diklik (kartu, tile daftar, chip filter, tombol kustom, foto interaktif) **wajib** memberikan umpan balik visual sentuhan berupa efek ripple (splash Material).
   - Gunakan `InkWell` untuk membuat area sentuh dengan efek ripple.

2. **Dukungan Widget Material**
   - Agar ripple `InkWell` terlihat di atas container atau kartu yang memiliki warna latar / dekorasi, pastikan `InkWell` berada di dalam widget `Material` (misalnya `Material(color: AppColors.cardWhite, borderRadius: ..., child: InkWell(...))`) atau gunakan `Material(color: AppColors.transparent, child: InkWell(...))` di dalam `Stack`/`Container`.
   - Selalu atur `borderRadius` pada `InkWell` agar sesuai dengan kelengkungan sudut container sehingga ripple tidak meluber keluar border radius.

3. **Gunakan Tombol Standar untuk Aksi Tombol**
   - Jika elemen clickable adalah sebuah tombol aksi (misalnya tombol "Mulai Misi", "Kirim", "Simpan", "Batal", ikon aksi), prioritaskan menggunakan widget tombol Flutter:
     * `ElevatedButton` / `FilledButton` untuk aksi primer
     * `OutlinedButton` untuk aksi sekunder ber-border
     * `TextButton` untuk tautan teks / aksi flat
     * `IconButton` untuk tombol ikon bulat
   - Semua widget tombol ini secara otomatis menyertakan efek ripple dan standar aksesibilitas Material.

4. **Larangan GestureDetector untuk Aksi Tap Sederhana**
   - **Dilarang** menggunakan `GestureDetector(onTap: ...)` untuk kartu, tombol, atau item daftar clickable tanpa indikator ripple.
   - `GestureDetector` hanya diperbolehkan untuk gesture khusus non-tap murni (misalnya: drag handle bottom sheet, pan/zoom peta, swipe kustom yang tidak memiliki state tap).

