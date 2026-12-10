# System Design

## 1. Tujuan dan ruang lingkup

Aplikasi Flutter untuk Student: melihat course, membuka detail, memilih lesson, dan menonton video. Tidak ada aplikasi Admin, login, atau backend sungguhan. Data course berasal dari mock API (static JSON) yang berada di belakang abstraksi repository, sehingga bisa diganti API asli tanpa mengubah UI.

## 2. Komponen utama

```mermaid
flowchart TB
    subgraph Presentation
        Pages["Pages dan Widgets"]
        Providers["Riverpod Providers"]
    end
    subgraph Domain
        UseCases["Use Cases: GetCourses, GetCourseDetail"]
        RepoIface["CourseRepository (abstract)"]
        Entities["Entities: Course, Lesson"]
    end
    subgraph Data
        RepoImpl["CourseRepositoryImpl"]
        DS["CourseDataSource (abstract)"]
        Mock["CourseMockDataSource (assets/mock/courses.json)"]
        Remote["CourseRemoteDataSource (Dio)"]
        Models["Models: CourseModel, LessonModel"]
    end
    Core["Core: error, network, router, theme, widgets"]

    Pages --> Providers
    Providers --> UseCases
    UseCases --> RepoIface
    RepoImpl -. implements .-> RepoIface
    RepoImpl --> DS
    Mock -. implements .-> DS
    Remote -. implements .-> DS
    DS --> Models
    Models -. extends .-> Entities
    Pages --> Core
    RepoImpl --> Core
```

### Aturan dependensi

`presentation -> domain <- data`

- **Domain** tidak mengimpor Flutter, Dio, maupun Riverpod. Isinya hanya entity, kontrak repository, dan use case.
- **Data** mengimplementasikan kontrak domain dan satu-satunya layer yang mengenal format JSON dan Dio.
- **Presentation** hanya memanggil use case. Pengecualian yang disengaja: `course_dependencies.dart` (composition root) mengenal data layer untuk merangkai dependency.
- **Fitur `player`** memakai entity `Lesson` dan provider detail course dari fitur `course`. Fitur ini hanya memiliki layer presentation karena tidak punya data sendiri.

## 3. Alur data

```
Page -> Provider (FutureProvider) -> UseCase -> Repository (abstract)
     -> RepositoryImpl -> DataSource (mock atau remote) -> Model -> Entity
```

Error mengalir ke arah sebaliknya: data source melempar exception atau `Failure`, `CourseRepositoryImpl` memetakannya lewat `mapToFailure`, lalu provider membungkusnya sebagai `AsyncError`, dan UI menampilkan `ErrorView`.

## 4. State management (Riverpod)

| Provider | Tipe | Fungsi |
|---|---|---|
| `courseDataSourceProvider` | `Provider` | Memilih data source (mock atau remote). Satu-satunya titik penggantian saat migrasi |
| `courseRepositoryProvider` | `Provider` | Menyediakan `CourseRepositoryImpl` |
| `getCoursesProvider`, `getCourseDetailProvider` | `Provider` | Use case |
| `courseListProvider` | `FutureProvider.autoDispose` | Daftar course |
| `courseDetailProvider` | `FutureProvider.autoDispose.family` (per `courseId`) | Detail course beserta lesson |
| `videoControllerProvider` | `Provider.autoDispose.family` (per `Lesson`) | `VideoPlayerController`, di-dispose otomatis |
| `mockScenarioProvider` | `NotifierProvider` | Skenario simulasi mock (debug) |
| `dioProvider`, `connectivityServiceProvider` | `Provider` | Dependensi jaringan |
| `appRouterProvider` | `Provider` | Instance `GoRouter` |

Catatan Riverpod 3: auto-retry bawaan dinonaktifkan di `ProviderScope(retry: ...)` agar state error langsung tampil, bukan tertahan di loading saat percobaan ulang.

Penanganan `AsyncValue` dipusatkan di widget `AsyncValueView`:

| Kondisi | Tampilan |
|---|---|
| Loading awal, atau retry setelah error | `LoadingView` |
| Refresh saat data sudah ada | Data lama tetap tampil |
| Error | `ErrorView` dengan tombol "Coba lagi" (ikon khusus untuk error koneksi) |
| Data | Konten halaman |

## 5. Routing (`go_router`)

| Path | Nama | Halaman |
|---|---|---|
| `/courses` | `courses` | `CourseListPage` |
| `/courses/:courseId` | `course-detail` | `CourseDetailPage` |
| `/courses/:courseId/lessons/:lessonId` | `lesson-player` | `LessonPlayerPage` |

Rute bersarang membentuk back stack List, Detail, Player. Berpindah lesson di halaman player tidak mengganti route: lesson aktif disimpan sebagai state halaman, sehingga transisi mulus dan tombol back tetap kembali ke detail course.

## 6. Penanganan error

Hierarki `Failure` (sealed class) membawa pesan siap tampil:

| Failure | Sumber |
|---|---|
| `NetworkFailure` | Timeout, koneksi gagal, tidak ada internet |
| `NotFoundFailure` | HTTP 404 atau course tidak ditemukan |
| `ServerFailure` | Respons error lain dari server |
| `ParsingFailure` | JSON tidak sesuai kontrak (`FormatException`, `TypeError`) |
| `UnknownFailure` | Error lain |

`mapToFailure` (di `core/error`) memetakan error Dio dan parsing ke `Failure`, sehingga domain dan UI tidak mengenal Dio. Timeout Dio: connect 10 detik, receive 15 detik.

## 7. Pengelolaan lifecycle video

- `videoControllerProvider` membuat `VideoPlayerController` dan mendaftarkan `ref.onDispose(controller.dispose)`. Karena `autoDispose`, controller di-dispose ketika halaman ditutup atau lesson diganti.
- `VideoPlayerView` meng-initialize controller, membuat `ChewieController` miliknya sendiri, dan men-dispose-nya di `dispose()`.
- Error saat memutar (mis. koneksi putus) ditangkap lewat listener `controller.value.hasError` dan dialihkan ke satu UI error dengan tombol coba lagi. Retry meng-invalidate provider sehingga controller baru dibuat.
- Video di-pause otomatis ketika aplikasi masuk background (`WidgetsBindingObserver`).
- `GlobalObjectKey(controller)` menjaga state view saat layout berpindah (rotasi atau fullscreen), sehingga video tidak mulai dari awal.

## 8. Alasan pemilihan package

| Package | Alasan |
|---|---|
| `flutter_riverpod` | Diutamakan pada brief. `AsyncValue` memetakan loading, error, dan data secara eksplisit; `autoDispose` cocok untuk mengelola lifecycle controller video; mudah dioverride saat test |
| `go_router` | Routing deklaratif dengan path parameter dan rute bersarang yang menghasilkan back stack yang benar |
| `dio` | Timeout, interceptor, dan klasifikasi error (`DioExceptionType`) lebih lengkap daripada `http` |
| `video_player` | Paket resmi Flutter (ExoPlayer di Android), mendukung streaming langsung dari URL, lebih baik daripada alur download lalu putar |
| `chewie` | Kontrol play, pause, seek, fullscreen, dan kecepatan putar siap pakai di atas `video_player` sehingga waktu fokus ke arsitektur dan penanganan state |
| `connectivity_plus` | Mendeteksi tidak adanya koneksi sebelum memanggil API (dipakai `CourseRemoteDataSource`) |
| `cached_network_image` | Cache thumbnail serta placeholder dan error widget |
| `equatable` | Value equality pada entity tanpa code generation; juga dipakai sebagai kunci family provider |
| `mocktail` | Mocking untuk unit test tanpa code generation |

Code generation (`freezed`, `riverpod_generator`) sengaja tidak dipakai agar setup ringan dan alur build sederhana.

## 9. Pengujian

| Jenis | Cakupan |
|---|---|
| Unit | `mapToFailure`, `formatDuration`, parsing model, `CourseRepositoryImpl`, `CourseMockDataSource` per skenario |
| Provider | `courseListProvider` dan `courseDetailProvider` (data, error, invalidate) |
| Widget | List (loading, data, empty, error plus retry, overflow pada judul panjang), detail (data, empty, error, not found), navigasi List ke Detail, halaman player untuk lesson yang tidak ada |
| Manual | Pemutaran video: play, pause, seek, fullscreen, ganti lesson, pause di background, error koneksi |
