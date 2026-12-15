# App icon + splash setup (flutter_launcher_icons + flutter_native_splash)

Copy `brandkit/icons/*` and `brandkit/splash/*` to `assets/brand/`. Add to pubspec.yaml (dev_dependencies: flutter_launcher_icons, flutter_native_splash; run `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`):

```yaml
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/brand/ios_app_icon_1024.png"
  adaptive_icon_background: "assets/brand/android_adaptive_background_1024.png"
  adaptive_icon_foreground: "assets/brand/android_adaptive_foreground_1024.png"
  adaptive_icon_monochrome: "assets/brand/android_monochrome_1024.png"
  remove_alpha_ios: true

flutter_native_splash:
  color: "#F7F8FA"
  image: "assets/brand/splash_logo_light_1152.png"
  color_dark: "#0F1220"
  image_dark: "assets/brand/splash_logo_dark_1152.png"
  android_12:
    color: "#F7F8FA"
    image: "assets/brand/android_adaptive_foreground_1024.png"
    color_dark: "#0F1220"
    image_dark: "assets/brand/android_adaptive_foreground_1024.png"
```
Verify option names against the packages' current READMEs before running (they change between versions); log any deviation in BUGS.md.
