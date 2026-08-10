# Patrol spike

This project has a Patrol 4 end-to-end test suite. The same Dart test file runs on Android and iOS once each platform's native runner is configured. Patrol runs the real app on an emulator or device; it is different from the faster widget test in `test/widget_test.dart`.

## Version checked

The current stable package when this spike was written is `patrol: ^4.8.0`. Patrol 4 looks for tests in `patrol_test/` by default and runs them with the `patrol test` command.

## What was added

- `patrol: ^4.8.0` in `dev_dependencies`
- Patrol configuration in `pubspec.yaml`
- Android instrumentation runner configuration in `android/app/build.gradle.kts`
- `android/app/src/androidTest/.../MainActivityTest.java`, which starts the Dart tests on Android
- `ios/RunnerUITests/RunnerUITests.m`, the source for the iOS UI-test runner
- `patrol_test/check_in_flow_test.dart`, with six end-to-end cases
- Stable widget keys in `check_in_screen.dart`, so tests do not depend on button text or layout

## Cases covered

1. The app begins at zero with the empty-state message.
2. One check-in shows the first card.
3. Three check-ins show three cards.
4. Check-out removes only the most recently added card.
5. Check-out at zero stays at zero.
6. Reset clears the count and all cards.

## Setup from scratch

Do these steps once. Run them in Terminal, not inside a Flutter `flutter run` session.

### 1. Check Flutter and the Android tools

```bash
flutter doctor
```

For Android Patrol tests, the Android SDK, `adb`, and at least one Android emulator or connected Android phone must be available. Patrol needs Android API 21 or newer.

### 2. Install the Patrol command

```bash
flutter pub global activate patrol_cli
```

This installs the `patrol` command into Dart's global executable folder.

### 3. Put Patrol on your PATH permanently

For zsh (the default shell on modern macOS), add this line to `~/.zshrc`:

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

You can add it from Terminal with:

```bash
printf '\nexport PATH="$PATH:$HOME/.pub-cache/bin"\n' >> ~/.zshrc
source ~/.zshrc
```

Confirm that the command can be found:

```bash
command -v patrol
patrol --version
```

#### If you see `Cannot open file ... ~/.zshrc (Permission denied)`

Your shell configuration file is not writable by your user. First inspect it:

```bash
ls -l ~/.zshrc
```

On your own Mac, if the file should belong to you, repair its ownership and permissions, then repeat step 3:

```bash
sudo chown "$USER" ~/.zshrc
chmod u+rw ~/.zshrc
```

Do not use `sudo` on a shared or managed computer unless its administrator has told you to do so.

### 4. Download this project's packages

From the `kids_club_check_in` folder:

```bash
flutter pub get
```

### 5. Check Patrol's environment

```bash
patrol doctor
```

Read the section for the platform you want to test. For Android, `adb` and `ANDROID_HOME` should both be found. For iOS Simulator, `xcodebuild` must be found.

## Run the Android end-to-end tests

### 1. Start an Android device

List the Android emulators installed on your Mac:

```bash
flutter emulators
```

Start one using the identifier printed by that command:

```bash
flutter emulators --launch <emulator-id>
```

Or connect an Android phone with USB debugging enabled.

### 2. Confirm Flutter sees it

```bash
flutter devices
```

You should see an Android device, for example `emulator-5554`. Do **not** choose macOS for this project; only Android has the Patrol native runner configured already.

### 3. Run the whole Patrol suite

Use the device ID explicitly. This avoids the device-selection question:

```bash
patrol test --device <android-device-id> --target patrol_test/check_in_flow_test.dart
```

Example:

```bash
patrol test --device emulator-5554 --target patrol_test/check_in_flow_test.dart
```

Patrol builds the app, installs it, then runs all six cases from `check_in_flow_test.dart`.

### 4. Work on a test more quickly

With the Android emulator already running:

```bash
patrol develop --device <android-device-id> --target patrol_test/check_in_flow_test.dart
```

Press `r` in that terminal after changing a test.

## iOS setup

The project now has the Patrol iOS bundle ID and runner source, but Xcode must create the UI-testing target. This one step is best done in Xcode because it safely updates the Xcode project file.

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Choose **File → New → Target**.
3. Choose **UI Testing Bundle**.
4. Name it `RunnerUITests`; set **Target to be Tested** to `Runner`; choose **Objective-C**.
5. Delete the generated `RunnerUITestsLaunchTests.m` file if Xcode creates it.
6. Replace the generated `RunnerUITests.m` content with the already-created `ios/RunnerUITests/RunnerUITests.m` file, and make sure that file belongs to the `RunnerUITests` target.
7. In the target's **Build Phases**, add two Run Script phases:

   ```sh
   /bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" build
   ```

   ```sh
   /bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" embed_and_thin
   ```

8. Add Patrol's local Swift package to the `RunnerUITests` target. In Xcode choose **File → Add Package Dependencies → Add Local**, then select the package at your local Pub-cache `patrol/darwin/patrol` folder. Add its `patrol` library to `RunnerUITests`.

After that, start an iPhone simulator and find its device ID:

```bash
flutter devices
```

Run the same suite with that ID:

```bash
patrol test --device <ios-simulator-id> --target patrol_test/check_in_flow_test.dart
```

Use `--full-isolation` on iOS Simulator if you need each test to start after a full app-data reset.

## Why the tests use keys

The buttons, count, empty message, and cards have keys such as `checkInButton` and `childCard1`. A key gives a test a stable name for a widget. Text and position can change when the design changes; a key should only change when the widget's purpose changes.

## Chrome note: testing a lazy grid

`GridView.builder` builds cards only when they are close enough to be visible. On a small browser window, `childCard3` can be below the fold, so this assertion fails:

```dart
expect($(#childCard3), findsOneWidget);
```

The test must scroll to the card first:

```dart
await $(#childCard3).scrollTo();
expect($(#childCard3), findsOneWidget);
```

`scrollTo()` tells Patrol to scroll the visible grid until `childCard3` exists on screen. This is why the multi-check-in test works both on a phone-sized screen and in Chrome.

If the Chrome run still says it cannot open `~/.zshrc`, fix that file's ownership and permission using the **Setup from scratch** section above. The warning is separate from a failed test assertion.

## Platform status

| Platform | Status | How to run |
| --- | --- | --- |
| Android | Native runner configured. | `patrol test --device <android-device-id> --target patrol_test/check_in_flow_test.dart` |
| iOS Simulator | Dart suite and runner source are ready; complete the eight Xcode steps above once. | `patrol test --device <ios-simulator-id> --target patrol_test/check_in_flow_test.dart` |
| Web/Chrome | Optional Playwright run; it does not validate native Android/iOS setup. | `patrol test --device chrome --target patrol_test/check_in_flow_test.dart` |

## Sources

- [Patrol installation guide](https://patrol.leancode.co/documentation)
- [Patrol test command](https://patrol.leancode.co/cli-commands/test)
- [Patrol package on pub.dev](https://pub.dev/packages/patrol)
