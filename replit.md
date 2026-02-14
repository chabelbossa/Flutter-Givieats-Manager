# Giveats Manager - Flutter Native Mobile App

## Overview
Giveats Manager is a Flutter native mobile application designed for restaurant order management. It offers a tablet-first interface to efficiently handle Delivery, Takeaway, and Reservation order types, along with their associated service workflows. The application aims to be a robust and intuitive platform for restaurant operations, providing comprehensive order management, real-time status tracking, grouped order handling, and notifications.

## User Preferences
- Multilingual UI (8 languages: FR, EN, ES, ZH, AR, PT, DE, IT) - default French
- Flutter mobile (Android/iOS) only — web app in a separate Next.js project
- Based on Figma design patterns
- Data model must match Flutter API expectations
- Optimized for tablet and mobile phone use (adaptive layout)
- Order page with 3 flows: Livraison, À emporter, Réservation
- 3-stage delivery service flow: en cuisine → attente livreur → en livraison → archivé
- Grouped orders with host/guest navigation between members
- Real-time Mercure SSE notifications with sounds and vibration

## System Architecture
The application is built with Dart and Flutter, utilizing Riverpod for state management and `go_router` for navigation. HTTP requests are handled by Dio with JWT interceptors, and local data storage uses `flutter_secure_storage` and `shared_preferences`.

### UI/UX Design System
- **Color Scheme**: Primary purple with orange accents for CTAs. Feedback colors are standard green, red, and blue. Order borders are color-coded by type.
- **Components**: Buttons are pill-shaped, and cards are white with rounded corners and no elevation.
- **Navigation**: Tablets use a purple gradient sidebar, while phones use a BottomNavigationBar.
- **Typography**: The Nunito font family is used throughout.
- **Adaptive Layouts**: Uses responsive helpers for conditional rendering based on device type (tablet or phone).

### Core Features and Technical Implementations
- **Authentication**: Includes full authentication flow with secure JWT token handling and auto-refresh.
- **Data Models**: All API data is parsed into strongly typed Dart models.
- **Order Management**: Comprehensive system with `OrderCard`, `OrderModal`, type/status tabs, time filtering, and CSV export.
- **Floor Plan Management**: Modular screens for editing floor plans, managing tables, generating QR codes, and integrating with reservations.
- **Restaurant Settings**: Dynamic loading of restaurant categories and tags, team management, customer feedback display, SEPA payment settings, fidelity programs, and legal acceptance handling.
- **Subscription Management**: Dynamic subscription pricing, activation flows, cancellation logic with engagement enforcement, and legal document access.
- **Order Mode Propagation**: Restaurant's enabled order modes (`Réservation`, `À emporter`, `Livraison`, `Sur place`) dynamically control UI elements across the application.
- **Promotions**: Management and display of promotions with engagement periods and automatic discounts on menu items.
- **Menu Management**: Advanced system for menu items, toppings, and sub-toppings with contextual pricing and validation.
- **QR Codes**: Generation of table-specific QR codes linking to the restaurant menu, with enhanced previews and payment method badges.
- **FAQ & Help/Support**: API-driven FAQ section with search and category filtering, and a support ticket submission system.
- **Real-time Updates**: Mercure SSE for real-time notifications with sound and vibration, polling fallback, and a `NewOrderOverlay` for new order alerts.
- **Role-Based Permission System**: Manages three access levels (Full Access, Read Only, No Access) across 12 permission keys, with GoRouter guards and UI filtering.
- **Performance**: Optimized with pagination, lazy loading, image caching, and reactive language switching.
- **Translation System**: Comprehensive translation system with 450+ keys across 8 languages, persistent language settings, and a reactive language provider.
- **Error Handling**: Standardized API error propagation with user-friendly toast notifications.
- **Feedback System**: Global utility for consistent toast notifications (success, error, warning, info).
- **Demo Mode System**: Full mock scenario for application features, accessible via a dedicated demo mode toggle.
- **External Delivery Integration**: Automated dispatch orchestration with third-party delivery providers (e.g., Stuart, Uber Eats) based on fee optimization, including driver contact and tracking link display.

### Project Structure
The project is modular, organizing code by domain into `lib/models`, `lib/services`, `lib/providers`, and `lib/features`. It includes environment configuration, shared UI components, a floating pause button for order types, and a consistent modal design.

## External Dependencies
- `dio`: HTTP client.
- `flutter_riverpod`: State management.
- `go_router`: Routing.
- `shared_preferences`: Local storage.
- `flutter_secure_storage`: Secure storage.
- `jwt_decoder`: JWT decoding.
- `intl`: Internationalization.
- `cached_network_image`: Image caching.
- `just_audio`: Audio playback.
- `vibration`: Device vibration.
- `flutter_local_notifications`: Local notifications.
- `image_picker`: Image selection.
- `flutter_svg`: SVG display.
- `fl_chart`: Charting.
- `google_fonts`: Custom fonts.
- `shimmer`: Shimmer loading effects.
- `qr_flutter`: QR code generation.
- `url_launcher`: URL launching.