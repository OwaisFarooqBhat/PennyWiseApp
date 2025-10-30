# 🚀 PennyWise Quick Start Guide

**Issue:** Activity and Settings tabs are empty  
**Reason:** Backend not running + Database not set up

---

## ✅ Quick Fix (3 Steps)

### Step 1: Set Up Database (5 minutes)

1. **Go to Supabase Dashboard**
   - Visit: https://supabase.com
   - Open your PennyWise project

2. **Run SQL Schema**
   - Click "SQL Editor" in left sidebar
   - Click "New Query"
   - Copy contents of `Backend/database_setup_safe.sql`
   - Paste and click "Run"
   - Wait for "Success" message

3. **Verify Tables Created**
   - Click "Table Editor" in left sidebar
   - You should see: users, expenses, groups, friendships, activities, etc.

---

### Step 2: Start Backend Server (1 minute)

```bash
# Open new terminal
cd Backend
npm install  # (only first time)
npm run dev
```

**Expected Output:**
```
✅ Server running on http://localhost:3000
✅ Database connected
```

**Keep this terminal running!**

---

### Step 3: Restart Frontend (Already Running)

Your Flutter app is already running. Just:
1. **Sign up** for a new account (or log in)
2. **Create some expenses** on Home screen
3. **Add friends** on Friends screen
4. **Check Activity tab** - You'll see your actions!
5. **Check Settings tab** - You'll see your profile!

---

## 📱 What Each Tab Does

### 🏠 Home (Dashboard)
- Shows your expense summary
- Total spent, income, balance
- Recent expenses
- Category breakdown
- **Works without backend** (shows empty state)

### 💰 Expenses
- List of all your expenses
- Add new expenses
- Edit/delete expenses
- **Needs backend** to save data

### 👥 Groups
- Create expense groups
- Add members
- Split group expenses
- **Needs backend** to save data

### 🤝 Friends
- Add friends by email
- See friend requests
- View balances with friends
- **Needs backend** to save data

### 📊 Activity
- **This is currently empty!**
- Shows recent actions (expenses created, friends added, etc.)
- **Needs backend + some activity data**
- Will populate once you create expenses/add friends

### ⚙️ Settings
- **This should show your profile!**
- Edit profile (name, email, phone)
- Change password
- Notification settings
- **Needs backend** to load user data

---

## 🔧 Troubleshooting

### Activity Tab is Empty

**Cause:** No activities created yet  
**Fix:**
1. Make sure backend is running
2. Create an expense on Home screen
3. Add a friend on Friends screen
4. Go back to Activity tab - you'll see entries!

### Settings Tab is Empty/Loading

**Cause:** Backend not running or user data not loading  
**Fix:**
1. Check backend is running (`npm run dev`)
2. Check browser console (F12) for errors
3. Make sure you're logged in
4. Try refreshing the page

### "Failed to load activities" Error

**Cause:** Backend not responding  
**Fix:**
```bash
# In Backend folder
npm run dev
```

Then refresh your app.

### Database Connection Error

**Cause:** Database not set up or wrong credentials  
**Fix:**
1. Check `Backend/.env` file has correct Supabase credentials
2. Run `database_setup_safe.sql` in Supabase
3. Restart backend server

---

## 📊 Expected Behavior

### After Setup:

**Activity Tab:**
```
✅ Shows:
- "You created an expense: Lunch - $15.00"
- "You added John as a friend"
- "You created group: Weekend Trip"
- Timestamps for each activity
```

**Settings Tab:**
```
✅ Shows:
- Your profile info (name, email, phone)
- Edit profile button
- Change password section
- Notification preferences
- Currency settings
- Theme toggle
- Logout button
```

---

## 🎯 Quick Test

To verify everything works:

1. **Start Backend:**
   ```bash
   cd Backend
   npm run dev
   ```

2. **In App:**
   - Sign up/Login
   - Go to Home → Click "Add Expense"
   - Enter: "Test Lunch", $15.00, category: Food
   - Click Save

3. **Check Activity Tab:**
   - You should see: "You created an expense: Test Lunch - $15.00"

4. **Check Settings Tab:**
   - You should see your profile with name and email

---

## 💡 Pro Tips

### For Development:

1. **Keep Backend Running**
   - Always run `npm run dev` in Backend folder
   - Don't close that terminal

2. **Check Console**
   - Press F12 in browser
   - Look for errors in Console tab
   - Helpful for debugging

3. **Test with Sample Data**
   - Create 2-3 expenses
   - Add 1-2 friends
   - Create a group
   - Activity tab will look populated!

4. **Backend Logs**
   - Watch backend terminal for API calls
   - Shows what's happening

---

## 🚀 Full Startup Sequence

```bash
# Terminal 1: Backend
cd Backend
npm run dev

# Terminal 2: Frontend (already running)
cd Frontend
flutter run -d chrome
```

**Then in app:**
1. Sign up/Login
2. Create expenses
3. Add friends
4. Check Activity tab ✅
5. Check Settings tab ✅

---

## 📝 Summary

**Why Empty:**
- Activity tab needs actual activity data (expenses, friends, groups)
- Settings tab needs backend to load user profile
- Both need backend server running

**Quick Fix:**
1. ✅ Start backend: `npm run dev`
2. ✅ Create some expenses
3. ✅ Activity tab will populate
4. ✅ Settings tab will show profile

---

**Need Help?**
- Check backend terminal for errors
- Check browser console (F12) for errors
- Make sure database is set up in Supabase
- Make sure `.env` file has correct credentials

---

*Your app is running! Just needs backend + some data* 🚀
