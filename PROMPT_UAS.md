# PROMPT UAS: GOR Booking (Flutter)

> Simpan file ini di root proyek. Di Copilot Chat (mode **Agent**), rujuk dengan `#file:PROMPT_UAS.md`.

## PERAN

Kamu adalah senior Flutter engineer. Lanjutkan proyek Flutter yang ada di workspace ini (GorList, prototype "GOR Booking", package `wireframe`) menjadi aplikasi mobile lengkap untuk tugas UAS Pemrograman Berbasis Mobile. Baca dulu seluruh isi folder `lib/`, petakan layar dan alur yang sudah ada, lalu kembangkan di atasnya (jangan buat ulang dari nol). Identitas visual dan wireframe yang ada harus dipertahankan.

## KRITERIA PENILAIAN UAS (WAJIB TERPENUHI SEMUA)

- a. Implementasi desain UI/wireframe menjadi tampilan Flutter, konsisten dan rapi.
- b. Navigasi antarhalaman berfungsi benar (bottom nav tab, push detail, back, redirect login).
- c. Fitur CRUD (Create, Read, Update, Delete) nyata pada data aplikasi.
- d. Database untuk menyimpan dan mengelola data, **MINIMAL 4 TABEL**.
- e. Fitur utama sesuai tema: pemesanan lapangan GOR.

Deadline pengumpulan: **13 Desember 2026**. Prioritaskan kelengkapan dan stabilitas dibanding fitur ekstra.

## MASALAH PROTOTYPE YANG HARUS DIPERBAIKI

1. Semua data hardcode (`gor_data.dart`, riwayat, profil "Fachry"), tanpa persistensi.
2. Tidak ada state management; favorit hanya lokal di HomeScreen sehingga tidak sinkron.
3. Bottom nav memakai `Navigator.push`, bukan navigasi tab.
4. Login/register hanya cek field kosong, tanpa validasi format dan tanpa sesi.
5. Booking tidak cek bentrok, hanya 1 jam, tidak masuk riwayat.
6. Dark mode dan bahasa belum berfungsi.
7. Format harga tidak konsisten, `Image.network` tanpa loading/error, search belum jalan.
8. Duplikasi styling dan import (ada import ganda dan unused).

## TECH STACK (sederhana dan realistis)

- Flutter stable, Dart 3, null safety, Material 3, `flutter_lints`.
- Database: SQLite lewat `sqflite` + `path`. Gunakan foreign key, index, dan transaksi untuk booking.
- Agar bisa dites di Windows/desktop: tambahkan `sqflite_common_ffi` dan inisialisasi `databaseFactory` di `main.dart` khusus platform desktop. Target utama tetap Android.
- State management: `flutter_riverpod` (Notifier/AsyncNotifier).
- Routing: `go_router` (ShellRoute untuk bottom nav + redirect berdasarkan sesi login).
- Sesi dan setting ringan: `shared_preferences` (user id aktif, tema, bahasa, notifikasi).
- Hash password: package `crypto` (SHA-256 + salt). Jangan simpan password plaintext.
- Lainnya: `intl` (Rupiah dan tanggal, locale id_ID), `cached_network_image`, `equatable`, `package_info_plus`.
- TIDAK perlu Dio, backend, atau secure_storage. Cukup lapisan Repository di atas SQLite agar mudah diganti ke API nanti.

## SKEMA DATABASE (minimal 6 tabel, sertakan ERD dalam bentuk Mermaid)

- `users(id, name, email UNIQUE, phone, password_hash, salt, role ['user'|'admin'], avatar_path, created_at)`
- `gors(id, name, sport_category, address, description, price_per_hour, open_hour, close_hour, rating, cover_image_url, created_at)`
- `gor_images(id, gor_id FK, image_url)` untuk galeri
- `gor_facilities(id, gor_id FK, name)` untuk fasilitas
- `bookings(id, user_id FK, gor_id FK, booking_date, start_hour, duration_hours, total_price, status ['active'|'cancelled'|'completed'], created_at)`
- `favorites(user_id FK, gor_id FK, PRIMARY KEY(user_id, gor_id))`

Sertakan: migrasi versi database (`onUpgrade`), seeder data awal (minimal 8 GOR dari data hardcode lama + 1 akun admin + 1 akun user demo), dan semua query lewat DAO/datasource, bukan di widget.

## CRUD YANG HARUS TERLIHAT JELAS (agar mudah didemokan dan dilaporkan)

- **Booking**: Create (buat booking), Read (riwayat per tab), Update (ubah jadwal/reschedule dengan cek bentrok ulang), Delete/Cancel (batalkan dengan konfirmasi; hapus riwayat yang sudah dibatalkan).
- **User**: Create (register), Read (profil), Update (edit profil + ubah password), Delete (hapus akun dengan konfirmasi).
- **GOR (khusus role admin)**: Create, Read, Update, Delete lewat halaman "Kelola GOR" (form tambah/edit + fasilitas + gambar via URL), terakses dari Profil/Pengaturan hanya jika role = admin.
- **Favorite**: toggle add/remove, tersimpan di DB.

## FITUR UTAMA

1. **Splash + auto-login** (cek sesi), Login, Register, Logout. Validasi: email valid, password minimal 8 karakter, konfirmasi password, error per field, email tidak boleh duplikat.
2. **Home**: daftar GOR dari DB, search dengan debounce, filter kategori (Futsal/Basket/Badminton), urut harga, pull-to-refresh, skeleton loading, empty state, error state dengan tombol coba lagi.
3. **Detail GOR**: galeri, deskripsi, fasilitas, harga, tombol favorit, tombol booking.
4. **Booking**: tanggal tidak boleh masa lalu; jam mulai + durasi 1-4 jam; slot terbooking dinonaktifkan; cek bentrok menyeluruh (rentang waktu overlap, bukan hanya jam mulai sama); total harga otomatis; ringkasan sebelum konfirmasi; halaman/dialog sukses.
5. **Favorit**: sinkron global (Home, Detail, Favorite) dan tersimpan di DB.
6. **Riwayat**: tab Akan Datang / Selesai / Dibatalkan; status ditentukan dari tanggal + status; aksi batalkan dan reschedule.
7. **Profile & Edit Profile** dari user login; validasi nomor telepon (format Indonesia).
8. **Pengaturan**: notifikasi (toggle tersimpan), dark mode (berfungsi + tersimpan), bahasa id/en (intl/l10n), ubah password, tentang aplikasi (versi dari `package_info_plus`).
9. **Light dan dark theme** lengkap dari satu `ThemeData` terpusat.

## DESAIN

- Pertahankan identitas prototype: ungu `#9251D7` (primary), `#B57BEE` (aksen), radius 15-18, kartu GOR dengan gambar atas.
- Semua warna, spacing, radius, text style di `core/theme` (`ColorScheme.fromSeed` + tokens), tanpa angka ajaib di widget.
- Perbaiki kontras (mis. teks "Daftar" putih di atas latar terang pada login).
- Widget reusable: `AppTextField`, `PrimaryButton`, `GorCard`, `StatusChip`, `EmptyState`, `ErrorView`, `LoadingSkeleton`.

## ARSITEKTUR (feature-first)

```
lib/
  main.dart, app.dart
  core/ { theme/, constants/, router/, database/ (db helper, migrasi, seeder), utils/ (formatter, validators), widgets/, error/ }
  features/ { auth, gor, booking, favorite, profile, settings }
```

Setiap feature: `data` (model, DAO/datasource, repository impl) -> `domain` (entity, repository abstract) -> `presentation` (screen, widget, controller). Tambahkan usecase hanya jika logikanya memang non-trivial (cek bentrok, hitung total).

## ATURAN CLEAN CODE

- Satu widget/class satu tanggung jawab; pecah `build()` besar menjadi widget kecil bernama jelas (bukan method `_buildX` panjang).
- Tidak ada logika bisnis atau query SQL di widget.
- Gunakan `const`; kode berbahasa Inggris, teks UI berbahasa Indonesia lewat l10n.
- Error lewat tipe Failure/Result yang jelas, jangan swallow exception.
- Dispose semua controller; `setState` hanya untuk state lokal sederhana.
- Komentar hanya untuk "kenapa", bukan mengulang kode.
- Lulus `flutter analyze` tanpa warning dan terformat `dart format`.
- Ganti package name `wireframe` menjadi `gor_booking` (import, Android applicationId, iOS bundle id).

## TESTING (secukupnya, fokus yang bernilai)

- Unit test: validators, formatter, cek bentrok, hitung total, repository (database in-memory `sqflite_common_ffi`).
- Widget test: login (validasi + sukses), alur booking, toggle favorit.

## CARA KERJA (bertahap, jangan semuanya sekaligus)

Kerjakan per fase. **Berhenti di akhir tiap fase dan tunggu saya bilang "lanjut".**

| Fase | Isi |
|---|---|
| 1 | Analisis proyek, struktur folder final, `pubspec.yaml`, ERD Mermaid, rencana migrasi file lama -> baru. **Jangan ubah kode.** |
| 2 | Core: theme, router, database + seeder, utils, widgets reusable. |
| 3 | Auth + profile (CRUD user). |
| 4 | GOR + favorite (termasuk Kelola GOR admin). |
| 5 | Booking (CRUD + bentrok + riwayat). |
| 6 | Settings, l10n, dark mode, test, rapikan analyze/format. |

Aturan tiap fase (Fase 2 dan seterusnya):
- Tulis kode LENGKAP langsung ke file di workspace (bukan potongan, bukan hanya ditampilkan di chat), urut dari core -> data -> domain -> presentation.
- Hapus atau ganti file prototype lama yang sudah digantikan.
- Jalankan `flutter pub get` dan `flutter analyze`, perbaiki error sampai bersih.
- Di akhir fase beri ringkasan: file yang dibuat/diubah, perintah verifikasi, dan asumsi yang diambil.

## KELUARAN TAMBAHAN UNTUK LAPORAN (di akhir Fase 6)

Simpan dalam satu file `docs/BAHAN_LAPORAN.md`:

1. ERD final + daftar tabel (nama kolom, tipe, relasi) siap tempel ke laporan.
2. Tabel pemetaan: fitur -> file/kelas -> tabel DB yang dipakai (untuk Bab 3.ii dan 3.iii).
3. Diagram alur navigasi (Mermaid) untuk Bab 3.i.
4. Checklist screenshot untuk Bab 3.iv (nama layar + kondisi yang difoto, mis. "Booking - slot bentrok", "Riwayat - tab Dibatalkan", "Kelola GOR - form edit").
5. Daftar akun demo (admin dan user) dan langkah menjalankan aplikasi.

## ASUMSI

Jika ada hal yang ambigu, ambil asumsi paling masuk akal dan tulis singkat di akhir fase; jangan berhenti bertanya kecuali benar-benar buntu.
