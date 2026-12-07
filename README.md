 
<div align="center">

<img src="assets/images/medical_app_icon.png" alt="Smart Medical Vending Machine Logo" width="115" />

# 💊 Smart Medical Vending Machine

**A Production-Grade, Offline-First Flutter Ecosystem for 24/7 Automated Medicine Dispensing**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Firestore%20%26%20Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![BLoC](https://img.shields.io/badge/State%20Management-BLoC%20%2F%20Cubit-00B4AB?style=for-the-badge)](https://bloclibrary.dev)
[![OpenStreetMap](https://img.shields.io/badge/Maps-OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org)
[![Cloudinary](https://img.shields.io/badge/Media-Cloudinary-3448C5?style=for-the-badge&logo=cloudinary&logoColor=white)](https://cloudinary.com)

*Clean Architecture • Atomic Firestore Transactions • Live GPS Auto-Discovery • Interactive Sales Analytics*

</div>

---

## 🎯 Overview

**Smart Medical Vending Machine** is a dual-role (**Customer & Admin**) cross-platform Flutter application (Android, iOS & Web) connecting patients with 24/7 automated medicine dispensing kiosks across **6th of October City & Greater Cairo**.

- **For Patients:** Instantly detect the nearest active vending machine via live GPS, search medicines across all nearby kiosks in real time, verify the kiosk via simulated QR code, complete checkout, and track order receipts.
- **For Administrators:** Manage vending machines on OpenStreetMap, control each kiosk's **5×5 physical slot matrix (A1–E5)**, maintain a centralized Cloudinary-backed medicine catalog, and monitor **Day / Month / Year revenue & zero-sales analytics** with interactive charts.

> [!NOTE]
> **Simulation Disclaimer (Demo Mode):** Both the **Machine QR Code Verification** and the **Payment Gateway (Visa / Mastercard / PayPal / Apple Pay)** are **simulated (mocked)** for academic & portfolio demonstration purposes and succeed automatically without real financial charges or hardware camera scanning. However, all backend operations — including **live stock validation, price verification, idempotent order creation, and atomic inventory deduction** — execute in real time against **Cloud Firestore**.

---

## ✨ Key Features

### 👤 Customer Experience
| Feature | Description |
| :--- | :--- |
| **📍 Live GPS Auto-Discovery** | Real-time `Geolocator` status listener detects GPS ON/OFF toggles instantly, calculates exact distances, sorts kiosks nearest-first, and auto-selects the closest machine. |
| **🗺️ Interactive OpenStreetMap** | Embedded Home map & full-screen map with named machine pins, live debounced cross-machine medicine search, and one-tap kiosk switching. |
| **🛒 Cloud-Synced Cart** | Persistent cart synced to Firestore (`users/{uid}`) — seamlessly restored across logouts, logins, and multiple devices. |
| **⚡ 4-Step Atomic Checkout** | Guided checkout (`Simulated QR Scan → Mock Payment → Order Summary → Pickup`) backed by Firestore Transactions with stock/price guards and idempotent retries. |
| **🔐 Account & Security** | Email/Password & Google Sign-In, Guest Browsing Mode with frosted-glass blurred dialogs, Cloudinary profile photo upload, and in-app password change with re-authentication. |

### 🛡️ Admin Dashboard
| Feature | Description |
| :--- | :--- |
| **📊 Day / Month / Year Analytics** | Filter revenue, orders, and dispensed units by **Day / Month / Year** with interactive bar charts, **zero-sales day tracking**, top-selling medicines, and machine performance comparison. |
| **🎛️ 5×5 Slot Matrix Control** | Visual 25-slot vending grid (`A1`–`E5`) to assign medicines, restock, update prices, and monitor low-stock alerts in real time. |
| **🏪 Kiosk Fleet Management** | Full CRUD for vending machines with OpenStreetMap coordinate picker, QR secret management, and live status toggles. |
| **💊 Central Medicine Catalog** | Shared medicine catalog with automatic Cloudinary HTTPS image hosting (zero Base64 bloat in Firestore). |

---

## 📱 App Showcase

### 🔐 Authentication
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/Login.png" width="220"/><br/><sub><b>Login Screen</b></sub></td>
    <td align="center"><img src="docs/screenshots/SignUp.png" width="220"/><br/><sub><b>Sign Up Screen</b></sub></td>
  </tr>
</table>

### 👤 Customer Flow
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/UserHome.png" width="200"/><br/><sub><b>Home & Live GPS</b></sub></td>
    <td align="center"><img src="docs/screenshots/MachinesMap.png" width="200"/><br/><sub><b>OSM Map & Search</b></sub></td>
    <td align="center"><img src="docs/screenshots/Cart.png" width="200"/><br/><sub><b>Cloud-Synced Cart</b></sub></td>
    <td align="center"><img src="docs/screenshots/OrderConfirm.png" width="200"/><br/><sub><b>Order Review</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/SuccessPayment.png" width="200"/><br/><sub><b>Payment Success</b></sub></td>
    <td align="center"><img src="docs/screenshots/OrderHistory.png" width="200"/><br/><sub><b>Orders History</b></sub></td>
    <td align="center"><img src="docs/screenshots/UserProfile.png" width="200"/><br/><sub><b>User Profile</b></sub></td>
    <td align="center"><img src="docs/screenshots/ProfileEdit.png" width="200"/><br/><sub><b>Edit Profile & Card</b></sub></td>
  </tr>
</table>

### 🛡️ Admin Dashboard
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/AdminHome.png" width="200"/><br/><sub><b>Machines Fleet</b></sub></td>
    <td align="center"><img src="docs/screenshots/add_new_machine.png" width="200"/><br/><sub><b>Add Machine (OSM)</b></sub></td>
    <td align="center"><img src="docs/screenshots/machine_matrix.png" width="200"/><br/><sub><b>5×5 Slot Matrix</b></sub></td>
    <td align="center"><img src="docs/screenshots/admin_catalog.png" width="200"/><br/><sub><b>Medicine Catalog</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/admin_orders_report.png" width="200"/><br/><sub><b>Sales Analytics</b></sub></td>
    <td align="center"><img src="docs/screenshots/admin_order_report2.png" width="200"/><br/><sub><b>Interactive Charts</b></sub></td>
    <td align="center"><img src="docs/screenshots/admin_order_report3.png" width="200"/><br/><sub><b>Top Medicines & Kiosks</b></sub></td>
    <td align="center"><img src="docs/screenshots/admin_profile.png" width="200"/><br/><sub><b>Admin Profile</b></sub></td>
  </tr>
</table>

---

## 🔄 Complete System Sequence Diagrams

### 1️⃣ Customer (User) End-to-End Sequence

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App (GoRouter + Cubits)
    participant Auth as Firebase Auth
    participant GPS as Geolocator & OSM
    participant FS as Cloud Firestore

    User->>App: Launch App & Sign In (Email / Google / Guest)
    App->>Auth: Authenticate & Resolve Role (user)
    Auth-->>App: UserEntity
    App->>FS: Bind User & Restore savedCart (users/{uid})
    App->>GPS: Watch Live GPS Status Stream
    GPS-->>App: Current Coordinates (or GPS Disabled)
    App->>FS: Stream Active Machines (machines)
    FS-->>App: Active Kiosks List
    App-->>User: Auto-Select Nearest Kiosk (or Show Embedded OSM Map)

    User->>App: Browse / Search Medicines & Add to Cart
    App->>FS: Sync Cart Automatically to users/{uid}.savedCart

    User->>App: Proceed to 4-Step Checkout
    App-->>User: Step 1 — Simulated QR Verification (Auto-Succeeds)
    App-->>User: Step 2 — Mock Payment Entry (Auto-Succeeds)
    User->>App: Step 3 — Confirm Order (idempotencyOrderId)

    App->>FS: Run Atomic Firestore Transaction
    FS->>FS: 1. Check orders/{orderId} (Idempotency Guard)
    FS->>FS: 2. Validate Machine Status, Live Stock & Prices
    alt Stock Insufficient or Price Changed
        FS-->>App: Abort Transaction & Return Live Values
        App-->>User: Show Failure Screen + Sync Cart + Retry Option
    else Validated
        FS->>FS: 3. Decrement Slot Stock & Create Order Document
        FS-->>App: Return Completed Order
        App->>FS: Clear savedCart
        App-->>User: Step 4 — Show Payment Success & Pickup Receipt
    end
```

### 2️⃣ Admin End-to-End Sequence

```mermaid
sequenceDiagram
    actor Admin
    participant App as Admin Dashboard (BLoC / Cubit)
    participant Auth as Firebase Auth
    participant Cloud as Cloudinary API
    participant FS as Cloud Firestore

    Admin->>App: Sign In with Admin Account
    App->>Auth: Authenticate & Verify Role (admin)
    Auth-->>App: Admin UserEntity
    App->>FS: Stream Owned Machines (machines where adminId == uid)
    FS-->>App: Live Fleet Updates

    rect rgb(236, 253, 245)
        Note over Admin,FS: Machine Fleet & 5×5 Matrix Management
        Admin->>App: Add / Edit Machine + Pick Location on OpenStreetMap
        App->>FS: Save Machine Document + Initialize 25 Slots (A1..E5)
        Admin->>App: Open 5×5 Matrix & Assign Medicine / Restock Slot
        App->>FS: Update machines/{machineId}/inventory/{slotId}
    end

    rect rgb(239, 246, 255)
        Note over Admin,Cloud: Central Medicine Catalog
        Admin->>App: Add / Edit Medicine + Pick Product Image
        App->>Cloud: Unsigned Multipart Upload (medicines folder)
        Cloud-->>App: Optimized HTTPS imageUrl
        App->>FS: Upsert medicines/{medicineId} with HTTPS URL
    end

    rect rgb(245, 243, 255)
        Note over Admin,FS: Sales Analytics & Reporting
        Admin->>App: Open Analytics Tab & Filter (Day / Month / Year / Machine)
        App->>FS: Query Orders for Admin's Machines
        FS-->>App: Orders List
        App-->>Admin: Render KPIs, Zero-Sales Days, Bar Charts & Top Medicines
    end
```

---

## 🏗️ Architecture & Project Structure

Built with **Feature-First Clean Architecture**, **BLoC/Cubit**, **GetIt DI**, and **GoRouter**:

```text
lib/
├── core/
│   ├── di/            # GetIt Dependency Injection container
│   ├── errors/        # Typed Failures & Exceptions (Stock, Price, Network)
│   ├── network/       # Cross-platform NetworkInfo + Global Offline Banner
│   ├── routing/       # GoRouter with Auth & Web-Reload guards
│   ├── services/      # LocationService (live GPS stream) & CloudinaryUploadService
│   ├── theme/         # Medical Emerald & Frosted Glass Design System
│   └── widgets/       # Reusable Blurred Dialogs & Safe Image Loader
└── features/
    ├── auth/          # Login, SignUp, Google Auth, Forgot Password, Splash
    ├── user/          # Store, OSM Map, Cloud Cart, Atomic Checkout, Orders, Profile
    └── admin/         # Kiosk Fleet, 5×5 Inventory Matrix, Catalog, Analytics & Charts
```

### 🔥 Firestore Data Model

```text
users/{uid}                       # Profile, role (user/admin), masked card, savedCart
medicines/{medicineId}            # Central catalog with Cloudinary HTTPS imageUrl
machines/{machineId}              # GeoPoint location, status, qrSecret, adminId
  └── inventory/{A1..E5}          # Slot medicine snapshot, live price, stock & maxCapacity
orders/{orderId}                  # Idempotent atomic order records + dispensed items
```

---

## 📦 Packages & Dependencies

### State Management, Routing & Architecture
| Package | Version | Purpose |
| :--- | :--- | :--- |
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | `^9.1.1` | State management (`Cubit` / `BLoC`) across Auth, User, and Admin modules |
| [`equatable`](https://pub.dev/packages/equatable) | `^3.0.0` | Value equality for entities and Cubit states |
| [`dartz`](https://pub.dev/packages/dartz) | `^0.10.1` | Functional error handling (`Either<Failure, T>`) in Clean Architecture repositories |
| [`get_it`](https://pub.dev/packages/get_it) | `^9.3.0` | Service locator & dependency injection container |
| [`go_router`](https://pub.dev/packages/go_router) | `^18.1.5` | Declarative navigation with route guards & Web reload protection |

### Firebase & Authentication
| Package | Version | Purpose |
| :--- | :--- | :--- |
| [`firebase_core`](https://pub.dev/packages/firebase_core) | `^5.1.0` | Core Firebase initialization across Android, iOS & Web |
| [`firebase_auth`](https://pub.dev/packages/firebase_auth) | `^7.0.1` | Email/Password auth, session persistence, password reset & re-authentication |
| [`cloud_firestore`](https://pub.dev/packages/cloud_firestore) | `^7.1.0` | Real-time NoSQL database, offline persistence, cloud-synced cart & atomic transactions |
| [`google_sign_in`](https://pub.dev/packages/google_sign_in) | `^6.1.0` | One-tap Google OAuth sign-in |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | `^9.0.0` | Encrypted local storage for sensitive session data |

### Maps, Geolocation & Connectivity
| Package | Version | Purpose |
| :--- | :--- | :--- |
| [`flutter_map`](https://pub.dev/packages/flutter_map) | `^8.4.0` | Interactive OpenStreetMap (OSM) views for Home, kiosk discovery & admin picker |
| [`latlong2`](https://pub.dev/packages/latlong2) | `^0.10.1` | Geographic coordinates (`LatLng`) handling for maps and distance calculations |
| [`geolocator`](https://pub.dev/packages/geolocator) | `^14.0.2` | Live GPS position, real-time GPS toggle stream & nearest-kiosk distance sorting |
| [`connectivity_plus`](https://pub.dev/packages/connectivity_plus) | `^7.3.1` | Real-time network monitoring powering the global offline banner |
| [`url_launcher`](https://pub.dev/packages/url_launcher) | `^6.3.3` | Opening external map directions & links |

### Media, Networking & UI Polish
| Package | Version | Purpose |
| :--- | :--- | :--- |
| [`http`](https://pub.dev/packages/http) | `^1.6.0` | Multipart image uploads to Cloudinary & CORS-safe connectivity ping |
| [`image_picker`](https://pub.dev/packages/image_picker) | `^1.2.4` | Picking product and profile images from gallery/camera |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | `^4.1.1` | Fast disk/memory caching for Cloudinary medicine & profile photos |
| [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) | `^2.4.8` | Native splash screen configuration (Android 12+, iOS & Web) |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | iOS-style system icons |

### Developer & Build Tools
| Package | Version | Purpose |
| :--- | :--- | :--- |
| [`device_preview`](https://pub.dev/packages/device_preview) | `^3.0.0` | Multi-device responsive preview via Flutter DevTools (`DevicePreview.enable()`) |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) | `^0.14.4` | Automated app launcher icon generation for Android, iOS & Web |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | `^6.0.0` | Recommended Dart & Flutter static analysis lint rules |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>= 3.x`
- Firebase project (**Authentication** & **Cloud Firestore** enabled)
- Cloudinary account with an unsigned upload preset

### Installation & Run
```bash
# 1. Clone the repository
git clone https://github.com/AhmedShehata2004/medical-vending-machine.git
cd medical-vending-machine

# 2. Install dependencies
flutter pub get

# 3. Run the application
flutter run
```

---

## 👨‍💻 Author

**Ahmed Shehata**
- GitHub: [@AhmedShehata2004](https://github.com/AhmedShehata2004)

If you found this project helpful, feel free to give it a ⭐!
````