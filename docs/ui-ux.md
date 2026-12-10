# UI/UX

Dokumen ini mencatat keputusan desain untuk halaman yang benar-benar diimplementasikan. Tidak ada template desain dari pihak lain; semua ditentukan sendiri.

## 1. Prinsip

- **Sederhana dan konsisten:** Material 3, satu seed color, satu set spacing, komponen yang dipakai ulang.
- **Setiap layar punya empat kondisi:** loading, data, kosong, dan error, dengan tampilan yang seragam.
- **Fokus pada tontonan:** video selalu berada di bagian paling atas (atau kiri pada layar lebar) dan daftar lesson tetap terlihat untuk berpindah lesson.

## 2. Warna, tipografi, spacing

| Aspek | Keputusan |
|---|---|
| Skema warna | Material 3 `ColorScheme.fromSeed`, seed `#2563EB` (biru) |
| Tema | Terang dan gelap, mengikuti pengaturan sistem (`ThemeMode.system`) |
| Tipografi | Typography default Material 3. Judul detail `headlineSmall`, judul lesson `titleLarge`, judul kartu `titleMedium`, isi `bodyLarge`/`bodyMedium`, info sekunder `bodySmall` |
| Spacing | Token `AppSpacing`: xs 4, sm 8, md 16, lg 24, xl 32 |
| Radius | 16 (thumbnail pada halaman detail) |

## 3. Komponen yang dipakai ulang

| Komponen | Fungsi |
|---|---|
| `CourseCard` | Kartu horizontal: thumbnail, judul (maks 2 baris), instruktur, jumlah lesson |
| `CourseThumbnail` | Gambar jaringan dengan placeholder dan ikon fallback saat gagal |
| `LessonTile` | Baris lesson: nomor urut, judul, durasi, ikon; mendukung status terpilih |
| `LoadingView`, `EmptyView`, `ErrorView` | Tiga state standar; `ErrorView` memiliki tombol "Coba lagi" dan aman dipakai di area sempit (bisa di-scroll) |
| `AsyncValueView` | Memilih tampilan loading, error, atau data dari `AsyncValue` |
| `VideoPlayerView` | Loading video, error video, dan player (Chewie) |

## 4. Perilaku responsif

| Layar | Perilaku |
|---|---|
| Daftar course | Grid dengan `maxCrossAxisExtent` 560: 1 kolom di ponsel, 2 kolom atau lebih di tablet dan landscape. Tinggi sel mengikuti skala font sistem (dibatasi 1,0 sampai 1,4) agar judul panjang tidak overflow |
| Detail course | Konten dibatasi lebar maksimum 720 dan dipusatkan pada layar lebar |
| Player | Lebar kurang dari 720: video di atas, daftar lesson di bawah. Lebar 720 atau lebih (tablet dan ponsel landscape): video di kiri, panel lesson selebar 360 di kanan |
| Fullscreen | Ditangani Chewie; state dan posisi video dipertahankan saat keluar |

## 5. State per layar

| Layar | Loading | Kosong | Error |
|---|---|---|---|
| Daftar course | "Memuat course..." | "Belum ada course yang tersedia." | Pesan sesuai jenis `Failure`, ikon wifi mati untuk koneksi, tombol Coba lagi |
| Detail course | "Memuat detail course..." | "Belum ada lesson untuk course ini." | Sama seperti di atas |
| Player (data course) | "Memuat lesson..." | "Lesson tidak ditemukan." | Sama seperti di atas |
| Player (video) | "Memuat video..." | - | "Video tidak dapat dimuat..." atau "Terjadi kesalahan saat memutar video...", tombol Coba lagi |

## 6. Wireframe

### Daftar course (ponsel)

```
+--------------------------------+
| Daftar Course              [🐞]|
+--------------------------------+
| +------+ Dasar Pemrograman     |
| | img  | Dart                  |
| |      | Rina Wijaya           |
| +------+ ▷ 3 lesson            |
|                                |
| +------+ Flutter untuk         |
| | img  | Pemula                |
| |      | Budi Santoso          |
| +------+ ▷ 3 lesson            |
|   ...                          |
+--------------------------------+
```

Ikon bug hanya tampil pada mode debug.

### Detail course

```
+--------------------------------+
| <  Detail Course           [🐞]|
+--------------------------------+
| +----------------------------+ |
| |        thumbnail 16:9      | |
| +----------------------------+ |
| Dasar Pemrograman Dart         |
| Instruktur: Rina Wijaya        |
|                                |
| Pelajari fondasi bahasa Dart...|
|                                |
| Daftar Lesson (3)              |
| (1) Pengenalan Dart...  9:56 ▷ |
| (2) Fungsi dan Alur...  0:15 ▷ |
| (3) Dasar OOP...        0:15 ▷ |
+--------------------------------+
```

### Player (ponsel, portrait)

```
+--------------------------------+
| <  Pengenalan Dart...      [⌂] |
+--------------------------------+
| +----------------------------+ |
| |      VIDEO 16:9            | |
| |  ▶  ━━━━●━━━━━━  [⛶]      | |
| +----------------------------+ |
| Pengenalan Dart dan Variabel   |
| Dasar Pemrograman Dart •       |
| Lesson 1 dari 3                |
| ------------------------------ |
| (1) Pengenalan Dart...  9:56 ≡ |  <- terpilih
| (2) Fungsi dan Alur...  0:15 ▷ |
| (3) Dasar OOP...        0:15 ▷ |
+--------------------------------+
```

### Player (layar lebar atau landscape)

```
+------------------------------------------------------+
| <  Pengenalan Dart...                            [⌂] |
+--------------------------------+---------------------+
|                                | Pengenalan Dart...  |
|        VIDEO 16:9              | Lesson 1 dari 3     |
|                                |---------------------|
|                                | (1) Pengenalan  ≡   |
|                                | (2) Fungsi      ▷   |
|                                | (3) Dasar OOP   ▷   |
+--------------------------------+---------------------+
```

## 7. Screenshot aplikasi

Tambahkan tangkapan layar aplikasi yang berjalan ke folder `docs/screenshots/` lalu tautkan di sini.

<!-- TODO: ganti dengan screenshot sebenarnya -->

| Layar | Berkas |
|---|---|
| Daftar course | `docs/screenshots/course-list.jpeg` |
| Detail course | `docs/screenshots/course-detail.jpeg` |
| Player | `docs/screenshots/lesson-player.jpeg` |
| State error | `docs/screenshots/error-state.jpeg` |
| State kosong | `docs/screenshots/empty-state.jpeg` |

## 8. Aksesibilitas

- Tombol ikon memiliki `tooltip` ("Daftar course", "Skenario mock").
- Tata letak mengikuti ukuran font sistem dan sudah diuji dengan skala 1,3 (tidak overflow).
- Warna diambil dari `ColorScheme` sehingga kontras mengikuti tema terang dan gelap Material 3.
