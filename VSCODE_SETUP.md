# VyaparIQ - VS Code Windows Setup & Run Guide

## Prerequisites

1. **Flutter SDK** installed and in PATH
   ```powershell
   # Verify installation
   flutter doctor -v
   ```

2. **VS Code** with extensions:
   - `Flutter` (by Dart Code)
   - `Dart` (by Dart Code)

3. **Chrome/Edge** for web debugging OR **Android Emulator** / **Physical Device**

---

## Quick Start (5 minutes)

### 1. Open Project in VS Code
```powershell
cd E:\anyone_can
code .
```

### 2. Configure Supabase Credentials
Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "VyaparIQ (Web)",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=SUPABASE_URL=https://your-project.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=your-anon-key-here"
      ]
    },
    {
      "name": "VyaparIQ (Android)",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=SUPABASE_URL=https://your-project.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=your-anon-key-here"
      ]
    }
  ]
}
```

### 3. Run Commands

**Terminal (PowerShell) in VS Code:**
```powershell
# Get dependencies
flutter pub get

# Generate code (freezed, riverpod, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Run on Chrome (web)
flutter run -d chrome --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key

# Run on Android emulator
flutter run -d <device_id> --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key

# List devices
flutter devices
```

---

## VS Code Launch Configurations

### Debug (F5)
Press `F5` → Select "VyaparIQ (Web)" or "VyaparIQ (Android)"

### Hot Reload
- Save file (`Ctrl+S`) → Auto hot reloads
- `Ctrl+Shift+.` → Manual hot reload

### DevTools
```powershell
# Open in browser automatically when running
# Or manually:
flutter pub global run devtools
```

---

## Supabase Setup (Required)

1. Create Supabase project at https://supabase.com
2. Run migrations in Supabase SQL Editor (in order):
   - `supabase/migrations/20241116000001_initial_schema.sql`
   - `supabase/migrations/20241116000002_storage_and_functions.sql`
   - `supabase/migrations/20241116000003_auth_user_sync.sql`
3. Deploy Edge Functions:
   ```powershell
   supabase functions deploy data-import
   supabase functions deploy daily-summary
   supabase functions deploy analytics-calculation
   supabase functions deploy pdf-generation
   ```
4. Create admin user:
   ```sql
   -- In Supabase SQL Editor
   SELECT public.promote_to_admin('your-auth-user-uuid');
   ```

---

## Common Issues

| Issue | Fix |
|-------|-----|
| `flutter` not found | Add Flutter to Windows PATH: `C:\flutter\bin` |
| Build runner fails | `dart run build_runner clean` then `dart run build_runner build --delete-conflicting-outputs` |
| Supabase connection fails | Check URL/Key in `launch.json` and Supabase project settings |
| Gradle build fails | `flutter clean` then `flutter pub get` |
| Chrome not launching | `flutter config --enable-web` |

---

## Test Commands

```powershell
# Run all tests
flutter test

# Unit tests only
flutter test test/unit/

# Widget tests only
flutter test test/widget/

# With coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

## Project Structure Quick Reference

```
lib/
├── main.dart                 # App entry point
├── core/                     # Constants, theme, network, errors
├── data/
│   ├── models/               # Freezed models (business, transaction, etc.)
│   ├── repositories/         # Auth, Business, Analytics, Reports
│   └── services/             # Import, Analytics, PDF, Notifications
├── presentation/
│   ├── admin/                # Admin screens (dashboard, upload, reports)
│   ├── shopkeeper/           # Shopkeeper screens (dashboard, analytics)
│   ├── auth/                 # Login, OTP, password reset
│   ├── providers/            # Riverpod state management
│   └── routes/               # GoRouter configuration
└── di/                       # GetIt dependency injection
```

---

## Environment Variables (Alternative to launch.json)

Create `.env` file (not committed):
```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

Add to `pubspec.yaml`:
```yaml
dependencies:
  flutter_dotenv: ^5.1.0
```

---

## Ready to Code!

1. ✅ `flutter pub get`
2. ✅ `dart run build_runner build --delete-conflicting-outputs`
3. ✅ Configure `launch.json` with Supabase credentials
4. ✅ Press **F5** to debug

Happy coding! 🚀