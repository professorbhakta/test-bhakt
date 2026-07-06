# Work Hub

Personal work hub — **Google account** + **dump inbox** middle ground.

Start small for yourself. Add connectors later as you need them (spiral model).

## What it does (v0.1)

| Tab | Purpose |
|-----|---------|
| **Today** | Unprocessed dump items + upcoming Google Calendar events |
| **Dump** | Middle ground — paste/dump work from anywhere, process when ready |
| **Google** | Sign in, view calendar + recent Gmail, import emails to dump |
| **Settings** | Account status and app info |

## Philosophy

- **Dump first** — WhatsApp forwards, email text, AI output, verbal notes (paste) go into one inbox
- **Google only** for now — Calendar (read) + Gmail (read)
- **You move items** — mark processed / archive when you're ready
- **Expand later** — more providers only when you need them

## Setup

### 1. Flutter

```bash
cd work_hub
flutter pub get
flutter run
```

### 2. Google Cloud Console

1. Create a project at [Google Cloud Console](https://console.cloud.google.com/)
2. Enable **Google Calendar API** and **Gmail API**
3. Configure **OAuth consent screen** (External → add your email as test user)
4. Create OAuth credentials:
   - **Android**: OAuth client (package name + SHA-1)
   - **iOS**: OAuth client (bundle ID `com.workhub.work_hub`)
   - **Web** (optional): for server-side if needed later

### 3. iOS (`ios/Runner/Info.plist`)

Add your reversed client ID URL scheme from Google:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.YOUR_CLIENT_ID</string>
    </array>
  </dict>
</array>
```

### 4. Android

Add SHA-1 fingerprint to Firebase/Google Cloud Android OAuth client.

Package name: `com.workhub.work_hub`

## Project structure

```
lib/
  app/           # Router, providers, theme
  core/
    models/      # DumpItem, Google snapshots
    storage/     # Hive dump repository (local)
    google/      # Sign-in + Calendar/Gmail APIs
  features/
    home/        # Today screen
    dump/        # Dump inbox
    google/      # Google integration UI
    settings/
```

## Roadmap (spiral)

- [ ] Share extension (iOS) → dump
- [ ] Voice note → dump
- [ ] AI extract action items from dump
- [ ] Calendar write (create events from dump)
- [ ] More providers when needed

## License

Private / personal use.
