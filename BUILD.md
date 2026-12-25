# NorthEntryPoint: Build Instructions

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 15.3 or later (Xcode 16 recommended)
- Homebrew, for XcodeGen (recommended), or willingness to set up the project manually

## Option A: Generate the project with XcodeGen (recommended)

1. Install XcodeGen:

   ```bash
   brew install xcodegen
   ```

2. From this folder (the one containing `project.yml`), generate the project:

   ```bash
   xcodegen generate
   ```

   This creates `NorthEntryPoint.xcodeproj`, including the Swift Package
   dependency on KeyboardShortcuts and the unit test target.

3. Open the project:

   ```bash
   open NorthEntryPoint.xcodeproj
   ```

4. Xcode will resolve the KeyboardShortcuts package automatically on first
   open. If it does not, choose File > Packages > Resolve Package Versions.

5. Set your signing identity. Select the NorthEntryPoint target, open
   Signing & Capabilities, choose your Team, and change the bundle identifier
   from `com.example.NorthEntryPoint` to your own (for example
   `com.yourname.NorthEntryPoint`). You can also edit `bundleIdPrefix` and
   `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml` and re-run `xcodegen generate`.

6. Build and run with Cmd+R.

## Option B: Create the project manually in Xcode

Use this only if you do not want XcodeGen.

1. In Xcode, choose File > New > Project > macOS > App. Name it
   `NorthEntryPoint`, interface SwiftUI, language Swift. Set the deployment
   target to macOS 14.0.
2. Delete the template `ContentView.swift` and the template app file.
3. Drag the `NorthEntryPoint` source folder contents into the project,
   keeping "Create groups" and adding to the app target.
4. Add the test target: File > New > Target > Unit Testing Bundle, then drag
   in `NorthEntryPointTests`. Set its host application to NorthEntryPoint.
5. Add the package: File > Add Package Dependencies, enter
   `https://github.com/sindresorhus/KeyboardShortcuts`, version 2.0.0 or later,
   and add the `KeyboardShortcuts` product to the app target.
6. In the app target's Build Settings, set Info.plist File to
   `NorthEntryPoint/Resources/Info.plist`, and Code Signing Entitlements to
   `NorthEntryPoint/NorthEntryPoint.entitlements`. Set Generate Info.plist
   File to No.
7. Under Signing & Capabilities, remove the App Sandbox capability if it was
   added automatically.

## Running tests

With the scheme selected, press Cmd+U, or run from the terminal:

```bash
xcodebuild test -project NorthEntryPoint.xcodeproj -scheme NorthEntryPoint -destination 'platform=macOS'
```

## Building a release from the terminal

```bash
xcodebuild -project NorthEntryPoint.xcodeproj -scheme NorthEntryPoint \
  -configuration Release -destination 'platform=macOS' \
  -derivedDataPath build build
```

The app is at `build/Build/Products/Release/NorthEntryPoint.app`.

## First-run permissions

- **Global shortcut (⌥Space):** works with no permission. Change it in Settings.
- **Open at login:** works after you move the app to `/Applications`.
- **Window switching (optional):** requires Accessibility. Enable it in
  Settings, then grant access in System Settings > Privacy & Security >
  Accessibility. Restart the app after granting.

## Distribution (optional)

The app is not sandboxed, so distribute it outside the Mac App Store.

1. Archive in Xcode (Product > Archive), or build a Release app as above.
2. Sign with a Developer ID Application certificate.
3. Notarize with `xcrun notarytool submit`, then staple with `xcrun stapler staple`.

## Troubleshooting

- **"No such module 'KeyboardShortcuts'":** File > Packages > Reset Package
  Caches, then Resolve Package Versions.
- **Shortcut does nothing:** another app may own ⌥Space. Rebind it in Settings.
- **Card does not dismiss on click-away:** make sure the card is the key
  window. Clicking inside the search field keeps focus by design.
- **Icon warning about AppIcon:** add a 1024px icon to
  `Resources/Assets.xcassets/AppIcon.appiconset` in the Asset Catalog. The app
  runs without one.
