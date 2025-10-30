# PennyWise Flutter App

A Flutter expense management app with a beautiful login screen and homepage.

## Features

- **Login Screen**: Matches the provided design with:
  - PennyWise branding with teal icon
  - "Continue with Google" button (navigates to homepage)
  - "Continue with Phone" button (placeholder)
  - Clean, modern UI with proper spacing and colors

- **Homepage**: Dummy expense tracking interface with:
  - Welcome section with gradient background
  - Quick action cards for adding expenses and creating groups
  - Recent activity list with sample transactions
  - Monthly summary with spending overview
  - Floating action button for quick expense addition

## Getting Started

### Prerequisites
- Flutter SDK installed on your system
- Supabase project with authentication enabled

### Setup Instructions

1. **Clone and navigate to the project:**
   ```bash
   cd c:\Users\91954\Desktop\APP
   ```

2. **Set up environment variables:**
   ```bash
   # Copy the example environment file
   cp .env.example .env
   ```
   
   Then edit `.env` and add your Supabase credentials:
   ```env
   SUPABASE_URL=your_supabase_project_url_here
   SUPABASE_ANON_KEY=your_supabase_anon_key_here
   ```

3. **Install dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

### Environment Variables

The app uses environment variables for secure credential management:

| Variable | Description | Required |
|----------|-------------|----------|
| `SUPABASE_URL` | Your Supabase project URL | ✅ Yes |
| `SUPABASE_ANON_KEY` | Your Supabase anonymous key | ✅ Yes |
| `APP_NAME` | Application name | ❌ Optional |
| `APP_VERSION` | Application version | ❌ Optional |
| `ENVIRONMENT` | Environment (development/staging/production) | ❌ Optional |

**⚠️ Security Note:** Never commit the `.env` file to version control. It's already added to `.gitignore`.

## Project Structure

```
lib/
├── main.dart              # App entry point
└── screens/
    ├── login_screen.dart   # Login page matching the design
    └── home_screen.dart    # Dummy homepage with expense tracking UI
```

## Dependencies

- `flutter`: Flutter SDK
- `google_fonts`: For Inter font family
- `cupertino_icons`: iOS-style icons
- `supabase_flutter`: Supabase authentication and database
- `flutter_dotenv`: Environment variable management
- `shared_preferences`: Local data storage
- `fl_chart`: Chart and graph components

## Navigation

- The "Continue with Google" button on the login screen navigates to the homepage
- The "Continue with Phone" button is a placeholder (no navigation implemented)

## Design Notes

- Uses Tailwind-inspired color palette
- Material Design 3 components
- Google Fonts (Inter) for typography
- Responsive layout with proper spacing
- Clean, modern UI following the provided screenshot design
