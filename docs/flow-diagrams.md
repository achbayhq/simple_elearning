# Flowchart dan Sequence Diagram

Diagram memakai Mermaid dan tampil otomatis di GitHub atau GitLab.

## 1. Alur pengguna: course dan lesson

```mermaid
flowchart TD
    A([Buka aplikasi]) --> B["Daftar Course: memuat data"]
    B --> C{Hasil}
    C -->|Berhasil, ada data| D["Tampilkan daftar course"]
    C -->|Berhasil, kosong| E["Tampilkan state kosong"]
    C -->|Gagal| F["Tampilkan error plus Coba lagi"]
    F -->|Coba lagi| B
    D -->|Tarik ke bawah| B
    D -->|Tap course| G["Detail Course: memuat data"]
    G --> H{Hasil}
    H -->|Gagal| I["Error plus Coba lagi"]
    I -->|Coba lagi| G
    H -->|Berhasil, tanpa lesson| J["Tampilkan state lesson kosong"]
    H -->|Berhasil, ada lesson| K["Tampilkan deskripsi dan daftar lesson"]
    K -->|Tap lesson| L["Halaman Player"]
    L --> M["Pilih lesson lain dari daftar"]
    M --> L
    L -->|Back| K
    L -->|Ikon Daftar course| D
    K -->|Back| D
```

## 2. Sequence: memuat daftar course

```mermaid
sequenceDiagram
    actor U as Pengguna
    participant Page as CourseListPage
    participant Prov as courseListProvider
    participant UC as GetCourses
    participant Repo as CourseRepositoryImpl
    participant DS as CourseDataSource

    U->>Page: Buka aplikasi
    Page->>Prov: watch
    Prov->>UC: call()
    UC->>Repo: getCourses()
    Repo->>DS: fetchCourses()
    alt Berhasil
        DS-->>Repo: List CourseModel
        Repo-->>Prov: List Course
        Prov-->>Page: AsyncData
        Page-->>U: Daftar course atau state kosong
    else Gagal
        DS-->>Repo: Exception atau Failure
        Repo->>Repo: mapToFailure
        Repo-->>Prov: throw Failure
        Prov-->>Page: AsyncError
        Page-->>U: ErrorView plus tombol Coba lagi
        U->>Page: Tap Coba lagi
        Page->>Prov: invalidate
    end
```

## 3. Sequence: pemutaran video

```mermaid
sequenceDiagram
    actor U as Pengguna
    participant D as CourseDetailPage
    participant P as LessonPlayerPage
    participant R as videoControllerProvider
    participant V as VideoPlayerView
    participant C as VideoPlayerController

    U->>D: Tap lesson
    D->>P: pushNamed lesson-player
    P->>R: watch lesson
    R->>C: buat controller dari videoUrl
    R-->>P: controller
    P->>V: tampilkan dengan key controller
    V->>C: initialize
    alt Berhasil
        C-->>V: siap
        V->>V: buat ChewieController dengan autoPlay
        V-->>U: Video diputar (play, pause, seek, fullscreen)
    else Gagal
        C-->>V: exception
        V-->>U: ErrorView plus Coba lagi
        U->>V: Tap Coba lagi
        V->>R: invalidate lesson
        R->>C: dispose controller lama
        R->>C: buat controller baru
    end

    U->>P: Pilih lesson lain
    P->>R: watch lesson baru
    R->>C: dispose controller lama

    U->>P: Tekan Back
    P->>R: tidak ada listener lagi
    R->>C: dispose controller
```

## 4. State halaman player

```mermaid
stateDiagram-v2
    [*] --> Loading
    Loading --> Ready: initialize berhasil
    Loading --> Error: initialize gagal
    Ready --> Error: error saat memutar
    Error --> Loading: Coba lagi (controller baru)
    Ready --> [*]: halaman ditutup atau lesson diganti (dispose)
```

## 5. Pengelolaan resource

| Kejadian | Tindakan |
|---|---|
| Halaman player ditutup | Provider `autoDispose` men-dispose `VideoPlayerController`, view men-dispose `ChewieController` |
| Lesson diganti | Controller lesson lama di-dispose, controller baru dibuat untuk lesson baru |
| Aplikasi masuk background | Video di-pause |
| Layout berubah (rotasi atau fullscreen) | State view dipertahankan (`GlobalObjectKey`), posisi video tidak kembali ke awal |
| Retry setelah error | Provider di-invalidate, controller lama di-dispose, controller baru dibuat |
