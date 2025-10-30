# API Endpoints TODO

This document lists the API endpoints that need to be implemented in your Node.js backend to support the Flutter frontend features.

## ✅ Already Implemented
- Authentication (login, register, logout, password reset)
- User profile operations
- Expense operations
- Group operations
- Friend operations

---

## 🔴 Need Implementation

### 1. Activity Service Endpoints

#### Create Activity
```
POST /api/activities
Headers: Authorization: Bearer <token>
Body: {
  "type": "expense_created" | "group_created" | "friend_request_sent" | etc.,
  "title": "Activity Title",
  "description": "Activity description",
  "metadata": {
    // Additional activity-specific data
  }
}
Response: {
  "success": true,
  "activity_id": "uuid"
}
```

#### Get User Activities
```
GET /api/activities?limit=50&offset=0
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "activities": [
    {
      "id": "uuid",
      "type": "expense_created",
      "title": "Expense Added",
      "description": "...",
      "created_at": "2024-01-01T00:00:00Z",
      "metadata": {}
    }
  ]
}
```

#### Get Group Activities
```
GET /api/activities/group/:groupId?limit=20&offset=0
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "activities": [...]
}
```

---

### 2. Analytics Service Endpoints

#### Get Monthly Spending
```
GET /api/analytics/monthly-spending?months=6
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "monthlySpending": {
    "2024-01": 150.50,
    "2024-02": 200.00,
    ...
  },
  "categoryBreakdown": {
    "Food": 100.00,
    "Transport": 50.00,
    ...
  },
  "groupBreakdown": {
    "Personal": 75.00,
    "Roommates": 125.00,
    ...
  },
  "totalExpenses": 25,
  "totalAmount": 850.50
}
```

#### Get Category Breakdown
```
GET /api/analytics/category-breakdown
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "categoryData": [
    {
      "category": "Food",
      "amount": 250.00,
      "percentage": 45.5
    },
    ...
  ],
  "totalAmount": 550.00
}
```

#### Get Spending Trends
```
GET /api/analytics/spending-trends
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "trendData": [
    {
      "date": "2024-01-01",
      "amount": 25.50,
      "day": 1,
      "weekday": "Mon"
    },
    ...
  ],
  "totalSpending": 450.00,
  "averageDaily": 15.00,
  "maxDaily": 75.00,
  "daysWithExpenses": 18
}
```

#### Get Balance Summary
```
GET /api/analytics/balance-summary
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "totalOwed": 150.00,    // Money others owe you
  "totalOwing": 75.00,    // Money you owe others
  "totalPaid": 500.00,    // Total paid expenses
  "netBalance": 75.00,    // totalOwed - totalOwing
  "totalExpenses": 35
}
```

---

### 3. Groups Count Endpoint

#### Get User's Groups Count
```
GET /api/groups/count
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "count": 5
}
```

---

### 4. Push Notification Endpoints (Optional)

#### Save Device Token
```
POST /api/device-tokens
Headers: Authorization: Bearer <token>
Body: {
  "token": "fcm_token_here",
  "device_type": "android" | "ios" | "web",
  "device_name": "Device Name"
}
Response: {
  "success": true,
  "message": "Device token saved"
}
```

#### Remove Device Token
```
DELETE /api/device-tokens/:token
Headers: Authorization: Bearer <token>
Response: {
  "success": true,
  "message": "Device token removed"
}
```

#### Send Notification
```
POST /api/notifications/send
Headers: Authorization: Bearer <token>
Body: {
  "userId": "target_user_id",
  "title": "Notification Title",
  "body": "Notification body",
  "data": {
    // Additional notification data
  }
}
Response: {
  "success": true,
  "message": "Notification sent"
}
```

---

## Database Schema Notes

### Activities Table
You'll need an `activities` table in your Supabase database:

```sql
CREATE TABLE activities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  type VARCHAR(50) NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_activities_user_id ON activities(user_id);
CREATE INDEX idx_activities_created_at ON activities(created_at DESC);
```

### Device Tokens Table (if using push notifications)
```sql
CREATE TABLE device_tokens (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id),
  token TEXT NOT NULL UNIQUE,
  device_type VARCHAR(20),
  device_name VARCHAR(100),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_device_tokens_user_id ON device_tokens(user_id);
```

---

## Implementation Priority

### High Priority (Dashboard functionality)
1. ✅ Analytics endpoints - needed for home screen charts
2. ✅ Groups count - needed for home screen stats

### Medium Priority (Activity feed)
3. ⚠️ Activity endpoints - nice to have for user activity tracking

### Low Priority (Advanced features)
4. ⚠️ Push notification endpoints - only if using Firebase Cloud Messaging

---

## Testing Endpoints

Use tools like:
- **Postman** or **Thunder Client** (VS Code extension)
- **curl** commands
- Your Flutter app's debug console

Example curl test:
```bash
curl -X GET http://localhost:3000/api/analytics/monthly-spending \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## Notes

- All endpoints should require authentication (JWT token)
- Use the existing Supabase connection in your Node.js backend
- Return consistent response format: `{ success: boolean, ... }`
- Handle errors gracefully with appropriate HTTP status codes
- Add proper error logging for debugging
