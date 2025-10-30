// User Types
export interface User {
  id: string;
  email: string;
  firstName: string;
  lastName: string;
  fullName: string;
  phone?: string;
  emailConfirmed: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface CreateUserRequest {
  firstName: string;
  lastName: string;
  email: string;
  password: string;
  phone?: string;
}

export interface UpdateUserRequest {
  firstName?: string;
  lastName?: string;
  phone?: string;
}

// Authentication Types
export interface LoginRequest {
  email: string;
  password: string;
}

export interface AuthResponse {
  success: boolean;
  message: string;
  user?: User;
  accessToken?: string;
  refreshToken?: string;
  requiresConfirmation?: boolean;
}

export interface RefreshTokenRequest {
  refreshToken: string;
}

// Expense Types
export interface ExpenseParticipant {
  userId: string;
  userName: string;
  userEmail: string;
  shareAmount: number;
  isPaid: boolean;
}

export interface Expense {
  id: string;
  creatorId: string;
  creatorEmail: string;
  creatorName: string;
  description: string;
  amount: number;
  category: string;
  participants: ExpenseParticipant[];
  createdAt: string;
  updatedAt: string;
  notes?: string;
  groupId?: string;
  groupName?: string;
}

export interface CreateExpenseRequest {
  description: string;
  amount: number;
  participantIds: string[];
  category?: string;
  notes?: string;
  paidByUserId?: string;
  groupId?: string;
  groupName?: string;
}

export interface UpdateExpenseRequest {
  description?: string;
  amount?: number;
  category?: string;
  notes?: string;
}

// Group Types
export interface GroupMember {
  userId: string;
  userEmail: string;
  userName: string;
}

export interface Group {
  id: string;
  name: string;
  description?: string;
  creatorId: string;
  creatorName: string;
  members: GroupMember[];
  createdAt: string;
  updatedAt: string;
}

export interface CreateGroupRequest {
  name: string;
  description?: string;
  memberIds: string[];
}

// Friend Types
export interface FriendInfo {
  id: string;
  name: string;
  email: string;
  balance: number;
  friendshipId: string;
}

export interface FriendRequest {
  id: string;
  senderId: string;
  senderEmail: string;
  senderName: string;
  receiverId?: string;
  receiverEmail: string;
  receiverName: string;
  status: 'pending' | 'accepted' | 'declined' | 'cancelled';
  createdAt: string;
  updatedAt: string;
}

export interface SendFriendRequestRequest {
  receiverEmail: string;
}

// Activity Types
export interface Activity {
  id: string;
  userId: string;
  type: string;
  description: string;
  metadata?: Record<string, any>;
  createdAt: string;
}

// Balance Types
export interface BalanceSummary {
  totalBalance: number;
  totalYouOwe: number;
  totalOwedToYou: number;
  friendCount: number;
}

// API Response Types
export interface ApiResponse<T = any> {
  success: boolean;
  message: string;
  data?: T;
  error?: string;
}

export interface PaginatedResponse<T> extends ApiResponse<T[]> {
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
}

// Database Types
export interface DatabaseUser {
  id: string;
  email: string;
  first_name: string;
  last_name: string;
  full_name: string;
  phone?: string;
  email_confirmed: boolean;
  created_at: string;
  updated_at: string;
}

export interface DatabaseExpense {
  id: string;
  creator_id: string;
  creator_email: string;
  creator_name: string;
  description: string;
  amount: number;
  category: string;
  notes?: string;
  group_id?: string;
  group_name?: string;
  created_at: string;
  updated_at: string;
}

export interface DatabaseExpenseParticipant {
  id: string;
  expense_id: string;
  user_id: string;
  user_email: string;
  user_name: string;
  share_amount: number;
  is_paid: boolean;
  created_at: string;
}

export interface DatabaseGroup {
  id: string;
  name: string;
  description?: string;
  creator_id: string;
  creator_name: string;
  created_at: string;
  updated_at: string;
}

export interface DatabaseGroupMember {
  id: string;
  group_id: string;
  user_id: string;
  user_email: string;
  user_name: string;
  created_at: string;
}

export interface DatabaseFriendship {
  id: string;
  user1_id: string;
  user1_email: string;
  user1_name: string;
  user2_id: string;
  user2_email: string;
  user2_name: string;
  user1_balance: number;
  user2_balance: number;
  created_at: string;
}

export interface DatabaseFriendRequest {
  id: string;
  sender_id: string;
  sender_email: string;
  sender_name: string;
  receiver_id?: string;
  receiver_email: string;
  receiver_name: string;
  status: string;
  created_at: string;
  updated_at: string;
}
