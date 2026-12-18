# Local Android Build Toolchain

This repository is configured for a conservative, on-device AndroidIDE build.
No CI or cloud build is required.

## Verified repository baseline

| Component | Repository value | Requirement / note |
|---|---:|---|
| Gradle Wrapper | 8.8 | Compatible with AGP 8.5.0 (minimum Gradle 8.7) |
| Android Gradle Plugin | 8.5.0 | Supports Android API levels up to 34 |
| JDK | 17 | Required to run AGP 8.x |
| Android SDK Build Tools | 34.0.0 | AGP 8.5 default |
| Kotlin Gradle Plugin | 1.9.24 | Keep aligned with the existing project |

Do not upgrade only one item in this matrix. AGP, Gradle, JDK, and the
Android API level must be upgraded as a compatible set.

## Install the baseline SDK packages

Run these commands in AndroidIDE's terminal after configuring its SDK location.
The SDK Manager executable must be available as `sdkmanager` on PATH.

```sh
sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
```

If the project requires additional SDK packages, install only the packages
reported missing by the Gradle build. The AndroidIDE application itself does
not require the Android NDK unless a native module is introduced.

## Configure the SDK path

Set `ANDROID_HOME` to the actual SDK directory used by AndroidIDE. For example,
if the SDK is stored at `$HOME/android-sdk`:

```sh
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

Do not copy this example path blindly; use the SDK path shown in AndroidIDE's
environment/settings. Persist the exports in the shell profile only after
confirming the path exists.

## Verify before building

Run the repository's checker (it is invoked through `sh`, so an executable bit is not required):

```sh
sh scripts/check-local-toolchain.sh
```

Then inspect the tool versions:

```sh
java -version
./gradlew --version
printf 'ANDROID_HOME=%s\n' "$ANDROID_HOME"
test -d "$ANDROID_HOME/platforms/android-34"
test -d "$ANDROID_HOME/build-tools/34.0.0"
```

The Java output must report version 17. Gradle should report wrapper version
8.8. Both SDK directory checks must succeed.

Then run a configuration-only check before the full APK build:

```sh
./gradlew help
```

If that succeeds, build the app locally:

```sh
./gradlew :core:app:assembleDebug
```

## API level upgrade policy

AGP 8.5.0 supports up to API 34. Do not change the app's compile SDK to 35 or
36 while keeping AGP 8.5.0. API 35 requires at least AGP 8.6.0; API 36 requires
at least AGP 8.9.1. Such an upgrade must also update the Gradle Wrapper to the
minimum version required by that AGP release and then be tested against this
repository's custom build logic and AndroidIDE tooling.

## Device-specific notes

- Keep Gradle worker count limited on memory-constrained phones.
- Avoid running multiple Gradle builds concurrently.
- First builds need network access to resolve Maven dependencies.
- A successful `./gradlew help` proves configuration can be evaluated; it does
  not prove that the APK compiles. Record the result of `:core:app:assembleDebug`
  separately.
