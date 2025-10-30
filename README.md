# 💰 PennyWise - Expense Splitting App

A modern Flutter + Node.js expense tracking and splitting application with a clean, professional UI.

## 🚀 Quick Start

### Prerequisites
- Flutter SDK
- Node.js & npm
- PostgreSQL (via Supabase)

### Setup

**1. Clone Repository**
```bash
git clone https://github.com/yourusername/pennywise.git
cd pennywise
```

**2. Database Setup**
- Create a Supabase project at [supabase.com](https://supabase.com)
- Run `Backend/database_setup_safe.sql` in your Supabase SQL editor
- Copy your Supabase URL and keys

**3. Backend Setup**
```bash
cd Backend
npm install
cp .env.example .env
# Edit .env with your Supabase credentials
npm run dev
```

**4. Frontend Setup**
```bash
cd Frontend
flutter pub get
cp .env.example .env
# Edit .env with your API URL
flutter run -d chrome
```

---

## 📁 Project Structure

```
PennyWise/
├── Backend/                    # Node.js Express API
│   ├── src/
│   │   ├── routes/            # API endpoints
│   │   ├── middleware/        # Auth & validation
│   │   └── server.ts          # Main server
│   ├── database_setup_safe.sql # Database schema
│   └── package.json
│
├── Frontend/                   # Flutter application
│   ├── lib/
│   │   ├── config/            # App configuration
│   │   ├── models/            # Data models
│   │   ├── screens/           # UI screens
│   │   ├── services/          # Business logic
│   │   └── widgets/           # Reusable components
│   └── pubspec.yaml
│
├── docs/                       # Documentation
├── scripts/                    # Startup scripts
└── README.md
```

---

## ✨ Features

### Core Features
- 👤 User authentication
- 💰 Expense tracking
- 👥 Friend management
- 🏘️ Group expenses
- 📊 Analytics & charts
- 🔔 Activity feed

### Modern UI Components
- `ModernButton` - 4 elegant button styles
- `ModernCard` - Professional cards
- `ModernInput` - Beautiful text fields
- `ModernChip` - Elegant tags
- `ModernEmptyState` - Beautiful empty states
- `ModernLoading` - Elegant loaders

---

## 🗄️ Database Schema

The app uses Supabase (PostgreSQL) with the following tables:

**Core Tables:**
- `users` - User accounts
- `expenses` - Expense records
- `expense_participants` - Expense splits
- `groups` - Expense groups
- `group_members` - Group membership
- `friendships` - Friend relationships
- `friend_requests` - Pending requests
- `activities` - Activity feed

**Setup:** Run `Backend/database_setup_safe.sql` in Supabase SQL editor

---

## 🛠️ Tech Stack

**Frontend:**
- Flutter
- Google Fonts (Inter)
- FL Chart (charts)
- HTTP client

**Backend:**
- Node.js
- Express
- PostgreSQL (Supabase)
- JWT authentication

---

## 🔧 Environment Variables

### Backend (.env)
```
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key
PORT=3000
JWT_SECRET=your_jwt_secret
```

### Frontend (.env)
```
API_BASE_URL=http://localhost:3000
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

---

## 🚀 Deployment

### Backend (Node.js)
- Deploy to Heroku, Railway, or Vercel
- Set environment variables
- Ensure database is accessible

### Frontend (Flutter)
- **Web:** `flutter build web` → deploy to Netlify/Vercel
- **Android:** `flutter build apk` → Google Play Store
- **iOS:** `flutter build ios` → App Store

---

## 📚 API Documentation

See `Backend/API_ENDPOINTS_TODO.md` for detailed API documentation.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

## 📝 License

MIT License - feel free to use for your projects!

---

## 🎯 Status

✅ **Production Ready**
- Modern UI implemented
- All core features working
- Clean project structure
- Comprehensive documentation

---

*Built with ❤️ using Flutter & Node.js*