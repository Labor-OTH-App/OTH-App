---
name: run-app
description: Build and run the OTH app on an iOS simulator, Android emulator or physical device to try a change. Use when asked to run, start, launch or test the app.
---

# Run app

The app uses custom native modules, so **Expo Go does not work**; always do a native dev build. Full setup: [docs/getting-started.md](../../../docs/getting-started.md).

**Android prerequisites** (see [getting-started](../../../docs/getting-started.md)):
- `ANDROID_HOME` must point to the Android SDK (macOS default `~/Library/Android/sdk`), with `platform-tools` and `emulator` on `PATH`. Check with `echo $ANDROID_HOME` in the shell you run commands from; it may be set only in the user's interactive shell (e.g. fish), so export it for the command if it is empty.
- Use a JDK version compatible with the project's Gradle and Android Gradle Plugin. If the build fails because of the Java version, set `JAVA_HOME` to a compatible JDK for the build (`/usr/libexec/java_home -V` lists installed ones on macOS).

All commands from `src/` (run `npm install` first if `node_modules` is missing or `package-lock.json` changed).

| Target | Command |
| --- | --- |
| iOS simulator (macOS) | `npx expo run:ios` |
| iOS device | `npx expo run:ios --device` |
| Android emulator/device | `npx expo run:android` |
| JS-only changes, app already installed | `npm start` |

- The first native build is slow; run it in the background.
- `android/` and `ios/` are generated and gitignored. After changing `app.json`, config plugins or native dependencies, regenerate: `npx expo prebuild --clean` (optionally `--platform ios|android`), then build again.
- Android logs: `adb logcat *:S ReactNative:V ReactNativeJS:V`.
- Large assets use Git LFS; if images are missing, run `git lfs pull` from the repo root.
- On build failures, read the Gradle/Xcode output for the first real error before retrying.
