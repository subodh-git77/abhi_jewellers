# 💎 Abhi Jewellers – Jewellery Shopping App

A modern jewellery shopping application built using **Flutter and Firebase**, featuring a premium black-and-gold UI, real-time product management, secure authentication, shopping cart, order management, and live gold and silver rates.

The application provides a smooth shopping experience for customers and powerful management capabilities for administrators.

---

## 📱 App Preview

\<p align="center">   \<img src="assets/icon/app_icon.png" alt="Abhi Jewellers Logo" width="150"/> \</p>

\<p align="center">   \<strong>Abhi Jewellers\</strong>   \<br/>   \<em>Elegance • Trust • Tradition\</em> \</p>

---

## ✨ Features

### 👤 Customer Features

- User registration and login using Firebase Authentication.
- Browse jewellery collections.
- View product details.
- Add products to shopping cart.
- Increase or decrease product quantities.
- Automatic cart total calculation.
- Place orders with customer details.
- Track order status.
- View live gold and silver rates.
- Customer profile management.
- Contact information and support.

### 👑 Admin Features

- Admin authentication and role-based access.
- Add new jewellery products.
- Edit existing product details.
- Delete products.
- Manage product availability.
- View customer orders in real time.
- Update order statuses.
- Manage gold and silver rates.

### 🎨 UI/UX Features

- Premium black-and-gold theme.
- Modern Material Design interface.
- Bottom navigation.
- Product cards with network images.
- Responsive layouts.
- Smooth navigation and interactions.

---

## 🛠️ Tech Stack

| Technology              | Purpose                       |
| ----------------------- | ----------------------------- |
| Flutter                 | Cross-platform UI development |
| Dart                    | Application programming       |
| Firebase Authentication | User authentication           |
| Cloud Firestore         | Real-time database            |
| Firebase Storage        | Image storage                 |
| Provider                | State management              |
| Cached Network Image    | Image caching                 |
| Carousel Slider         | Image carousel                |
| Material Design         | UI components                 |

---

## 🏗️ Project Architecture

```text
abhi_jewellers/
│
├── lib/
│   ├── core/
│   │   └── theme/
│   │       └── app_theme.dart
│   │
│   ├── data/
│   │   └── models/
│   │       └── order_model.dart
│   │
│   ├── presentation/
│   │   ├── navigation/
│   │   │   └── main_navigation.dart
│   │   │
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   ├── product_provider.dart
│   │   │   ├── cart_provider.dart
│   │   │   ├── order_provider.dart
│   │   │   └── rates_provider.dart
│   │   │
│   │   ├── screens/
│   │   │   ├── auth/
│   │   │   ├── home/
│   │   │   ├── shop/
│   │   │   ├── cart/
│   │   │   ├── product/
│   │   │   ├── profile/
│   │   │   ├── contact/
│   │   │   ├── rates/
│   │   │   └── admin/
│   │   │
│   │   └── widgets/
│   │
│   ├── firebase_options.dart
│   └── main.dart
│
├── assets/
│   └── icon/
│       └── app_icon.png
│
├── android/
├── ios/
├── pubspec.yaml
└── README.md
```

---

## 🔥 Firebase Configuration

The application uses the following Firebase services:

- **Firebase Authentication:** Handles customer login and registration.
- **Cloud Firestore:** Stores users, products, orders, and live metal rates.
- **Firebase Storage:** Supports jewellery image storage.

### Firestore Collections

| Collection | Purpose                       |
| ---------- | ----------------------------- |
| users      | User profiles and roles       |
| products   | Jewellery product information |
| orders     | Customer orders               |
| settings   | Gold and silver rates         |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio
- VS Code (recommended)
- Firebase account

### 1. Clone the Repository

```bash
git clone https://github.com/subodh-git77/abhi_jewellers.git
```

### 2. Open the Project

```bash
cd abhi_jewellers
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure your Firebase project using FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Make sure the following Firebase services are enabled in your Firebase Console:

- Firebase Authentication
- Cloud Firestore
- Firebase Storage

### 5. Run the Application

```bash
flutter run
```

---

## 📦 Build APK

To generate a release APK, run:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔐 Security

- Firebase Authentication for account management.
- Role-based admin access.
- Firestore Security Rules.
- User-specific order access should be enforced through Firestore rules.
- Admin-only product and rate management.

**Security Note:** Configure and test Firebase Security Rules before deploying the application publicly. Never commit private service-account credentials or signing keys.

---

## 🗺️ Future Improvements

- [ ] Wishlist and favourites.
- [ ] Product category filters.
- [ ] Advanced product search.
- [ ] Firebase Storage image upload from admin panel.
- [ ] WhatsApp order integration.
- [ ] Payment gateway integration.
- [ ] Push notifications.
- [ ] Advanced order tracking.
- [ ] Product reviews and ratings.
- [ ] Analytics dashboard for administrators.

---

## 👨‍💻 Developer

**Subodh Kumar Agrahari**

- GitHub: [subodh-git77](https://github.com/subodh-git77)
- Project Repository: [Abhi Jewellers](https://github.com/subodh-git77/abhi_jewellers)

---

## 📄 License

This project is developed for the Abhi Jewellers application. All rights reserved unless otherwise specified.

---

\<p align="center">   \<strong>💎 Abhi Jewellers\</strong>   \<br/>   \<em>Bringing Elegance to Every Occasion.\</em> \</p>
