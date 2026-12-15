# VyaparIQ Setup Guide

## Prerequisites

1. **Flutter SDK** (3.22+)
2. **Dart SDK** (3.3+)
3. **Supabase Account** (for backend)
4. **Firebase Project** (for push notifications)
5. **Android Studio / Xcode** (for mobile builds)

## Quick Start

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Generate Code

Run the code generation for freezed, json_serializable, riverpod_generator, and injectable:

```bash
dart run build_runner build --delete-conflicting-outputs
```

For development with auto-regeneration:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

### 3. Supabase Setup

1. Create a new Supabase project at https://supabase.com
2. Go to SQL Editor and run the migrations in order:
   - `supabase/migrations/20241116000001_initial_schema.sql`
   - `supabase/migrations/20241116000002_storage_and_functions.sql`
3. Enable Authentication providers:
   - Email/Password
   - Phone (OTP)
4. Configure Storage buckets:
   - `business-data` (private)
   - `reports` (private)
   - `business-logos` (private)
5. Deploy Edge Functions:
   ```bash
   supabase functions deploy data-import
   supabase functions deploy pdf-generation
   supabase functions deploy analytics-calculation
   supabase functions deploy daily-summary
   ```
6. Set Edge Function secrets:
   ```bash
   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
   supabase secrets set FCM_SERVER_KEY=your_fcm_server_key
   ```

### 4. Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com
2. Add Android app with package name `com.vyapariq.app`
3. Add iOS app with bundle ID `com.vyapariq.app`
4. Download `google-services.json` to `android/app/`
5. Download `GoogleService-Info.plist` to `ios/Runner/`
6. Enable Cloud Messaging
7. Get FCM Server Key for Edge Functions

### 5. Environment Configuration

Create a `.env` file or pass via `--dart-define`:

```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your_anon_key
```

Or create `.env`:
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_anon_key
```

### 6. Run the App

```bash
# Development
flutter run

# Release build
flutter build apk --release
flutter build ios --release
```

## Project Structure

```
lib/
├── core/                    # Core utilities, constants, theme
│   ├── constants/           # App constants, colors, dimensions
│   ├── errors/              # Error handling
│   ├── network/             # Supabase client config
│   ├── theme/               # App theme, text styles
│   └── utils/               # Formatters, validators, extensions
├── data/                    # Data layer
│   ├── models/              # Freezed models
│   ├── repositories/        # Repository interfaces & implementations
│   └── services/            # Business logic services
├── di/                      # Dependency injection
├── presentation/            # UI layer
│   ├── auth/                # Authentication screens
│   ├── admin/               # Admin screens
│   ├── shopkeeper/          # Shopkeeper screens
│   ├── providers/           # Riverpod providers
│   ├── routes/              # GoRouter configuration
│   └── shared/              # Shared widgets
└── main.dart                # App entry point
```

## Key Features Implemented

### Authentication
- Email/Password login
- Phone OTP login
- Password reset
- Session persistence
- Role-based access (Admin/Shopkeeper)

### Admin Features
- Business management (CRUD)
- Data upload (CSV/XLSX with validation)
- Data editor with audit logging
- Report editor with versioning
- PDF generation
- Import history
- Audit logs

### Shopkeeper Features
- Home dashboard with KPIs
- Daily analytics with hourly charts
- Monthly/period analytics
- Report history with PDF download
- Insights & recommendations
- Business journey (historical trends)
- Profile & subscription management

### Technical
- Multi-tenant architecture with RLS
- Offline-first with local caching
- Push notifications (FCM)
- Responsive UI with Material 3
- Dark mode support
- Indian currency formatting
- Gujarati/Hindi/English localization ready

## Creating the First Admin User

After setting up Supabase, create your admin account:

1. Sign up via the app (Email/Password)
2. In Supabase SQL Editor, run:
   ```sql
   SELECT public.promote_to_admin('user-uuid-from-auth');
   ```
3. Or manually update in `public.users` table:
   ```sql
   UPDATE public.users SET role = 'admin' WHERE id = 'your-user-id';
   ```

## Testing

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Code analysis
flutter analyze
```

## Deployment

### Android
1. Configure signing in `android/app/build.gradle`
2. Run `flutter build appbundle --release`
3. Upload to Play Console

### iOS
1. Configure signing in Xcode
2. Run `flutter build ipa --release`
3. Upload via Transporter

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `SUPABASE_URL` | Supabase project URL | Yes |
| `SUPABASE_ANON_KEY` | Supabase anonymous key | Yes |
| `FCM_SENDER_ID` | Firebase project number | For push |

## Troubleshooting

### Common Issues

1. **Build runner errors**: Run `flutter clean && flutter pub get && dart run build_runner build --delete-conflicting-outputs`
2. **Supabase connection**: Check URL and anon key in `--dart-define`
3. **Firebase not initialized**: Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations
4. **RLS errors**: Verify user has correct role and business membership

### Code Generation Issues

If freezed/json_serializable models have issues:
```bash
# Delete generated files
find lib -name "*.g.dart" -delete
find lib -name "*.freezed.dart" -delete
find lib -name "*.gr.dart" -delete

# Regenerate
dart run build_runner build --delete-conflicting-outputs
```

## Support

For issues or questions, check the documentation or create an issue in the repository.