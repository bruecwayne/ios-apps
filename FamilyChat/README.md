# FamilyChat

Private iOS chat app for a single family. SwiftUI + Firebase + Agora.

**Features**
- Email/password sign-up with **admin approval** (pending → approved/rejected)
- Realtime family-only group chat
- Photo messages (Firebase Storage)
- Voice notes (schema ready; recording UI to add)
- 1-tap audio & video calls via Agora (whole-family channel)
- Admin tab: approve/reject pending members, see member list

## 1. Create the Xcode project

1. Open Xcode → **New Project → iOS → App**
2. Product Name: `FamilyChat`, Interface: **SwiftUI**, Language: **Swift**
3. Save into this folder (`ios-apps/FamilyChat/`) so it uses the existing `FamilyChat/` source folder.
4. Delete Xcode's default `ContentView.swift` and `FamilyChatApp.swift`, then drag in the `FamilyChat/` folder from this repo (check **Create groups**).

## 2. Add Swift Package dependencies

In Xcode: **File → Add Packages…**

- `https://github.com/firebase/firebase-ios-sdk` → products: `FirebaseAuth`, `FirebaseFirestore`, `FirebaseFirestoreSwift`, `FirebaseStorage`
- `https://github.com/AgoraIO/AgoraRtcEngine_iOS` → product: `RtcBasic` (or full `AgoraRtcKit`)

## 3. Firebase setup

1. [console.firebase.google.com](https://console.firebase.google.com) → new project.
2. Add iOS app with your bundle ID → download `GoogleService-Info.plist` → drag into Xcode target.
3. Enable **Authentication → Email/Password**.
4. Create **Firestore** database (production mode).
5. Create **Storage** bucket.
6. Paste `firestore.rules` and `storage.rules` from this repo into the Firebase console (Rules tabs) and publish.

## 4. Agora setup

1. [console.agora.io](https://console.agora.io) → new project (App ID + App Certificate).
2. Copy the App ID into `Services/CallService.swift` → `appId`.
3. For production, generate tokens server-side (Cloud Function). For first test, disable App Certificate so `token: nil` works.

## 5. Info.plist

See `FamilyChat/Resources/Info.plist.additions.md` — add camera, mic, photos keys and background modes.

## 6. Bootstrap the first admin

Firestore doesn't have a UI for "first admin." Easiest path:

1. Sign up in the app as the first user — a member doc is created with `status: pending`, `role: member` in `families/{familyId}/members/{uid}`.
2. You created `families/{familyId}` manually or via `FamilyService.createFamily(...)`. Easiest: in Firebase console, create:
   - `families/FAM1` with fields: `name: "The Smiths"`, `inviteCode: "SMITH1"`, `adminUids: [<your uid>]`, `createdAt: now`.
3. Set your own member doc: `status: approved`, `role: admin`.
4. Share the Family ID (`FAM1`) with family members — they enter it on sign-up. You approve in the Admin tab.

## 7. Run

Select a real device (calls don't work in simulator reliably) → Run.

## Security notes

- Firestore rules ensure only **approved** members read/write messages.
- Only admins can change member status or role.
- Agora channel name = `familyId`, so outsiders can't guess/join random channels. For stronger protection, enable Agora App Certificate and mint per-call tokens from a Cloud Function.

## Roadmap

- [ ] Voice note recording UI (`AVAudioRecorder`) + playback
- [ ] CallKit integration + VoIP push for incoming call ringing
- [ ] Per-call Agora token via Cloud Function
- [ ] End-to-end encryption for messages (libsignal)
- [ ] Multi-family support (user belongs to multiple families)
