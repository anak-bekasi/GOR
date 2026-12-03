# Bahan Laporan - GOR Booking

## 1. ERD Final

```mermaid
erDiagram
    USERS ||--o{ BOOKINGS : membuat
    USERS ||--o{ FAVORITES : menyimpan
    GORS ||--o{ GOR_IMAGES : memiliki
    GORS ||--o{ GOR_FACILITIES : memiliki
    GORS ||--o{ BOOKINGS : ditempati
    GORS ||--o{ FAVORITES : difavoritkan

    USERS {
        INTEGER id PK
        TEXT name
        TEXT email UK
        TEXT phone
        TEXT password_hash
        TEXT salt
        TEXT role
        TEXT avatar_path
        TEXT created_at
    }

    GORS {
        INTEGER id PK
        TEXT name
        TEXT sport_category
        TEXT address
        TEXT description
        INTEGER price_per_hour
        INTEGER open_hour
        INTEGER close_hour
        REAL rating
        TEXT cover_image_url
        TEXT created_at
    }

    GOR_IMAGES {
        INTEGER id PK
        INTEGER gor_id FK
        TEXT image_url
    }

    GOR_FACILITIES {
        INTEGER id PK
        INTEGER gor_id FK
        TEXT name
    }

    BOOKINGS {
        INTEGER id PK
        INTEGER user_id FK
        INTEGER gor_id FK
        TEXT booking_date
        INTEGER start_hour
        INTEGER duration_hours
        INTEGER total_price
        TEXT status
        TEXT created_at
    }

    FAVORITES {
        INTEGER user_id PK_FK
        INTEGER gor_id PK_FK
    }
```

### Daftar tabel

| Tabel | Kolom utama | Relasi |
|---|---|---|
| `users` | `id`, `name`, `email`, `phone`, `password_hash`, `salt`, `role`, `avatar_path`, `created_at` | Parent untuk `bookings` dan `favorites` |
| `gors` | `id`, `name`, `sport_category`, `address`, `description`, `price_per_hour`, `open_hour`, `close_hour`, `rating`, `cover_image_url`, `created_at` | Parent untuk gambar, fasilitas, booking, dan favorit |
| `gor_images` | `id`, `gor_id`, `image_url` | `gor_id -> gors.id` |
| `gor_facilities` | `id`, `gor_id`, `name` | `gor_id -> gors.id` |
| `bookings` | `id`, `user_id`, `gor_id`, `booking_date`, `start_hour`, `duration_hours`, `total_price`, `status`, `created_at` | `user_id -> users.id`, `gor_id -> gors.id` |
| `favorites` | `user_id`, `gor_id` | Primary key gabungan; foreign key ke `users` dan `gors` |

## 2. Pemetaan fitur

| Fitur | File/Kelas | Tabel DB |
|---|---|---|
| Login/register/logout | `features/auth/data`, `AuthRepositoryImpl`, `AuthController` | `users` |
| CRUD profil/password/hapus akun | `features/profile/presentation`, `UserDao`, `AuthRepositoryImpl` | `users` |
| Daftar, search, filter GOR | `features/gor/data/gor_dao.dart`, `GorRepositoryImpl` | `gors`, `gor_images`, `gor_facilities` |
| Detail GOR | `screens/gor_detail_screen.dart`, `GorEntity` | `gors`, `gor_images`, `gor_facilities` |
| Favorit | `features/favorite/data/favorite_dao.dart` | `favorites` |
| Kelola GOR admin | `ManageGorScreen`, `GorFormScreen`, `GorRepositoryImpl` | `gors`, `gor_images`, `gor_facilities` |
| Booking | `features/booking/data/booking_dao.dart`, `BookingRepository` | `bookings`, `gors` |
| Riwayat/reschedule/batal/hapus | `screens/history_screen.dart`, `BookingScreen`, `BookingDao` | `bookings`, `gors` |
| Pengaturan | `screens/setting_screen.dart`, `core/settings/settings_providers.dart` | SharedPreferences |

## 3. Diagram navigasi

```mermaid
flowchart TD
    SPLASH[Splash/Auto Login] --> LOGIN{Sesi aktif?}
    LOGIN -->|Tidak| REGISTER[Register]
    REGISTER --> HOME
    LOGIN -->|Tidak| LOGIN_PAGE[Login]
    LOGIN_PAGE --> HOME
    LOGIN -->|Ya| HOME[Home GOR]
    HOME --> DETAIL[Detail GOR]
    DETAIL --> BOOKING[Booking]
    BOOKING --> SUCCESS[Konfirmasi/Sukses]
    SUCCESS --> HISTORY
    HOME --> FAVORITE[Tab Favorit]
    HOME --> PROFILE[Tab Profil]
    PROFILE --> EDIT[Edit Profil]
    PROFILE --> HISTORY[Riwayat Booking]
    PROFILE --> SETTINGS[Pengaturan]
    SETTINGS --> MANAGE[Kelola GOR Admin]
```

## 4. Checklist screenshot

1. Login - tampilan awal dan pesan validasi email/password.
2. Register - validasi password/konfirmasi dan email duplikat.
3. Home - daftar GOR hasil seed.
4. Home - pencarian dan filter kategori.
5. Home - empty state atau error state.
6. Detail GOR - galeri, fasilitas, dan harga.
7. Booking - ringkasan total dan durasi.
8. Booking - satu slot terisi dan slot lain dinonaktifkan.
9. Booking - konfirmasi/halaman sukses.
10. Riwayat - tab Akan Datang.
11. Riwayat - tab Selesai.
12. Riwayat - tab Dibatalkan.
13. Riwayat - dialog batalkan booking.
14. Riwayat - reschedule dengan rentang bentrok.
15. Profil - data user login.
16. Edit Profil - validasi nomor telepon.
17. Edit Profil - ubah password.
18. Pengaturan - mode gelap aktif.
19. Pengaturan - bahasa English.
20. Pengaturan - Tentang Aplikasi dengan versi.
21. Kelola GOR - daftar admin.
22. Kelola GOR - form tambah GOR.
23. Kelola GOR - form edit GOR.
24. Kelola GOR - konfirmasi hapus GOR.

## 5. Akun demo

| Peran | Email | Password |
|---|---|---|
| Admin | `admin@gorbooking.id` | `Admin123!` |
| User | `user@gorbooking.id` | `User123!` |

## 6. Menjalankan aplikasi

```powershell
flutter pub get
flutter run
```

Untuk Windows desktop:

```powershell
flutter run -d windows
```

Untuk Android:

```powershell
flutter run -d android
```
