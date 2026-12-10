# Asumsi dan Keterbatasan

## 1. Asumsi

| Area | Asumsi |
|---|---|
| Pengguna | Hanya Student. Tidak ada login, registrasi, atau aplikasi Admin |
| Backend | Tidak ada. Data course dari mock API berupa static JSON (`assets/mock/courses.json`) di belakang abstraksi repository |
| Platform | Android sebagai target utama dan demo. Struktur project mencakup iOS tetapi tidak diuji |
| Bahasa | UI dan data dummy memakai Bahasa Indonesia |
| Koneksi | Video dan thumbnail diambil dari internet. Aplikasi memerlukan koneksi saat memutar video |
| Kontrak API | Bentuk respons mengikuti [docs/data-model.md](data-model.md). API asli diasumsikan mengikuti kontrak yang sama |
| Menu skenario mock | Hanya tampil pada mode debug (`flutter run`), sesuai cara demo yang dipakai |

## 2. Data dummy

- **Video** adalah klip sample publik dan isinya tidak sesuai dengan topik lesson (mis. lesson "Pengenalan Dart" memutar video sample). Tujuannya hanya mendemokan pemutaran.
- **Durasi** (`durationSeconds`) mengikuti perkiraan durasi video sample dan mungkin berbeda tipis dari durasi sebenarnya.
- **Thumbnail** adalah gambar acak dari layanan placeholder publik dan tidak berkaitan dengan isi course.
- Ketersediaan URL video dan gambar bergantung pada pihak ketiga dan tidak dijamin. Periksa semuanya sebelum demo.
- Beberapa video dipakai ulang di course berbeda karena jumlah video sample terbatas.

## 3. Keterbatasan

| Area | Keterbatasan |
|---|---|
| Pengujian video | Pemutaran video tidak diuji otomatis karena bergantung pada platform channel `video_player` dan perangkat sungguhan. Diuji manual: play, pause, seek, fullscreen, ganti lesson, pause di background, error koneksi |
| Remote data source | `CourseRemoteDataSource` sudah ditulis sesuai kontrak tetapi belum diuji terhadap server sungguhan |
| Seek | Seek pada video jaringan bergantung pada dukungan HTTP Range di server video. Server sample yang dipakai mendukungnya; API asli perlu dicek |
| Offline | Tidak ada cache data course maupun video. Tanpa internet, aplikasi menampilkan error koneksi dengan tombol coba lagi |
| Progres belajar | Tidak menyimpan lesson terakhir yang ditonton atau posisi video |
| Fitur daftar | Belum ada pencarian, filter, atau pagination |
| Pemutaran lanjutan | Belum ada tombol lesson berikutnya atau sebelumnya, maupun putar otomatis lesson berikutnya |
| Kontrol video | Tampilan kontrol mengikuti bawaan Chewie dan tidak dikustomisasi |
| iOS | Belum diverifikasi pada perangkat atau simulator iOS |
| Aksesibilitas | Dasar saja (tooltip dan dukungan skala font). Belum diaudit dengan screen reader |
| Tema | Terang dan gelap dihasilkan otomatis dari seed color; tampilan mode gelap belum disesuaikan manual |
| Autentikasi API | Belum ada penanganan token. Perlu interceptor jika API asli memerlukannya |

## 4. Bagian yang belum selesai atau opsional

Fitur wajib pada brief (course list, course detail, lesson selection, video, player control, navigasi, penanganan state) sudah selesai. Yang belum dikerjakan adalah fitur tambahan yang bersifat opsional:

- Pencarian dan filter course
- Penyimpanan progres tontonan
- Cache atau download video untuk mode offline
- Lesson berikutnya atau sebelumnya serta putar otomatis
- Pengujian terhadap API asli

## 5. Catatan lingkungan pengembangan

- Flutter 3.50 memerlukan Gradle 9.3.1 atau lebih baru dan JDK 17 atau lebih baru. Project dibuat dari template Flutter 3.50, sehingga sudah sesuai. Jika membuka project dengan Flutter versi lama, versi Gradle dan Android Gradle Plugin perlu disesuaikan.
- Paket `wakelock` (tanpa `_plus`) sudah tidak dirawat dan menggagalkan build Android modern. Project ini hanya memakai versi yang bergantung pada `wakelock_plus`.
