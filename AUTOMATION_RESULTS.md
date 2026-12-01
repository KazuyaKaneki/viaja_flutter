# Viaja Automation Results

## Latest Execution

| Area | Command | Result |
|---|---|---|
| Web QA smoke + auth suites | `flutter test test/features/qa/viaja_web_smoke_test.dart test/features/auth` | PASS - 39 tests |
| Flutter login/register matrix | `flutter test test/features/auth/login_register_matrix_test.dart` | PASS - 9 tests |
| Complete Flutter auth folder | `flutter test test/features/auth` | PASS - 45 tests |
| Static analysis | `flutter analyze` | PASS - no issues |
| Web build | `flutter build web --debug` | PASS - built `build/web` |
| Contributor role test | `flutter test test/features/profile/role_permission_test.dart` | PASS - 3 tests |
| Laravel account security/auth suite | `php artisan test --compact --filter=AccountSecurityTest` | PASS - 15 tests (82 assertions) |
| Laravel web auth suite | `php artisan test --compact --filter=WebAuthTest` | PASS - 8 tests (32 assertions) |

## Defects Found

### QA-001

- **Test ID:** profile contributor UI
- **Severity:** P2
- **Failure:** The test expected an outdated contributor label.
- **Root cause:** stale test expectation after contributor UI copy changed.
- **Fix:** updated the test to expect `+ Destinasi`.
- **Retest status:** PASS - 3 tests.

No application-code defect was confirmed in the executed web QA or auth suites.

## Environment

- Project: `viaja_flutter`
- Platform: Windows
- Flutter web bundle: debug
- API calls: not required for the local widget smoke suite
