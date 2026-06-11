# 🏃 Fitness Tracker

A premium, modern Flutter fitness and wellness tracking application designed to help users log their daily activities, monitor fitness goals, and analyze weekly progress. Built with a Soft Slate aesthetic, fluid animations, and robust state management.

---

## ✨ Features

### 1. 📊 Interactive Dashboard (Daily Pulse)
* **Nested Goal Progress Rings**: Nested Apple Watch-style rings displaying Steps, Calories, and Water goal completion.
* **Animated Summary Cards**: Core health statistics (Steps, Distance, Calories, Water) with animated count-up numbers.
* **Timeline Feed**: Chronological vertical flow of today's logs with custom progress icons and interactive nodes.
* **Dismissible History**: Swipe-to-delete logged entries with confirmation dialogs and tactile haptic feedback.
* **Weekly Bar Chart**: Clean, minimalist week-to-date step analytics built with `fl_chart`.

### 2. 📝 Activity Logging
* Dedicated entry sheets to log:
  * **Steps** (converts to distance dynamically based on stride length).
  * **Workouts** (duration, intensity levels, and custom workout types).
  * **Calories Burned**.
  * **Water Intake** (in ml).
  * **Sleep Duration** (in hours).
  * **Heart Rate** (monitors resting, normal, elevated, and high zones).

### 3. 👤 Profile & Goals
* **Demographics Settings**: Full Name, Age, Weight, and Height.
* **BMI Calculator**: Automatic BMI calculation with colored weight category indicators (Underweight, Normal, Overweight, Obese).
* **Target Management**: Configurable goals for daily steps, active calorie burn, and water intake.
* **Historical logs view**: Organized historical tab to review previous logged events.

### 4. 🎨 Design & Polish
* **Soft Slate Theme**: Custom balanced theme avoiding harsh brightness or darkness—utilizes a cool grey background (`#F0F4F8`), high-contrast card blocks (`#FFFFFF`), and deep slate text (`#1E293B`).
* **Floating Bottom Navigation Bar**: Elegant floating navigation dock with elevated shadows and soft animations.
* **Branded Splash Screen**: Fluid scale-fade entry animation showcasing the app branding on boot.
* **Haptics**: Tactile feedback on critical UI interactions (logging, deletes, tab switching, and pull-to-refresh).

---

## 🛠️ Tech Stack & Packages
* **Framework**: Flutter (Dart)
* **State Management**: [Riverpod (flutter_riverpod)](https://pub.dev/packages/flutter_riverpod)
* **Database**: [Firebase Firestore (cloud_firestore)](https://pub.dev/packages/cloud_firestore)
* **Charts**: [fl_chart](https://pub.dev/packages/fl_chart)
* **Caching**: [shared_preferences](https://pub.dev/packages/shared_preferences)
* **Typography**: [google_fonts](https://pub.dev/packages/google_fonts) (Poppins)

---

## ⚡ State Management (Riverpod)
The application leverages `flutter_riverpod` for high-performance, reactive state management. The architecture is clean, decoupled, and updates reactively as data changes:
* **profileProvider**: Manages demographic profiles and handles BMR/stride-length calculations.
* **goalsProvider**: Handles loading, caching, and editing daily targets.
* **activityLogsProvider**: Stream-based provider that syncs today's logs in real-time from Firestore.
* **dashboardStatsProvider**: Automatically derives today's summary stats, step distance, and calculates active streaks.

---

## 📦 Release APK
The compiled release APK is published directly inside the repository for easy installation and testing on physical Android devices.
* **Download APK**: You can access it at [build/app/outputs/flutter-apk/app-release.apk](build/app/outputs/flutter-apk/app-release.apk).

---

## 📂 Project Structure
```text
lib/
├── models/         # UserProfile, ActivityLog, and DailyGoal data models
├── providers/      # Riverpod providers for profile, goals, logs, and stats
├── screens/        # Onboarding, Today (Dashboard), Log Entry, Profile, Splash
├── services/       # Firebase service layer (anonymous UUID storage)
├── theme/          # AppTheme configuration (Soft Slate colors)
├── widgets/        # Progress rings, timeline nodes, summary cards, charts
└── main.dart       # App initialization and routing flow
```

