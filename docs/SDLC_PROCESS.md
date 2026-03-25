# SDLC Process

This document defines the standard Software Development Life Cycle for SmartSwitchboard Flutter project.

## 1. Planning
- Gather feature requests and hardware protocol changes.
- Define release objective and scope.
- Estimate effort and timeline.

## Deliverables
- Release scope note
- Prioritized backlog

## 2. Requirements
- Convert scope into explicit functional/non-functional requirements.
- Update `docs/SRS.md`.

## Deliverables
- Approved SRS baseline
- Acceptance criteria

## 3. Design
- Define architecture and module impact (`docs/ARCHITECTURE.md`).
- Review UI/UX impact and service-level protocol updates.

## Deliverables
- Architecture updates
- Design review checklist

## 4. Implementation
- Develop in small PRs with clear commit messages.
- Keep docs synchronized with code changes.
- Use feature branches and code review.

## Deliverables
- Reviewed and merged code
- Updated documentation

## 5. Verification
- Run minimum quality gates:
  - `flutter analyze`
  - `flutter test`
- Execute manual functional tests:
  - BLE provisioning
  - TCP control/status
  - OTA update path

## Deliverables
- Test evidence and defect list
- Release readiness decision

## 6. Release
- Update version in `pubspec.yaml`.
- Build and validate release artifact.
- Publish release notes/changelog entry.

## Deliverables
- Signed/released artifact
- Release notes

## 7. Maintenance
- Monitor issues from field testing/use.
- Prioritize bug fixes and improvements.
- Feed findings into next planning cycle.

## Deliverables
- Maintenance backlog
- Patch releases

## Governance
- All changes tracked in Git.
- No direct hotfix to main branch without review.
- Documentation must be updated for requirement/design/process changes.

## Suggested Definition of Done
- Feature implemented and reviewed
- No analyzer/test failures
- Manual validation complete for affected flows
- Related docs updated

