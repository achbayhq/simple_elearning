# Model Data dan Kontrak API

Aplikasi tidak memakai database lokal. Model data berupa entity domain yang dipetakan dari respons JSON, sehingga dokumen ini memuat diagram kelas (pengganti ERD) dan kontrak API.

## 1. Diagram kelas

```mermaid
classDiagram
    class Course {
        +String id
        +String title
        +String description
        +String thumbnailUrl
        +String instructor
        +int lessonCount
        +List~Lesson~ lessons
    }
    class Lesson {
        +String id
        +String title
        +int order
        +int durationSeconds
        +String videoUrl
        +Duration duration
    }
    class CourseModel {
        +fromJson(json)
        +copyWith()
    }
    class LessonModel {
        +fromJson(json)
    }

    Course "1" o-- "0..*" Lesson
    CourseModel --|> Course
    LessonModel --|> Lesson
    CourseModel "1" o-- "0..*" LessonModel
```

`CourseModel` dan `LessonModel` (layer data) mewarisi entity (layer domain) dan menambahkan `fromJson`. UI hanya mengenal `Course` dan `Lesson`.

## 2. Field

### Course

| Field | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `id` | string | ya | Unik |
| `title` | string | ya | Judul course |
| `description` | string | ya | Deskripsi course |
| `thumbnailUrl` | string | ya | URL gambar (disarankan https) |
| `instructor` | string | ya | Nama instruktur |
| `lessonCount` | int | tidak | Jumlah lesson. Jika tidak ada, dihitung dari panjang `lessons` |
| `lessons` | array of Lesson | tidak | Hanya dikirim pada endpoint detail. Jika tidak ada, dianggap list kosong |

### Lesson

| Field | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `id` | string | ya | Unik |
| `title` | string | ya | Judul lesson |
| `order` | int | ya | Urutan tampil. Aplikasi mengurutkan menaik berdasarkan field ini |
| `durationSeconds` | int | ya | Durasi dalam detik (ditampilkan sebagai `m:ss` atau `h:mm:ss`) |
| `videoUrl` | string | ya | URL video yang didukung `video_player` (mis. MP4 progressive melalui https) |

Field wajib yang hilang atau salah tipe menghasilkan `ParsingFailure` dan layar menampilkan pesan "Format data tidak valid."

## 3. Kontrak API

Semua respons memakai envelope `data`. Base URL dikonfigurasi di `lib/core/constants/api_constants.dart` (saat ini placeholder `https://api.example.com/v1`).

### `GET /courses`

Mengembalikan ringkasan course. Field `lessons` tidak dikirim.

```json
{
  "data": [
    {
      "id": "c1",
      "title": "Dasar Pemrograman Dart",
      "description": "Pelajari fondasi bahasa Dart.",
      "thumbnailUrl": "https://example.com/c1.jpg",
      "instructor": "Rina Wijaya",
      "lessonCount": 3
    }
  ]
}
```

### `GET /courses/{id}`

Mengembalikan satu course lengkap dengan lesson.

```json
{
  "data": {
    "id": "c1",
    "title": "Dasar Pemrograman Dart",
    "description": "Pelajari fondasi bahasa Dart.",
    "thumbnailUrl": "https://example.com/c1.jpg",
    "instructor": "Rina Wijaya",
    "lessonCount": 3,
    "lessons": [
      {
        "id": "c1-l1",
        "order": 1,
        "title": "Pengenalan Dart dan Variabel",
        "durationSeconds": 596,
        "videoUrl": "https://example.com/c1-l1.mp4"
      }
    ]
  }
}
```

### Pemetaan status error

| Kondisi | Hasil di aplikasi |
|---|---|
| Timeout atau koneksi gagal | `NetworkFailure`: "Tidak ada koneksi internet. Periksa jaringan Anda." |
| HTTP 404 | `NotFoundFailure`: "Data tidak ditemukan." |
| HTTP status error lain | `ServerFailure` dengan kode status |
| Body tidak sesuai kontrak | `ParsingFailure` |

Isi body error tidak dibaca; hanya status HTTP yang dipakai.

## 4. Mock API (kondisi saat ini)

- Sumber data: [`assets/mock/courses.json`](../assets/mock/courses.json), berisi 4 course dengan masing-masing 3 lesson, dengan envelope `{"data": [...]}`.
- `CourseMockDataSource` memuat file ini lalu meniru kontrak: endpoint list **menghapus** `lessons` (hanya `lessonCount`), endpoint detail mengembalikan lesson lengkap.
- Delay 800 ms disimulasikan agar state loading terlihat.
- `MockScenario` (`success`, `empty`, `error`, `offline`) mensimulasikan kondisi khusus lewat menu debug.

## 5. Cara mengganti mock dengan API sebenarnya

`CourseRemoteDataSource` sudah tersedia dan mengikuti kontrak di atas.

1. **Atur base URL** di `lib/core/constants/api_constants.dart`:

   ```dart
   static const String baseUrl = 'https://alamat-api-anda.com/v1';
   ```

2. **Ganti data source** di `lib/features/course/presentation/providers/course_dependencies.dart` (satu-satunya tempat yang berubah):

   ```dart
   import '../../../../core/network/connectivity_service.dart';
   import '../../../../core/network/dio_client.dart';
   import '../../data/datasources/course_remote_data_source.dart';

   final courseDataSourceProvider = Provider<CourseDataSource>((ref) {
     return CourseRemoteDataSource(
       ref.watch(dioProvider),
       ref.watch(connectivityServiceProvider),
     );
   });
   ```

3. **Pastikan respons API sesuai kontrak** pada bagian 3 (envelope `data`, nama dan tipe field).
4. **Jika API memakai `http://` (bukan https)**, aktifkan cleartext traffic di Android (`android:usesCleartextTraffic="true"`). Disarankan memakai https.
5. **Jika API memerlukan autentikasi**, tambahkan interceptor (mis. header `Authorization`) pada `dioProvider` di `lib/core/network/dio_client.dart`.
6. **Opsional:** hapus `MockScenarioMenu` dari AppBar karena skenario mock tidak lagi berpengaruh.

Test tidak perlu diubah karena memakai `FakeCourseRepository`, bukan data source asli.

> Catatan: `CourseRemoteDataSource` belum diuji terhadap server sungguhan. Setelah migrasi, lakukan uji manual pada skenario sukses, 404, dan koneksi gagal.
