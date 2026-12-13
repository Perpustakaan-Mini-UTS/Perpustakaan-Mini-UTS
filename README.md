# 📚 Aplikasi Perpustakaan Mini (UAS Pemrograman Multi Platform)

Aplikasi manajemen peminjaman buku berbasis mobile yang dibangun menggunakan **Flutter**, **Firebase (Auth & Cloud Firestore)**, **Dio REST API (Open Library)**, serta fitur lanjutan UAS (**Animasi**, **Platform Channel**, **Automated Testing**, dan **Build APK Release**). Proyek ini dikembangkan sebagai kelanjutan/pembaruan untuk memenuhi tugas **Ujian Akhir Semester (UAS)** mata kuliah **Pemrograman Multi Platform**, Fakultas Teknologi Informasi, Institut Sains dan Bisnis Atma Luhur Pangkalpinang, Semester Ganjil TA 2026/2027.

---

## 👥 Tabel Anggota Kelompok & Peran

| NIM            | Nama                 | Peran     | Deskripsi Tanggung Jawab                                                                              |
| :------------- | :------------------- | :-------- | :---------------------------------------------------------------------------------------------------- |
| **2411500032** | **Rifqi Al Ghifari** | Anggota 1 | Auth Flow (`AuthProvider`, `LoginScreen`), Navigasi, Struktur Folder, & Integrasi Firebase            |
| **2411500024** | **Jibran Pratama**   | Anggota 2 | Firestore CRUD (`Write`: Add, Update, Delete), Model/Service/Provider, & Platform Channel             |
| **2411500013** | **Rifky Peratama**   | Anggota 3 | Dio REST API (Open Library), Layar List/Detail API, `loading`/`error`/`empty`, & `Future` vs `Stream` |
| **2411500008** | **Muhamad Julfandi** | Anggota 4 | Firestore CRUD (`Read`: Realtime Stream & Client-side Sorting), Animasi, Testing, & Build Release     |

> Catatan: Sesuaikan rincian pembagian peran UAS dengan kesepakatan dan segmen presentasi masing-masing anggota kelompok.

---

## 🚀 Fitur Utama & Pembaruan UAS Aplikasi

### A. Spesifikasi Turunan UTS (Wajib Jalan)

1. **Firebase Authentication (Auth)**:
   - Registrasi akun baru, Login, dan Logout.
   - Pemantauan status login pengguna secara _real-time_ menggunakan `Stream<User?>` (`authStateChanges()`).
   - Penanganan alur registrasi agar tidak langsung masuk ke halaman utama sebelum pengguna melakukan login, disertai notifikasi umpan balik yang jelas.

2. **Firestore CRUD Data Utama (`books`)**:
   - **Create**: Menambahkan data koleksi buku baru pada `CollectionReference` (`books`) dengan field `Timestamp` (`borrowedAt`).
   - **Read (Stream)**: Menampilkan daftar buku secara _real-time_ menggunakan `.snapshots()`.
   - **Update**: Mengubah detail buku serta memperbarui status (_Tersedia_ / _Dipinjam_) dan nama peminjam (`borrower`).
   - **Delete**: Menghapus koleksi buku dari database.
   - **Client-side Sorting**: Pengurutan data dilakukan di sisi client (Dart) berdasarkan `borrowedAt` (`Timestamp`) tanpa `orderBy` query Firestore.

3. **State Management & Provider**:
   - Menggunakan minimal 3 `ChangeNotifier` (`AuthProvider`, `BookProvider`, `ApiProvider`) dan `MultiProvider` pada `lib/main.dart`.
   - Manajemen tampilan berorientasi `ViewState` (`loading`, `loaded`, `error`, `empty`).
   - `dispose` `StreamSubscription` secara otomatis untuk mencegah kebocoran memori (_memory leak_).

4. **REST API Read-Only (`Dio` — Open Library)**:
   - Mengambil data katalog buku eksternal dari **Open Library API** (`/search.json`) menggunakan package `Dio`.
   - Dilengkapi penanganan `ViewState`: _loading spinner_, _error message + retry_, dan _empty state_.
   - Navigasi minimal 4 layar: **Login/Register**, **Home CRUD**, **List API**, dan **Detail API**.

5. **Struktur Folder Proyek**:
   ```text
   lib/
   ├── main.dart
   ├── firebase_options.dart
   ├── models/
   ├── providers/
   ├── services/
   │   ├── api_service.dart
   │   └── firestore_service.dart
   └── views/
   ```

### B. Spesifikasi Baru UAS

1. **Animasi (Minimal 2 Jenis dari 2 Kategori Berbeda & Relevan)**:
   - Menerapkan kombinasi animasi dari minimal dua kategori berbeda (misalnya **Implicit** seperti `AnimatedCrossFade`/`AnimatedOpacity`/`AnimatedContainer`, **Eksplisit** dengan `SingleTickerProviderStateMixin` + controller + `Tween` + `forward()`/`repeat()` + `dispose()`, atau **Hero** + `PageRouteBuilder`) yang relevan dengan interaksi aplikasi.

2. **Platform Channel (`MethodChannel`)**:
   - Menghubungkan kode Flutter dengan kode native platform melalui `MethodChannel` untuk fitur perangkat (misalnya getar/_vibrate_, info baterai, atau info device).

3. **Automated Testing (`flutter test`)**:
   - Menyediakan minimal **3 unit test** dan **1 widget test** yang seluruhnya lulus saat `flutter test` dijalankan (termasuk penggunaan `pump(Duration)` berulang bila menguji animasi `repeat()`).

4. **Build APK Release, Identitas Aplikasi & Kualitas Kode**:
   - Menggunakan `applicationId` unik (bukan `com.example...`), `android:label` sesuai nama project (`Perpustakaan Mini`), dan ikon kustom via `flutter_launcher_icons` dari `assets/icon/icon.png`.
   - Menerapkan `const` dan `ListView.builder` untuk list panjang, serta bebas error pada `flutter analyze`.

---

## 💻 Panduan Menjalankan Aplikasi

Ikuti langkah-langkah di bawah ini untuk menjalankan proyek di perangkat lokal / emulator.

### 1. Prasyarat Sistem

- **Flutter SDK** (Versi `3.0.0` atau yang lebih baru)
- **Dart SDK**
- **Git**, **Firebase CLI**, dan **FlutterFire CLI** (`dart pub global activate flutterfire_cli`)
- **Android Studio / SDK / Emulator** atau perangkat Android fisik

### 2. Clone Repository

```bash
git clone <URL_REPOSITORY_GITHUB_UAS_ANDA>
cd <NAMA_FOLDER_PROJECT_UAS>
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Konfigurasi Firebase (`flutterfire configure`)

Proyek ini menggunakan Firebase backend (`Firebase Auth` & `Cloud Firestore`). File `lib/firebase_options.dart` sudah **dideklarasikan dan di-commit ke dalam repository ini** agar dapat langsung dijalankan.

Jika ingin menghubungkan kembali ke proyek Firebase lokal:

1. Pastikan Firebase CLI sudah terinstall dan terotentikasi:
   ```bash
   firebase login
   ```
2. Jalankan perintah `flutterfire configure` pada root folder proyek:
   ```bash
   flutterfire configure
   ```
3. Pilih proyek Firebase target dan platform yang digunakan, lalu tekan **Enter**. File `lib/firebase_options.dart` akan diperbarui secara otomatis.

### 5. Generate Icon, Analisis Kode & Testing

```bash
dart run flutter_launcher_icons
flutter analyze
flutter test
```

### 6. Jalankan Aplikasi & Build APK Release

Menjalankan aplikasi di emulator / perangkat:

```bash
flutter run
```

Membangun APK release (`app-release.apk` akan dihasilkan di `build/app/outputs/flutter-apk/app-release.apk`):

```bash
flutter build apk --release
```

---

## 📌 Catatan Repository, Keamanan & File Konfigurasi

- File `lib/firebase_options.dart` **WAJIB di-commit ke Git** dan **TIDAK BOLEH** dimasukkan ke dalam file `.gitignore` agar proyek dapat dijalankan oleh dosen.
- Keystore dan kredensial signing (`android/key.properties` dan file `*.jks`) **WAJIB** dimasukkan ke dalam `.gitignore` dan **tidak boleh** di-commit ke repository.

---
