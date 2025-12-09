# App Icon Setup Instructions

## New App Icon Requirements

You need to add your new app icon file to the project. The icon should be:
- **Purple circular background** with white ambulance icon on a phone
- **Format**: PNG
- **Recommended sizes**:
  - **1024x1024 pixels** (for iOS App Store)
  - **512x512 pixels** (for Android Play Store)
  - **192x192 pixels** (for Android adaptive icon foreground)

## Steps to Add the Icon:

1. **Place your icon file** in the `assets/icons/` directory
2. **Name it**: `app_icon.png`
3. **Run the icon generator**:
   ```bash
   flutter pub run flutter_launcher_icons
   ```

## Icon Specifications:

- **Background Color**: Purple (#7B2CBF) - already configured
- **Foreground**: Your ambulance-on-phone icon (white outline)
- **Shape**: Circular (will be automatically applied)
- **Format**: PNG with transparency

## After Adding the Icon:

1. Make sure `app_icon.png` is in `assets/icons/` folder
2. Run: `flutter pub run flutter_launcher_icons`
3. Rebuild your app: `flutter run`

## Note:

The old icon files (`app_icon_debug.png` and `app_icon_profile.png`) have been removed from the configuration. You only need one icon file now: `app_icon.png`

