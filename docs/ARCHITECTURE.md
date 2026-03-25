# Architecture Document

## 1. Architecture Style
Layered, feature-oriented Flutter architecture with dedicated service classes for BLE, TCP, OTA, and preferences.

## 2. High-Level Modules
- `lib/main.dart`, `lib/app.dart`: app bootstrap and root `MaterialApp`
- `lib/core/`: shared constants and theming
- `lib/features/`: UI feature modules
  - `splash`, `home`, `devices`, `ota`, `settings`, `shell`
- `lib/services/`: platform/network integrations
- `lib/models/`: state model objects

## 3. Primary Feature Flow

## 3.1 App Launch
1. `main.dart` starts app.
2. Splash screen animates.
3. Navigation transitions to main shell.

## 3.2 BLE Provisioning Flow
1. User enters SSID/password in `Settings`.
2. `BleProvisioningService` requests permissions.
3. Service scans by board MAC, connects, discovers GATT service.
4. SSID/PASS written to characteristics.
5. IP read/notify consumed and saved via `PreferencesService`.

## 3.3 Device Runtime Control Flow
1. `DevicesPage` loads saved board IPs.
2. Periodic ping checks online status.
3. Periodic status fetch updates switch UI.
4. User switch toggle sends command through `TcpDeviceService`.

## 3.4 OTA Flow
1. User selects firmware file.
2. `OtaService` opens OTA socket and streams bytes.
3. Progress callback updates UI.
4. Final response converted to success/failure message.

## 4. Key Configuration
- Command port: `12345`
- Status port: `12346`
- OTA port: `12347`
- BLE UUIDs and board MAC addresses are centralized in `core/app_constants.dart`.

## 5. Persistence Strategy
`shared_preferences` keys:
- `device1_ip`, `device2_ip`
- `ssid`, `password`

## 6. Error Handling Strategy
- Service methods catch and return user-friendly messages.
- UI shows errors through status labels/snackbars.
- Operations are guarded against null IPs and missing file input.

## 7. Future Improvement Opportunities
- Introduce state management (Riverpod/BLoC) for better separation.
- Add repository abstraction for testability.
- Add integration tests with mocked BLE/TCP layers.
- Add structured logging and telemetry hooks.

