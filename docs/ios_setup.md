# iOS setup notes

After running `flutter create .`, do these once:

## 1. Info.plist

`ios/Runner/Info.plist` — add inside the outer `<dict>`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Cursed Arcade uses your photos to turn them into playable mini-games.</string>
<key>NSCameraUsageDescription</key>
<string>Snap a face to use as a character.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Record voice memos to use as in-game sounds.</string>

<key>UISupportedInterfaceOrientations</key>
<array>
  <string>UIInterfaceOrientationPortrait</string>
</array>

<key>UIStatusBarHidden</key>
<true/>
<key>UIViewControllerBasedStatusBarAppearance</key>
<false/>
```

## 2. Deployment target

`ios/Podfile` — set platform near the top:

```ruby
platform :ios, '13.0'
```

Then in `ios/Runner.xcodeproj`, set the iOS Deployment Target to **13.0**.
`flame`, `image_picker`, and `audioplayers` all need iOS 13+.

## 3. App icons & launch

Replace `ios/Runner/Assets.xcassets/AppIcon.appiconset` and the
`LaunchScreen.storyboard` color with the brand pink (`#FF2D87`) for an
instant on-brand cold-start.

## 4. Build & run

```bash
flutter pub get
cd ios && pod install && cd ..
flutter run -d "iPhone 15"
```

For TestFlight: `flutter build ipa --release`.
