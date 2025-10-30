# SplitWise Backend API

A comprehensive Node.js TypeScript backend for the SplitWise expense sharing application, built with Express, Supabase, JWT authentication, and bcrypt security.

## Features

- 🔐 **Secure Authentication**: JWT-based authentication with refresh tokens
- 👥 **User Management**: Complete user profile management
- 💰 **Expense Tracking**: Create, update, delete, and track shared expenses
- 👫 **Friend System**: Send/accept friend requests, manage friendships
- 🏢 **Group Management**: Create and manage expense groups
- ⚖️ **Balance Calculation**: Automatic balance calculation and settlement
- 🛡️ **Security**: Rate limiting, input validation, and secure password handling
- 📊 **Activity Logging**: Track all user activities and changes

## Tech Stack

- **Runtime**: Node.js 18+
- **Language**: TypeScript
- **Framework**: Express.js
- **Database**: Supabase (PostgreSQL)
- **Authentication**: JWT + Supabase Auth
- **Security**: bcryptjs, helmet, cors
- **Validation**: express-validator
- **Rate Limiting**: express-rate-limit

## API Endpoints

### Authentication (`/api/auth`)
- `POST /register` - Register new user
- `POST /login` - User login
- `GET /profile` - Get user profile
- `PUT /profile` - Update user profile
- `POST /refresh` - Refresh access token
- `POST /logout` - User logout
- `POST /reset-password` - Reset password
- `PUT /password` - Update password
- `POST /verify-email` - Verify email address

### Expenses (`/api/expenses`)
- `POST /` - Create new expense
- `GET /` - Get user expenses
- `GET /:id` - Get expense by ID
- `PUT /:id` - Update expense
- `DELETE /:id` - Delete expense
- `POST /:id/mark-paid` - Mark expense as paid
- `GET /balance/summary` - Get balance summary

### Groups (`/api/groups`)
- `POST /` - Create new group
- `GET /` - Get user groups
- `GET /:id` - Get group by ID
- `PUT /:id` - Update group
- `DELETE /:id` - Delete group
- `GET /:id/expenses` - Get group expenses
- `POST /:id/members` - Add member to group
- `DELETE /:id/members/:memberId` - Remove member from group

### Friends (`/api/friends`)
- `POST /search` - Search users by email
- `POST /requests` - Send friend request
- `GET /requests` - Get pending requests
- `POST /requests/:id/accept` - Accept friend request
- `POST /requests/:id/decline` - Decline friend request
- `GET /` - Get friends list
- `DELETE /:friendshipId` - Remove friend
- `POST /:friendshipId/settle` - Settle up with friend

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd Backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Environment Setup**
   ```bash
   cp env.example .env
   ```
   
   Fill in your environment variables in `.env`:
   ```env
   # Server Configuration
   PORT=3000
   NODE_ENV=development
   
   # JWT Configuration
   JWT_SECRET=your-super-secret-jwt-key-here
   JWT_EXPIRES_IN=7d
   JWT_REFRESH_EXPIRES_IN=30d
   
   # Supabase Configuration
   SUPABASE_URL=your-supabase-url
   SUPABASE_ANON_KEY=your-supabase-anon-key
   SUPABASE_SERVICE_ROLE_KEY=your-supabase-service-role-key
   
   # CORS Configuration
   CORS_ORIGIN=http://localhost:3000,http://localhost:8080
   ```

4. **Database Setup**
   
   Run the SQL scripts in your Supabase database to create the required tables:
   ```sql
   -- Users table (extends Supabase auth.users)
   CREATE TABLE users (
     id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
     email TEXT UNIQUE NOT NULL,
     first_name TEXT NOT NULL,
     last_name TEXT NOT NULL,
     full_name TEXT NOT NULL,
     phone TEXT,
     email_confirmed BOOLEAN DEFAULT FALSE,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );
   
   -- Expenses table
   CREATE TABLE expenses (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     creator_id UUID REFERENCES users(id) ON DELETE CASCADE,
     creator_email TEXT NOT NULL,
     creator_name TEXT NOT NULL,
     description TEXT NOT NULL,
     amount DECIMAL(10,2) NOT NULL,
     category TEXT DEFAULT 'other',
     notes TEXT,
     group_id UUID,
     group_name TEXT,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );
   
   -- Expense participants table
   CREATE TABLE expense_participants (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     expense_id UUID REFERENCES expenses(id) ON DELETE CASCADE,
     user_id UUID REFERENCES users(id) ON DELETE CASCADE,
     user_email TEXT NOT NULL,
     user_name TEXT NOT NULL,
     share_amount DECIMAL(10,2) NOT NULL,
     is_paid BOOLEAN DEFAULT FALSE,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     UNIQUE(expense_id, user_id)
   );
   
   -- Groups table
   CREATE TABLE groups (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     name TEXT NOT NULL,
     description TEXT,
     creator_id UUID REFERENCES users(id) ON DELETE CASCADE,
     creator_name TEXT NOT NULL,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );
   
   -- Group members table
   CREATE TABLE group_members (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
     user_id UUID REFERENCES users(id) ON DELETE CASCADE,
     user_email TEXT NOT NULL,
     user_name TEXT NOT NULL,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     UNIQUE(group_id, user_id)
   );
   
   -- Friend requests table
   CREATE TABLE friend_requests (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
     sender_email TEXT NOT NULL,
     sender_name TEXT NOT NULL,
     receiver_id UUID REFERENCES users(id) ON DELETE CASCADE,
     receiver_email TEXT NOT NULL,
     receiver_name TEXT NOT NULL,
     status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined', 'cancelled')),
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     UNIQUE(sender_id, receiver_email)
   );
   
   -- Friendships table
   CREATE TABLE friendships (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     user1_id UUID REFERENCES users(id) ON DELETE CASCADE,
     user1_email TEXT NOT NULL,
     user1_name TEXT NOT NULL,
     user2_id UUID REFERENCES users(id) ON DELETE CASCADE,
     user2_email TEXT NOT NULL,
     user2_name TEXT NOT NULL,
     user1_balance DECIMAL(10,2) DEFAULT 0.00,
     user2_balance DECIMAL(10,2) DEFAULT 0.00,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     UNIQUE(user1_id, user2_id),
     CHECK (user1_id < user2_id)
   );
   
   -- Settlements table
   CREATE TABLE settlements (
     id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
     friendship_id UUID REFERENCES friendships(id) ON DELETE CASCADE,
     payer_id UUID REFERENCES users(id) ON DELETE CASCADE,
     receiver_id UUID REFERENCES users(id) ON DELETE CASCADE,
     amount DECIMAL(10,2) NOT NULL,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );
   ```

5. **Development**
   ```bash
   npm run dev
   ```

6. **Production Build**
   ```bash
   npm run build
   npm start
   ```

## API Usage Examples

### Authentication
```javascript
// Register
const registerResponse = await fetch('/api/auth/register', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    firstName: 'John',
    lastName: 'Doe',
    email: 'john@example.com',
    password: 'password123'
  })
});

// Login
const loginResponse = await fetch('/api/auth/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    email: 'john@example.com',
    password: 'password123'
  })
});
```

### Create Expense
```javascript
const expenseResponse = await fetch('/api/expenses', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${accessToken}`
  },
  body: JSON.stringify({
    description: 'Dinner at restaurant',
    amount: 100.00,
    participantIds: ['user-id-1', 'user-id-2'],
    category: 'food',
    notes: 'Great meal!'
  })
});
```

### Create Group
```javascript
const groupResponse = await fetch('/api/groups', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${accessToken}`
  },
  body: JSON.stringify({
    name: 'Trip to Europe',
    description: 'Summer vacation expenses',
    memberIds: ['user-id-1', 'user-id-2', 'user-id-3']
  })
});
```

## Security Features

- **JWT Authentication**: Secure token-based authentication
- **Password Hashing**: bcryptjs for secure password storage
- **Rate Limiting**: Protection against brute force attacks
- **Input Validation**: Comprehensive request validation
- **CORS Protection**: Configurable cross-origin resource sharing
- **Helmet Security**: Security headers and protection
- **SQL Injection Protection**: Parameterized queries via Supabase

## Error Handling

The API uses consistent error responses:

```json
{
  "success": false,
  "message": "Error description",
  "error": "Detailed error information (development only)"
}
```

## Development

- **Linting**: `npm run lint`
- **Type Checking**: `npm run build`
- **Development Server**: `npm run dev`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

MIT License - see LICENSE file for details.
