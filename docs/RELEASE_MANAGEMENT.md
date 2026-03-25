# Release Management

## 1. Versioning
- Source version is defined in `pubspec.yaml`:
  - `version: <major>.<minor>.<patch>+<build>`
- Android uses:
  - `versionName` from semantic version
  - `versionCode` from build number

## 2. Release Branch Strategy
- `main`: stable integration branch
- `feature/*`: feature development branches
- `release/*` (optional): release hardening and final QA

## 3. Pre-Release Checklist
- Update docs if requirements/behavior changed.
- Run:
  - `flutter analyze`
  - `flutter test`
- Execute manual smoke tests:
  - BLE provisioning
  - Device control/status
  - OTA upload
- Confirm assets and permission changes are intentional.

## 4. Build Artifacts
Debug build:
```powershell
flutter build apk --debug
```

Release build:
```powershell
flutter build apk --release
```

Optional app bundle:
```powershell
flutter build appbundle --release
```

## 5. Release Notes Template
- Release version:
- Date:
- Included features:
- Bug fixes:
- Known limitations:
- Migration/config notes:

## 6. Rollback Guidance
- Keep previous release artifacts accessible.
- If severe defect is found:
  - revert offending commit(s)
  - bump patch version
  - publish hotfix release

## 7. Post-Release Validation
- Verify installation and first launch.
- Verify board provisioning and control on at least one real hardware setup.
- Capture issues and feed into next sprint backlog.

