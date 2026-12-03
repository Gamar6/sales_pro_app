# Fiva Sales App — Mobile

> Flutter-based mobile application for Fiva Food's field sales operations.

Fiva Sales App is a mobile application for field sales representatives. It supports store visits, visit reporting, weekly visit schedules, field store registration, stock monitoring, store retention, and sales support activities.

The mobile application communicates with the Fiva Sales App Backend through authenticated REST API requests.

## Table of Contents

- [Overview](#overview)
- [Application Workflow](#application-workflow)
- [Features](#features)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Backend API Integration](#backend-api-integration)
- [Local Data and Offline Behavior](#local-data-and-offline-behavior)
- [Installation and Setup](#installation-and-setup)
- [Development Commands](#development-commands)
- [Build](#build)
- [Testing](#testing)
- [Security Notes](#security-notes)
- [Supported Platforms](#supported-platforms)
- [Related Repository](#related-repository)
- [Project Information](#project-information)

---

## Overview

The application is designed primarily for Android devices used by field sales representatives.

Its main responsibilities are:

- Authenticate sales users and maintain their local session.
- Display dashboard information and the current active visit.
- Retrieve assigned weekly visit plans.
- Find stores and manage store visit claims.
- Capture GPS coordinates for field activity records.
- Submit visit reports and supporting photos.
- Register stores discovered by sales representatives.
- Display visit history and allow supported report corrections.
- Display stock and store retention information.
- Provide price simulation and profile management.

The mobile app is a client application. Business validation, visit ownership, report persistence, and operational data processing are handled by the backend.

## Application Workflow

```text
                         Login
                           |
                           v
                         Home
                           |
        +------------------+-------------------+
        |                  |                   |
        v                  v                   v
  Weekly Planner      Store Visits        Field Store
        |                  |              Registration
        |                  v                   |
        |             Select Store              |
        |                  |                   |
        |              Claim Store              |
        |                  |                   |
        |              Active Visit             |
        |                  |                   |
        |             Capture GPS               |
        |                  |                   |
        |             Fill Report               |
        |                  |                   |
        |             Upload Photos             |
        |                  |                   |
        |             Submit Report             |
        |                  |                   |
        +------------------+-------------------+
                           |
                           v
                    Visit History
                           |
                           v
                    Visit Details
                           |
                           v
                    Visit Correction

Other modules: Stock, Store Retention, Price Simulation, Profile
```

## Features

### Authentication and Session

The authentication module provides:

- Login using username and password.
- Forgot password.
- Reset password.
- Change password.
- Automatic session check during application startup.
- Logout and local session cleanup.

After a successful login, the application stores the authentication token and basic user information with `SharedPreferences`. Protected API requests include the token as a Bearer token.

The startup flow checks for a locally stored token to decide whether to open the Home or Login screen. This local check does not independently validate token expiry; protected API responses remain authoritative.

### Home Dashboard

The Home screen is the main workspace for sales representatives.

It includes:

- Sales user information and profile photo.
- Dashboard visit information.
- Active visit information.
- Today's weekly visit schedule.
- Recent visit history.
- Shortcuts to the main application modules.
- Refresh and retry states for data loading.

The dashboard loads its main data asynchronously. Where supported, previously cached data can be shown while the application attempts to refresh from the backend.

### Weekly Visit Planner

The Weekly Visit Planner displays the sales representative's assigned schedule.

Capabilities include:

- Display today's schedule on the Home screen.
- Open the full weekly planner.
- Navigate to the previous or next week.
- Refresh the selected week's schedule.
- Group schedule entries by day.
- Display customer/store name, customer identifier, priority, task, and visit status.

The planner uses Monday as the first day of the week. The mobile app retrieves the selected week's data from the backend; it does not create or publish schedules.

Supported schedule statuses:

| API status | Display label    |
| ---------- | ---------------- |
| `Planned`  | Direncanakan     |
| `Visited`  | Sudah dikunjungi |
| `Missed`   | Terlewat         |

API:

```http
GET /api/v1/weekly-visit-plans?week_start=YYYY-MM-DD
```

`week_start` is calculated by the app as the Monday date of the selected week.

### Store Visit Management

Store visits are a core field workflow.

The application allows sales representatives to:

1. Browse available stores.
2. Search and filter the store list.
3. Sort stores, including by distance when location data is available.
4. Claim an available store.
5. Continue an active visit.
6. Submit the visit report.
7. Cancel an active visit where supported.
8. Review previous visits.

The active visit is retrieved from the backend so the application can restore the current visit context when the Home screen is opened again.

Relevant API endpoints:

```http
GET  /api/visits/active
POST /api/store-visits/claim
POST /api/store-visits/{visit_id}/cancel
GET  /api/store-visits/history
```

The backend controls claim availability, visit ownership, and visit state.

### GPS and Location

The application uses the device location service through `geolocator`.

Location functionality includes:

- Checking whether device location services are enabled.
- Requesting location permission when needed.
- Retrieving the current position with high accuracy.
- Reading latitude, longitude, and reported accuracy.
- Calculating distance between two coordinates.
- Displaying distances in meters or kilometers.

GPS coordinates and accuracy are included in visit report data. The backend performs the authoritative location and visit validation; the client-side distance calculation is used for mobile presentation and workflow support.

The project includes map-related dependencies (`flutter_map`, `latlong2`, and `google_maps_flutter`) for map-related screens and location presentation.

### Visit Reports

Sales representatives submit a structured report as part of a visit.

The report model supports:

- Store type and store identifier.
- Active visit identifier for regular stores.
- PIC / contact person name.
- One or more activities.
- Stock percentage.
- Stock quantity in pieces.
- Notes.
- Visit photos.
- Check-in photo for field store reports.
- Check-in latitude and longitude.
- GPS accuracy.
- Visit timestamp and location capture timestamp.

The report form includes activity options such as **Tukar Faktur** and **Tagihan**. These are submitted as visit activities; they are not separate mobile modules or payment-processing flows.

Report submission uses multipart form data so that report fields and photos can be uploaded together.

**Regular store report**

```http
POST /api/store-visits/{visit_id}/submit-report
Content-Type: multipart/form-data
```

**Field store report**

```http
POST /api/v1/visit-reports
Content-Type: multipart/form-data
```

The `VisitReportModel` builds separate form fields for regular-store and field-store report requests. Photo files are sent using `photos[]`; field-store reports can also include `check_in_photo`.

### Field Store Registration

Sales representatives can register a store discovered during field operations.

The registration form collects store information, including:

- Store name.
- Owner name.
- Phone number.
- Address.
- GPS latitude and longitude.
- Store photo.

The photo can be captured using the camera or selected from the device's image picker. The app uploads the store details and photo in a multipart request.

API:

```http
POST /api/v1/field-stores
Content-Type: multipart/form-data
```

After the store is created, the app uses the returned store record/ID when submitting its visit report. Field Store registration is a separate flow from claiming an existing regular store.

### Visit History

The Visit History screen retrieves previously recorded store visits.

Capabilities include:

- Display visit history returned by the backend.
- Open a visit's detail screen.
- Refresh the history.
- Display cached history when a refresh fails and cached data is available.

API:

```http
GET /api/store-visits/history
```

### Visit Details and Photo Viewer

The completed visit detail screen displays visit information and the submitted report.

It includes:

- Store name and address.
- Check-in and check-out information.
- PIC name.
- Activities.
- Stock values.
- Notes.
- Visit photos.

Visit photos can be opened in an expanded viewer to inspect them in full-screen mode and zoom in or out.

### Visit Correction

The Visit Correction feature is available from the completed visit detail screen.

The mobile interface supports:

- Loading the correction history.
- Displaying the original report and latest effective report.
- Editing supported report fields.
- Requiring a correction reason.
- Displaying the correction deadline/countdown supplied by the backend.
- Showing correction history and before/after values.

Supported fields include:

- PIC name.
- Activities.
- Stock percentage.
- Stock quantity.
- Notes.

API:

```http
GET  /api/store-visits/{visit_id}/corrections
POST /api/store-visits/{visit_id}/corrections
```

The app sends an `Idempotency-Key` with correction submissions to protect against duplicate requests. The backend remains authoritative for visit ownership, completion state, correction eligibility, and the correction deadline. The countdown in the app is informational.

### Stock Monitoring

The Stock screen displays stock information retrieved from the backend.

The interface includes:

- Total SKU count.
- Low-stock count.
- Product stock information.
- Refresh and retry handling.
- Cached stock data when a request fails and a previous cache is available.

API:

```http
GET /api/stocks
```

### Store Retention

The Store Retention screen displays store/customer retention data retrieved from the backend.

The mobile app parses the response into typed model objects and provides store browsing tools such as search, filtering, and sorting. The store list can be prioritized and sorted using the data returned by the backend. The screen also supports displaying cached store data when available.

API:

```http
GET /api/retensi
```

### Price Simulation

The application includes a Price Simulation screen for sales-related price calculations.

Main screen:

```text
lib/screens/sim_harga/sim_harga.dart
```

The calculation interface is implemented in the Flutter application.

### Profile Management

The Profile screen provides:

- View profile information.
- Change username.
- Change password.
- Upload profile photo.
- Logout.

Profile photo upload uses multipart form data.

Relevant API endpoints:

```http
GET  /api/user
PUT  /api/user/username
POST /api/profile/photo
POST /api/change-password
```

### Password Reset Deep Link

The app supports opening the password reset screen through an application deep link.

Configured URI format:

```text
fieldoperations://reset-password?token=<token>&email=<email>
```

The application uses the `app_links` package to handle both an initial deep link and links received while the app is running. When the URI scheme and host match the reset-password route and the required query parameters are present, the app navigates to the Reset Password screen.

---

## Architecture

The Flutter application is organized into screens, models, services, widgets, and utility code.

```text
+-------------------------------------------+
|              Fiva Sales App               |
|                  Flutter                  |
|                                           |
|  Screens        Models        Widgets     |
|  Services       API Config                |
+----------------------+--------------------+
                       |
                       | HTTPS / REST API
                       |
+----------------------v--------------------+
|            Fiva Sales App Backend         |
|                  Laravel                  |
|                                           |
| Authentication | Visits | Reports         |
| Weekly Planner | Stock  | Retention       |
+-------------------------------------------+
                       |
                       v
                 Backend Systems
```

The mobile app handles presentation, user interaction, local session storage, request construction, and response parsing. Persistent operational records and business rules are handled by the backend.

## Technology Stack

### Core

| Technology      | Purpose                              |
| --------------- | ------------------------------------ |
| Flutter         | Cross-platform application framework |
| Dart            | Application programming language     |
| Material Design | User interface components            |

### Networking and Local Storage

| Package              | Purpose                                       |
| -------------------- | --------------------------------------------- |
| `http`               | REST API communication and multipart requests |
| `shared_preferences` | Local session and lightweight cache storage   |

### Location and Maps

| Package               | Purpose                                                 |
| --------------------- | ------------------------------------------------------- |
| `geolocator`          | Device location, GPS accuracy, and distance calculation |
| `flutter_map`         | Map visualization                                       |
| `latlong2`            | Geographic coordinates                                  |
| `google_maps_flutter` | Google Maps integration                                 |

### Media and Navigation

| Package        | Purpose                          |
| -------------- | -------------------------------- |
| `image_picker` | Capture or select photos         |
| `app_links`    | Handle password reset deep links |
| `url_launcher` | Open external URLs               |

### Utilities and Branding

| Package                  | Purpose                    |
| ------------------------ | -------------------------- |
| `intl`                   | Date and number formatting |
| `flutter_native_splash`  | Native splash screen       |
| `flutter_launcher_icons` | Application launcher icons |
| `cupertino_icons`        | Cupertino-style icons      |

Dependency versions are maintained in `pubspec.yaml`.

## Project Structure

The following is a high-level structure of the application source:

```text
sales_pro_app/
├── android/
├── ios/
├── macos/
├── web/
├── windows/
├── assets/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── contact_person.dart
│   │   ├── field_store_model.dart
│   │   ├── login_response.dart
│   │   ├── partner_model.dart
│   │   ├── status_style.dart
│   │   ├── stock_model.dart
│   │   ├── store_model.dart
│   │   ├── visit_correction_history_model.dart
│   │   ├── visit_report_model.dart
│   │   └── weekly_visit_plan_item.dart
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── forgot_password_screen.dart
│   │   │   └── reset_password_screen.dart
│   │   ├── home/
│   │   │   ├── add_field_store_screen.dart
│   │   │   ├── detail_kunjungan_page.dart
│   │   │   ├── history_visit.dart
│   │   │   ├── home.dart
│   │   │   ├── report.dart
│   │   │   └── weekly_visit_planner_page.dart
│   │   ├── profile/
│   │   │   ├── profile_screen.dart
│   │   │   └── change_password_screen.dart
│   │   ├── retensi/
│   │   │   └── retensi_toko.dart
│   │   ├── sim_harga/
│   │   │   └── sim_harga.dart
│   │   └── stock/
│   │       └── stock_page.dart
│   ├── services/
│   │   ├── api_config.dart
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── field_store_service.dart
│   │   ├── location_service.dart
│   │   ├── stock_service.dart
│   │   ├── store_retention_service.dart
│   │   ├── store_visit_service.dart
│   │   ├── visit_service.dart
│   │   └── weekly_visit_planner_service.dart
│   ├── utils/
│   │   └── date_helper.dart
│   └── widgets/
│       ├── async_state_widgets.dart
│       ├── bottom_nav_widget.dart
│       └── home_header.dart
├── test/
├── pubspec.yaml
└── README.md
```

This is a representative source layout; individual files may be added or reorganized as development continues.

## Backend API Integration

### API Configuration

API configuration is centralized in:

```text
lib/services/api_config.dart
```

The configuration provides:

- API base URL.
- Version 1 API base URL (`/v1`).
- Default request timeout.
- Upload timeout.
- Shared HTTP request helpers.
- Bearer token header generation.

The current source defines a production API base URL. For another environment, update the base URL through the project's configuration before building. Do not commit private endpoints, credentials, or environment-specific secrets.

### Request Headers

Authenticated requests use:

```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <token>
```

Multipart requests remove the JSON `Content-Type` header so the HTTP client can generate the multipart boundary.

### Endpoint Summary

| Module                      | Method | Endpoint                                           |
| --------------------------- | ------ | -------------------------------------------------- |
| Login                       | `POST` | `/api/login`                                       |
| Forgot password             | `POST` | `/api/forgot-password`                             |
| Reset password              | `POST` | `/api/reset-password`                              |
| Change password             | `POST` | `/api/change-password`                             |
| Profile                     | `GET`  | `/api/user`                                        |
| Update username             | `PUT`  | `/api/user/username`                               |
| Profile photo               | `POST` | `/api/profile/photo`                               |
| Active visit                | `GET`  | `/api/visits/active`                               |
| Claim store                 | `POST` | `/api/store-visits/claim`                          |
| Cancel visit                | `POST` | `/api/store-visits/{visit_id}/cancel`              |
| Submit regular store report | `POST` | `/api/store-visits/{visit_id}/submit-report`       |
| Visit history               | `GET`  | `/api/store-visits/history`                        |
| Visit correction history    | `GET`  | `/api/store-visits/{visit_id}/corrections`         |
| Submit visit correction     | `POST` | `/api/store-visits/{visit_id}/corrections`         |
| Register field store        | `POST` | `/api/v1/field-stores`                             |
| Submit field store report   | `POST` | `/api/v1/visit-reports`                            |
| Weekly visit planner        | `GET`  | `/api/v1/weekly-visit-plans?week_start=YYYY-MM-DD` |
| Stock                       | `GET`  | `/api/stocks`                                      |
| Store retention             | `GET`  | `/api/retensi`                                     |
| Contact persons             | `GET`  | `/api/contact-persons`                             |

The endpoint list describes routes called by the mobile client. Request validation, authorization, and final business behavior are implemented by the backend.

## Local Data and Offline Behavior

The app uses `SharedPreferences` for session values and selected lightweight data caches.

Session values include:

```text
token
user_id
user_name
username
```

The app also stores selected cached data using user-scoped keys, including:

- Store retention/partner data.
- Visit history.
- Stock response data.
- Profile photo URL.

For supported screens, the application can display previously cached data when a network request fails and provides a retry/refresh action.

Offline support is limited to reading previously cached data. The app does not provide a general offline queue for submitting visits or reports. Weekly Visit Planner data is requested from the API and is not described as an offline-first feature.

## Installation and Setup

### Requirements

Prepare the following tools:

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`.
- Dart SDK.
- Git.
- Android Studio and Android SDK for Android development.
- Xcode for iOS and macOS builds.
- Platform-specific build tools for other targets.

Check the local Flutter environment:

```bash
flutter doctor
```

### 1. Clone the Repository

```bash
git clone https://github.com/Gamar6/sales_pro_app.git
cd sales_pro_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure the Backend API

Open:

```text
lib/services/api_config.dart
```

Set the API base URL for the environment you want to use:

```dart
class ApiConfig {
  static const String baseUrl = 'https://your-backend-host/api';
}
```

The versioned API base URL is derived from this value by appending `/v1`.

For Android Emulator development, `localhost` refers to the emulator itself, not the development computer. Use a backend address reachable from the emulator or device.

### 4. Run the Application

Connect a device or start an emulator:

```bash
flutter devices
flutter run
```

To target a specific device:

```bash
flutter run -d <device-id>
```

## Development Commands

Run the common development checks:

```bash
# Install/update package dependencies
flutter pub get

# Analyze Dart source
flutter analyze

# Run automated tests
flutter test

# Run the application
flutter run
```

## Build

### Android APK

```bash
flutter build apk --release
```

Output directory:

```text
build/app/outputs/flutter-apk/
```

For architecture-specific APKs:

```bash
flutter build apk --split-per-abi
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### Other Platform Targets

The repository includes Flutter platform folders for iOS, Web, Windows, and macOS.

```bash
flutter build web
flutter build windows
flutter build macos
flutter build ios
```

The iOS and macOS builds require macOS and Xcode. Platform-specific configuration may be required before producing distributable builds.

## Testing

Run the automated test suite:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

The test suite includes coverage for application models and selected widget workflows, including weekly visit planner data/display and visit report activity selections.

## Security Notes

- Do not commit production credentials, authentication tokens, or private configuration.
- Do not expose user or customer data in logs, screenshots, test fixtures, or documentation.
- Use HTTPS for production API communication.
- Keep API environment configuration appropriate for each build environment.
- Treat the locally stored token as sensitive session data.
- Backend authorization and validation must remain authoritative; client-side checks are not a security boundary.

## Supported Platforms

Flutter platform targets present in the repository include:

| Platform | Project target                      |
| -------- | ----------------------------------- |
| Android  | Present; primary field-use target   |
| iOS      | Present                             |
| Web      | Present                             |
| Windows  | Present                             |
| macOS    | Present                             |
| Linux    | Not listed in the project structure |

The primary usage of this application is Android mobile devices for field sales operations.

## Related Repository

### Backend and Admin Dashboard

[Fiva Sales App Backend](https://github.com/Gamar6/api_sales_pro_app)

The backend repository contains the Laravel API and administrative application used by the mobile client.

## Project Information

**Project:** Fiva Sales App — Mobile  
**Framework:** Flutter  
**Repository:** [Gamar6/sales_pro_app](https://github.com/Gamar6/sales_pro_app)  
**Maintainer:** Gamar6

The application is maintained as an internal field sales tool.
