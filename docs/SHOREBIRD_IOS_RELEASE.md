# Shorebird iOS Release + Transporter Upload

This guide is for creating iOS release artifacts with Shorebird, then uploading the `.ipa` to App Store Connect using Apple Transporter.

## 1) Prerequisites

- macOS with Xcode + command line tools installed.
- Apple Developer account with access to App Store Connect.
- App already created in App Store Connect.
- Shorebird CLI installed and authenticated.
- From repo root, app directory is `flutter_app/`.

## 2) Prepare app version

In `flutter_app/pubspec.yaml`, bump version before creating a new App Store build.

Example:

```yaml
version: 0.4.0+211
```

`1.2.3` = marketing version, `45` = build number.

## 3) Create iOS release artifacts with Shorebird

From repo root:

```bash
cd flutter_app
shorebird release ios
```

Typical output artifact:

- `build/ios/ipa/<app_name>.ipa`

If you sign outside Shorebird, use:

```bash
shorebird release ios --no-codesign
```

## 4) Upload `.ipa` with Apple Transporter

1. Install/open **Transporter** (Mac App Store).
2. Sign in with your App Store Connect account.
3. Drag `build/ios/ipa/<app_name>.ipa` into Transporter.
4. Click **Deliver**.
5. Wait for upload + processing.

Then in App Store Connect:

1. Open your app.
2. Go to the target version (or create a new one).
3. Select the uploaded build under **Build**.
4. Complete metadata/review fields and submit when ready.

## 5) Send a Shorebird patch (no new App Store binary)

For Dart-only/code-push updates to an existing release:

```bash
cd flutter_app
shorebird patch ios
```

Notes:
- Patches do **not** go through Transporter.
- Native iOS changes still require a new App Store build (`shorebird release ios` + Transporter upload).

## 6) Useful checks

```bash
shorebird doctor
shorebird releases
shorebird patches --platform ios
```

## References

- Shorebird App Store guide: https://docs.shorebird.dev/code-push/guides/stores/app-store/
- Shorebird release docs: https://docs.shorebird.dev/code-push/release/
- Apple upload builds (App Store Connect): https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds
- Apple Transporter help: https://support.apple.com/en-euro/guide/transporter-app/apdac1c9a477/mac
