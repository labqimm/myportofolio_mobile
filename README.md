# MyPortfolio Mobile

[![CI](https://github.com/labqimm/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/labqimm/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi mobile Flutter untuk **portofolio pribadi Muhammad Iqbal**, dibuat untuk mata kuliah **Pemrograman Berbasis Platform (CSGE602022)**, Fakultas Ilmu Komputer Universitas Indonesia, Semester Gasal 2026/2027.

Aplikasi ini adalah klien mobile dari situs portofolio Django saya ([myportofolio](https://github.com/labqimm/myportofolio)). Sejak Tutorial 10, aplikasi ini terhubung langsung ke REST API (Django REST Framework) milik situs tersebut dan memakai autentikasi token untuk operasi tulis.

| | |
|---|---|
| **Nama** | Muhammad Iqbal |
| **NPM** | 2506657075 |
| **Kelas** | PBP C |
| **Framework** | Flutter (Dart) |
| **Repositori web (Django)** | [labqimm/myportofolio](https://github.com/labqimm/myportofolio) |
| **API yang sudah di-deploy** | https://muhammad-iqbal517-myportofolio.pws.cs.ui.ac.id/api/v1/ |

---

## Daftar Isi

- [Fitur](#fitur)
- [Tampilan](#tampilan)
- [Cara Menjalankan](#cara-menjalankan)
- [Struktur Proyek](#struktur-proyek)
- [Widget Tree Halaman Utama](#widget-tree-halaman-utama)
- [Progres Mingguan](#progres-mingguan)
- [Troubleshooting](#troubleshooting)
- [Pertanyaan Reflektif](#pertanyaan-reflektif)
- [AI Disclosure](#ai-disclosure)

---

## Fitur

**Kartu identitas (`InfoCard`)**
Tiga kartu di bagian atas halaman yang menampilkan NPM, nama, dan kelas.

**Tombol aksi (`ItemCard`) dengan warna unik**

| Tombol | Ikon | Warna |
|---|---|---|
| Lihat Proyek | `Icons.folder` | Biru |
| Tambah Proyek | `Icons.add_circle` | Hijau |
| Lihat Education | `Icons.school` | Ungu |
| Lihat Experience | `Icons.work` | Teal |
| Logout | `Icons.logout` | Merah |

Warna setiap tombol disimpan di model `ItemHomepage` (atribut `color`), sehingga `ItemCard` tidak memerlukan percabangan `if-else`. Menambah tombol baru cukup dengan menambah satu baris di list `items`.

**SnackBar interaktif**
Saat tombol ditekan, muncul pesan *"Kamu telah menekan tombol [Nama Tombol]!"* di bagian bawah layar. SnackBar sebelumnya ditutup dulu (`hideCurrentSnackBar`), jadi pesan tidak menumpuk saat tombol ditekan berkali-kali.

**Tata letak responsif** *(fitur tambahan)*
- Halaman dibungkus `SingleChildScrollView`, sehingga bisa di-scroll dan tidak terjadi *overflow* saat isi halaman lebih tinggi dari layar.
- Lebar grid tombol dibatasi maksimal 600 piksel (`ConstrainedBox`), sehingga tombol tetap berukuran wajar saat dibuka di browser desktop yang lebar.

**Drawer navigasi (`LeftDrawer`)** *(Tutorial 09 & Tugas 8)*
Menu samping berisi opsi **Home**, **Add Project**, dan **Add Education**. Drawer yang sama dipakai di halaman utama, formulir proyek, dan formulir pendidikan.

**Formulir Tambah Proyek (`ProjectFormPage`)** *(Tutorial 09)*
Formulir nama, deskripsi, kategori, teknologi, dan tautan proyek. Setelah lolos validasi, isian ditampilkan dalam dialog.

**Formulir Tambah Education (`EducationFormPage`)** *(Tugas 8)*
Field mengikuti model `Education` di proyek Django:

| Field | Widget | Aturan validasi |
|---|---|---|
| Nama Institusi | `TextFormField` | Wajib, tidak boleh hanya spasi, maks. 150 karakter |
| Jenjang | `DropdownButtonFormField` | Pilihan SD, SMP, SMA/SMK, D3, S1, S2 (default S1) |
| Jurusan | `TextFormField` | Opsional, tidak boleh hanya spasi, maks. 100 karakter |
| Tahun Mulai | `TextFormField` (papan ketik angka) | Wajib, 4 digit, antara 1950 dan tahun sekarang |
| Masih berlangsung | `SwitchListTile` | Jika aktif, Tahun Selesai disembunyikan dan tidak divalidasi |
| Tahun Selesai | `TextFormField` (papan ketik angka) | Wajib jika sudah lulus, 4 digit, tidak boleh sebelum Tahun Mulai, maks. 10 tahun dari sekarang |

Formulir bisa dibuka dari kartu **Tambah Education** di halaman utama (`Navigator.push`) atau dari opsi **Add Education** di drawer. Tombol **Simpan** memanggil `validate()`; ringkasan isian hanya muncul di `AlertDialog` jika semua input valid. Tombol **OK** menutup dialog dan mengosongkan formulir.

*Fitur tambahan:* switch "Masih berlangsung", ikon di setiap input, penghitung karakter, filter input hanya angka, tombol Simpan lebar penuh, dan lebar formulir dibatasi 600 piksel agar rapi di browser desktop.

---

## Tampilan

> Tambahkan screenshot aplikasi ke folder `docs/` lalu ganti baris di bawah ini.

<!-- ![Tampilan halaman utama](docs/screenshot-tugas7.png) -->

---

## Cara Menjalankan

### Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Google Chrome (untuk menjalankan versi web)
- VS Code dengan ekstensi **Flutter** dan **Dart** (opsional, tapi disarankan)

Periksa kelengkapan instalasi dengan:
```bash
flutter doctor
```

### Langkah
```bash
# 1. Clone repositori
git clone https://github.com/labqimm/myportofolio_mobile.git
cd myportofolio_mobile

# 2. Unduh dependensi
flutter pub get

# 3. Buat berkas model hasil generasi (*.g.dart).
#    Berkas ini TIDAK ada di Git, jadi wajib dijalankan setelah clone
#    dan setiap kali isi lib/models/ diubah.
dart run build_runner build --delete-conflicting-outputs

# 4. Jalankan aplikasi (pilih salah satu)
flutter run                                                      # emulator Android -> http://10.0.2.2:8000
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
flutter run --dart-define=API_BASE_URL=https://muhammad-iqbal517-myportofolio.pws.cs.ui.ac.id

# 5. Periksa kualitas kode (sama dengan yang dicek CI)
dart format .
flutter analyze
flutter test
```

### Backend Django
Aplikasi ini butuh backend dari repositori [labqimm/myportofolio](https://github.com/labqimm/myportofolio). Untuk menguji secara lokal:

```bash
# di folder repositori Django
python manage.py migrate          # membuat tabel authtoken_token
python manage.py runserver
```

| Method | Path | Autentikasi | Fungsi |
|---|---|---|---|
| GET | `/api/v1/projects/`, `/api/v1/education/` | Publik | Daftar data |
| POST | `/api/v1/projects/`, `/api/v1/education/` | `Authorization: Token <key>` | Menambah data (superuser) |
| DELETE | `/api/v1/education/<id>/` | `Authorization: Token <key>` | Menghapus data (superuser) |
| POST | `/api/v1/auth/token/` | Publik | Menukar username + password menjadi token |
| POST | `/api/v1/auth/logout/` | `Authorization: Token <key>` | Mencabut token (204) |

`API_BASE_URL` ditulis **tanpa** garis miring di akhir. Untuk build APK di GitHub Actions, nilainya diambil dari repository variable `API_BASE_URL` (Settings > Secrets and variables > Actions > Variables).

Saat aplikasi berjalan di terminal:
- `r` untuk **hot reload**
- `R` untuk **hot restart**
- `q` untuk keluar

---

## Struktur Proyek

```
myportofolio_mobile/
├── .github/workflows/main.yaml     # CI (very_good_workflows) + CD (build APK)
├── lib/
│   ├── main.dart                   # MyApp + MultiProvider (ApiClient, AuthState)
│   ├── config.dart                 # apiBaseUrl dari --dart-define=API_BASE_URL
│   ├── models/
│   │   ├── project.dart            # @JsonSerializable Project (project.g.dart di-generate)
│   │   └── education.dart          # @JsonSerializable Education (Tugas 9)
│   ├── services/
│   │   ├── api_client.dart         # Semua request HTTP + ApiException
│   │   └── auth_state.dart         # Token login (ChangeNotifier)
│   ├── screens/
│   │   ├── menu.dart               # Halaman utama (MyHomePage, InfoCard, ItemHomepage)
│   │   ├── login_screen.dart       # Login token
│   │   ├── project_list_screen.dart / project_detail_screen.dart
│   │   ├── project_form.dart       # POST proyek
│   │   ├── education_list_screen.dart / education_detail_screen.dart  # Tugas 9
│   │   └── education_form.dart     # POST education (Tugas 9)
│   └── widgets/
│       ├── left_drawer.dart        # Drawer + menu Login/Logout
│       ├── project_card.dart       # ItemCard: kartu aksi + navigasi
│       ├── auth_guard.dart         # ensureLoggedIn(context)
│       ├── load_states.dart        # Tampilan error/Retry dan daftar kosong
│       └── detail_row.dart         # Baris label-nilai di halaman detail
├── test/                           # Unit test ApiClient, model, AuthState (MockClient)
├── pubspec.yaml
└── analysis_options.yaml           # Linter (mengabaikan **/*.g.dart)
```

| Kelas | Berkas | Jenis | Fungsi |
|---|---|---|---|
| `MyHomePage` | `screens/menu.dart` | `StatelessWidget` | Halaman utama: AppBar, drawer, kartu identitas, dan grid tombol |
| `InfoCard` | `screens/menu.dart` | `StatelessWidget` | Kartu identitas berisi judul dan isi |
| `ItemHomepage` | `screens/menu.dart` | Model data | Menyimpan nama, ikon, dan warna sebuah tombol |
| `ProjectFormPage` | `screens/project_form.dart` | `StatefulWidget` | Formulir tambah proyek |
| `EducationFormPage` | `screens/education_form.dart` | `StatefulWidget` | Formulir tambah riwayat pendidikan |
| `LeftDrawer` | `widgets/left_drawer.dart` | `StatelessWidget` | Menu navigasi samping |
| `ItemCard` | `widgets/project_card.dart` | `StatelessWidget` | Tombol berwarna yang memunculkan SnackBar dan membuka halaman |

Pemisahan ini menerapkan prinsip *separation of concerns*: `screens/` berisi halaman utuh, sedangkan `widgets/` berisi komponen yang dipakai ulang di beberapa halaman.

---

## Widget Tree Halaman Utama

```
MyApp
└── MaterialApp
    └── MyHomePage
        └── Scaffold
            ├── AppBar
            │   └── Text ("MyPortfolio")
            └── SingleChildScrollView
                └── Column
                    ├── Row
                    │   ├── InfoCard (NPM)  → Card → Container → Column → Text, SizedBox, Text
                    │   ├── InfoCard (Name)
                    │   └── InfoCard (Class)
                    ├── SizedBox
                    ├── Padding → Text ("Selamat datang ...")
                    └── ConstrainedBox
                        └── GridView.count
                            └── ItemCard ×5 → Material → InkWell → Container → Center → Column → Icon, Padding, Text
```

---

## Progres Mingguan

| Minggu | Tugas | Isi |
|---|---|---|
| 8 | Tutorial 08 | Instalasi Flutter SDK, membuat proyek `myportofolio_mobile`, memisahkan `menu.dart` dari `main.dart`, mengubah `MyHomePage` menjadi `StatelessWidget`, membuat `InfoCard` dan `ItemCard` |
| 8 | Tugas 7 | Identitas pribadi pada `InfoCard`, warna latar unik per tombol lewat atribut `color` di `ItemHomepage`, SnackBar per tombol. **Tambahan:** tombol Lihat Education dan Lihat Experience, tata letak responsif (scroll dan lebar grid dibatasi), komentar dokumentasi pada setiap kelas |
| 9 | Tutorial 09 | Refactor ke `screens/` dan `widgets/`, `LeftDrawer`, formulir Tambah Proyek dengan validasi dan dialog, navigasi dari kartu aksi |
| 9 | Tugas 8 | Formulir Tambah Education sesuai model Django, kartu aksi Tambah Education, opsi Add Education di drawer, validasi panjang/tahun/urutan tahun, dialog ringkasan. **Tambahan:** switch "Masih berlangsung", opsi Home memakai `pushAndRemoveUntil` agar stack navigasi bersih |
| 10 | Tutorial 10 | Token auth DRF + CORS di Django, model `Project` dengan `json_serializable`, `ApiClient`, daftar dan detail proyek dengan `FutureBuilder` + `RefreshIndicator`, `AuthState` + `MultiProvider`, `LoginScreen`, `ensureLoggedIn`, POST proyek, GitHub Actions |
| 10 | Tugas 9 | Model `Education`, GET/POST `/api/v1/education/`, daftar + detail Education, formulir Tugas 8 dikirim ke API dengan token, penanganan 401/403/400, badge CI. **Tambahan:** DELETE terautentikasi dari halaman detail, pencarian `?q=`, unit test `MockClient` untuk `ApiClient`, model, dan `AuthState` |

---

## Troubleshooting

Masalah yang saya temui selama pengerjaan dan cara mengatasinya:

| Masalah | Penyebab | Solusi |
|---|---|---|
| `flutter : The term 'flutter' is not recognized` | Flutter SDK belum terpasang atau belum terdaftar di `PATH` | Unduh SDK lewat `Flutter: New Project` di VS Code, klik **Add SDK to PATH**, lalu restart VS Code |
| `Flutter failed to delete a directory at ...\build\flutter_assets` | Folder `build` dikunci oleh sinkronisasi OneDrive dan proses `dart.exe` lama | Pindahkan proyek keluar dari OneDrive, matikan proses dengan `taskkill /F /IM dart.exe`, hapus folder `build` dengan `Remove-Item -Recurse -Force build`, lalu jalankan ulang |
| Garis kuning-hitam *"BOTTOM OVERFLOWED BY ... PIXELS"* | Di jendela browser yang lebar, grid 3 kolom membuat tombol sangat besar sehingga halaman melebihi tinggi layar | Membungkus body dengan `SingleChildScrollView` dan membatasi lebar grid dengan `ConstrainedBox(maxWidth: 600)` |
| Proyek Flutter sempat terbuat di dalam folder repo Django | Terminal masih berada di folder proyek Django saat membuat proyek | Membuat ulang proyek di folder terpisah agar repositori Git tidak bersarang |

---

## Pertanyaan Reflektif

### Tugas 7

1. **Widget tree dan hubungan parent-child.**
   Di Flutter, seluruh tampilan aplikasi disusun dari widget, dan widget-widget itu saling bersarang membentuk struktur pohon yang disebut *widget tree*. Widget paling atas (root) adalah induk dari semua widget lain. Setiap widget bisa punya anak lewat properti `child` (satu anak) atau `children` (banyak anak). Hubungannya bekerja dua arah:
   - **Constraints turun ke bawah:** induk memberi batasan ukuran kepada anaknya. Contohnya `ConstrainedBox` membatasi lebar `GridView` maksimal 600 piksel, dan `Padding` memberi jarak di sekeliling anaknya.
   - **Ukuran naik ke atas:** anak menentukan ukurannya sendiri di dalam batasan itu, lalu melaporkannya kembali ke induk.
   - **Induk mengatur posisi:** setelah tahu ukuran anak-anaknya, induk menentukan posisinya. Contohnya `Row` menyusun tiga `InfoCard` berjajar dengan `spaceEvenly`.
   - **Data mengalir dari atas:** tema dan informasi lain bisa diakses widget di bawahnya. Contohnya `Theme.of(context)` di `MyHomePage` membaca tema yang dipasang oleh `MaterialApp`.

   Gambaran lengkap pohon widget aplikasi ini ada di bagian [Widget Tree Halaman Utama](#widget-tree-halaman-utama).

2. **Widget yang digunakan dan fungsinya.**
   - `MaterialApp`: root aplikasi. Menyediakan tema, navigasi, dan gaya Material Design.
   - `Scaffold`: kerangka halaman dengan slot untuk `appBar` dan `body`, sekaligus tempat SnackBar ditampilkan.
   - `AppBar`: bilah judul di bagian atas halaman.
   - `Text`: menampilkan teks (judul, isi kartu, nama tombol).
   - `SingleChildScrollView`: membuat isi halaman bisa di-scroll agar tidak *overflow*.
   - `Padding`: memberi jarak kosong di sekitar widget anaknya.
   - `Column`: menyusun anak-anaknya secara vertikal.
   - `Row`: menyusun anak-anaknya secara horizontal (dipakai untuk tiga `InfoCard`).
   - `SizedBox`: memberi jarak dengan ukuran tetap antar-widget.
   - `Center`: menempatkan anaknya di tengah.
   - `ConstrainedBox`: membatasi lebar maksimal grid tombol.
   - `GridView.count`: menampilkan tombol aksi dalam kisi 3 kolom.
   - `Card`: kotak dengan bayangan (*elevation*), dipakai sebagai wadah `InfoCard`.
   - `Container`: mengatur lebar dan padding isi kartu.
   - `Material`: memberi warna latar dan sudut melengkung pada `ItemCard`, sekaligus permukaan untuk efek *ripple*.
   - `InkWell`: membuat area yang bisa ditekan (`onTap`) dengan efek riak.
   - `Icon`: menampilkan ikon pada tombol.
   - `ScaffoldMessenger` dan `SnackBar`: menampilkan notifikasi singkat di bawah layar saat tombol ditekan.
   - `MediaQuery`: membaca ukuran layar agar lebar `InfoCard` menyesuaikan layar.
   - Widget buatan sendiri: `MyApp`, `MyHomePage`, `InfoCard`, dan `ItemCard`.

3. **Fungsi `MaterialApp` dan alasan dipakai sebagai root.**
   `MaterialApp` adalah widget pembungkus yang menyiapkan semua hal yang dibutuhkan aplikasi bergaya Material Design: tema (`theme`, `colorScheme`), navigasi antarhalaman (`Navigator`, `routes`), judul aplikasi, lokalisasi, dan arah teks. Widget ini dipakai sebagai root karena banyak widget Material di bawahnya bergantung pada apa yang ia sediakan:
   - `Scaffold`, `AppBar`, dan `SnackBar` membutuhkan tema dan `Navigator`.
   - `Theme.of(context)` hanya mengembalikan tema buatan kita (indigo) jika di atasnya ada `MaterialApp` yang memasang tema tersebut.

   Dengan memasangnya di paling atas, seluruh halaman otomatis mendapat gaya dan fitur yang konsisten tanpa perlu diatur ulang di setiap halaman.

4. **`StatelessWidget` vs `StatefulWidget`.**
   - `StatelessWidget` tidak menyimpan *state* (data yang bisa berubah). Tampilannya hanya bergantung pada data yang diberikan saat dibuat, jadi tidak akan berubah sendiri.
   - `StatefulWidget` dipasangkan dengan objek `State` yang menyimpan data yang bisa berubah. Saat data itu diubah lewat `setState()`, Flutter memanggil ulang `build()` sehingga tampilan ikut diperbarui.

   Pilih `StatelessWidget` untuk tampilan yang tetap, seperti halaman menu ini (identitas dan daftar tombol tidak berubah). SnackBar pun tidak butuh state, karena ia ditampilkan oleh `ScaffoldMessenger`. Pilih `StatefulWidget` jika tampilan harus berubah karena interaksi atau data, misalnya penghitung klik (seperti aplikasi bawaan Flutter), form input, checkbox, atau data yang dimuat dari API. Aturan praktisnya: mulai dengan `StatelessWidget`, lalu ganti ke `StatefulWidget` hanya jika memang ada data yang perlu berubah.

5. **`BuildContext`.**
   `BuildContext` adalah "alamat" sebuah widget di dalam widget tree. Lewat context, sebuah widget bisa mencari dan memakai sesuatu yang disediakan oleh widget di atasnya. Di metode `build(BuildContext context)` pada proyek ini, context dipakai untuk:
   - `Theme.of(context)`: mengambil warna primer tema untuk `AppBar`.
   - `MediaQuery.of(context)`: membaca lebar layar untuk menentukan lebar `InfoCard`.
   - `ScaffoldMessenger.of(context)`: menemukan `Scaffold` terdekat untuk menampilkan SnackBar.

   Context itu penting karena posisinya menentukan apa yang bisa ditemukan. Pencarian selalu berjalan ke atas dari posisi widget tersebut, jadi context yang salah tempat (misalnya context milik widget di atas `Scaffold`) bisa membuat `.of(context)` gagal menemukan widget yang dicari.

6. **Hot reload vs hot restart.**
   - **Hot reload** (`r`) menyuntikkan kode yang berubah ke aplikasi yang sedang berjalan, lalu menjalankan ulang `build()`. Prosesnya sangat cepat dan **state tetap dipertahankan** (misalnya angka counter tidak kembali ke nol). Cocok untuk mengubah tampilan, warna, atau teks.
   - **Hot restart** (`R`) memuat ulang seluruh kode dan menjalankan aplikasi dari awal (`main()`), sehingga **semua state hilang**. Hasilnya lebih lambat dari hot reload, tapi masih lebih cepat daripada menjalankan ulang aplikasi sepenuhnya.

   Hot reload tidak cukup, sehingga perlu hot restart, ketika perubahan menyentuh hal yang hanya dijalankan sekali di awal. Contohnya: mengubah `main()` atau `initState()`, mengubah nilai variabel global atau `static`, mengubah `StatelessWidget` menjadi `StatefulWidget` (atau sebaliknya), atau mengubah definisi enum dan generic. **Full restart** (menghentikan lalu menjalankan ulang aplikasi) diperlukan saat mengubah kode native (Android/iOS), menambah *package* baru di `pubspec.yaml` yang punya kode native, atau mengubah aset dan konfigurasi platform.

### Tugas 8

1. **`Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`.**
   Navigator menyimpan halaman dalam bentuk tumpukan (*stack*), mirip tumpukan piring.
   - `push()` menaruh halaman baru di atas tumpukan. Halaman lama tetap ada di bawahnya, sehingga pengguna bisa kembali dengan tombol Back.
   - `pushReplacement()` mengganti halaman paling atas dengan halaman baru. Halaman lama dibuang, jadi tombol Back tidak akan kembali ke halaman itu.
   - `pop()` membuang halaman paling atas sehingga pengguna kembali ke halaman di bawahnya. Metode ini juga dipakai untuk menutup dialog.

   Kartu **Tambah Education** di halaman utama memakai `Navigator.push()`, karena pengguna diharapkan kembali ke halaman utama setelah selesai mengisi formulir. Opsi **Add Education** di drawer memakai `pushReplacement()` agar halaman tidak menumpuk setiap kali pengguna berpindah lewat drawer. Untuk opsi **Home**, saya memakai `Navigator.pushAndRemoveUntil(..., (route) => false)`, yaitu membuka `MyHomePage` lalu menghapus semua halaman di bawahnya. Jika memakai `pushReplacement()` seperti di tutorial, alur *Home → kartu Tambah Education → drawer Home* akan menyisakan dua halaman Home di stack, sehingga tombol Back justru membuka Home yang lama. Dengan `pushAndRemoveUntil`, Home selalu menjadi satu-satunya halaman di stack.

2. **Peran `Scaffold`, `AppBar`, dan `Drawer`.**
   `Scaffold` adalah kerangka halaman yang menyediakan "slot" tetap: `appBar` di atas, `drawer` di samping, dan `body` di tengah. Karena setiap halaman (`MyHomePage`, `ProjectFormPage`, `EducationFormPage`) memakai `Scaffold` dengan susunan yang sama, posisi judul dan menu selalu sama di setiap halaman, sehingga pengguna tidak bingung. `AppBar` menampilkan judul halaman, sedangkan `Drawer` diisi dengan widget `LeftDrawer` yang sama di semua halaman. Akibatnya, menambah satu opsi menu cukup dilakukan di satu berkas.

   Contoh warna tema: `main.dart` mendefinisikan `ColorScheme.fromSeed(seedColor: Colors.indigo)`. Warna primer dari tema ini diambil dengan `Theme.of(context).colorScheme.primary` untuk latar `AppBar` di halaman utama dan di formulir Education. Warna yang sama juga dipakai untuk tombol Simpan, sementara `DrawerHeader` memakai indigo. Jika warna seed diganti, AppBar dan tombol di kedua halaman ikut berubah tanpa perlu diubah satu per satu.

3. **Tata letak formulir.**
   Formulir disusun dalam satu `Column` vertikal karena urutan pengisian data pendidikan alami dari atas ke bawah: institusi, jenjang, jurusan, lalu tahun. `crossAxisAlignment: CrossAxisAlignment.stretch` membuat setiap input dan tombol Simpan selebar formulir, sehingga mudah ditekan di HP.
   - **Widget pengatur jarak:** `Padding` memberi ruang di tepi layar, dan `SizedBox(height: ...)` memberi jarak antar-input agar label dan pesan error tidak berdempetan. `ConstrainedBox(maxWidth: 600)` di dalam `Center` membatasi lebar formulir agar input tidak terlalu panjang di browser desktop.
   - **Widget penggulir:** `SingleChildScrollView` membuat seluruh formulir bisa di-scroll. Ini penting saat layar sempit atau saat papan ketik muncul dan menutupi setengah layar. Tanpa penggulir, `Column` yang terlalu tinggi akan *overflow* dan tombol Simpan tidak bisa dijangkau. Dengan penggulir, pengguna cukup menggeser layar untuk mencapai tombol tersebut.

4. **`GlobalKey<FormState>`, `validator`, dan `validate()`.**
   - `GlobalKey<FormState>` adalah "pegangan" ke widget `Form`. Lewat `_formKey.currentState`, tombol Simpan yang berada di luar setiap input bisa memerintahkan seluruh formulir sekaligus.
   - `validator` adalah fungsi aturan di setiap `TextFormField`. Fungsi ini mengembalikan `null` jika isian valid, atau teks pesan error jika tidak valid.
   - `validate()` menjalankan semua `validator` di dalam formulir. Pesan error langsung ditampilkan di bawah kolom yang salah, lalu fungsi ini mengembalikan `true` hanya jika semua kolom valid. Karena itu dialog ringkasan saya letakkan setelah `if (!_formKey.currentState!.validate()) return;`, sehingga dialog hanya muncul jika semua input lolos validasi.

   Contoh nilai yang ditolak: **Tahun Mulai `2024` dan Tahun Selesai `2020`**. Kolom tahun sudah memakai `TextInputType.number` dan `FilteringTextInputFormatter.digitsOnly`, sehingga pengguna hanya bisa mengetik angka. Tetapi papan ketik dan filter hanya mengatur *jenis karakter*. Keduanya tidak tahu *arti* angkanya, sehingga tahun selesai yang lebih awal dari tahun mulai, tahun `1800`, atau tahun mulai di masa depan tetap bisa diketik. Lagi pula, di Chrome desktop papan ketik angka tidak berlaku sama sekali. Aturan yang menyangkut makna data (rentang tahun, urutan tahun, isian yang hanya berisi spasi) hanya bisa diperiksa oleh `validator`.

### Assignment 9

1. **`@JsonSerializable` vs `Map<String, dynamic>` mentah.** Dengan model, nama kunci JSON hanya ditulis sekali (di kode hasil generasi), dan `FieldRename.snake` mengubah `startYear` menjadi `start_year` secara otomatis. Kalau widget membuat `Map` sendiri, salah ketik seperti `'startYear'` atau `'start-year'` tidak terdeteksi compiler, dan Django hanya membalas `400 {"start_year": ["This field is required."]}` saat aplikasi sudah berjalan. `@JsonKey(includeToJson: false)` mencegah field milik server (`id`, `level_display`, `is_ongoing`, `star_count`) ikut terkirim. Contoh bug yang dicegah pada bagian Education: formulir Tugas 8 menyimpan jenjang sebagai teks tampilan `"SMA/SMK"`, padahal Django hanya menerima kode `"sma"`. Karena `Education.level` diisi dari `Education.levelChoices` (kunci = kode API), nilai yang dikirim selalu kode yang valid. `@JsonKey(defaultValue: '')` pada `major` juga mencegah crash saat field opsional tidak dikirim server.

2. **`Future` di `initState()` dan `ApiException`.** `build()` bisa dipanggil berkali-kali (setState, keyboard muncul, rotasi layar, rebuild dari Provider). Kalau `getEducations()` dipanggil di `build()`, setiap rebuild mengirim request HTTP baru, dan `FutureBuilder` kembali ke status loading sehingga layar berkedip atau bahkan loop. Di `initState()`, request hanya dikirim sekali, dan request ulang hanya terjadi saat kita minta (Retry / pull-to-refresh lewat `setState`). `ApiClient` melempar `ApiException` karena `null` tidak membawa informasi apa pun: kita tidak tahu apakah gagal karena 400, 401, atau 403, dan setiap pemanggil harus ingat mengecek null. Exception otomatis masuk ke `snapshot.hasError` di `FutureBuilder` atau ke blok `on ApiException catch (e)`, dan `e.statusCode` dipakai untuk memilih reaksi: 401 menghapus sesi dan meminta login ulang, 403/400 menampilkan SnackBar.

3. **SessionAuthentication vs TokenAuthentication.** `SessionAuthentication` memakai cookie `sessionid` yang otomatis dikirim browser, sehingga butuh token CSRF untuk mencegah situs lain menumpang cookie tersebut. Cocok untuk halaman web Django (fetch di `education.js`). `TokenAuthentication` memakai header `Authorization: Token <key>` yang dikirim secara eksplisit oleh aplikasi. Aplikasi Flutter tidak punya cookie jar browser, dan karena header tidak dikirim otomatis, CSRF tidak diperlukan. Keduanya diaktifkan di `DEFAULT_AUTHENTICATION_CLASSES` karena backend melayani dua klien sekaligus: situs web tetap login lewat sesi, aplikasi mobile lewat token. `TokenAuthentication` ditaruh pertama agar request tanpa kredensial dibalas `401` (dengan header `WWW-Authenticate: Token`), bukan `403`, sehingga Flutter bisa membedakan "belum/sesi habis" dari "tidak punya izin".

4. **Pipeline CI/CD.** Job `build` memanggil workflow `flutter_package.yml` dari very_good_workflows. Di balik layar workflow itu: checkout, memasang Flutter, `flutter pub get`, menjalankan perintah `setup` (`build_runner`), mengecek format dengan `dart format --set-exit-if-changed`, menjalankan `flutter analyze`, lalu `flutter test --coverage` dan memeriksa coverage terhadap `min_coverage` (berkas `*.g.dart` dikecualikan dari hitungan). Job `build_apk` memakai `needs: build`, jadi hanya berjalan kalau semua pemeriksaan itu hijau. Job ini menjalankan `build_runner` lagi, `flutter build apk --release` dengan `API_BASE_URL` dari repository variable, lalu mengunggah `app-release.apk` sebagai artefak `app-release-apk`. Berkas `*.g.dart` tetap di `.gitignore` karena berkas itu sepenuhnya dihasilkan dari `lib/models/*.dart`. Kalau ikut di-commit, berkas itu bisa basi (lupa menjalankan ulang `build_runner` setelah model diubah) dan mengotori diff serta riwayat commit. CI tidak membutuhkan berkas dari Git karena kedua job membuatnya ulang sendiri sebelum analyze/test/build.

---

## AI Disclosure

**Tools yang digunakan:** Claude (Anthropic).

**Log chat AI:** Percakapan dilakukan di Claude Cowork, yang tidak mendukung fitur share link. Sebagai gantinya, log prompting saya cantumkan di bawah, dan tangkapan layar percakapan ada di folder [`docs/ai-log/`](docs/ai-log/).

### Bagian yang dibantu AI
- **Setup lingkungan:** panduan instalasi Flutter SDK lewat ekstensi VS Code, serta troubleshooting saat `flutter` belum dikenali di `PATH`.
- **Struktur proyek:** saran untuk memindahkan proyek Flutter keluar dari folder repositori Django dan keluar dari OneDrive.
- **Kode `lib/menu.dart`:** penambahan atribut `color` pada `ItemHomepage` dan pemakaiannya di `ItemCard`, tombol tambahan Education dan Experience, perbaikan *overflow*, serta komentar dokumentasi.
- **Dokumentasi:** draf jawaban pertanyaan reflektif dan struktur README ini.

### Strategi prompting
Saya mengunggah PDF Tutorial 08 dan soal Tugas 7, lalu meminta penjelasan langkah demi langkah. Setiap kali ada error, saya mengirim screenshot terminal, VS Code, atau tampilan aplikasi di Chrome untuk didiagnosis, alih-alih mendeskripsikan error dengan kata-kata.

Ringkasan prompt yang saya gunakan:
1. "coba gimana cara kerjain tutor ini step by step" (lampiran PDF Tutorial 08)
2. "donlot versi yang mana dart nya" (screenshot halaman Dart SDK archive)
3. "ini gimana" (screenshot error `flutter` is not recognized)
4. "runnya gimana" (screenshot `main.dart` di VS Code)
5. "coba kerjakan step by step" (lampiran PDF Tugas 7)
6. "bearti kita disuruh ngapain sih di tugas 7 ini"
7. "masih gabisa" (screenshot error `Flutter failed to delete a directory ... build\flutter_assets`)
8. "ini udah nilai 4 belom buat semuanya"
9. "ini emang gini" (screenshot tampilan dengan garis *overflow*)

### Pemeriksaan dan perbaikan manual
- Mengisi NPM saya sendiri dan menyesuaikan identitas pada `InfoCard`.
- Menjalankan aplikasi di Chrome untuk memastikan warna tiap tombol berbeda dan SnackBar muncul dengan nama tombol yang benar.
- Menemukan sendiri tampilan *overflow* saat aplikasi dibuka di jendela browser yang lebar, lalu meminta perbaikannya.
- Menjalankan `flutter analyze` sampai hasilnya *No issues found*.
- Membaca ulang dan menyesuaikan jawaban reflektif dengan pemahaman saya sendiri.

### Keterbatasan AI yang saya temui
- **Tidak bisa menguji kode secara langsung.** AI tidak menjalankan proyek di laptop saya, sehingga kode yang diberikan belum teruji. Hasilnya harus saya verifikasi sendiri lewat `flutter run` dan `flutter analyze`.
- **Kode awal menimbulkan bug tata letak.** Versi pertama `menu.dart` dari AI mengalami *overflow* saat dibuka di browser desktop yang lebar, karena AI tidak memperhitungkan ukuran layar selain HP. Bug ini baru ketahuan setelah saya menjalankan aplikasinya sendiri.
- **Perkiraan alur instalasi kurang tepat.** AI mengira akan langsung muncul tombol *Download SDK*, padahal VS Code lebih dulu menampilkan pilihan template proyek.
- **Konteks lingkungan perlu diberikan secara eksplisit.** Masalah folder `build` yang terkunci baru bisa didiagnosis setelah AI melihat path proyek di screenshot (folder OneDrive), sehingga screenshot yang lengkap sangat membantu.

### Tugas 8
**Bagian yang dibantu AI:** kerangka `education_form.dart` (field disesuaikan dengan model `Education` di repo Django saya), fungsi validator, penambahan kartu aksi dan opsi drawer, perubahan opsi Home menjadi `pushAndRemoveUntil`, serta draf jawaban reflektif dan pembaruan README.

**Prompt yang saya gunakan:**
1. "coba kerjakan dengan memberikan step by step untuk saya copy dan ikuti dan sesuaikan dengan progress saya" (lampiran PDF Tugas 8)

Agar hasilnya sesuai progres saya, AI membaca repositori publik `myportofolio_mobile` (kode hasil Tutorial 09) dan `models.py` di repositori Django, lalu menyesuaikan nama field dan batas panjang dengan model yang sudah ada.

**Keterbatasan AI yang saya temui:**
- AI tidak bisa menjalankan `flutter analyze` maupun `flutter run` karena lingkungannya tidak dapat mengunduh Flutter SDK dan paket dari pub.dev. Semua kode harus saya uji sendiri.
- Versi pertama fungsi reset formulir ikut mengembalikan jenjang ke S1. Karena dropdown memakai `initialValue`, tampilan dropdown dan variabel `_level` bisa tidak sinkron setelah reset. Bagian ini kemudian diubah agar jenjang tidak ikut di-reset.
- Alur Home dari tutorial (`pushReplacement`) menyisakan halaman Home ganda di stack. Hal ini perlu dicek dengan menekan tombol Back setelah kembali ke Home.


### Tutorial 10 dan Tugas 9
**Bagian yang dibantu AI:** konfigurasi `TokenAuthentication` + `django-cors-headers` dan endpoint logout di repo Django (termasuk penyesuaian test lama yang berubah dari 403 menjadi 401), kerangka `ApiClient`, `AuthState`, `LoginScreen`, `ensureLoggedIn`, model `@JsonSerializable` untuk Project dan Education, layar daftar/detail, workflow GitHub Actions, unit test `MockClient`, serta draf jawaban reflektif.

**Strategi prompting:** saya mengunggah PDF Tutorial 10 dan Tugas 9, lalu meminta pengerjaan langkah demi langkah yang disesuaikan dengan progres saya. AI membaca repositori publik `myportofolio` dan `myportofolio_mobile` agar field model sama dengan serializer Tugas 6 saya (bukan field contoh di PDF).

**Penyesuaian dari contoh PDF:**
- `id` di model Django saya berupa integer, bukan UUID, jadi `int? id` dan URL `<int:...>`.
- Model `Project` saya memakai `repo_url`, `year`, dan `is_featured`, bukan `project_url`/`project_image_url`, sehingga formulir proyek ikut disesuaikan.
- Nama paket saya `myportofolio_mobile` (bukan `myportfolio_mobile`), dan widget memakai `package:material_ui`.

**Keterbatasan AI yang saya temui:**
- AI tidak bisa menjalankan `build_runner`, `flutter analyze`, maupun `flutter test` karena lingkungannya tidak dapat mengunduh Dart SDK dan paket pub.dev. Sisi Django sempat diuji AI (100 test lulus dan uji `curl`), tetapi seluruh kode Flutter saya jalankan dan uji sendiri.
- AI tidak bisa mengubah directory file

Link CHAT AI : https://claude.ai/share/2caf59a6-4a74-4b38-8aec-5fe35d10c3f1