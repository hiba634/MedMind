# MedMind – AI-Powered Medicine Management & Alert System

[![Download Android APK](https://img.shields.io/badge/Download-Android%20APK-green?style=for-the-badge&logo=android)](https://github.com/hiba634/MedMind/releases/latest)

MedMind is an advanced, student-led Final Year Project (FYP) mobile application built with **Flutter**. It is designed to assist users in managing their medication schedules, verifying prescriptions, and identifying potential drug allergies using **Groq AI (Llama 3)**.

---

## 🚀 Key Features

*   **Smart Reminders & Alarms:** Reminds users to take their medicines on time with customized sounds and options to "Take" or "Dismiss".
*   **AI Prescription Parser:** Leverages Groq Vision / Text AI models to parse scanned prescriptions and schedule medicine timers automatically.
*   **Allergy Alerts:** Identifies ingredients inside medicines and checks them against the user's profile to warn about matching allergens.
*   **Store & Dispenser Portal:** Allows pharmacy store owners to upload medicine inventories and manage orders.

---

## 🛠️ Project Setup & Installation

Follow these steps to run MedMind locally on your machine:

### 1. Prerequisites
Ensure you have the following installed on your machine:
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Stable Channel)
*   [Android Studio](https://developer.android.com/studio) / VS Code
*   Java Development Kit (JDK 17)

### 2. Clone the Repository
```bash
git clone https://github.com/hiba634/MedMind.git
cd MedMind
```

### 3. Install Dependencies
Run the following command to download all pub packages:
```bash
flutter pub get
```

---

## 🔑 Configure API Keys (Crucial Step)

For security purposes, **live API keys have been removed** from the public repository history.

To enable the Groq AI features:
1. Open the following file in your editor:  
   `lib/core/constants/app_constants.dart`
2. Locate the `groqApiKey` constant on **Line 7**:
   ```dart
   static const String groqApiKey = 'gsk_PLACEHOLDER_API_KEY_CHANGE_ME';
   ```
3. Replace `'gsk_PLACEHOLDER_API_KEY_CHANGE_ME'` with your actual **Groq API key**.  
   *(You can obtain a free key from the [Groq Console](https://console.groq.com/keys)).*

---

## 📱 Running the Application

Connect a physical device or start an emulator and run:
```bash
flutter run
```

---

## 🎓 Academic Standards
This project has been formatted and organized in compliance with University of Agriculture Faisalabad (UAF) FYP documentation and software submission standards.
