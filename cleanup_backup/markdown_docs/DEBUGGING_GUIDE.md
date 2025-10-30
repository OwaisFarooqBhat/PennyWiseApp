# PennyWise Debugging Guide

## ✅ What I Just Fixed

### 1. **Added Detailed Error Logging**
- ✅ `expenseService.ts` - Now logs full error details when fetching expenses fails
- ✅ `groupService.ts` - Now logs full error details when fetching groups fails
- ✅ `database.ts` - Now shows Supabase URL on startup

### 2. **Improved Error Messages**
Instead of generic "Failed to fetch", errors now show:
- The actual error message from Supabase
- Full error object in JSON format
- Helps identify if it's a schema issue, permission issue, or connection issue

---

## 🚀 How to Test & Debug

### Step 1: Start Backend with Logging
```bash
cd Backend
npm run dev
```

**Watch for:**
- ✅ `Supabase configuration check` - All should say "Set"
- ✅ `📍 Supabase URL:` - Should show your actual Supabase project URL
- ✅ `📖 API Documentation: http://localhost:5000/`

### Step 2: Start Frontend
```bash
cd Frontend
flutter run -d chrome
```

### Step 3: Try to Log In

When you log in and the app tries to fetch groups/expenses, **check the backend terminal** for detailed error messages like:

```
❌ Error fetching expenses: { ... }
Error details: {
  "code": "PGRST...",
  "message": "...",
  "details": "..."
}
```

---

## 🔍 Common Issues & Solutions

### Issue 1: "relation does not exist"
**Error:** `relation "public.expenses" does not exist`

**Solution:**
1. Go to your Supabase dashboard
2. Click on **SQL Editor**
3. Run the SQL from `Backend/database_setup.sql`

### Issue 2: "JWT expired" or "Invalid token"
**Error:** `JWT expired` or `Invalid JWT`

**Solution:**
1. Log out of the app
2. Log back in to get a fresh token
3. Check that `SUPABASE_JWT_SECRET` in Backend `.env` matches your Supabase project

### Issue 3: "permission denied"
**Error:** `permission denied for table expenses`

**Solution:**
1. Go to Supabase dashboard → **Authentication** → **Policies**
2. Make sure RLS (Row Level Security) policies are set up
3. Or temporarily disable RLS for testing:
   ```sql
   ALTER TABLE expenses DISABLE ROW LEVEL SECURITY;
   ALTER TABLE expense_participants DISABLE ROW LEVEL SECURITY;
   ALTER TABLE groups DISABLE ROW LEVEL SECURITY;
   ALTER TABLE group_members DISABLE ROW LEVEL SECURITY;
   ```

### Issue 4: "Failed to fetch" with no details
**Error:** Generic "Failed to fetch" with no backend logs

**Solution:**
- Backend is not running - restart it
- Wrong port - check Frontend `.env` has `API_BASE_URL=http://localhost:5000/api`
- CORS issue - check Backend `.env` has correct `CORS_ORIGIN`

---

## 📋 Checklist Before Testing

### Backend (.env file)
- [ ] `SUPABASE_URL` - Your Supabase project URL
- [ ] `SUPABASE_ANON_KEY` - Your Supabase anon key
- [ ] `SUPABASE_SERVICE_ROLE_KEY` - Your Supabase service role key
- [ ] `SUPABASE_JWT_SECRET` - Your Supabase JWT secret
- [ ] `PORT=5000`

### Frontend (.env file)
- [ ] `API_BASE_URL=http://localhost:5000/api`

### Database
- [ ] All tables created (users, expenses, expense_participants, groups, group_members)
- [ ] RLS policies configured OR disabled for testing
- [ ] At least one user account exists

---

## 🔧 Quick Database Check

Run this in Supabase SQL Editor to verify tables exist:

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('users', 'expenses', 'expense_participants', 'groups', 'group_members');
```

Should return 5 rows.

---

## 📊 Next Steps

1. **Start backend** - `cd Backend && npm run dev`
2. **Start frontend** - `cd Frontend && flutter run -d chrome`
3. **Try to log in**
4. **Check backend terminal** for error messages
5. **Share the error details** with me so I can help fix the specific issue

---

## 🆘 If You're Still Stuck

Send me:
1. The error message from the backend terminal (the detailed JSON)
2. Your Supabase project URL (from backend startup logs)
3. Whether the tables exist in your Supabase dashboard

I'll help you fix it! 🚀
