# HeartAble

HeartAble is a Flutter matrimonial app for people with disabilities. It includes a Node.js/MongoDB API with real-time chat and push notifications, plus a React/Vite admin dashboard.

## Project structure

| Path | Purpose |
| --- | --- |
| `lib/` | Flutter mobile and web application |
| `backend/` | Express API, Socket.IO chat server, MongoDB models, uploads, and Firebase push sender |
| `admin-dashboard/` | React/Vite dashboard for users, profiles, proposals, reports, and announcements |
| `android/`, `ios/`, `web/` | Flutter platform configuration |

## Prerequisites

Install these before cloning the project.

| Tool | Required version | Why it is needed |
| --- | --- | --- |
| Git | Current stable version | Clone the repository |
| Node.js | **24.x** | Runs the backend and admin dashboard. The backend is pinned to Node 24 in `backend/.nvmrc`. |
| npm | Bundled with Node 24 | Installs JavaScript dependencies |
| Flutter | **3.44.x stable** (Dart 3.x) | Builds and runs the Flutter app |
| JDK | **17** | Required by the Android Gradle configuration |
| Android Studio + Android SDK | Current stable version | Android emulator/device builds |
| MongoDB Community Server | 8.x recommended | Local development database |
| Xcode (macOS only) | Current compatible version | Required only to build/run iOS; an Apple Developer account is also required for iOS push notifications |

Check the installation:

```bash
node --version       # should print v24.x
npm --version
flutter --version    # should print Flutter 3.44.x or a compatible stable release
flutter doctor
java -version        # should print Java 17
```

### Install Node 24 with nvm (recommended)

macOS/Linux:

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
# Open a new terminal after installation.
nvm install 24
nvm use 24
```

The `npm run dev` scripts load Node 24 through nvm automatically. nvm must therefore be installed on the laptop; you should not need to manually run `nvm use` every time.

### Install MongoDB locally on macOS

```bash
brew tap mongodb/brew
brew install mongodb-community@8.0
brew services start mongodb-community@8.0
```

Confirm it is running:

```bash
mongosh --eval 'db.runCommand({ ping: 1 })'
```

On Windows or Linux, install MongoDB Community Server using the official MongoDB installer/package manager, start the `mongod` service, and use the default address `mongodb://127.0.0.1:27017`.

## Clone and install

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd HeartAble

# Flutter application dependencies
flutter pub get

# Backend dependencies
cd backend
npm ci

# Admin dashboard dependencies
cd ../admin-dashboard
npm ci
cd ..
```

Use `npm install` instead of `npm ci` only if you intentionally want npm to update the lockfile.

## Backend configuration

Create your local environment file from the example. Never commit `backend/.env`.

```bash
cd backend
cp .env.example .env
```

Set at least these values in `backend/.env`:

```dotenv
PORT=5001
MONGO_URI=mongodb://127.0.0.1:27017/heartable
JWT_SECRET=replace-with-a-long-random-secret
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=replace-with-a-strong-admin-password
```

`PORT=5001` is important: the Flutter app and the admin dashboard use port 5001 by default.

### Optional integrations

| Variable | Purpose |
| --- | --- |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS` | Email delivery for proposal-related emails |
| `GOOGLE_CLIENT_ID` | Google sign-in server-side client ID |
| `APPLE_CLIENT_ID` | Sign in with Apple client ID |
| `FIREBASE_SERVICE_ACCOUNT_KEY_PATH` | **Absolute path** to a Firebase Admin service-account JSON file, used by the backend to send push notifications |
| `FIREBASE_PROJECT_ID` | Firebase project ID; defaults to `heartable-9ba2f` if omitted |

Example Firebase service-account setup:

```dotenv
FIREBASE_SERVICE_ACCOUNT_KEY_PATH=/absolute/path/to/firebase-service-account.json
FIREBASE_PROJECT_ID=your-firebase-project-id
```

Download that private JSON key from Firebase Console → Project settings → Service accounts. Do **not** put it in this repository, a public GitHub repository, or the Flutter app. Firebase client files such as `google-services.json` and `GoogleService-Info.plist` are different from the private Admin key.

### Firebase client configuration

The app needs Firebase registrations for Android, iOS, and web. For a new Firebase project, run from the repository root:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Select Android, iOS, and web. This generates/updates `lib/firebase_options.dart` and platform configuration. For Android, ensure `android/app/google-services.json` is present. For iOS, ensure `ios/Runner/GoogleService-Info.plist` is present. Configure an APNs key in Firebase before expecting iOS notifications.

## Run locally

Open three terminals from the repository root.

### 1. Backend API, sockets, and local MongoDB

```bash
cd backend
npm run dev
```

The script selects Node 24 and, when using a local `MONGO_URI`, starts MongoDB if it is not already listening. A successful start prints both `MongoDB Connected` and `Server running on port 5001`.

Verify it in a browser or terminal:

```bash
curl http://localhost:5001/
```

### 2. Flutter app on Android emulator

```bash
flutter devices
flutter run -d <DEVICE_ID>
```

Android emulators use `http://10.0.2.2:5001` automatically, which reaches the host machine's backend.

### Flutter app on a physical Android phone

The phone cannot use `127.0.0.1` or `localhost` to reach your laptop. Use your laptop's Wi-Fi IP address or an HTTPS tunnel.

```bash
# Replace the address with your laptop's LAN IP.
flutter run -d <DEVICE_ID> \
  --dart-define=HEARTABLE_SERVER_URL=http://192.168.1.50:5001
```

For devices on another network, use an HTTPS tunnel such as ngrok:

```bash
ngrok http 5001
flutter run -d <DEVICE_ID> \
  --dart-define=HEARTABLE_SERVER_URL=https://your-subdomain.ngrok-free.app
```

Keep `npm run dev` in the `backend` directory running while the app is open. If Android blocks plain HTTP traffic on a physical phone, use the HTTPS ngrok URL.

### Flutter web (Chrome)

```bash
flutter run -d chrome \
  --dart-define=HEARTABLE_SERVER_URL=http://localhost:5001
```

Web push permissions must be requested through the in-app notification control because browsers require a user action. Android 13+ asks for notification permission on a fresh mobile install.

### 3. Admin dashboard

```bash
cd admin-dashboard
npm run dev
```

Open the Vite URL printed in the terminal (normally `http://localhost:5173`). The dashboard currently calls the local backend at `http://localhost:5001`, so start the backend first.

To expose the dashboard on your LAN:

```bash
npm run dev -- --host 0.0.0.0
```

## Build and quality checks

```bash
# Flutter static analysis and tests
flutter analyze
flutter test

# Android debug APK
flutter build apk --debug

# Android release APK (configure a real signing key before distributing)
flutter build apk --release

# Admin dashboard quality/build checks
cd admin-dashboard
npm run lint
npm run build
```

The current Android release configuration uses the debug signing key for convenience. Do not publish that build to Google Play. Set up a private release keystore and replace the release signing configuration before production distribution.

## Dependencies

### Flutter app

| Package | Declared version | Purpose |
| --- | --- | --- |
| `flutter_riverpod` | `^2.5.1` | Application state management |
| `dio` | `^5.4.1` | REST API client |
| `socket_io_client` | `^3.0.1` | Real-time chat and system events |
| `shared_preferences` | `^2.2.2` | Local session and preference storage |
| `image_picker` | `^1.0.7` | Profile photo selection |
| `firebase_core`, `firebase_messaging` | `^4.2.1`, `^16.0.4` | Firebase initialization and push notifications |
| `app_settings` | `^9.0.0` | Opens device notification settings when permission has been denied |
| `intl`, `intl_phone_field` | `^0.19.0`, `^3.2.0` | Formatting and phone-number inputs |
| `cupertino_icons` | `^1.0.6` | iOS-style icons |

### Backend

| Package | Declared version | Purpose |
| --- | --- | --- |
| `express` | `^4.19.2` | REST API server |
| `mongoose` | `^8.2.1` | MongoDB object modelling |
| `socket.io` | `^4.7.4` | Real-time chat connections |
| `jsonwebtoken`, `bcryptjs` | `^9.0.2`, `^2.4.3` | Authentication tokens and password hashing |
| `firebase-admin` | `^13.6.0` | Server-side Firebase push notifications |
| `multer` | `^1.4.5-lts.1` | Profile-image uploads |
| `nodemailer` | `^6.9.11` | Optional transactional email |
| `cors`, `dotenv` | `^2.8.5`, `^16.4.5` | Cross-origin access and environment configuration |
| `nodemon` | `^3.1.0` | Development server restart on file changes |

### Admin dashboard

| Package | Declared version | Purpose |
| --- | --- | --- |
| `react`, `react-dom`, `react-router-dom` | `^19.2.7`, `^19.2.7`, `^7.18.0` | Dashboard UI and navigation |
| `vite`, `@vitejs/plugin-react` | `^8.1.0`, `^6.0.2` | Development server and production build |
| `lucide-react` | `^1.21.0` | Icons |
| `oxlint` | `^1.69.0` | JavaScript/React linting |

Exact package versions are pinned in `pubspec.lock`, `backend/package-lock.json`, and `admin-dashboard/package-lock.json`.

## Common problems

| Problem | Fix |
| --- | --- |
| `npm run dev` says Node 24/nvm is required | Install nvm, then run `nvm install 24`. Open a new terminal and retry. |
| Backend starts but MongoDB never connects | Start MongoDB, check `mongosh --eval 'db.runCommand({ ping: 1 })'`, and confirm `MONGO_URI` in `backend/.env`. |
| Phone cannot reach the API | Do not use `127.0.0.1`; use `--dart-define=HEARTABLE_SERVER_URL=...` with the laptop LAN IP or ngrok URL. |
| Android build fails | Run `flutter doctor`, accept Android SDK licenses with `flutter doctor --android-licenses`, then run `flutter clean && flutter pub get`. |
| No push notification arrives | Confirm the Firebase Admin key path, device permission, Firebase app registration, and that the device token has been saved after login. iOS additionally needs APNs configured in Firebase. |
| Admin dashboard has no data | Confirm the backend is running on port 5001 and sign in with the `ADMIN_EMAIL`/`ADMIN_PASSWORD` values in `backend/.env`. |

## Security before pushing to GitHub

- Never commit `backend/.env`, Firebase Admin service-account JSON files, keystores, APNs `.p8` keys, or real uploaded user photos.
- Rotate any credential that was ever copied into a chat, screenshot, or public repository.
- Use a strong, unique `JWT_SECRET` and admin password outside local development.
- Review `git status` before every push. In particular, do not accidentally add files under `backend/uploads/` or private credential files.

## Useful data cleanup command

The backend has a guarded cleanup script for the two development accounts defined in it. It performs a dry run unless `--confirm` is included:

```bash
cd backend
node scripts/delete_user_data.js           # inspect only
node scripts/delete_user_data.js --confirm # permanently delete the script's configured accounts and related data
```

Review the emails in `backend/scripts/delete_user_data.js` before using `--confirm`.
