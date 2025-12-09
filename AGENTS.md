# Repository Guidelines

## Common
- 英語で考え、日本語で回答して

## Project Structure & Module Organization
- App code lives in `Example CocoaMQTT/` with SwiftUI entrypoint `Example_CocoaMQTTApp.swift`, UI in `ContentView.swift`, and MQTT-related scaffolding in `MQTTService.swift` and `MQTTViewModel.swift`.
- Shared resources are in `Assets.xcassets`; broker configuration defaults are in `Config.plist` (keep secrets out of version control).
- Project settings and schemes sit under `Example CocoaMQTT.xcodeproj/`; dependency pins are tracked in `Example CocoaMQTT.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.

## Build, Test, and Development Commands
- Open in Xcode: `open "Example CocoaMQTT.xcodeproj"`.
- CLI build (simulator example): `xcodebuild -project "Example CocoaMQTT.xcodeproj" -scheme "Example CocoaMQTT" -destination 'platform=iOS Simulator,name=iPhone 15' build`.
- CLI tests (once a test target exists): use the same invocation with `test` instead of `build` to run XCTest from the command line or CI.

## Coding Style & Naming Conventions
- Follow Swift API Design Guidelines with 4-space indentation and `camelCase` for members, `PascalCase` for types. Keep view types suffixed with `View`, models with `ViewModel`, and services with `Service`.
- Prefer `struct` for SwiftUI views and keep state isolated; mark helpers `private` unless needed outside the file.
- Keep UI strings localized-ready and avoid hard-coding broker endpoints—read from `Config.plist` or injected configuration instead.

## Testing Guidelines
- Use XCTest; create a `Example CocoaMQTTTests` target in the project and mirror production file names with a `Tests` suffix (e.g., `MQTTViewModelTests`).
- Name test methods `test_<Behavior>()`, keep them deterministic, and prefer faking MQTT interactions via injected services rather than hitting a live broker.
- Run tests in Xcode (`⌘U`) or via the `xcodebuild ... test` command noted above; add new tests alongside new features or bug fixes.

## Commit & Pull Request Guidelines
- Commit messages should be short, imperative summaries (e.g., `Add MQTT view model wiring`), consistent with the existing concise history.
- PRs should describe the change, note manual test steps (simulator/device, broker target), and include screenshots for UI updates. Link related issues and call out config or dependency updates (e.g., changes to `Package.resolved` or `Config.plist`).

## Security & Configuration Tips
- Do not commit real broker hosts, credentials, or tokens; keep `Config.plist` as a template and load secrets from secure local storage or CI secrets.
- If dependencies change, regenerate pins with `xcodebuild -resolvePackageDependencies` and commit the updated `Package.resolved` to keep builds reproducible.
