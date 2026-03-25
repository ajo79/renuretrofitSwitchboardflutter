# Test Plan

## 1. Test Objectives
- Validate BLE provisioning for SB1 and SB2.
- Validate TCP switch controls and status synchronization.
- Validate OTA upload flow and result handling.
- Ensure no regressions in navigation and persisted settings.

## 2. Test Levels
- Static checks:
  - `flutter analyze`
- Automated:
  - `flutter test`
- Manual functional:
  - BLE, TCP, OTA flows on device and network setup

## 3. Test Environment
- Android physical device (mandatory for BLE confidence)
- Same LAN as switchboard hardware for TCP/OTA tests
- Firmware endpoints aligned with configured ports and UUIDs

## 4. Functional Test Cases

## 4.1 Provisioning
- TC-BLE-001: Provision SB1 using valid SSID/password.
- TC-BLE-002: Provision SB2 using valid SSID/password.
- TC-BLE-003: Deny permissions and verify graceful error.
- TC-BLE-004: Invalid/offline target board scan timeout behavior.

## 4.2 Device Control
- TC-DEV-001: Toggle each SB1 relay ON/OFF and confirm board response.
- TC-DEV-002: Toggle each SB2 relay ON/OFF and confirm board response.
- TC-DEV-003: Verify online/offline indicators for both boards.
- TC-DEV-004: Verify status polling updates switch UI correctly.

## 4.3 OTA
- TC-OTA-001: Select valid firmware and complete OTA successfully.
- TC-OTA-002: Start OTA without file (validation error).
- TC-OTA-003: Start OTA with invalid/unreachable IP (error handling).
- TC-OTA-004: Verify progress updates and final status messaging.

## 4.4 Persistence and UX
- TC-PREF-001: Relaunch app and verify saved SSID/password are restored.
- TC-PREF-002: Relaunch app and verify stored board IPs are reused.
- TC-NAV-001: Verify all bottom-nav screens render and transitions work.

## 5. Entry and Exit Criteria
- Entry:
  - Buildable code, dependencies installed
  - Target hardware/firmware available
- Exit:
  - Critical test cases pass
  - No blocking defects in BLE/TCP/OTA core paths

## 6. Defect Severity
- P0: Crash/data loss/security issue
- P1: Core flow failure (provisioning/control/OTA blocked)
- P2: Functional inconsistency with workaround
- P3: Cosmetic/UI only

## 7. Regression Trigger Points
- BLE service or permission flow updates
- Port/command/UUID protocol changes
- Navigation/state-management refactors
- OTA service updates

