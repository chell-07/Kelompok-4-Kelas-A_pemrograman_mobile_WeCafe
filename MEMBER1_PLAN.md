# OZEIS Cafe POS to WeCafe, Web Application to Mobile App Porting (Flutter Customer App) — Blueprint Khusus Member 1

**Peran:** UI/UX & Design System Lead *(Zero Business Logic)*  
**Branch Git:** `feat/ui-design-system` (dari `main`)  
**Scope App:** 100% Customer App (Dashboard Dapur & tabel `karyawan` TIDAK dimigrasi).

---

## 0. Konteks Proyek & Tujuan Porting

- **Proyek Asal:** **OZEIS Cafe POS**, dalam folder /OZEIS, web pemesanan kafe (Next.js 16 + React 19 + Supabase) berisi profil kafe (`/`), pemesanan self-service via QR meja (`/order`), dan dashboard dapur (`/dapur`).
- **Tujuan Porting ke Flutter:** Mengonversi pengalaman pelanggan ke aplikasi mobile Android & iOS native agar pelanggan bisa **scan QR meja lewat kamera native**, **membuka menu saat Wi-Fi lemah (offline cache)**, **memesan dengan sesi Guest/Customer persisten**, dan **memantau progres pesanan realtime** tanpa browser.
- **Pembagian Ekosistem:** Flutter difokuskan 100% untuk **Customer**, sedangkan **Dashboard Dapur (`/dapur`) tetap di Web**.

---

## 1. Batas Wilayah File & Aturan Zero Logic (Wajib Dipatuhi)

- **BOLEH dibuat/diedit Member 1:**
  - `lib/design_system/**` (`app_theme.dart`, `widgets/*`, `ui_preview_gallery.dart`)
  - `lib/features/cafe_info/presentation/views/landing_view.dart`
  - `lib/features/auth/presentation/views/auth_view.dart`
  - `lib/features/catalog/presentation/views/{qr_scanner_view.dart, menu_catalog_view.dart, menu_card.dart}`
  - `lib/features/checkout/presentation/views/{cart_sheet_view.dart, order_status_view.dart, order_history_view.dart}`
  - Aset visual di `assets/**` (app icon & splash screen)
- **DILARANG disentuh Member 1:**
  - `pubspec.yaml`, `lib/main.dart`, `lib/app.dart`, `lib/core/**` *(Milik Member 2)*
  - `lib/features/*/data/**`, `lib/features/*/presentation/controllers/**`, `lib/features/*/presentation/screens/**` *(Milik Member 2 & 3)*
  - `test/unit/**` & `test/integration/**` *(Milik Member 2 & 3)*
- **Aturan Mutlak Zero Logic:** Dilarang meng-import `flutter_riverpod`, `supabase_flutter`, `drift`, atau `go_router` di `design_system/` maupun `views/`. Semua data masuk lewat constructor props, semua aksi keluar lewat callback.

---

## 2. Panduan Desain & Data Nyata OZEIS Cafe

- **Palet Warna Minimalis Slate:** Background `Slate 50` (`#F8FAFC`), card putih dengan border `Slate 200`, tombol/header utama `Slate 900` (`#0F172A`), aksen interaktif `Blue 600` (`#2563EB`).
- **Warna 4 Status Order:** `pending` (Orange), `preparing` (Blue), `served` (Indigo/Teal), `paid` (Green).
- **Detail Konten Aktual (Sesuai Web & Database):**
  - **`LandingView`:** Brand `OZEIS Cafe`, alamat *Ruko Flavour Walk, Citra Garden, Blk. D15 No.D12, Paccinongang, Kec. Somba Opu, Kab. Gowa 92113*, jam buka (*Mon–Fri 08:00 AM–10:00 PM*, *Sat–Sun 09:00 AM–11:00 PM*), dan tombol Maps/Review.
  - **`MenuCard`:** **Tanpa teks deskripsi** (kolom `description` tidak ada di DB). Cukup tampilkan foto (`cached_network_image`), badge kategori (`Coffee`, `Non-Coffee`, `Food`, `Snack`), nama menu, dan harga format `Rp`.
  - **`CartSheetView`:** Wajib menyediakan input **catatan opsional (`notes`)** per item (mis. *"Less ice"*).
  - **`OrderStatusView`:** Wajib memetakan ke-4 status (`pending`, `preparing`, `served`, `paid`) + banner konfirmasi siap diambil saat `paid`.

---

## 3. Kontrak Parameter `*View` (Disambungkan Member 2 & 3)

| View (`*_view.dart`) | Parameter Data (Props) | Callback (Events) |
| :--- | :--- | :--- |
| **`LandingView`** | *(opsional `bool isLoggedIn`)* | `onStartOrder`, `onOpenMaps`, `onWriteReview`, `onOpenAuth`, `onOpenHistory` |
| **`AuthView`** | `bool isLoading`, `String? errorMessage` | `onContinueAsGuest`, `onLogin(String email, String password)`, `onRegister(String email, String password)` |
| **`QrScannerView`** | `Widget scannerPreview`, `bool isValidating`, `String? errorMessage` | `onManualTableSubmit(int tableNumber)` |
| **`MenuCatalogView`** | `int tableNumber`, `List<MenuItem> menus`, `List<String> categories`, `String selectedCategory`, `String searchQuery`, `int cartItemCount`, `int cartTotalPrice`, `bool isLoading`, `bool isOffline`, `String? errorMessage` | `onSelectCategory(String)`, `onSearchChanged(String)`, `onAddToCart(MenuItem)`, `onOpenCart`, `onChangeTable`, `onRefresh` |
| **`MenuCard`** | `MenuItem menu`, `int quantityInCart` | `onTap`, `onIncrement`, `onDecrement` |
| **`CartSheetView`** | `List<CartItem> items`, `int totalPrice`, `bool isCheckingOut`, `bool isOffline`, `String? errorMessage` | `onUpdateQuantity(String menuId, int delta)`, `onUpdateNotes(String menuId, String notes)`, `onCheckout` |
| **`OrderStatusView`** | `OrderModel order`, `bool isConnected`, `bool isSyncPending` | `onOrderMore`, `onViewHistory` |
| **`OrderHistoryView`** | `List<OrderModel> orders`, `bool isLoading`, `String? errorMessage` | `onSelectOrder(String orderId)`, `onRefresh` |

---

## 4. Strategi Preview Mandiri (`ui_preview_gallery.dart`)

Buat satu halaman `UiPreviewGallery` di `lib/design_system/ui_preview_gallery.dart` berisi data dummy `MenuItem`, `CartItem`, dan `OrderModel` (4 status) agar seluruh `*View` bisa langsung dicek tampilannya dalam state **Normal**, **Loading**, **Kosong**, **Offline Banner**, dan **Error** tanpa menunggu API atau login.

---

## 5. Checklist Eksekusi Member 1

### Fase 1: Design System & Komponen Dasar (Hari 1–3)
- [ ] Buat `app_theme.dart` (tema slate minimalis, TextTheme, style tombol & input).
- [ ] Buat widget reusable di `design_system/widgets/`: `StatusBadge`, `CurrencyText`, `LoadingSkeleton`, dan `EmptyErrorView`.
- [ ] Buat kerangka `ui_preview_gallery.dart` untuk preview interaktif seluruh layar.

### Fase 2: Pembangunan Seluruh `*View` Berurutan (Hari 4–10)
- [ ] **Prioritas 1 (untuk Member 2):** `LandingView` dan `AuthView` → merge ke `main`.
- [ ] **Prioritas 2 (untuk Member 2):** `QrScannerView`, `MenuCard`, dan `MenuCatalogView` (filter chips + search + offline banner) → merge ke `main`.
- [ ] **Prioritas 3 (untuk Member 3):** `CartSheetView` (qty + input `notes`), `OrderStatusView` (4 status), dan `OrderHistoryView` → merge ke `main`.

### Fase 3: Polishing Visual & Aset Rilis (Hari 11–14)
- [ ] Uji responsivitas di layar HP kecil & besar (cek overflow nama menu panjang dan keyboard overlap di `CartSheetView` / `AuthView`).
- [ ] Siapkan aset app icon & splash screen, lalu perbaiki bug visual hasil QA tim.

---

**Prompt siap copy-paste di sesi chat baru:**
> *"Baca `MEMBER1_PLAN.md`. Kerjakan tugas Member 1 mulai dari Fase 1 (Design System & `*View` murni tanpa logika) dan patuhi kontrak parameter serta batas folder agar tidak bentrok dengan Member 2 dan Member 3."*
