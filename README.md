# 🌱 SmartAgri: Intelligent Agriculture & Crop Lifecycle Management System

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-18+-339933?logo=node.js)](https://nodejs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.x-3178C6?logo=typescript)](https://www.typescriptlang.org)
[![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python)](https://www.python.org)
[![TensorFlow](https://img.shields.io/badge/TensorFlow-2.x-FF6F00?logo=tensorflow)](https://tensorflow.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## 📌 Executive Summary & Abstract

**SmartAgri** is a full-stack, AI-powered agricultural advisory and lifecycle management platform designed to empower smallholder farmers, agribusinesses, and agronomists. Modern farming faces significant hurdles: late detection of plant diseases, suboptimal fertilizer utilization, lack of real-time market price visibility, and unpredictable microclimates. Furthermore, most digital farming apps fail in remote rural fields due to intermittent or non-existent internet connectivity and reliance on local developer servers.

SmartAgri addresses these critical challenges through a **dual-architecture paradigm**:
1. **Intelligent Cloud Microservices**: Node.js/TypeScript REST API backed by Python deep learning (CNN) disease diagnostics and Scikit-Learn fertilizer recommendations.
2. **Offline-First / Zero-Server Architecture**: An autonomous Flutter mobile application with on-device credential storage, local SQLite/SharedPreferences crop planning, offline Agmarknet mandi benchmarks, Open-Meteo direct satellite weather, and an intelligent on-device leaf health diagnostic engine.

Farmers can run this application anywhere—remotely on 4G/5G mobile networks or completely offline in rural fields without requiring a workstation or backend server to be running.

---

## 🏗️ System Architecture

```mermaid
graph TD
    subgraph MobileClient ["📱 Flutter Mobile Client (Cross-Platform)"]
        UI["Flutter UI (Material 3)"]
        BLoC["BLoC State Management (Auth, Crop, Weather, Mandi, Disease)"]
        LocalStorage["Local Persistent Engine (SharedPreferences / SQLite)"]
        OnDeviceDiag["On-Device Leaf Diagnostic Engine"]
        UI --> BLoC
        BLoC --> LocalStorage
        BLoC --> OnDeviceDiag
    end

    subgraph ExternalAPIs ["🌐 External Public APIs"]
        OpenMeteo["Open-Meteo Meteorological Service"]
        AgmarknetGov["Indian Agmarknet Mandi Pricing Portal"]
    end

    subgraph BackendGateway ["🖥️ Backend Application Server (Port 6070)"]
        ExpressApp["Express.js / TypeScript Gateway"]
        AuthMiddleware["JWT & Role Authorization Guard"]
        InputValidator["Joi Schema Validation"]
        FarmerController["Farmer & Crop Planning Controller"]
        AuthController["Auth & User Profile Controller"]
        ExpressApp --> AuthMiddleware
        ExpressApp --> InputValidator
        ExpressApp --> AuthController
        ExpressApp --> FarmerController
    end

    subgraph MLSever ["🧠 Machine Learning Microservices (Ports 4000 & 5000)"]
        DiseaseFlask["Flask Disease Vision Service (Port 5000)"]
        CNNModel["Deep CNN Classifier (.h5)"]
        FertilizerFlask["Flask Fertilizer Advisor (Port 4000)"]
        RFModel["Random Forest Regressor (.pkl)"]
        DiseaseFlask --> CNNModel
        FertilizerFlask --> RFModel
    end

    BLoC -- "Direct Satellite Weather" --> OpenMeteo
    BLoC -- "Government Price Fallback" --> AgmarknetGov
    BLoC -- "REST API (When Online)" --> ExpressApp
    ExpressApp -- "Internal Microservice Call" --> DiseaseFlask
    ExpressApp -- "Internal Microservice Call" --> FertilizerFlask
```

---

## 🌟 Core Modules & Capabilities

### 1. 🍃 AI Plant Disease Vision & Diagnostics
- **Supported Crops**: Tomato, Potato, Rice, Wheat, Corn, Cabbage, Pepper, Apple.
- **Input Flexibility**: Live phone camera capture (`ImageSource.camera`) or gallery upload (`ImageSource.gallery`).
- **Precision Classification**: Distinguishes between healthy foliage and pathological strains (Early Blight, Late Blight, Leaf Blast, Yellow Rust, Bacterial Spot, Scab).
- **Dual-Layer Inference**:
  - *Cloud Layer*: Deep Convolutional Neural Network (CNN) hosted via Flask microservice.
  - *Edge Layer*: On-device heuristic RGB lesion analyzer that classifies leaf health offline with zero server requirement.
- **Actionable Remediation**: Delivers pathogen description, severity percentage, chemical fungicide/bactericide recommendations, and organic/biological controls (e.g., *Trichoderma*, neem oil, copper sulfate).

### 2. 🧪 Precision Fertilizer Recommendation
- **Agronomic Inputs**: Soil Nitrogen (N), Phosphorus (P), Potassium (K), Soil Moisture (%), Ambient Temperature (°C), Humidity (%), Soil Type (Sandy, Loamy, Black, Clay, Red), and Crop Type.
- **Model**: Multi-class Random Forest trained on agronomic field trials.
- **Output**: Tailored nutrient advisory (e.g., Urea, DAP, 14-35-14, 28-28-0) specifying application dosage and schedule to prevent soil degradation and maximize yield.

### 3. 📊 Real-Time Mandi (Agmarknet) Market Pricing
- **Data Coverage**: Direct integration with the Indian Directorate of Marketing & Inspection (DMI) Agmarknet database.
- **Filtering**: State, District, and Market level filtering across major agricultural commodities (Wheat, Rice, Tomato, Potato, Mustard, Onion, Cotton).
- **Visual Analytics**: Interactive price volatility charts (`fl_chart`) plotting Min Price, Max Price, and Modal Price (₹/Quintal) over time.
- **Offline Resilience**: Bundled with historical benchmark pricing datasets so farmers can negotiate with local traders even without cell coverage.

### 4. ☀️ Hyperlocal Meteorological Forecasts
- **Direct Cloud Integration**: Connects via GPS coordinates to Open-Meteo without routing through developer servers.
- **Metrics**: Real-time temperature (°C), apparent temperature, humidity (%), wind speed (km/h), precipitation probability (%), atmospheric pressure, and weather status codes (WMO standard).
- **7-Day Agronomic Outlook**: Minimum/maximum temperatures and rainfall forecasts to assist in scheduling sowing, harvesting, irrigation, and pesticide spraying.

### 5. 📅 Crop Planning & Lifecycle Task Management
- **Library of Preloaded Crops**: 10 major crops (Wheat, Rice, Tomato, Potato, Maize, Cotton, Soybean, Mustard, Onion, Cabbage) with recommended sowing windows and growth cycles.
- **Lifecycle Tracking**: Sowing date, expected harvest date, field notes, and automated irrigation/fertilizer reminders.
- **Milestone Management**: Dynamic checklist for Land Preparation, Seed Treatment, Sowing, First Irrigation, Weeding, Fertilizer Top-Dressing, and Harvest.

### 6. 🔐 Dual-Mode Authentication (Cloud + Standalone)
- **Cloud Mode**: JSON Web Token (JWT) authorization signed with SHA-256 and salted `bcrypt` password hashes.
- **Standalone On-Device Mode**: When the remote server is unreachable, the app's `AuthBloc` automatically registers the user locally, saves credentials to encrypted `SharedPreferences`, and grants full platform access.
- **Zero Server Lockout**: Farmers are never locked out of their accounts due to a closed PC or severed network connection.

---

## 🛠️ Technology Stack Breakdown

| Layer | Technology | Key Libraries / Frameworks |
|---|---|---|
| **Mobile App (Frontend)** | Flutter 3.x / Dart 3.x | `flutter_bloc` (v8.1.4), `dio` (v5.8.0), `shared_preferences`, `fl_chart`, `image_picker`, `geolocator`, `intl` |
| **API Gateway (Backend)** | Node.js 18+ / TypeScript 5.x | `express` (v4.19), `jsonwebtoken`, `bcrypt`, `joi` validation, `cors`, `dotenv` |
| **Machine Learning** | Python 3.10+ | `TensorFlow` / `Keras`, `scikit-learn`, `numpy`, `pandas`, `flask`, `pillow` |
| **Databases & Storage** | Local & Cloud | `SharedPreferences` (JSON document store), PostgreSQL / MySQL relational support |
| **External APIs** | RESTful HTTP | Open-Meteo Open API, Indian Agmarknet Gov Open Data Portal |

---

## 📂 Project Directory Structure

```
smart_agri_project/
├── agri_app_frontend/                 # Flutter Cross-Platform Client
│   ├── android/                       # Native Android configuration & Manifests
│   │   └── app/src/main/
│   │       └── AndroidManifest.xml    # Permissions, Application & Activity mappings
│   ├── assets/                        # Static assets (background images, icons)
│   ├── lib/
│   │   ├── bloc/                      # Business Logic Components (BLoC Pattern)
│   │   │   ├── auth/                  # Login, Register & Session States
│   │   │   ├── disease/               # Leaf Diagnosis & Model Inference States
│   │   │   ├── fertilizer/            # Soil Nutrient Recommendation States
│   │   │   ├── market/                # Mandi Pricing & Chart States
│   │   │   └── weather/               # GPS & Hyperlocal Weather States
│   │   ├── local/
│   │   │   └── pref_helper.dart       # Local User DB, Crop Plans & Task Persistence
│   │   ├── models/                    # Data transfer objects & schemas
│   │   ├── screens/                   # User interface screens
│   │   │   ├── bottom_screens/        # Main Tab views (Detection, Planning, Mandi, Weather)
│   │   │   ├── login_screen.dart      # Dual-mode authentication screen
│   │   │   ├── registration_screen.dart # User onboarding & profile registration
│   │   │   └── main_screen.dart       # Shell navigation & user profile drawer
│   │   ├── service/                   # Network & API integration services
│   │   ├── config.dart                # Dynamic host resolution & network endpoints
│   │   └── main.dart                  # Application entry point & BlocProviders
│   └── pubspec.yaml                   # Dart dependencies & asset configurations
│
└── agri_backend/                      # Backend API & ML Microservices
    ├── dist/                          # Compiled TypeScript production output
    ├── ml_service/                    # Python Flask Microservices
    │   ├── app.py                     # Flask service endpoints (Ports 4000 & 5000)
    │   ├── start_ml.py                # Process launcher for ML daemons
    │   └── requirements.txt           # Python package dependencies
    ├── src/
    │   ├── config/database.ts         # Relational database connector
    │   ├── controllers/               # Business logic controllers
    │   │   ├── authController.ts      # Authentication & User Management
    │   │   └── farmerController.ts    # Crop Planning & Task Management
    │   ├── middleware/                # JWT auth, error handlers, and Joi validators
    │   ├── models/                    # TypeScript interfaces & SQL models
    │   ├── routes/                    # Express route definitions
    │   ├── fertilizer_model.pkl       # Trained Random Forest fertilizer model (60 MB)
    │   ├── plant_disease_model.h5     # Trained CNN plant disease model (40 MB)
    │   └── app.ts                     # Main Express HTTP server configuration
    ├── package.json                   # Node.js dependencies & scripts
    └── tsconfig.json                  # TypeScript compiler settings
```

---

## 📡 REST API Specifications

### Authentication Routes (`/api/auth`)
| Method | Endpoint | Description | Payload Schema |
|---|---|---|---|
| `POST` | `/api/auth/register` | Register new user profile | `{ username, password, role, name, address, phone_no, gender, dob, farm_name, farmer_registration_no }` |
| `POST` | `/api/auth/login` | Authenticate and issue JWT | `{ username, password }` |
| `GET` | `/api/auth/me` | Fetch authenticated user data | Header: `Authorization: Bearer <token>` |

### Farmer & Crop Planning Routes (`/api/farmer`)
| Method | Endpoint | Description | Payload Schema |
|---|---|---|---|
| `GET` | `/api/farmer/get_crop_list` | Preloaded crop library | Header: `Authorization: Bearer <token>` |
| `GET` | `/api/farmer/planning` | Get user's active crop plans | Header: `Authorization: Bearer <token>` |
| `POST` | `/api/farmer/planning` | Create a new crop plan | `{ crop_id, start_date, expected_harvest_date, notes, irrigation_reminder, fertilizer_reminder }` |
| `DELETE` | `/api/farmer/planning/:id` | Delete a crop plan | URL Parameter: `id` |
| `GET` | `/api/farmer/tasks/:planId/tasks` | Get tasks for a plan | URL Parameter: `planId` |
| `POST` | `/api/farmer/tasks` | Create crop milestone task | `{ planning_id, task_type, task_date }` |
| `PATCH` | `/api/farmer/tasks/:id` | Update task status | `{ status: "pending" \| "completed" }` |
| `DELETE` | `/api/farmer/tasks/:id` | Remove milestone task | URL Parameter: `id` |

### Machine Learning Routes (Internal / Flask)
| Method | Endpoint | Port | Description |
|---|---|---|---|
| `POST` | `/predict_disease` | `5000` | Multipart form: `image` (JPEG/PNG) + `crop` (string) |
| `POST` | `/predict_fertilizer` | `4000` | JSON: `{ Temperature, Humidity, Moisture, Soil_Type, Crop_Type, Nitrogen, Potassium, Phosphorous }` |

---

## 🚀 Setup & Installation Guide

### Prerequisites
- **Flutter SDK**: version `3.22.0` or higher ([Install Flutter](https://docs.flutter.dev/get-started/install))
- **Node.js**: version `18.x` or higher ([Install Node](https://nodejs.org))
- **Python**: version `3.10` or higher ([Install Python](https://www.python.org))
- **Android SDK & Studio**: with Android Build Tools 34+ and Android Gradle Plugin 8.9+
- **Physical Device or Android Virtual Device (AVD)**: running Android 9.0+ (API level 28+)

---

### Step 1: Start Backend Services (Optional for Remote/Offline Usage)

1. **Clone the repository**:
   ```powershell
   git clone https://github.com/Kuldip210/Flutter-Project.git
   cd Flutter-Project
   ```

2. **Install Node.js dependencies & build**:
   ```powershell
   npm install
   npm run build
   ```

3. **Install Python ML dependencies**:
   ```powershell
   cd ml_service
   pip install -r requirements.txt
   ```

4. **Launch Backend & ML Services**:
   ```powershell
   # Terminal 1 (Python ML Microservices):
   python ml_service\start_ml.py

   # Terminal 2 (Express API Gateway):
   node dist\app.js
   ```
   *Express server will listen on `http://0.0.0.0:6070`.*

---

### Step 2: Configure & Run the Flutter Application

1. **Switch to Frontend directory / branch**:
   ```powershell
   git checkout frontend
   # or navigate to your frontend directory
   cd C:\agri_app_frontend
   ```

2. **Install Flutter packages**:
   ```powershell
   flutter pub get
   ```

3. **Verify project diagnostics**:
   ```powershell
   flutter analyze
   ```
   *Should report: `No issues found!`*

4. **Run on Connected Emulator or Physical Phone**:
   ```powershell
   flutter run
   ```

---

### Step 3: Build Standalone Production / Debug APK

To deploy the app directly to an Android phone without needing a developer PC:

1. **Compile the APK**:
   ```powershell
   flutter build apk --debug
   # or for optimized release binary:
   flutter build apk --release
   ```

2. **Locate the binary**:
   ```
   C:\agri_app_frontend\build\app\outputs\flutter-apk\app-debug.apk
   ```

3. **Install via ADB or Transfer over USB/Drive**:
   ```powershell
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   ```

---

## 📴 Field Guide: Using the App Without a Server

SmartAgri is architected to work completely off-grid:
1. **Launch App**: Open the app on your mobile phone anywhere (on mobile data or offline).
2. **Register**: Tap **"Don't have an account? Register"**. Fill in your name, farm details, username, and password. Tap **Register**.
   - *If no server is detected, the app automatically creates your profile in the encrypted local storage.*
3. **Login**: Enter your registered username and password and tap **Login** (or tap **"Continue in Standalone / Offline Mode"**).
4. **Use Features**:
   - **Disease Detection**: Select your crop type, snap a photo using the phone's camera, and receive instant diagnostic treatment guidance.
   - **Weather**: View real-time satellite forecasts directly via GPS coordinates.
   - **Mandi Prices**: Search prices across Indian markets with offline datasets.
   - **Planning**: Add crop plans, check off tasks, and track harvest dates locally.

---

## 🛡️ License

This project is licensed under the **MIT License** &mdash; see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Project Authors & Acknowledgements
- **Developer**: Kuldip Goswami ([@Kuldip210](https://github.com/Kuldip210))
- **Dataset Acknowledgements**:
  - Directorate of Marketing and Inspection (DMI), Ministry of Agriculture and Farmers Welfare, Govt. of India (Agmarknet).
  - Open-Meteo Meteorological Open API.
  - PlantVillage Dataset for Plant Disease Classification.

