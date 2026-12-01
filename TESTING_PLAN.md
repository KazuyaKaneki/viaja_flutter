# Viaja Flutter Web Automation Plan

## Scope

This plan covers the highest-risk Flutter journeys for web execution:

1. application startup and initial routing;
2. login form rendering and validation;
3. authentication repository success and failure handling;
4. session restoration, logout, and expired-token handling;
5. API 401 verification and session expiry policy;
6. responsive layouts at web and narrow widths;
7. core navigation and server URL configuration.

## Test Matrix

| Test ID | Scenario | Priority | Automation |
|---|---|---|---|
| P0-WEB-001 | First run starts without an exception | P0 | Widget test |
| P0-WEB-002 | Login form renders at desktop web size | P0 | Widget test |
| P0-WEB-003 | Invalid login values show validation errors | P0 | Widget test |
| AUTH-001 | Login posts credentials and parses token | P0 | Repository test |
| AUTH-002 | Wrong password maps to invalid credentials | P0 | Repository test |
| AUTH-003 | Banned account maps to banned failure | P0 | Repository test |
| AUTH-004 | API unavailable maps to network failure | P0 | Repository test |
| AUTH-005 | Saved session without token is logged out | P0 | Session test |
| AUTH-006 | 401 on protected API expires session | P0 | Session/API test |
| AUTH-007 | Concurrent 401 responses verify only once | P1 | API test |
| AUTH-008 | Login 401 never expires an existing session | P1 | API test |
| LOGIN-AUTO-001 | Empty login fields fail local validation | P0 | Notifier test |
| LOGIN-AUTO-002 | Invalid login email fails local validation | P0 | Notifier test |
| LOGIN-AUTO-003 | Valid login creates an authenticated session | P0 | Notifier test |
| LOGIN-AUTO-004 | Wrong password returns a login error | P0 | Notifier test |
| LOGIN-AUTO-005 | Unverified login requires OTP | P0 | Notifier test |
| REGISTER-AUTO-001 | Empty/short/mismatched registration is rejected | P0 | Notifier test |
| REGISTER-AUTO-002 | Valid register requires OTP when verification is enabled | P0 | Notifier test |
| REGISTER-AUTO-003 | Valid register signs in when verification is disabled | P0 | Notifier test |
| REGISTER-AUTO-004 | Duplicate email is assigned to the email field | P0 | Notifier test |

## Execution Commands

Run the web QA smoke suite:

```powershell
cd g:\Projects\viaja_flutter
flutter test test/features/qa/viaja_web_smoke_test.dart
```

Run authentication coverage:

```powershell
flutter test test/features/auth
```

Run static analysis:

```powershell
flutter analyze
```

Run the app in web:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=https://api.domain.example
```

## Existing Coverage

The repository already contains 152 Flutter test files, including auth, API, session,
exploration, event, feeds, home, journey, league, mission history, profile, and search.
The Laravel backend separately contains PHPUnit feature coverage.

## Result Rules

- PASS: the test command executed and passed.
- FAIL: the test command executed and reported a failure.
- BLOCKED: environment or service access prevents execution.
- NOT TESTED: the scenario was not executed.

No test result should be reported as passed unless it was executed.
