# BudgetFlow - Architecture Blueprint

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  Widgets → Material3 Themed Honeydue UX                    │
│  Pages: Dashboard / Transactions / Reports / Settings       │
│  State: BLoC (TransactionBloc, ProfileBloc)                │
│  Navigation: Profile Dual-Switcher + Bottom Tabs            │
└───────────────────────────┬─────────────────────────────────┘
                            │ Depends on (Abstractions)
┌───────────────────────────▼─────────────────────────────────┐
│                      DOMAIN LAYER                            │
│  Entities: Transaction / Category / WalletProfile /         │
│            BillReminder / BackupMetadata                    │
│  Use Cases: FilteredTransactions / CashFlow /              │
│             BackupFlow / RestoreFlow                       │
│  Repository Interfaces: TransactionRepository /            │
│                          CategoryRepository /               │
│                          ProfileRepository /                │
│                          BillReminderRepository /           │
│                          BackupRepository                   │
└───────────────────────────┬─────────────────────────────────┘
                            │ Depends on (Abstractions)
┌───────────────────────────▼─────────────────────────────────┐
│                        DATA LAYER                            │
│  Repos (Impl): Local + Remote (Google Drive)               │
│  DataSources:                                              │
│    • Local: Isar (NoSQL/ACID)                              │
│    • Remote: googleapis Drive / google_sign_in             │
│  Mappers:   Entity ↔ Isar Entity ↔ JSON                    │
│  Security:  XOR + HMAC encryption for receipts & backups   │
└─────────────────────────────────────────────────────────────┘
```

## Directory Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── errors/
│   │   └── app_errors.dart
│   ├── security/
│   │   ├── app_secured_key.dart
│   │   └── file_encryption_util.dart
│   ├── extensions/
│   └── utils/
├── data/
│   ├── datasources/
│   │   ├── local/
│   │   │   ├── local_storage_service.dart
│   │   │   ├── local_backup_data_source.dart
│   │   │   └── media_encryption_service.dart
│   │   └── remote/
│   │       ├── google_drive_backup.dart
│   │       └── backup_repository_impl.dart
│   ├── mappers/
│   │   ├── mappers.dart
│   │   └── index.dart
│   ├── models/
│   │   └── database_schema.dart
│   └── repositories/
│       ├── local_repositories.dart
│       └── remote_repositories.dart
├── domain/
│   ├── entities/
│   │   ├── transaction.dart
│   │   ├── category.dart
│   │   ├── wallet_profile.dart
│   │   ├── bill_reminder.dart
│   │   └── backup_metadata.dart
│   ├── repositories/
│   │   ├── transaction_repository.dart
│   │   ├── backup_repository.dart
│   ├── usecases/
│   │   └── transaction_usecases.dart
│   └── services/
├── presentation/
│   ├── bloc/
│   │   ├── transaction_bloc.dart
│   │   ├── transaction_event.dart
│   │   ├── transaction_state.dart
│   │   ├── profile_bloc.dart
│   │   ├── profile_event.dart
│   │   ├── profile_state.dart
│   │   └── bloc_providers.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── widgets/
│   ├── pages/
│   │   ├── dashboard/
│   │   │   └── dashboard_page.dart
│   │   ├── transactions/
│   │   │   └── transactions_page.dart
│   │   ├── reports/
│   │   │   └── reports_page.dart
│   │   └── settings/
│   │       └── settings_page.dart
└── assets/
    └── images/
```

## Phase 1: Local Storage & Core Domain ✅ COMPLETE

✅ **Directory structure** (Clean layers)  
✅ **Domain entities** (Transaction, Category, WalletProfile, BillReminder)  
✅ **Isar Database schema + local repositories**  
✅ **BLoC state skeleton** (TransactionBloc + ProfileBloc)  
✅ **Receipt encryption** (XOR + HMAC with hardware-backed key)  
✅ **Google Drive backup service** (authentication, upload, download, list)  
✅ **Material 3 themed Dashboard** (quick-add sheet, cash flow card, dual profile switcher)  
✅ **Navigation shell** (Home / Activity / Reports / Settings)  

## Phase 2: State Management ✅ COMPLETE

- **TransactionBloc** → Load, Add, Delete, Update, SwitchProfile  
- **ProfileBloc** → Manage Personal / Business switching  
- **Dashboard UI** → CashFlowCard, QuickActionGrid, RecentTransactionList  
- **Honeydue-inspired layout** → Gradient header, dual-section quick actions, color-coded cash items  

## Phase 3: Media & Feature Security ✅ COMPLETE

- `media_encryption_service.dart` → Camera + Gallery picker → XOR encrypt → `.enc` file on disk  
- Decryption utility for displaying receipts  
- Auto-cleanup of original image bytes after encryption  

## Phase 4: Google Drive Backup ✅ COMPLETE

- `GoogleDriveBackupService` wraps `googleapis` + `google_sign_in`  
- App-specific `appDataFolder` for encrypted `.zip` backup  
- Backup restore service with decryption and DB hydration  

## Setup Instructions (Next Steps)

1. `flutter pub get`
2. `flutter pub run build_runner build` (generates Isar code)
3. Google Cloud Console:
   - Create OAuth 2.0 Client ID (Android + iOS)
   - Enable Google Drive API
   - Add SHA-1 / Bundle ID + Client IDs to `google_sign_in` config
4. Run on device: `flutter run`
