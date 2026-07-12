# SEED DATA — PIRLO_APP

## Why manual seeding?

The `jobs` and `notifications` collections have Firestore Security Rules with `allow write: if false` (or equivalent), which blocks client-side writes. This is correct — these are system/admin-provided data, not user-created content. The app only reads from these collections (plus `notifications` has `addFromSystem()` and `markAsRead()` for authenticated users).

**Do NOT add auto-seed logic back to the app.** If the collections are cleared, re-seed them manually using the instructions below.

## Field Type Reference

**IMPORTANT:** When adding documents in Firebase Console, use the **exact types** listed below. Using the wrong type (e.g. Number instead of String for salary) will cause runtime errors.

### Jobs collection — field types

| Field | Firestore Type | Example | Notes |
|-------|---------------|---------|-------|
| title | **string** | Flutter Developer | |
| company | **string** | Tech Startup ID | |
| location | **string** | Jakarta | |
| category | **string** | Teknologi | Must match one of: Teknologi, Pemasaran, Keuangan |
| salary | **string** | Rp 8.000.000 - Rp 15.000.000 | Must be String, NOT Number — includes "Rp" prefix and range format |
| description | **string** | Kami mencari... | |
| contact | **string** | hr@techstartupid.com | Email or phone (e.g. +6281234567890) |

### Notifications collection — field types

| Field | Firestore Type | Example | Notes |
|-------|---------------|---------|-------|
| ownerId | **string** | global | **Required.** Use `"global"` for system-wide notifications (announcements, job alerts). Personal transaction notifications are created automatically by the app with the user's real uid. |
| title | **string** | Selamat Datang | |
| message | **string** | Aplikasi siap... | |
| type | **string** | announcement | Must be: announcement, job, or transaction |
| targetRoute | **string** or **null** | /jobs/job-001 | null for announcements |
| createdAt | **timestamp** | (use timestamp picker) | NOT a string |
| isRead | **boolean** | false | |

---

## Jobs Collection

**Collection name:** `jobs`

Go to Firebase Console → Firestore Database → `jobs` collection → Add document for each job below.

> **Note:** The `contact` field contains email addresses or phone numbers. The "Lamar Sekarang" dialog in the app uses this field to offer "Salin Kontak", "Buka Email", or "WhatsApp" actions.

### Document 1: `job-001`

| Field | Type | Value |
|-------|------|-------|
| title | string | Flutter Developer |
| company | string | Tech Startup ID |
| location | string | Jakarta |
| category | string | Teknologi |
| salary | string | Rp 8.000.000 - Rp 15.000.000 |
| description | string | Kami mencari Flutter Developer berpengalaman untuk mengembangkan aplikasi mobile cross-platform. Kualifikasi: minimal 2 tahun pengalaman dengan Flutter/Dart, memahami state management (Riverpod/Bloc), dan familiar dengan Firebase. |
| contact | string | hr@techstartupid.com |

### Document 2: `job-002`

| Field | Type | Value |
|-------|------|-------|
| title | string | Digital Marketing Specialist |
| company | string | Kreatif Media |
| location | string | Bandung |
| category | string | Pemasaran |
| salary | string | Rp 5.000.000 - Rp 8.000.000 |
| description | string | Bergabunglah dengan tim marketing kami untuk mengelola kampanye digital. Kualifikasi: pengalaman minimal 1 tahun di digital marketing, menguasai SEO/SEM, dan kreatif dalam pembuatan konten. |
| contact | string | +6281234567890 |

### Document 3: `job-003`

| Field | Type | Value |
|-------|------|-------|
| title | string | Staff Akuntansi |
| company | string | CV Mitra Usaha |
| location | string | Surabaya |
| category | string | Keuangan |
| salary | string | Rp 4.500.000 - Rp 6.500.000 |
| description | string | Membantu pencatatan keuangan dan pelaporan pajak perusahaan. Kualifikasi: D3/S1 Akuntansi, menguasai Accurate/Zahir, dan teliti dalam bekerja. |
| contact | string | rekrutmen@cvmitrausaha.co.id |

### Document 4: `job-004`

| Field | Type | Value |
|-------|------|-------|
| title | string | UI/UX Designer |
| company | string | Design Studio 98 |
| location | string | Yogyakarta |
| category | string | Teknologi |
| salary | string | Rp 6.000.000 - Rp 10.000.000 |
| description | string | Mendesain antarmuka aplikasi yang intuitif dan menarik. Kualifikasi: portofolio yang kuat, menguasai Figma, dan memahami design system. |
| contact | string | +6285678901234 |

### Document 5: `job-005`

| Field | Type | Value |
|-------|------|-------|
| title | string | Content Writer |
| company | string | Pustaka Digital |
| location | string | Jakarta |
| category | string | Pemasaran |
| salary | string | Rp 4.000.000 - Rp 6.000.000 |
| description | string | Menulis konten artikel dan copywriting untuk website dan media sosial. Kualifikasi: kemampuan menulis yang baik, kreatif, dan mampu bekerja dengan deadline. |
| contact | string | careers@pustakadigital.id |

---

## Notifications Collection

**Collection name:** `notifications`

Go to Firebase Console → Firestore Database → `notifications` collection → Add document for each notification below.

> **Note:** The `createdAt` field must be a **Timestamp**, not a string. In Firebase Console, select "Timestamp" from the type dropdown when adding this field.

### Document 1

| Field | Type | Value |
|-------|------|-------|
| ownerId | string | global |
| title | string | Selamat Datang di PIRLO_APP |
| message | string | Aplikasi siap digunakan! Mulai catat keuangan dan promosikan produk UMKM Anda. |
| type | string | announcement |
| targetRoute | null | (leave empty or set to null) |
| createdAt | timestamp | (set to current time or a recent past time) |
| isRead | boolean | false |

### Document 2

| Field | Type | Value |
|-------|------|-------|
| ownerId | string | global |
| title | string | Lowongan Baru: Flutter Developer |
| message | string | Tech Startup ID membuka posisi Flutter Developer. Cek detailnya sekarang! |
| type | string | job |
| targetRoute | string | /jobs/job-001 |
| createdAt | timestamp | (set to 1 hour before Document 1) |
| isRead | boolean | false |

### Document 3

| Field | Type | Value |
|-------|------|-------|
| ownerId | string | global |
| title | string | Lowongan Baru: Digital Marketing Specialist |
| message | string | Kreatif Media mencari Digital Marketing Specialist. Yuk lamar! |
| type | string | job |
| targetRoute | string | /jobs/job-002 |
| createdAt | timestamp | (set to 2 hours before Document 1) |
| isRead | boolean | false |

---

## Quick Seed via Firebase Console (alternative)

If you prefer to paste JSON directly:

### Jobs (paste each as a separate document with the specified document ID):

```json
// Document ID: job-001
{
  "title": "Flutter Developer",
  "company": "Tech Startup ID",
  "location": "Jakarta",
  "category": "Teknologi",
  "salary": "Rp 8.000.000 - Rp 15.000.000",
  "description": "Kami mencari Flutter Developer berpengalaman untuk mengembangkan aplikasi mobile cross-platform. Kualifikasi: minimal 2 tahun pengalaman dengan Flutter/Dart, memahami state management (Riverpod/Bloc), dan familiar dengan Firebase.",
  "contact": "hr@techstartupid.com"
}

// Document ID: job-002
{
  "title": "Digital Marketing Specialist",
  "company": "Kreatif Media",
  "location": "Bandung",
  "category": "Pemasaran",
  "salary": "Rp 5.000.000 - Rp 8.000.000",
  "description": "Bergabunglah dengan tim marketing kami untuk mengelola kampanye digital. Kualifikasi: pengalaman minimal 1 tahun di digital marketing, menguasai SEO/SEM, dan kreatif dalam pembuatan konten.",
  "contact": "+6281234567890"
}

// Document ID: job-003
{
  "title": "Staff Akuntansi",
  "company": "CV Mitra Usaha",
  "location": "Surabaya",
  "category": "Keuangan",
  "salary": "Rp 4.500.000 - Rp 6.500.000",
  "description": "Membantu pencatatan keuangan dan pelaporan pajak perusahaan. Kualifikasi: D3/S1 Akuntansi, menguasai Accurate/Zahir, dan teliti dalam bekerja.",
  "contact": "rekrutmen@cvmitrausaha.co.id"
}

// Document ID: job-004
{
  "title": "UI/UX Designer",
  "company": "Design Studio 98",
  "location": "Yogyakarta",
  "category": "Teknologi",
  "salary": "Rp 6.000.000 - Rp 10.000.000",
  "description": "Mendesain antarmuka aplikasi yang intuitif dan menarik. Kualifikasi: portofolio yang kuat, menguasai Figma, dan memahami design system.",
  "contact": "+6285678901234"
}

// Document ID: job-005
{
  "title": "Content Writer",
  "company": "Pustaka Digital",
  "location": "Jakarta",
  "category": "Pemasaran",
  "salary": "Rp 4.000.000 - Rp 6.000.000",
  "description": "Menulis konten artikel dan copywriting untuk website dan media sosial. Kualifikasi: kemampuan menulis yang baik, kreatif, dan mampu bekerja dengan deadline.",
  "contact": "careers@pustakadigital.id"
}
```

### Notifications (auto-generated document IDs — Firebase will assign):

```json
// Document 1
{
  "ownerId": "global",
  "title": "Selamat Datang di PIRLO_APP",
  "message": "Aplikasi siap digunakan! Mulai catat keuangan dan promosikan produk UMKM Anda.",
  "type": "announcement",
  "targetRoute": null,
  "createdAt": Timestamp.now(),
  "isRead": false
}

// Document 2
{
  "ownerId": "global",
  "title": "Lowongan Baru: Flutter Developer",
  "message": "Tech Startup ID membuka posisi Flutter Developer. Cek detailnya sekarang!",
  "type": "job",
  "targetRoute": "/jobs/job-001",
  "createdAt": Timestamp (1 hour before Doc 1),
  "isRead": false
}

// Document 3
{
  "ownerId": "global",
  "title": "Lowongan Baru: Digital Marketing Specialist",
  "message": "Kreatif Media mencari Digital Marketing Specialist. Yuk lamar!",
  "type": "job",
  "targetRoute": "/jobs/job-002",
  "createdAt": Timestamp (2 hours before Doc 1),
  "isRead": false
}
```
