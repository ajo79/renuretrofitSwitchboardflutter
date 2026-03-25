# Setup and Run Guide

## 1. Prerequisites
- Flutter SDK compatible with this project (`Dart ^3.8.1`)
- Android Studio and Android SDK
- Java/JDK required by Flutter Android toolchain
- A real Android device recommended for BLE testing

## 2. Project Setup
```powershell
cd "E:\work\Projects\Project_82_Retrofit Switchboard\flutter_app\FlutterApp"
flutter pub get
flutter doctor
```

## 3. Run on Emulator
```powershell
flutter emulators
flutter emulators --launch <emulator_id>
flutter devices
flutter run -d <device_id>
```

Note: BLE provisioning is limited on emulator. Use a physical device for BLE validation.

## 4. Run on Physical Android Device
1. Enable Developer Options and USB debugging.
2. Connect phone via USB.
3. Authorize debug connection on phone.
4. Run:
```powershell
flutter devices
flutter run -d <device_id>
```

## 5. Build APK
Debug:
```powershell
flutter build apk --debug
```

Release:
```powershell
flutter build apk --release
```

## 6. Common Commands
Static analysis:
```powershell
flutter analyze
```

Tests:
```powershell
flutter test
```

Clean and re-resolve:
```powershell
flutter clean
flutter pub get
```

## 7. Android Permissions
The app uses Bluetooth, location (for BLE scan compatibility), and network permissions. Ensure runtime prompts are accepted during provisioning tests.

