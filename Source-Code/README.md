# StormSafe (Source-Code)

Offline-first thunderstorm safety companion built with Flutter (Material 3, Android & Web).

## Run Locally

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run            # Android device / emulator
flutter run -d chrome --web-port=8080
flutter build apk --release
```

## Key Features
- **Splash & Onboarding:** Custom StormSafe vector logo, animated thunderstorm illustration, `"Stay Alert. Stay Safe."`, and 3-slide first-launch onboarding.
- **Main Dashboard:** Welcome message, live Open-Meteo local weather (with explicit location permission dialog + manual city search), thunderstorm safety alerts, 30-30 countdown, quick safety tips, emergency contacts, and simple 4-tab navigation.
- **Lightning Tracker:** Flash-to-Bang stopwatch, manual delay calculator, trend chart, and reading history.
- **Safety Guides & Checklists:** Thunderstorm Awareness, Do's & Don'ts, Indoor Safety, Outdoor Safety, Travel Safety (Car/Bus/Bicycle/Walking), After-Storm Safety, Situation-Wise Guidance, Pre-Storm Checklist, and Emergency Kit Checklist.
- **Weather Alerts:** Real NWS (`api.weather.gov`) active alerts where available, user-logged timestamped alerts, and Normal/Watch/Warning reference definitions (no fake live alerts).
- **SOS & Offline Access:** Full-screen Morse SOS strobe beacon, offline helplines, personal contacts CRUD, Android local notification reminders, accessibility options (larger text, high contrast borders, reduce motion), language preference, and Privacy Policy.
