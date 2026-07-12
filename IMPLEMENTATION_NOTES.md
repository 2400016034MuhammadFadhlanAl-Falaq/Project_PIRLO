# IMPLEMENTATION NOTES — PIRLO_APP Flutter

## Stack & Architecture

| Component | Technology |
|-----------|-----------|
| Frontend | Flutter (Dart) |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Storage | Firebase Storage (future use) |
| Routing | go_router (declarative) |
| State Management | ChangeNotifier (singleton services) |
| Charts | fl_chart |
| Target Platform | Web |

## Firestore Collections

| Collection | Owner | Key Fields | Access Pattern |
|-----------|-------|------------|----------------|
| `users` | Per-user | name, email, phone, photoUrl, createdAt | Written on register/update |
| `transactions` | Per-user | ownerId, type, amount, category, date, description, createdAt | Filtered by `ownerId == currentUser.uid`, ordered by `createdAt` desc |
| `products` | Public | ownerId, name, description, category, price, stock, imageUrl, createdAt | **Public read** (all users see all products), owner-only write |
| `jobs` | System-wide | title, company, location, category, salary, description | Read-only, seeded once if empty |
| `notifications` | Per-user + Global | ownerId, title, message, type, targetRoute, createdAt, isRead | **Two-query fetch:** personal (`ownerId == currentUser.uid`) + global (`ownerId == 'global'`), merged & sorted client-side |

## Service Migration Details

### TransactionService — SharedPreferences → Cloud Firestore

**Before:** Used `SharedPreferences` to store transactions as a JSON string in local storage.

**After:** Uses `cloud_firestore` with a `transactions` collection. Each document includes an `ownerId` field set to the current user's Firebase Auth `uid`. Queries use `where('ownerId', isEqualTo: user.uid).orderBy('createdAt', descending: true)` to ensure data isolation per user.

**Key changes:**
- Removed `shared_preferences` import and `_save()` method
- Added `FirebaseFirestore` and `FirebaseAuth` fields
- `loadTransactions()` now queries Firestore asynchronously
- `addTransaction()` writes to Firestore with `ownerId` field
- Computed properties (`totalIncome`, `totalExpense`, `netBalance`) remain unchanged — they operate on the in-memory `_transactions` list after it's loaded from Firestore

### JobService — Hardcoded In-Memory → Cloud Firestore

**Before:** 5 job listings hardcoded as `const List<Job>` in memory. No persistence.

**After:** Uses `cloud_firestore` with a `jobs` collection. On first load, checks if the collection is empty. If empty, batch-writes the 5 seed jobs. After seeding (or if already populated), reads all jobs from Firestore.

**Key changes:**
- Added `_seedIfEmpty()` method that checks `limit(1)` and batch-writes seed data
- `loadJobs()` is now async with `_isLoading`/`_error` state
- `search()`, `filterByCategory()`, `getById()` now operate on the Firestore-loaded `_jobs` list
- `categories` getter extracts unique categories dynamically

### NotificationService — In-Memory → Cloud Firestore

**Before:** 3 notifications hardcoded in `init()` method, stored only in memory. Lost on app restart. No `ownerId` field — all notifications were treated as global.

**After:** Uses `cloud_firestore` with a `notifications` collection. Supports two types of notifications with different ownership models:

**Key changes:**
- `init()` is now `async` and calls `loadNotifications()`
- `loadNotifications()` runs **two separate Firestore queries** and merges results client-side:
  1. Personal notifications: `.where('ownerId', isEqualTo: currentUser.uid)` — only the current user's transaction-triggered notifications
  2. Global notifications: `.where('ownerId', isEqualTo: 'global')` — system-wide announcements and job alerts visible to all users
  - Results are merged and sorted by `createdAt` descending
  - Two queries avoid composite index issues (a single `whereIn` query on `ownerId` + `orderBy` would require a composite index)
- `addFromSystem()` now accepts an optional `isGlobal` parameter (default `false`):
  - Personal notifications (`isGlobal: false`): `ownerId` is set to the current user's Firebase Auth uid
  - Global notifications (`isGlobal: true`): `ownerId` is set to the string `"global"`
- `markAsRead()` updates Firestore document's `isRead` field
- `AppNotification` model now includes an `ownerId` field

## Seed Data Architecture

Jobs and notifications are system/admin-provided content, not user-created data. Client-side auto-seed was removed because Firestore Security Rules (`allow write: if false`) block client writes to these collections.

- `JobService` — read-only. Loads from Firestore, no write operations.
- `NotificationService` — read + append. `addFromSystem()` and `markAsRead()` are used by the app for authenticated user actions (transaction notifications, marking read). The `notifications` collection must allow authenticated writes.
- Re-seeding is done manually via Firebase Console. See `SEED.md` for exact document data.

## Color Palette Update

| Token | Old Value | New Value | Source |
|-------|-----------|-----------|--------|
| `AppColors.primary` | `#1E5AA8` (blue) | `#6B2147` (maroon/wine) | Updated visual reference |
| `AppColors.splashBg` | N/A (used primary) | `#5D264A` (darker maroon) | Splash screen specific |

This supersedes the original design_system.md color token based on the updated visual reference provided by the user.

## UI Redesign Summary

All 12 screens were visually updated while preserving existing business logic and navigation:

- **Splash:** Two-button layout ("Mulai Sekarang" filled, "Masuk" outlined), rounded icon container
- **Login/Register:** Input fields with leading icons, consistent auth layout
- **Dashboard:** Gradient balance card with income/expense summary, Jumlah Produk card, 4-icon quick menu grid, recent transactions list
- **Finance List:** Segmented Pemasukan/Pengeluaran tabs with colored indicators, date range filter
- **Add Income/Expense:** Fields with labels (Nama, Tanggal with date picker, Kategori, Jumlah, Catatan)
- **Finance Report:** Month selector, gradient profit summary card, real line chart (fl_chart) showing income vs expense trend, daily breakdown table
- **Product List:** 2-column grid cards with image placeholder, name, price
- **Product Detail:** Full-width image, name, price, category/stock info chips, description, edit/delete buttons (owner-only)
- **Product Add/Edit:** Nama, Kategori dropdown, Harga, Jumlah Stok, Deskripsi fields
- **Job List:** Search bar, horizontal filter chips, job cards with colored avatars
- **Job Detail:** Company header card, info chips, description, qualifications, salary, "Lamar Sekarang" button
- **Notifications:** Type-colored icons (transaction/job/announcement), read/unread styling
- **Profile:** Profile header card, menu items in cards, logout with confirmation dialog

## Feature Implementation Status

| Feature | Status | Details |
|---------|--------|---------|
| Login | ✅ | Firebase Auth with validation |
| Register | ✅ | Firebase Auth + Firestore user doc |
| Forgot Password | ✅ | Real `sendPasswordResetEmail()` via Firebase |
| Input Pemasukan | ✅ | Writes to Firestore transactions |
| Input Pengeluaran | ✅ | Writes to Firestore transactions |
| Riwayat Transaksi | ✅ | Segmented tabs + date range filter |
| Laporan Keuangan | ✅ | Total Pemasukan/Pengeluaran/Saldo Bersih |
| Tambah Produk | ✅ | Form with Nama, Kategori dropdown, Harga, Stok, Deskripsi; writes to Firestore with ownerId |
| Daftar Produk | ✅ | 2-column grid with image placeholder, name, price; Loading/Empty states; FAB button |
| Detail Produk | ✅ | Full detail page with image, name, price, category/stock info chips, description; owner-only edit/delete |
| Edit Produk | ✅ | Prefilled form with Kategori dropdown, Harga, Stok, Deskripsi; updates same Firestore document |
| Hapus Produk | ✅ | Confirmation dialog, deletes from Firestore, navigates back to list |
| Daftar Lowongan | ✅ | Loads from Firestore, Loading/Empty/Error states, job cards with company/title/location/avatar |
| Pencarian by Keyword | ✅ | Dedicated search page, real-time filter by title/company/description |
| Filter Kategori | ✅ | Dynamic chips from actual job categories (Teknologi, Pemasaran, Keuangan) |
| Detail Lowongan | ✅ | Company header, info chips (location, category, salary), description, qualifications, Cara Melamar, "Lamar Sekarang" SnackBar |
| Total Pemasukan | ✅ | Gradient balance card |
| Total Pengeluaran | ✅ | Gradient balance card |
| Jumlah Produk | ✅ | Product count card on dashboard |
| Statistik (chart) | ✅ | Real line chart via fl_chart, income vs expense by day, empty state for new users |
| 3 Notifikasi Types | ✅ | transaction/job/announcement with icons |
| Auto-trigger Transaction | ✅ | `addFromSystem()` called on add income/expense |
| Auto-trigger Job | ⚠️ | Jobs seeded silently, no auto-notification |
| Pengumuman | ✅ | Seeded on first load |
| Edit Profil | ✅ | Updates Firestore user document |
| Pengaturan | ✅ | Notification + Dark Mode toggles with SharedPreferences |
| Riwayat Aktivitas | ✅ | Reads from Firestore transactions + products |
| Tentang Aplikasi | ✅ | Developer names + SDGs Goal 8 |
| Logout | ✅ | Firebase Auth signout → login page |

## Known Limitations

- Photo upload is placeholder only (Firebase Storage not yet integrated)
- Job listing does not auto-trigger notification when new job added

## Bug Fix: Firestore Field Type Mismatch (TypeError)

**Bug:** `TypeError: 3500000: type 'int' is not a subtype of type 'String'` when loading Lowongan Kerja.

**Root cause:** A job document in Firebase Console had the `salary` field entered as **Number** type (e.g. `3500000`) instead of **String** type (`"Rp 3.500.000 - Rp 5.000.000"`). The Dart model expected `String`, causing a runtime cast error.

**Fix applied:** All models (`Job`, `Product`, `Transaction`, `AppNotification`, `UserProfile`) now use defensive `_.toString()`, `_.toDouble()`, `_.toInt()` helper methods instead of direct `as String` / `as int` casts. This prevents the same class of error from occurring if any field is accidentally stored with the wrong Firestore type.

**To fix in Firebase Console:** Open the `jobs` collection → find the document with the bad `salary` field → change the field type from Number to String → set the value to the formatted salary string (e.g. `"Rp 3.500.000 - Rp 5.000.000"`). See `SEED.md` for the exact field types required for each collection.

## Bug Fix: LocaleDataException + Transaction-Add-Stuck (fl_chart integration)

**Bug 1:** Red error screen — `LocaleDataException: Locale data has not been initialized, call initializeDateFormatting(<locale>)` — when opening Laporan & Statistik after adding a transaction.

**Root cause:** `finance_report_page.dart:360` calls `DateFormat('dd MMM yyyy', 'id_ID')` for the daily breakdown table rows. The `intl` package requires locale data to be initialized before any `DateFormat` with a non-default locale is used. `main.dart` never called `initializeDateFormatting()`.

**Fix:** Added `await initializeDateFormatting('id_ID', null)` in `main.dart` before `runApp()`. All three `DateFormat` call sites in the codebase:
- `finance_report_page.dart:360` — `DateFormat('dd MMM yyyy', 'id_ID')` — **requires** `id_ID` locale
- `add_income_page.dart:41` — `DateFormat('yyyy-MM-dd')` — uses default locale (works, no change needed)
- `add_expense_page.dart:41` — `DateFormat('yyyy-MM-dd')` — uses default locale (works, no change needed)

**Bug 2:** After the crash in Bug 1, adding a second transaction appeared to fail — user could only add one income/expense, then the app seemed stuck.

**Root cause analysis:** The add pages (`add_income_page.dart`, `add_expense_page.dart`) themselves have no faulty "already submitted" guard — `_save()` is clean with no boolean flag. The actual issue was in `TransactionService.loadTransactions()`: the `_isLoading = false; notifyListeners();` at the end of the method was **outside** the try/catch/finally block. If an exception occurred mid-load (e.g., a `failed-precondition` from a missing composite index, or any unexpected error), the method would throw before reaching `_isLoading = false`, leaving the service permanently stuck in `_isLoading = true`. Subsequent calls to `addTransaction()` (which doesn't check `_isLoading`) would succeed at the Firestore write, but the calling page's `context.pop()` after the snackbar would navigate away, and the next load cycle would be broken.

**Fix:** Moved `_isLoading = false; notifyListeners();` into a `finally` block in `TransactionService.loadTransactions()` — this guarantees the loading state is always reset regardless of exceptions.

**Error isolation added:**
- `finance_report_page.dart`: `_processData()` wrapped in try/catch (data processing failures don't crash the service)
- `finance_report_page.dart`: `_LineChart.build()` wraps `_buildChart()` in try/catch — chart rendering failures show a fallback "Gagal memuat grafik" message instead of crashing the page or corrupting shared state
- `TransactionService.loadTransactions()`: `finally` block ensures `_isLoading` is always reset

These layers ensure a rendering exception in the chart can never break the shared `TransactionService` state used by other pages (Tambah Pemasukan, Tambah Pengeluaran, Pencatatan Usaha).

## Bug Fix: Add-Transaction-Once-Only (silent failure + no submit guard)

**Bug:** After successfully adding one income/expense transaction, attempting to add a second one appears to fail silently — the user sees "berhasil dicatat" but the transaction never appears in Riwayat Transaksi, or the save simply doesn't complete.

**Root cause (confirmed):** Three separate issues combined:

1. **`addTransaction()` swallowed errors silently.** The `try/catch` block caught all exceptions and only called `debugPrint(e.toString())`. The caller (`_save()`) had no way to know the write failed. The user saw "Pemasukan berhasil dicatat" and the page popped, even if the Firestore write failed (network error, permission denied, etc.).

2. **`_save()` was synchronous and fire-and-forget.** `_save()` was `void _save()` (synchronous). It called `addTransaction()` without `await`, then immediately showed a snackbar and called `context.pop()`. The Firestore write happened in the background with no error propagation.

3. **No `_isSubmitting` guard.** The Simpan button was always enabled (`onPressed: _save` with no condition). If the user double-tapped, two concurrent `addTransaction()` calls could race. Additionally, after the first failed save, there was no visual feedback that something went wrong.

4. **No FAB on FinanceListPage.** After the first transaction filled the list, the only "add" button was inside the `EmptyState` widget, which is only shown when the list is empty. There was no visible way to add more transactions from the finance list page.

**Fix applied:**

- `TransactionService.addTransaction()`: Removed the `try/catch` wrapper — errors now propagate to the caller. The caller decides how to handle failures.
- `AddIncomePage._save()` / `AddExpensePage._save()`: Changed from `void _save()` to `Future<void> _save()`. Now `await`s `addTransaction()`. Wrapped in `try/catch` — on failure, shows a red error snackbar with the actual error message. Added `if (!mounted) return` after each `await` to prevent calling `context` on a disposed widget.
- Added `_isSubmitting` boolean flag: set to `true` before the Firestore write, reset to `false` on error. Button is disabled while submitting (`onPressed: _isSubmitting ? null : _save`), and shows a `CircularProgressIndicator` spinner during the write.
- `FinanceListPage`: Wrapped the `Column` in a `Stack` and added a `Positioned` FAB (FloatingActionButton) so users can always add transactions regardless of list state.

## Dashboard: Per-User Product Count + Personalized Greeting

### Jumlah Produk = Per-user (not public)

**Before:** `dashboard_page.dart` used `prodService.products.length`, which counts ALL products from the public listing. A user with 3 products would see "5 Produk" if another user also had 2 products.

**After:** `prodService.getMyProducts().length` — the existing `getMyProducts()` method filters the loaded product list by `ownerId == currentUser.uid`. The public product listing (`product_list_page.dart`) is unaffected — it still shows all products for promotional browsing.

This aligns with srs.md Section E: the Dashboard is a "Dashboard Usaha" showing the logged-in user's own business stats (Total Pemasukan, Total Pengeluaran, Jumlah Produk, Statistik). Financial data (transactions) was already per-user. Product count is now also per-user.

### Personalized Greeting Section

Added a greeting/avatar section at the top of the Dashboard, above the balance card:

- Shows "Halo, [First Name]" with the user's email below it
- Displays the user's profile photo from Firestore `users` collection (fetched via `AuthService.instance.currentUser`)
- If no photo is set, shows a circular avatar with the user's initials (first letter of name, or first letters of first+last name for multi-word names)
- If the user has no name set, falls back to "Pengguna"
- Tapping the greeting navigates to the Profil page (`/profile`)
- The greeting section uses the existing maroon (#6B2147) design system with `AppColors.primary.withValues(alpha: 0.15)` background for the avatar circle
- Loading state: the profile data is already loaded during `AuthService.init()` at app startup, so there's no additional loading state needed on the Dashboard. If `currentUser` is null (shouldn't happen since the redirect guard ensures login), the greeting gracefully falls back to "Halo, Pengguna"

## Keputusan Desain: Lowongan Kerja Read-Only

Fitur "Informasi Lowongan Kerja" dirancang sebagai fitur **read-only, satu arah** (Option A), sesuai dengan ruang lingkup srs.md:

- **Tidak ada peran recruiter/perusahaan** — pengguna tidak bisa mendaftar atau memposting lowongan sendiri.
- **Tidak ada sistem lamaran/CV upload** — tombol "Lamar Sekarang" menampilkan dialog dengan informasi kontak perusahaan (email/WhatsApp) untuk melamar secara langsung di luar aplikasi.
- **Data lowongan dikelola manual oleh developer** — di-seed via Firebase Console (lihat `SEED.md`), bukan oleh pengguna akhir.

Ini adalah **keputusan arsitektural yang disengaja**, bukan fitur yang belum selesai. Pekerjaan ini adalah prototipe UMKM management app, bukan platform rekrutmen dua arah seperti Jobstreet atau LinkedIn. Model read-only ini cocok untuk scope dan timeline prototipe, serta menjaga keamanan data (Firestore Security Rules: `allow write: if false` pada collection `jobs`).

## Keputusan Desain: Visibilitas Data — Transactions vs Products

### Transaksi = Private per-user (financial data)

`TransactionService.loadTransactions()` queries `.where('ownerId', isEqualTo: user.uid)`. Each user can only see their own income and expense records. This is correct — financial data is sensitive and belongs to the individual UMKM owner. No changes were made to this behavior.

### Produk = Public/shared (promotional data)

**Before (incorrect):** `ProductService.loadProducts()` filtered by `where('ownerId', isEqualTo: user.uid)`, meaning each user could only see their own products. This was a direct copy-paste from the transaction pattern, but it contradicts the app's purpose.

**Why it was wrong:** Per srs.md, the target users include **konsumen lokal** (local consumers) searching for UMKM products. The "Promosi Produk UMKM" feature is explicitly about **public promotion** — if each seller can only see their own products, the marketplace is useless. There is no discovery, no browsing, no comparison.

**After (fixed):** `ProductService.loadProducts()` now fetches **all products** with no `ownerId` filter. Ownership is enforced only on write operations:

- **Read:** All users see all products (public marketplace).
- **Edit/Delete:** Owner-only. `product_detail_page.dart` hides the Edit/Delete buttons if `ownerId != currentUser.uid`. `ProductService.updateProduct()` and `deleteProduct()` perform server-side ownership verification before writing.
- **Toggle:** `product_list_page.dart` provides "Semua Produk" / "Produk Saya" segmented tabs — users can browse the full public catalog or switch to view only their own products.

### Summary

| Collection | Read Access | Write Access | Rationale |
|-----------|------------|-------------|-----------|
| `transactions` | Owner-only (`where ownerId == uid`) | Owner-only | Financial data — sensitive, private |
| `products` | Public (all users) | Owner-only (`ownerId == doc.ownerId`) | Promotional data — must be discoverable by consumers |
| `jobs` | Public (all users) | None (admin-seeded) | System-provided information |
| `notifications` | Authenticated users | Authenticated users (add/mark-read) | System + user read state |

## Composite Index Fallback

TransactionService uses the Firestore query pattern `.where('ownerId').orderBy('createdAt')`, which requires a composite index on `(ownerId, createdAt)`. It implements a fallback: if the query fails with `failed-precondition`, it retries without `orderBy` and sorts in-memory. Once the composite index is created in Firebase Console, the optimized indexed query kicks in automatically.

ProductService does **not** need a composite index — it fetches all products (no ownerId filter) and sorts client-side.

**To create the composite index manually:**
1. Firebase Console → Firestore Database → Indexes tab
2. Create Index: Collection `transactions`, Fields `ownerId` (Ascending) + `createdAt` (Descending)

## Seed Data (Jobs & Notifications)

The `jobs` and `notifications` collections are **admin-provided, read-only content**. The app only reads from these collections (plus `notifications` has `addFromSystem()` and `markAsRead()` for authenticated users). Client-side auto-seed was removed because Firestore Security Rules block client writes to these collections.

**If the collections are empty or cleared**, re-seed them manually via Firebase Console. See `SEED.md` in the project root for exact document data and step-by-step instructions.

### Jobs (5 documents)

| Document ID | title | company | category | location |
|-------------|-------|---------|----------|----------|
| job-001 | Flutter Developer | Tech Startup ID | Teknologi | Jakarta |
| job-002 | Digital Marketing Specialist | Kreatif Media | Pemasaran | Bandung |
| job-003 | Staff Akuntansi | CV Mitra Usaha | Keuangan | Surabaya |
| job-004 | UI/UX Designer | Design Studio 98 | Teknologi | Yogyakarta |
| job-005 | Content Writer | Pustaka Digital | Pemasaran | Jakarta |

### Notifications (3 documents)

| title | type | targetRoute |
|-------|------|-------------|
| Selamat Datang di PIRLO_APP | announcement | null |
| Lowongan Baru: Flutter Developer | job | /jobs/job-001 |
| Lowongan Baru: Digital Marketing Specialist | job | /jobs/job-002 |
