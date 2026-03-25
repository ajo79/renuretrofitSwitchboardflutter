# Project Overview

## Project
- Name: SmartSwitchboard Flutter App
- Path: `E:\work\Projects\Project_82_Retrofit Switchboard\flutter_app\FlutterApp`
- Platform Target: Flutter (primary runtime tested for Android)

## Purpose
Provide a mobile control panel for retrofit switchboards and connected devices. The app enables provisioning, control, monitoring, and OTA updates from a single UI.

## Core Features
- Splash and bottom-navigation shell (`Home`, `Devices`, `OTA`, `Settings`)
- BLE provisioning for two target boards:
  - `SB1`: `C4:CC:37:A0:01:6F`
  - `SB2`: `C4:CC:37:A0:01:1F`
- TCP command control for relays:
  - Light, Fan, Socket, AC
- Live connectivity and relay status polling
- OTA firmware file selection and upload with progress/status feedback
- Preferences persistence for:
  - saved SSID/password
  - board IP addresses

## Technology Stack
- Flutter / Dart (`sdk: ^3.8.1`)
- Dependencies:
  - `flutter_blue_plus`
  - `permission_handler`
  - `shared_preferences`
  - `file_picker`

## Key Constraints
- BLE provisioning should be validated on real Android hardware.
- Emulator is suitable for UI flow validation but limited for BLE behavior.
- TCP and OTA features require board firmware and network compatibility.

