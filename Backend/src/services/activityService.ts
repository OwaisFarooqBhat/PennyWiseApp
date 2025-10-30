import { supabase } from '../config/database';

export class ActivityService {
  static async createActivity(
    userId: string,
    type: string,
    title: string,
    description: string,
    metadata: any = {}
  ) {
    // Get user info for user_name and user_email
    const { data: user } = await supabase
      .from('users')
      .select('first_name, last_name, email')
      .eq('id', userId)
      .single();

    const userName = user ? `${user.first_name} ${user.last_name}` : 'Unknown User';
    const userEmail = user?.email || 'unknown@email.com';

    const { data, error } = await supabase
      .from('activities')
      .insert({
        user_id: userId,
        type,
        title,
        description,
        user_name: userName,
        user_email: userEmail,
        metadata
      })
      .select()
      .single();

    if (error) throw error;
    return data;
  }

  static async getUserActivities(userId: string, limit = 50) {
    const { data, error } = await supabase
      .from('activities')
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(limit);

    if (error) throw error;
    return data || [];
  }

  private static getIconForType(type: string): string {
    switch (type) {
      case 'expense_created': return 'receipt_long';
      case 'group_created': return 'group_add';
      case 'friend_added': return 'person_add';
      case 'friend_request_sent': return 'person_add_alt';
      case 'friend_removed': return 'person_remove';
      case 'settlement_paid': return 'payment';
      case 'settlement_received': return 'account_balance_wallet';
      default: return 'notifications';
    }
  }

  private static getColorForType(type: string): string {
    switch (type) {
      case 'expense_created': return '#20B2AA';
      case 'group_created': return '#4299E1';
      case 'friend_added': return '#51CF66';
      case 'friend_request_sent': return '#FFA500';
      case 'friend_removed': return '#FF6B6B';
      case 'settlement_paid': return '#FF9500';
      case 'settlement_received': return '#34C759';
      default: return '#8E8E93';
    }
  }
}