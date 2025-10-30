import { supabase } from '../config/database';
import { FriendInfo, FriendRequest, SendFriendRequestRequest } from '../types';
import { createError } from '../middleware/errorHandler';
import { ActivityService } from './activityService';
import { NotificationService } from './notificationService';

export class FriendService {
  // Search for users by email
  static async searchUserByEmail(userId: string, email: string): Promise<{ user: { email: string; name: string } }> {
    try {
      // Get current user email to avoid self-invitation
      const { data: currentUser, error: userError } = await supabase
        .from('users')
        .select('email')
        .eq('id', userId)
        .single();

      if (userError || !currentUser) {
        throw createError('User not found', 404);
      }

      if (currentUser.email.toLowerCase() === email.toLowerCase()) {
        throw createError('You cannot add yourself as a friend', 400);
      }

      // Validate email format
      if (!this.isValidEmail(email)) {
        throw createError('Please enter a valid email address', 400);
      }

      // Search for user in database
      const { data: targetUser, error: targetUserError } = await supabase
        .from('users')
        .select('email, first_name, last_name')
        .eq('email', email.toLowerCase())
        .single();

      if (targetUserError || !targetUser) {
        throw createError('User not found with this email address', 404);
      }

      // Check if there's already a friendship or pending request
      const existingRelationship = await this.checkExistingRelationship(userId, email);
      if (existingRelationship.exists) {
        throw createError(existingRelationship.message || 'Relationship already exists', 409);
      }

      return {
        user: {
          email: targetUser.email,
          name: `${targetUser.first_name} ${targetUser.last_name}`
        }
      };
    } catch (error) {
      throw error;
    }
  }

  // Send friend request
  static async sendFriendRequest(userId: string, receiverEmail: string): Promise<FriendRequest> {
    try {

      // Get sender profile
      const { data: senderProfile, error: senderError } = await supabase
        .from('users')
        .select('first_name, last_name, email')
        .eq('id', userId)
        .single();

      if (senderError || !senderProfile) {
        throw createError('User not found', 404);
      }

      const senderName = `${senderProfile.first_name} ${senderProfile.last_name}`;

      // Check if there's already a friendship or pending request
      const existingRelationship = await this.checkExistingRelationship(userId, receiverEmail);
      if (existingRelationship.exists) {
        throw createError(existingRelationship.message || 'Relationship already exists', 409);
      }

      // Create friend request
      const { data: friendRequest, error: requestError } = await supabase
        .from('friend_requests')
        .insert({
          sender_id: userId,
          sender_email: senderProfile.email,
          sender_name: senderName,
          receiver_email: receiverEmail.toLowerCase(),
          receiver_name: this.extractNameFromEmail(receiverEmail),
          status: 'pending'
        })
        .select()
        .single();

      if (requestError) {
        if (requestError.message.includes('duplicate key value')) {
          throw createError('Friend request already sent to this user', 409);
        }
        throw createError('Failed to send friend request', 500);
      }

      // Log activity for sender
      await ActivityService.createActivity(
        userId,
        'friend_request_sent',
        'Friend request sent',
        `You sent a friend request to ${receiverEmail}`,
        { receiverEmail }
      );

      // Send notification to receiver (if they have FCM token)
      // Note: You'll need to store FCM tokens in user profiles
      // await NotificationService.sendNotification(
      //   receiverToken,
      //   'New Friend Request',
      //   `${senderName} sent you a friend request`
      // );

      return {
        id: friendRequest.id,
        senderId: friendRequest.sender_id,
        senderEmail: friendRequest.sender_email,
        senderName: friendRequest.sender_name,
        receiverId: friendRequest.receiver_id,
        receiverEmail: friendRequest.receiver_email,
        receiverName: friendRequest.receiver_name,
        status: friendRequest.status,
        createdAt: friendRequest.created_at,
        updatedAt: friendRequest.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Get pending friend requests (received)
  static async getPendingRequests(userId: string): Promise<FriendRequest[]> {
    try {
      // Get user email
      const { data: userProfile, error: userError } = await supabase
        .from('users')
        .select('email')
        .eq('id', userId)
        .single();

      if (userError || !userProfile) {
        throw createError('User not found', 404);
      }

      // Get pending requests sent to current user
      const { data: requests, error: requestsError } = await supabase
        .from('friend_requests')
        .select('*')
        .eq('receiver_email', userProfile.email.toLowerCase())
        .eq('status', 'pending')
        .order('created_at', { ascending: false });

      if (requestsError) {
        throw createError('Failed to fetch pending requests', 500);
      }

      return requests.map(request => ({
        id: request.id,
        senderId: request.sender_id,
        senderEmail: request.sender_email,
        senderName: request.sender_name,
        receiverId: request.receiver_id,
        receiverEmail: request.receiver_email,
        receiverName: request.receiver_name,
        status: request.status,
        createdAt: request.created_at,
        updatedAt: request.updated_at
      }));
    } catch (error) {
      throw error;
    }
  }

  // Accept friend request
  static async acceptFriendRequest(userId: string, requestId: string): Promise<void> {
    try {
      // Get user email
      const { data: userProfile, error: userError } = await supabase
        .from('users')
        .select('email, first_name, last_name')
        .eq('id', userId)
        .single();

      if (userError || !userProfile) {
        throw createError('User not found', 404);
      }

      // Update the friend request status to 'accepted'
      const { data: friendRequest, error: requestError } = await supabase
        .from('friend_requests')
        .update({ status: 'accepted' })
        .eq('id', requestId)
        .eq('receiver_email', userProfile.email.toLowerCase())
        .select()
        .single();

      if (requestError || !friendRequest) {
        throw createError('Friend request not found or already processed', 404);
      }

      // Create friendship record
      const senderId = friendRequest.sender_id;
      const receiverName = `${userProfile.first_name} ${userProfile.last_name}`;

      // Ensure user1_id < user2_id as per database constraint
      const friendshipData = senderId < userId ? {
        user1_id: senderId,
        user1_email: friendRequest.sender_email,
        user1_name: friendRequest.sender_name,
        user2_id: userId,
        user2_email: userProfile.email,
        user2_name: receiverName,
        user1_balance: 0.0,
        user2_balance: 0.0
      } : {
        user1_id: userId,
        user1_email: userProfile.email,
        user1_name: receiverName,
        user2_id: senderId,
        user2_email: friendRequest.sender_email,
        user2_name: friendRequest.sender_name,
        user1_balance: 0.0,
        user2_balance: 0.0
      };

      // Try to create friendship, but handle case where it already exists
      const { error: friendshipError } = await supabase
        .from('friendships')
        .insert(friendshipData);

      if (friendshipError && !friendshipError.message.includes('duplicate key value')) {
        throw createError('Failed to create friendship', 500);
      }

      // Log activity for both users
      await ActivityService.createActivity(
        userId,
        'friend_added',
        'New friend added',
        `You are now friends with ${friendRequest.sender_name}`,
        { friendName: friendRequest.sender_name, friendEmail: friendRequest.sender_email }
      );

      await ActivityService.createActivity(
        senderId,
        'friend_added',
        'Friend request accepted',
        `${receiverName} accepted your friend request`,
        { friendName: receiverName, friendEmail: userProfile.email }
      );
    } catch (error) {
      throw error;
    }
  }

  // Decline friend request
  static async declineFriendRequest(userId: string, requestId: string): Promise<void> {
    try {
      // Get user email
      const { data: userProfile, error: userError } = await supabase
        .from('users')
        .select('email')
        .eq('id', userId)
        .single();

      if (userError || !userProfile) {
        throw createError('User not found', 404);
      }

      // Update the friend request status to 'declined'
      const { error: requestError } = await supabase
        .from('friend_requests')
        .update({ status: 'declined' })
        .eq('id', requestId)
        .eq('receiver_email', userProfile.email.toLowerCase());

      if (requestError) {
        throw createError('Failed to decline friend request', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Get friends list
  static async getFriends(userId: string): Promise<{ friends: FriendInfo[]; totalFriends: number; totalYouOwe: number; totalOwedToYou: number }> {
    try {
      // Get friendships where current user is either user1 or user2
      const { data: friendships, error: friendshipsError } = await supabase
        .from('friendships')
        .select('*')
        .or(`user1_id.eq.${userId},user2_id.eq.${userId}`);

      if (friendshipsError) {
        throw createError('Failed to fetch friends', 500);
      }

      const friends: FriendInfo[] = [];
      let totalYouOwe = 0;
      let totalOwedToYou = 0;

      friendships.forEach(friendship => {
        const isUser1 = friendship.user1_id === userId;
        
        // Get the correct balance for the current user's perspective
        const balance = isUser1 
          ? (friendship.user1_balance || 0)
          : (friendship.user2_balance || 0);

        const friendInfo: FriendInfo = {
          id: isUser1 ? friendship.user2_id : friendship.user1_id,
          name: isUser1 ? friendship.user2_name : friendship.user1_name,
          email: isUser1 ? friendship.user2_email : friendship.user1_email,
          balance,
          friendshipId: friendship.id
        };

        friends.push(friendInfo);

        // Calculate totals
        if (balance > 0) {
          totalOwedToYou += balance;
        } else if (balance < 0) {
          totalYouOwe += Math.abs(balance);
        }
      });

      return {
        friends,
        totalFriends: friends.length,
        totalYouOwe,
        totalOwedToYou
      };
    } catch (error) {
      throw error;
    }
  }

  // Remove friend
  static async removeFriend(userId: string, friendshipId: string): Promise<void> {
    try {
      // Check if user is part of this friendship
      const { data: friendship, error: friendshipError } = await supabase
        .from('friendships')
        .select('user1_id, user2_id, user1_name, user2_name')
        .eq('id', friendshipId)
        .single();

      if (friendshipError || !friendship) {
        throw createError('Friendship not found', 404);
      }

      if (friendship.user1_id !== userId && friendship.user2_id !== userId) {
        throw createError('You are not part of this friendship', 403);
      }

      // Check if there are outstanding balances
      const { data: balanceData, error: balanceError } = await supabase
        .from('friendships')
        .select('user1_balance, user2_balance')
        .eq('id', friendshipId)
        .single();

      if (balanceError || !balanceData) {
        throw createError('Failed to check friendship balance', 500);
      }

      const hasOutstandingBalance = (balanceData.user1_balance || 0) !== 0 || (balanceData.user2_balance || 0) !== 0;

      if (hasOutstandingBalance) {
        throw createError('Cannot remove friend with outstanding balance. Please settle up first.', 400);
      }

      // Delete friendship
      const { error: deleteError } = await supabase
        .from('friendships')
        .delete()
        .eq('id', friendshipId);

      if (deleteError) {
        throw createError('Failed to remove friend', 500);
      }

      // Get friend info for activity log
      const friendId = friendship.user1_id === userId ? friendship.user2_id : friendship.user1_id;
      const friendName = friendship.user1_id === userId ? friendship.user2_name : friendship.user1_name;

      // Log activity
      await ActivityService.createActivity(
        userId,
        'friend_removed',
        'Friend removed',
        `You removed ${friendName} from your friends`,
        { friendName, friendId }
      );
    } catch (error) {
      throw error;
    }
  }

  // Settle up between friends
  static async settleUp(userId: string, friendshipId: string): Promise<{ amount: number }> {
    try {
      // Get friendship details
      const { data: friendship, error: friendshipError } = await supabase
        .from('friendships')
        .select('*')
        .eq('id', friendshipId)
        .single();

      if (friendshipError || !friendship) {
        throw createError('Friendship not found', 404);
      }

      const user1Balance = friendship.user1_balance || 0;
      const user2Balance = friendship.user2_balance || 0;

      // Determine who owes whom
      let payerId: string;
      let receiverId: string;
      let amount: number;

      if (user1Balance > 0) {
        // User2 owes User1
        payerId = friendship.user2_id;
        receiverId = friendship.user1_id;
        amount = user1Balance;
      } else if (user2Balance > 0) {
        // User1 owes User2
        payerId = friendship.user1_id;
        receiverId = friendship.user2_id;
        amount = user2Balance;
      } else {
        throw createError('No balance to settle', 400);
      }

      // Only allow the person who owes money to settle
      if (userId !== payerId) {
        throw createError('Only the person who owes money can settle up', 403);
      }

      // Create settlement record
      const { error: settlementError } = await supabase
        .from('settlements')
        .insert({
          friendship_id: friendshipId,
          payer_id: payerId,
          receiver_id: receiverId,
          amount: amount
        });

      if (settlementError) {
        throw createError('Failed to create settlement record', 500);
      }

      // Reset friendship balances to zero
      const { error: balanceError } = await supabase
        .from('friendships')
        .update({
          user1_balance: 0.0,
          user2_balance: 0.0
        })
        .eq('id', friendshipId);

      if (balanceError) {
        throw createError('Failed to reset friendship balances', 500);
      }

      // Get friend names for activity log
      const payerName = payerId === friendship.user1_id ? friendship.user1_name : friendship.user2_name;
      const receiverName = receiverId === friendship.user1_id ? friendship.user1_name : friendship.user2_name;

      // Log activity for both users
      await ActivityService.createActivity(
        payerId,
        'settlement_paid',
        'Settlement completed',
        `You paid $${amount.toFixed(2)} to ${receiverName}`,
        { amount, receiverName, receiverId }
      );

      await ActivityService.createActivity(
        receiverId,
        'settlement_received',
        'Payment received',
        `${payerName} paid you $${amount.toFixed(2)}`,
        { amount, payerName, payerId }
      );

      return { amount };
    } catch (error) {
      throw error;
    }
  }

  // Helper methods
  private static async checkExistingRelationship(userId: string, email: string): Promise<{ exists: boolean; message?: string }> {
    try {
      // Check for existing friend request
      const { data: existingRequest, error: requestError } = await supabase
        .from('friend_requests')
        .select('*')
        .eq('sender_id', userId)
        .eq('receiver_email', email.toLowerCase())
        .eq('status', 'pending')
        .single();

      if (existingRequest) {
        return {
          exists: true,
          message: 'Friend request already sent to this user'
        };
      }

      // Check for existing friendship
      const { data: existingFriendship, error: friendshipError } = await supabase
        .from('friendships')
        .select('*')
        .or(`and(user1_id.eq.${userId},user2_id.eq.${email}),and(user1_id.eq.${email},user2_id.eq.${userId})`)
        .single();

      if (existingFriendship) {
        return {
          exists: true,
          message: 'You are already friends with this user'
        };
      }

      return { exists: false };
    } catch (error) {
      return { exists: false };
    }
  }

  private static isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  private static extractNameFromEmail(email: string): string {
    try {
      const parts = email.split('@');
      if (parts.length === 0) return 'User';
      
      const username = parts[0];
      if (!username) return 'User';
      return username.replace(/[._]/g, ' ').split(' ')
        .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())
        .join(' ')
        .trim();
    } catch (error) {
      return 'User';
    }
  }
}
