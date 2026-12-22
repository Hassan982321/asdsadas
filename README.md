# iOS Launcher Pro

Flutter + Kotlin Android HOME launcher starter implementation with a GitHub Actions APK build.

## Build on GitHub
1. Create a GitHub repository.
2. Upload the **contents** of this ZIP (not the ZIP itself) to the repository root.
3. Ensure the default branch is `main` (or `master`).
4. Open **Actions → Build Android APK**. The workflow runs on every push.
5. Download `ios-launcher-pro-release-apk` from the completed workflow run's Artifacts section.

The workflow generates the Android Gradle wrapper/platform scaffolding on GitHub's runner, restores the included Kotlin activity and manifest, then builds the release APK.

## Local build
Install Flutter stable and Android SDK, then run:
```bash
flutter create --platforms=android --org com.ioslauncher .
# Restore the native integration from .github/native/ into android/app/src/main/
flutter pub get
flutter build apk --release
```

## Install and select as Home
Install the APK, press the Android Home button, and select **iOS Launcher Pro**. You can also open Settings from the launcher and tap **Set as default launcher**.

## Implemented in this source
- Android HOME intent registration.
- Installed launcher app discovery and launching through Kotlin MethodChannel.
- Two swipeable home pages, app grid, dock, app library search and alphabetical ordering.
- Long-press app information sheet.
- Animated visual Dynamic Island pill.
- Right-edge pull-down Control Center panel with links to supported Android settings panels.
- Persistent grid, dark theme, animation and island preferences.
- GitHub Actions release APK artifact workflow.

## Important platform limitations
This is a functional launcher foundation, not a full replacement for every OEM launcher capability:
- Android does not allow ordinary apps to silently toggle Wi-Fi, Bluetooth, airplane mode, rotation, or system volume on current versions. The shortcuts open Android's supported system panels/settings instead.
- Brightness and volume sliders in this first version are visual controls; they do not change global system values.
- The Dynamic Island is an in-app visual element. It does not draw over other apps or read notifications/music yet.
- Notification-listener and usage-access settings links are provided, but no notification listener or usage-statistics ranking service is enabled in this version. No special permissions are requested automatically.
- Wallpaper selection, true per-app icon artwork, configurable dock selection, recent-app ranking, and OEM-specific gesture replacement are not implemented yet.
- This app changes the HOME experience only after the user explicitly selects it as the default launcher. It does not replace Android's system navigation bar.

## Permissions and privacy
No notification, usage, overlay, storage, or broad package-visibility permission is requested. The launcher queries activities that declare the standard launcher intent using Android package visibility `<queries>`. Notification access and usage access are optional Android settings pages only; enabling them is not required for the core launcher.

## Compatibility
Designed for modern Android devices with Flutter stable. Test on the target phone and Android version before public release. The GitHub workflow builds an APK but does not sign it for Play Store publication.
