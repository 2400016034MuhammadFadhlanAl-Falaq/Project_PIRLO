# PIRLO_APP — Flutter + Firebase

A Flutter web application for MSME (UMKM) management: financial recording, product promotion, and job information.

**Stack:** Flutter, Firebase Authentication, Cloud Firestore, go_router

---

## Setup & Running

### Prerequisites
- Flutter SDK ≥ 3.11.4
- Firebase project configured (already done via FlutterFire CLI)

### Install & Run
```bash
cd pirlo_app
flutter pub get
flutter run -d chrome
```

The app runs on web at `localhost:XXXX` (port shown in terminal).

---

## Firebase Configuration

Firebase is already connected. The `firebase_options.dart` file contains the web configuration for the `projecttekmobpirlo` Firebase project.

**Firestore Collections:**
| Collection | Purpose | Access |
|---|---|---|
| `users` | User profiles | Per-user (uid) |
| `transactions` | Income/expense records | Per-user (ownerId) |
| `products` | UMKM product listings | Per-user (ownerId) |
| `jobs` | Job listings (manually seeded) | Read-only, system-wide |
| `notifications` | Notifications (seeded) | Read, system-wide |

---

## Testing Each Flow

### UC-001 Login
1. App opens on Splash Screen → auto-redirects to Login
2. Enter email + password → tap "Masuk"
3. Validation: empty fields show per-field errors; wrong credentials show "Email atau password salah"

### UC-002 Register
1. From Login, tap "Daftar" → Registration form
2. Fill: Nama, Email, Password (min 8 chars), Konfirmasi Password
3. Tap "Daftar Sekarang" → auto-login → Dashboard

### UC-003 Forgot Password
1. From Login, tap "Lupa Password?"
2. Enter registered email → tap "Kirim Link Reset"
3. See confirmation message → tap "Kembali ke Login"

### UC-004 Input Pemasukan
1. From Dashboard, tap "Pencatatan Usaha" or Keuangan tab → tap "+"
2. Select "Pemasukan" → fill: Nama, Tanggal (date picker), Kategori, Jumlah
3. Tap "Simpan Pemasukan" → success SnackBar → back to finance list

### UC-005 Input Pengeluaran
1. Same flow as UC-004 but select "Pengeluaran"

### UC-006 Riwayat & Laporan Keuangan
1. Keuangan tab shows transactions filtered by Pemasukan/Pengeluaran tabs
2. Tap "Lihat Laporan" → see Total Pemasukan, Total Pengeluaran, Saldo Bersih

### UC-007 Tambah Produk
1. Produk tab → tap "+"
2. Fill: Nama Produk, Harga, Deskripsi
3. Tap "Simpan Produk" → success → back to product grid

### UC-008 Edit/Hapus Produk
1. Tap product in grid → Detail page
2. Edit: tap edit icon → modify fields → "Simpan Perubahan"
3. Delete: tap "Hapus Produk" → confirm dialog → "Ya, Hapus"

### UC-009 Cari & Filter Lowongan
1. Lowongan tab → see 5 seeded job listings
2. Tap category chips to filter (Semua, Teknologi, Pemasaran, Keuangan)
3. Tap search bar → enter keyword → see filtered results
4. Tap job → Detail page with company info, description, salary, "Lamar Sekarang"

### UC-010 Dashboard
1. Home tab shows: balance card (gradient), income/expense summary, quick menu grid, recent transactions
2. Tap stat cards → navigate to report or relevant pages
3. Pull down to refresh

### UC-011 Notifikasi
1. Tap bell icon on Topbar → Notifications page
2. See seeded notifications + auto-generated from transactions
3. Tap notification → navigate to related page

### UC-012 Edit Profil & Logout
1. Profil tab → see profile header + menu items
2. Tap "Edit Profil" → modify name/phone → "Simpan"
3. Tap "Logout" → confirm dialog → "Ya, Keluar" → Login page

---

## Firestore Data Isolation

- **Transactions & Products:** Filtered by `ownerId == currentUser.uid` — each user only sees their own data
- **Jobs & Notifications:** System-wide, read-only (seeded manually via Firebase Console — see `SEED.md`)

## Keputusan Desain: Lowongan Kerja Read-Only

Fitur "Informasi Lowongan Kerja" dirancang sebagai fitur **read-only, satu arah**, sesuai dengan ruang lingkup srs.md:

- Tidak ada peran recruiter/perusahaan — pengguna tidak bisa memposting lowongan sendiri.
- Tidak ada sistem lamaran/CV upload — tombol "Lamar Sekarang" menampilkan dialog dengan informasi kontak perusahaan (email/WhatsApp) untuk melamar secara langsung di luar aplikasi.
- Data lowongan dikelola manual oleh developer via Firebase Console.

Ini adalah keputusan arsitektural yang disengaja, bukan fitur yang belum selesai. Pekerjaan ini adalah prototipe UMKM management app, bukan platform rekrutmen dua arah. Model read-only ini cocok untuk scope dan timeline prototipe, serta menjaga keamanan data (Firestore Security Rules: `allow write: if false` pada collection `jobs`).

## Color Tokens

| Token | Hex | Usage |
|---|---|---|
| Primary | `#6B2147` | Buttons, active nav, CTAs |
| Splash BG | `#5D264A` | Splash screen background |
| Success | `#2E7D32` | Income indicators, success messages |
| Danger | `#D32F2F` | Expense indicators, delete actions |
| Secondary | `#F5A623` | Accent, category badges |

---

## Project Structure

```
lib/
  main.dart                    # Entry point, Firebase init
  app.dart                     # MaterialApp.router with theme
  firebase_options.dart        # FlutterFire config
  router/router.dart           # GoRouter with auth redirect
  theme/app_theme.dart         # Colors, typography, component themes
  services/
    auth_service.dart          # Firebase Auth + Firestore users
    transaction_service.dart   # Firestore transactions (per-user)
    product_service.dart       # Firestore products (per-user)
    job_service.dart           # Firestore jobs (seeded)
    notification_service.dart  # Firestore notifications (seeded)
  models/                      # Data classes with Firestore serialization
  layouts/                     # Splash, MainLayout, AuthLayout
  widgets/                     # Topbar, BottomNav, StateViews, MobileFrame
  pages/                       # All 12+ screen implementations
```
