# Software Requirements Specification (SRS)

## 1. Introduction

## 1.1 Purpose
Define functional and non-functional requirements for SmartSwitchboard Flutter application.

## 1.2 Product Scope
The app controls two switchboards (`SB1`, `SB2`) through BLE setup and TCP runtime operations, and supports OTA firmware update.

## 2. Functional Requirements

## 2.1 Navigation and UI
- FR-001: App shall show splash screen on launch.
- FR-002: App shall provide bottom navigation with tabs: `Home`, `Devices`, `OTA`, `Settings`.

## 2.2 BLE Provisioning
- FR-003: App shall scan for board by target MAC.
- FR-004: App shall connect via BLE GATT and send SSID and password.
- FR-005: App shall read or subscribe to receive board IP.
- FR-006: App shall persist received IP (`SB1`/`SB2`) locally.
- FR-007: App shall show provisioning progress and status messages.

## 2.3 Device Control (TCP)
- FR-008: App shall send TCP commands to turn relay ON/OFF for each device channel.
- FR-009: App shall support channels for each board: Light, Fan, Socket, AC.
- FR-010: App shall ping both boards periodically and display online/offline state.
- FR-011: App shall poll board status and reflect state on UI switches.

## 2.4 OTA Update
- FR-012: App shall allow user to select firmware file.
- FR-013: App shall upload firmware to board over OTA TCP port.
- FR-014: App shall show OTA progress percentage and final result.

## 2.5 Data Persistence
- FR-015: App shall store and retrieve SSID/password locally.
- FR-016: App shall store and retrieve `device1_ip` and `device2_ip`.

## 3. Non-Functional Requirements
- NFR-001: App shall handle BLE/network exceptions without crashing.
- NFR-002: App shall provide visible feedback for user actions and failures.
- NFR-003: UI interactions should remain responsive during background operations.
- NFR-004: App shall request runtime permissions before BLE scanning/connection.
- NFR-005: Codebase shall pass static analysis (`flutter analyze`) and baseline tests.

## 4. External Interface Requirements
- BLE Service/Characteristic UUIDs as defined in app constants.
- TCP ports:
  - Command: `12345`
  - Status: `12346`
  - OTA: `12347`

## 5. Assumptions and Dependencies
- Board firmware matches BLE UUID contract and TCP command/status protocol.
- Mobile device and switchboard are on reachable network for TCP operations.
- User provides valid Wi-Fi credentials and firmware file.

## 6. Acceptance Criteria
- AC-001: Provisioning works for both SB1/SB2 on target hardware.
- AC-002: Relay control commands update board state reliably.
- AC-003: Status polling updates switch states correctly.
- AC-004: OTA upload reaches completion and reports success/failure.
- AC-005: Persisted data reloads after app restart.

