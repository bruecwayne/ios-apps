# Info.plist keys to add in Xcode

Add these in Target → Info:

- **NSCameraUsageDescription** — "FamilyChat uses your camera for video calls."
- **NSMicrophoneUsageDescription** — "FamilyChat uses your microphone for voice notes and calls."
- **NSPhotoLibraryUsageDescription** — "FamilyChat needs photo access to share pictures."
- **NSPhotoLibraryAddUsageDescription** — "FamilyChat saves photos you receive."

Background modes (Signing & Capabilities → +Capability → Background Modes):
- Audio, AirPlay, and Picture in Picture
- Voice over IP (for call push / CallKit later)
