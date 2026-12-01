# Viaja Flutter

Flutter client for the Viaja Laravel API. Requests use
`<API_BASE_URL>/api/...`; provide the Laravel application origin without a
trailing `/api`.

## Local development

- Android emulator: `http://10.0.2.2:8000`
- Browser or desktop on the Laravel host: `http://127.0.0.1:8000`
- Physical device: `http://<computer-LAN-IP>:8000`

For example:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

See the Laravel project's README for startup, authentication, and API details.

Release builds must explicitly provide an HTTPS API origin:

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
```

The app stops with a configuration message if a release build omits the
variable or supplies a non-HTTPS URL.

## Checks

```sh
flutter analyze
flutter test
```
