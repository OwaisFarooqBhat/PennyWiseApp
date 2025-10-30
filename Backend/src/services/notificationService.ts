import admin from 'firebase-admin';
import { supabase } from '../config/database';

// Initialize Firebase Admin SDK
if (!admin.apps.length) {
  try {
    const projectId = process.env['FIREBASE_PROJECT_ID'];
    const clientEmail = process.env['FIREBASE_CLIENT_EMAIL'];
    const privateKey = process.env['FIREBASE_PRIVATE_KEY'];
    
    if (!projectId || !clientEmail || !privateKey) {
      console.log('⚠️ Firebase credentials not found, skipping initialization');
    } else {
      admin.initializeApp({
        credential: admin.credential.cert({
          projectId,
          clientEmail,
          privateKey: privateKey.replace(/\\n/g, '\n'),
        }),
      });
      console.log('✅ Firebase Admin initialized');
    }
  } catch (error) {
    console.error('❌ Firebase Admin initialization failed:', error);
  }
}

export interface NotificationData {
  title: string;
  body: string;
  data?: Record<string, string>;
  userId: string;
}

export class NotificationService {
  // Save device token to database
  static async saveDeviceToken(userId: string, token: string, platform: string = 'flutter') {
    try {
      const { error } = await supabase
        .from('device_tokens')
        .upsert({
          user_id: userId,
          token,
          platform,
          updated_at: new Date().toISOString(),
        });

      if (error) throw error;
      console.log(`✅ Device token saved for user ${userId}`);
    } catch (error) {
      console.error('❌ Error saving device token:', error);
      throw error;
    }
  }

  // Remove device token from database
  static async removeDeviceToken(userId: string) {
    try {
      const { error } = await supabase
        .from('device_tokens')
        .delete()
        .eq('user_id', userId);

      if (error) throw error;
      console.log(`✅ Device token removed for user ${userId}`);
    } catch (error) {
      console.error('❌ Error removing device token:', error);
      throw error;
    }
  }

  // Get device tokens for a user
  static async getUserTokens(userId: string): Promise<string[]> {
    try {
      const { data, error } = await supabase
        .from('device_tokens')
        .select('token')
        .eq('user_id', userId);

      if (error) throw error;
      return data?.map(row => row.token) || [];
    } catch (error) {
      console.error('❌ Error getting user tokens:', error);
      return [];
    }
  }

  // Send notification to specific user
  static async sendToUser(notification: NotificationData) {
    try {
      if (!admin.apps.length) {
        console.log('⚠️ Firebase not initialized, skipping notification');
        return null;
      }
      
      const tokens = await this.getUserTokens(notification.userId);
      
      if (tokens.length === 0) {
        console.log(`⚠️ No device tokens found for user ${notification.userId}`);
        return null;
      }

      const message = {
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: notification.data || {},
        tokens,
      };

      const response = await admin.messaging().sendEachForMulticast(message);
      console.log(`✅ Notification sent to user ${notification.userId}: ${response.successCount}/${tokens.length} successful`);

      return response;
    } catch (error) {
      console.error('❌ Error sending notification:', error);
      console.log('📧 Notification would have been sent:', notification.title, notification.body);
      return null;
    }
  }

  // Send notification to multiple users
  static async sendToUsers(userIds: string[], notification: Omit<NotificationData, 'userId'>) {
    const promises = userIds.map(userId => 
      this.sendToUser({ ...notification, userId })
    );
    
    return Promise.allSettled(promises);
  }
}