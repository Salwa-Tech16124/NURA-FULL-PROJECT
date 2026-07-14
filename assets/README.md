PLACE THE PROVIDED LOGO HERE

- Save the provided logo image as `assets/logo.png` (replace any existing file).
- Optional: add vector/splash versions under `assets/branding/` (e.g., splash.svg, logo_round.png).

After adding the image run:

```bash
flutter pub get
```

Then reference in code with:

```dart
Image.asset('assets/logo.png')
```

To generate adaptive launcher icons for Android/iOS, consider using the `flutter_launcher_icons` package or supply platform-specific icon sets under `android/app/src/main/res/` and `ios/Runner/Assets.xcassets/AppIcon.appiconset/`.
