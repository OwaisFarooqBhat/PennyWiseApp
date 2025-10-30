# 📁 PennyWise - Clean Project Structure

## 🎯 Organized Directory Layout

```
PennyWise/
├── 📁 Backend/                 # Node.js + TypeScript API
│   ├── src/
│   │   ├── config/            # Database & Swagger config
│   │   ├── middleware/        # Auth, validation, error handling
│   │   ├── routes/            # API endpoints
│   │   ├── services/          # Business logic
│   │   ├── types/             # TypeScript definitions
│   │   └── server.ts          # Main server file
│   ├── database_setup_safe.sql # ⭐ Main database schema
│   ├── cleanup_policies.sql   # RLS utilities
│   ├── pro_subscribers_table.sql # Premium features (disabled)
│   ├── .env                   # Environment variables
│   └── package.json           # Dependencies
│
├── 📁 Frontend/               # Flutter Application
│   ├── lib/
│   │   ├── config/           # App configuration & theme
│   │   ├── models/           # Data models
│   │   ├── screens/          # UI screens (6 main screens)
│   │   ├── services/         # Business logic & API calls
│   │   └── widgets/          # Reusable UI components
│   ├── .env                  # Flutter environment config
│   └── pubspec.yaml          # Flutter dependencies
│
├── 📁 functions/             # Firebase Cloud Functions
├── 📁 docs/                  # 📚 Documentation
│   ├── COMPLETE_MODERNIZATION_DONE.md
│   ├── QUICK_REFERENCE.md
│   ├── STARTUP_GUIDE.md
│   └── PROJECT_CLEANUP_SUMMARY.md
│
├── 📁 scripts/              # 🚀 Startup Scripts
│   ├── start_backend.bat
│   ├── start_frontend.bat
│   └── start_both.bat
│
├── 📁 cleanup_backup/       # 🗄️ Archived files
└── README.md                # Main project readme
```

## ✅ What Was Cleaned Up

### Removed Files:
- ❌ Duplicate SQL files from Frontend/
- ❌ Debug and test files (debug_auth.dart, connection_test.dart, etc.)
- ❌ Bug report zip files
- ❌ Redundant documentation (12+ markdown files)
- ❌ Test notification screens
- ❌ Unused theme files
- ❌ Setup and migration scripts

### Organized:
- ✅ Documentation moved to `docs/`
- ✅ Scripts moved to `scripts/`
- ✅ Clean separation of concerns
- ✅ Only essential files remain

## 🎯 Core Files You Need

### Backend (Essential):
- `src/` - All TypeScript source code
- `database_setup_safe.sql` - Complete database schema
- `.env` - Configuration
- `package.json` - Dependencies

### Frontend (Essential):
- `lib/` - All Dart source code
- `.env` - Configuration  
- `pubspec.yaml` - Dependencies

### Scripts:
- `scripts/start_both.bat` - Start everything
- `scripts/start_backend.bat` - Backend only
- `scripts/start_frontend.bat` - Frontend only

## 🚀 Quick Start

1. **Start App**: `scripts/start_both.bat`
2. **Documentation**: Check `docs/` folder
3. **Database Setup**: Run `Backend/database_setup_safe.sql`

Your project is now clean and organized! 🎉