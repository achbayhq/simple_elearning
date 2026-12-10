# Simple E-Learning (Flutter)

Aplikasi E-Learning sederhana untuk **Student**: melihat daftar course, membuka detail course, memilih lesson, dan menonton video lesson.
Dibuat sebagai *technical assessment* Flutter Developer (Track B).

## Fitur

| Fitur | Keterangan |
|---|---|
| Course list | Daftar course (thumbnail, judul, instruktur, jumlah lesson), pull-to-refresh, layout adaptif |
| Course detail | Thumbnail, deskripsi, instruktur, dan daftar lesson berikut durasinya |
| Lesson selection | Tap lesson untuk membuka player; lesson lain bisa dipilih langsung dari daftar di bawah/samping video |
| Video streaming | Video diputar langsung dari URL (streaming), tanpa download penuh |
| Player control | Play, pause, seek, fullscreen, kecepatan putar; state loading dan error dengan tombol coba lagi |
| Navigasi | Kembali ke detail/daftar course lewat tombol back, serta ikon "Daftar course" di halaman player |
| State handling | Loading, empty, error, dan koneksi gagal di setiap layar |

## Tech Stack

| Kebutuhan | Package | Versi (pubspec) |
|---|---|---|
| State management | `flutter_riverpod` | ^3.3.2 |
| Routing | `go_router` | ^17.2.3 |
| Networking | `dio` | ^5.11.1 |
| Video | `video_player`, `chewie` | ^2.14.1, ^1.18.1 |
| Koneksi | `connectivity_plus` | ^7.3.2 |
| Gambar | `cached_network_image` | ^3.4.1 |
| Value equality | `equatable` | ^3.0.0 |
| Testing | `flutter_test`, `mocktail` | - |

Alasan pemilihan package ada di [docs/system-design.md](docs/system-design.md#alasan-pemilihan-package).

## Requirement

- Flutter **3.50.2** (stable) dengan Dart 3.14.2
- **JDK 17 atau lebih baru** (dikembangkan dengan JDK 21). Template Android Flutter 3.50 memerlukan Gradle 9.3.1 ke atas, sudah termasuk di dalam folder `android/`
- Android SDK (compileSdk 35 atau lebih baru) melalui Android Studio
- Perangkat Android atau emulator dengan **koneksi internet** (video dan thumbnail diambil dari URL publik)
- Git

Cek lingkungan:

```bash
flutter doctor -v
```

Jika build Android gagal karena versi Java, arahkan Flutter ke JDK yang sesuai:

```bash
flutter config --jdk-dir "<path-ke-jdk-21>"
```

## Instalasi

```bash
git clone <url-repository>
cd simple_elearning
flutter pub get
```

## Konfigurasi

Tidak ada file `.env` atau API key. Data course dibaca dari mock API berupa static JSON:

- Data: [`assets/mock/courses.json`](assets/mock/courses.json)
- Bentuk respons dan cara menggantinya dengan API sebenarnya: [docs/data-model.md](docs/data-model.md)

## Menjalankan

```bash
flutter run
```

Pilih perangkat Android saat diminta.

**Akun demo:** tidak ada. Aplikasi hanya untuk Student dan tidak memiliki login.

### Menu skenario mock (khusus mode debug)

Di AppBar tersedia ikon bug yang hanya muncul saat `flutter run` (mode debug). Menu ini memaksa data mock menghasilkan kondisi tertentu agar penanganan state mudah didemokan:

| Pilihan | Efek |
|---|---|
| Normal | Data tampil seperti biasa |
| Data kosong | Daftar course dan lesson kosong |
| Error server | Memunculkan error server dengan tombol coba lagi |
| Tanpa koneksi | Memunculkan error koneksi dengan tombol coba lagi |

## Pengujian

```bash
flutter analyze
flutter test
flutter test --coverage
```

Cakupan test: unit test (pemetaan error, format durasi, parsing model, repository, data source mock), test provider Riverpod, dan widget test (list, detail, navigasi, state loading/empty/error). Pemutaran video tidak diuji otomatis, lihat [docs/assumptions-limitations.md](docs/assumptions-limitations.md).

## Struktur Folder

```
lib/
├── main.dart, app.dart
├── core/                      # dipakai lintas fitur
│   ├── constants/  error/  network/  router/  theme/  utils/  widgets/
└── features/
    ├── course/
    │   ├── domain/            # entity, repository (abstract), use case
    │   ├── data/              # model, data source (mock dan remote), repository impl
    │   └── presentation/      # provider, page, widget
    └── player/
        └── presentation/      # provider controller video, page, widget player
assets/mock/courses.json
docs/                          # dokumentasi desain
test/                          # unit, provider, dan widget test
```

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [docs/system-design.md](docs/system-design.md) | Komponen, arsitektur layer, alur data, state management, alasan package |
| [docs/data-model.md](docs/data-model.md) | Model data, kontrak API, cara mengganti mock dengan API asli |
| [docs/flow-diagrams.md](docs/flow-diagrams.md) | Flowchart dan sequence diagram (course/lesson dan pemutaran video) |
| [docs/ui-ux.md](docs/ui-ux.md) | Keputusan visual, komponen, perilaku responsif, wireframe |
| [docs/assumptions-limitations.md](docs/assumptions-limitations.md) | Asumsi, keterbatasan, dan bagian yang belum selesai |

## Pemenuhan Kriteria Assessment

| Kriteria (Track B) | Implementasi |
|---|---|
| Course list | `CourseListPage`, `CourseCard` |
| Course detail | `CourseDetailPage`, `LessonTile` |
| Lesson selection | Tap lesson di detail, atau di daftar pada halaman player |
| Video streaming/view | `video_player` memutar langsung dari URL |
| Player control | `chewie` (play, pause, seek, fullscreen) |
| Navigation | `go_router` dengan rute bersarang |
| Loading, empty, error, koneksi gagal | `AsyncValueView`, `LoadingView`, `EmptyView`, `ErrorView`, hierarki `Failure` |
| Controller dikelola benar | `videoControllerProvider` (`autoDispose`), pause saat app ke background |
| State management | Riverpod |
| Arsitektur | Feature-first clean architecture (domain, data, presentation) |
| Mock API terdokumentasi | [docs/data-model.md](docs/data-model.md) |
