# Firebase setup — one-time steps for HUZA

Do these three steps once. After you finish, the app will compile and run.

## 1. Create the Firebase project

1. Go to https://console.firebase.google.com/ (sign in with your Google account).
2. Click **Add project**.
3. Project name: `huza-alu` (or any name — the ID does not matter).
4. Disable Google Analytics for now (faster setup; can add later).
5. Wait for the project to be provisioned.

## 2. Enable the services HUZA uses

Inside the Firebase console for your new project:

### Authentication
- Left sidebar → **Build → Authentication → Get started**.
- Sign-in method tab → enable **Email/Password**.

### Firestore
- Left sidebar → **Build → Firestore Database → Create database**.
- Start in **production mode**.
- Location: `europe-west1` (closest to Rwanda; anywhere is fine).
- After it's created, open the **Rules** tab and paste the rules from `docs/schema.md` (the block titled *Security rules v1*). Publish.

### Storage
- Left sidebar → **Build → Storage → Get started**.
- Start in production mode; same location as Firestore.

## 3. Wire the Flutter app to your Firebase project

From the terminal, in `FORMATIVE_ASSIGNMENT/huza/`:

```bash
# Install the FlutterFire CLI (once per machine)
dart pub global activate flutterfire_cli

# Log in to your Google account (opens a browser)
firebase login

# Generate lib/firebase_options.dart wired to your project
flutterfire configure
```

When `flutterfire configure` asks:
- **Select a Firebase project** → pick the `huza-alu` project.
- **Which platforms should your configuration support?** → select **android** and **ios** (space to toggle, enter to confirm).
- **Android application id** → accept default (`com.mwizera.huza`).

The command creates `lib/firebase_options.dart` and adds platform-specific config files (`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`).

## 4. Verify

```bash
flutter analyze   # should report "No issues found"
flutter run       # should boot to the Login screen
```

Register a first account with `mamengisele@gmail.com` — this account is auto-flagged as admin and will land on the admin verification screen.

Register a second test account with any `@alustudent.com` address to try the student flow.
