# Equilibrium for iOS

Native SwiftUI companion, iOS 17+, iPhone and iPad. Open `Equilibrium.xcodeproj` in Xcode, select an iPhone simulator, and Run.

For a physical iPhone, select the Equilibrium target → Signing & Capabilities → your Apple development team; change the bundle identifier if needed. Connect your iPhone, enable Developer Mode if prompted, choose it as the destination, and Run. Distribution through TestFlight requires an Apple Developer account and App Store Connect setup; this project has not been uploaded.

Includes Home/practice intention, SOS grounding and breathing, reflection editing with recoverable new drafts, history/search/delete, seven-day progress with missing-data counts, and JSON import/export. No network requests or third-party packages. System keyboard dictation can be used in text fields; there is no custom audio recorder.

Core web reflection fields import through Settings. Additional web fields and practice settings are not included in the native model yet; retain the original web backup. Browser storage does not transfer automatically. Learn content, local text suggestions, sample mode, and complete field parity are not included in this first native version.

Sources are under `Equilibrium/`; `project.yml` regenerates the checked-in Xcode project using XcodeGen. Tests cover median/zero, SOS deduplication, optional fields, persistence/merge, and corrupt-file preservation.

UI tests launch with `--ui-test-sandbox` (data in a temp file and a separate defaults suite, never the real moments, draft or intention) and `--ui-test-reset` (empty that sandbox first), so every test starts from no data and runs don't pile up moments in the simulator.

```sh
xcodebuild -project Equilibrium.xcodeproj -scheme Equilibrium -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test CODE_SIGNING_ALLOWED=NO
```

## Verification — 17 October 2026

Built with Xcode for iOS Simulator. Five model tests passed on the iPhone 17 Pro simulator (also independently on macOS). The SOS/navigation/progress UI test passed. The reflection draft/relaunch/save UI test passed on its final targeted rerun after correcting accessibility selection and adding a bounded sheet-navigation wait. Screenshots of the native progress and reflection screens were inspected. Physical-device signing, microphone/dictation, full accessibility auditing, and TestFlight delivery have not been tested.
