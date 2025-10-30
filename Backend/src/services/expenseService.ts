import { supabase } from '../config/database';
import { Expense, CreateExpenseRequest, UpdateExpenseRequest, ExpenseParticipant } from '../types';
import { createError } from '../middleware/errorHandler';
// import { NotificationService } from './notificationService';

export class ExpenseService {
  // Create a new expense
  static async createExpense(userId: string, expenseData: CreateExpenseRequest): Promise<Expense> {
    try {
      const { description, amount, participantIds, category, notes, paidByUserId, groupId, groupName } = expenseData;

      console.log('🔍 Creating expense with data:', {
        description,
        amount,
        participantIds,
        category,
        notes,
        paidByUserId,
        groupId,
        groupName
      });

      // Get user profile for creator info
      const { data: userProfile, error: userError } = await supabase
        .from('users')
        .select('first_name, last_name, email')
        .eq('id', userId)
        .single();

      if (userError || !userProfile) {
        throw createError('User not found', 404);
      }

      const creatorName = `${userProfile.first_name} ${userProfile.last_name}`;
      const actualPayerId = paidByUserId || userId;

      // Get payer info if different from creator
      let payerName = creatorName;
      let payerEmail = userProfile.email;

      if (actualPayerId !== userId) {
        const { data: payerProfile, error: payerError } = await supabase
          .from('users')
          .select('first_name, last_name, email')
          .eq('id', actualPayerId)
          .single();

        if (payerError || !payerProfile) {
          throw createError('Payer not found', 404);
        }

        payerName = `${payerProfile.first_name} ${payerProfile.last_name}`;
        payerEmail = payerProfile.email;
      }

      // Ensure current user is included in participants
      const allParticipantIds = [...new Set([...participantIds, userId])];
      if (actualPayerId !== userId) {
        allParticipantIds.push(actualPayerId);
      }

      const shareAmount = amount / allParticipantIds.length;

      // Create expense record
      const { data: expense, error: expenseError } = await supabase
        .from('expenses')
        .insert({
          creator_id: actualPayerId,
          creator_email: payerEmail,
          creator_name: payerName,
          description,
          amount,
          category: category || 'other',
          notes,
          group_id: groupId,
          group_name: groupName
        })
        .select()
        .single();

      if (expenseError) {
        throw createError('Failed to create expense', 500);
      }

      // Create expense participants
      const participantData = allParticipantIds.map(participantId => ({
        expense_id: expense.id,
        user_id: participantId,
        user_email: '', // Will be filled below
        user_name: '', // Will be filled below
        share_amount: shareAmount,
        is_paid: participantId === actualPayerId
      }));

      // Get participant info and update participant data
      for (const participant of participantData) {
        const { data: participantProfile } = await supabase
          .from('users')
          .select('first_name, last_name, email')
          .eq('id', participant.user_id)
          .single();

        if (participantProfile) {
          participant.user_name = `${participantProfile.first_name} ${participantProfile.last_name}`;
          participant.user_email = participantProfile.email;
        }
      }

      // Insert participants
      const { error: participantsError } = await supabase
        .from('expense_participants')
        .insert(participantData);

      if (participantsError) {
        // Clean up expense if participants creation fails
        await supabase.from('expenses').delete().eq('id', expense.id);
        throw createError('Failed to create expense participants', 500);
      }

      // Update friendship balances
      await this.updateFriendshipBalances(expense.id, actualPayerId, participantData);

      // Send notifications to participants
      await this.sendExpenseNotifications(expense, participantData, 'created');

      // Create activity based on expense type
      await this.createExpenseActivity(expense, participantData, userId);

      // Create expense object for response
      const participants: ExpenseParticipant[] = participantData.map(p => ({
        userId: p.user_id,
        userName: p.user_name,
        userEmail: p.user_email,
        shareAmount: p.share_amount,
        isPaid: p.is_paid
      }));

      return {
        id: expense.id,
        creatorId: expense.creator_id,
        creatorEmail: expense.creator_email,
        creatorName: expense.creator_name,
        description: expense.description,
        amount: expense.amount,
        category: expense.category,
        participants,
        createdAt: expense.created_at,
        updatedAt: expense.updated_at,
        notes: expense.notes,
        groupId: expense.group_id,
        groupName: expense.group_name
      };
    } catch (error) {
      throw error;
    }
  }

  // Get user expenses
  static async getUserExpenses(userId: string): Promise<Expense[]> {
    try {
      // Get expense IDs where user is a participant
      const { data: participantExpenses, error: participantError } = await supabase
        .from('expense_participants')
        .select('expense_id')
        .eq('user_id', userId);

      if (participantError) {
        console.error('❌ Error fetching participant expenses:', participantError);
        throw createError(`Failed to fetch participant expenses: ${participantError.message}`, 500);
      }

      if (!participantExpenses || participantExpenses.length === 0) {
        return [];
      }

      const expenseIds = participantExpenses.map(p => p.expense_id);

      // Get full expense details
      const { data: expenses, error: expenseError } = await supabase
        .from('expenses')
        .select(`
          *,
          expense_participants (
            user_id,
            user_name,
            user_email,
            share_amount,
            is_paid
          )
        `)
        .in('id', expenseIds)
        .order('created_at', { ascending: false });

      if (expenseError) {
        console.error('❌ Error fetching expenses:', expenseError);
        throw createError(`Failed to fetch expenses: ${expenseError.message}`, 500);
      }

      return expenses.map((expense: any) => ({
        id: expense.id,
        creatorId: expense.creator_id,
        creatorEmail: expense.creator_email,
        creatorName: expense.creator_name,
        description: expense.description,
        amount: expense.amount,
        category: expense.category,
        participants: expense.expense_participants.map((p: any) => ({
          userId: p.user_id,
          userName: p.user_name,
          userEmail: p.user_email,
          shareAmount: p.share_amount,
          isPaid: p.is_paid
        })),
        createdAt: expense.created_at,
        updatedAt: expense.updated_at,
        notes: expense.notes,
        groupId: expense.group_id,
        groupName: expense.group_name
      }));
    } catch (error) {
      throw error;
    }
  }

  // Update expense
  static async updateExpense(userId: string, expenseId: string, updateData: UpdateExpenseRequest): Promise<Expense> {
    try {
      // Check if user is the creator
      const { data: expense, error: expenseError } = await supabase
        .from('expenses')
        .select('creator_id')
        .eq('id', expenseId)
        .single();

      if (expenseError || !expense) {
        throw createError('Expense not found', 404);
      }

      if (expense.creator_id !== userId) {
        throw createError('Only the expense creator can update it', 403);
      }

      // Update expense
      const { data: updatedExpense, error: updateError } = await supabase
        .from('expenses')
        .update(updateData)
        .eq('id', expenseId)
        .select()
        .single();

      if (updateError) {
        throw createError('Failed to update expense', 500);
      }

      // If amount changed, recalculate participant shares
      if (updateData.amount !== undefined) {
        await this.recalculateParticipantShares(expenseId, updateData.amount);
      }

      // Get full expense with participants
      const { data: fullExpense, error: fullError } = await supabase
        .from('expenses')
        .select(`
          *,
          expense_participants (
            user_id,
            user_name,
            user_email,
            share_amount,
            is_paid
          )
        `)
        .eq('id', expenseId)
        .single();

      if (fullError) {
        throw createError('Failed to fetch updated expense', 500);
      }

      return {
        id: fullExpense.id,
        creatorId: fullExpense.creator_id,
        creatorEmail: fullExpense.creator_email,
        creatorName: fullExpense.creator_name,
        description: fullExpense.description,
        amount: fullExpense.amount,
        category: fullExpense.category,
        participants: fullExpense.expense_participants.map((p: any) => ({
          userId: p.user_id,
          userName: p.user_name,
          userEmail: p.user_email,
          shareAmount: p.share_amount,
          isPaid: p.is_paid
        })),
        createdAt: fullExpense.created_at,
        updatedAt: fullExpense.updated_at,
        notes: fullExpense.notes,
        groupId: fullExpense.group_id,
        groupName: fullExpense.group_name
      };
    } catch (error) {
      throw error;
    }
  }

  // Delete expense
  static async deleteExpense(userId: string, expenseId: string): Promise<void> {
    try {
      // Check if user is the creator
      const { data: expense, error: expenseError } = await supabase
        .from('expenses')
        .select('creator_id')
        .eq('id', expenseId)
        .single();

      if (expenseError || !expense) {
        throw createError('Expense not found', 404);
      }

      if (expense.creator_id !== userId) {
        throw createError('Only the expense creator can delete it', 403);
      }

      // Delete expense (participants will be deleted by cascade)
      const { error: deleteError } = await supabase
        .from('expenses')
        .delete()
        .eq('id', expenseId);

      if (deleteError) {
        throw createError('Failed to delete expense', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Mark expense as paid
  static async markExpenseAsPaid(userId: string, expenseId: string, participantUserId: string): Promise<void> {
    try {
      // Check if user is authorized to mark this expense as paid
      const { data: participant, error: participantError } = await supabase
        .from('expense_participants')
        .select('expense_id, user_id')
        .eq('expense_id', expenseId)
        .eq('user_id', participantUserId)
        .single();

      if (participantError || !participant) {
        throw createError('Participant not found in this expense', 404);
      }

      // Update participant as paid
      const { error: updateError } = await supabase
        .from('expense_participants')
        .update({ is_paid: true })
        .eq('expense_id', expenseId)
        .eq('user_id', participantUserId);

      if (updateError) {
        throw createError('Failed to mark expense as paid', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Get expense by ID
  static async getExpenseById(expenseId: string, userId: string): Promise<Expense> {
    try {
      const { data: expense, error } = await supabase
        .from('expenses')
        .select(`
          *,
          expense_participants (
            id,
            user_id,
            user_email,
            user_name,
            share_amount,
            is_paid
          )
        `)
        .eq('id', expenseId)
        .eq('creator_id', userId)
        .single();

      if (error || !expense) {
        throw createError('Expense not found', 404);
      }

      return {
        id: expense.id,
        creatorId: expense.creator_id,
        creatorEmail: expense.creator_email,
        creatorName: expense.creator_name,
        description: expense.description,
        amount: parseFloat(expense.amount),
        category: expense.category,
        notes: expense.notes,
        groupId: expense.group_id,
        groupName: expense.group_name,
        createdAt: expense.created_at,
        updatedAt: expense.updated_at,
        participants: expense.expense_participants || []
      };
    } catch (error) {
      throw error;
    }
  }

  // Settle up with a friend
  static async settleUp(userId: string, friendId: string, amount: number): Promise<void> {
    try {
      // This would typically involve creating a settlement transaction
      // For now, we'll just update the friendship balance
      const { error } = await supabase
        .from('friendships')
        .update({
          balance: amount
        })
        .or(`user1_id.eq.${userId},user2_id.eq.${friendId}`)
        .or(`user1_id.eq.${friendId},user2_id.eq.${userId}`);

      if (error) {
        throw createError('Failed to settle up', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Get balance summary
  static async getBalanceSummary(userId: string): Promise<{ totalBalance: number; totalYouOwe: number; totalOwedToYou: number; friendCount: number }> {
    try {
      // Get all friendships for the user
      const { data: friendships, error } = await supabase
        .from('friendships')
        .select('user1_id, user2_id, user1_balance, user2_balance')
        .or(`user1_id.eq.${userId},user2_id.eq.${userId}`);

      if (error) {
        throw createError('Failed to fetch balance summary', 500);
      }

      let totalYouOwe = 0;
      let totalOwedToYou = 0;

      friendships.forEach(friendship => {
        if (friendship.user1_id === userId) {
          totalYouOwe += friendship.user1_balance || 0;
        } else {
          totalOwedToYou += friendship.user2_balance || 0;
        }
      });

      const totalBalance = totalOwedToYou - totalYouOwe;

      return {
        totalBalance,
        totalYouOwe,
        totalOwedToYou,
        friendCount: friendships.length
      };
    } catch (error) {
      throw error;
    }
  }

  // Helper method to update friendship balances
  private static async updateFriendshipBalances(expenseId: string, payerId: string, participants: any[]): Promise<void> {
    try {
      for (const participant of participants) {
        const participantId = participant.user_id;
        const shareAmount = participant.share_amount;

        // Skip if participant is the payer
        if (participantId === payerId) continue;

        // Find friendship between payer and participant
        const { data: friendship, error: friendshipError } = await supabase
          .from('friendships')
          .select('id, user1_id, user2_id, user1_balance, user2_balance')
          .or(`and(user1_id.eq.${payerId},user2_id.eq.${participantId}),and(user1_id.eq.${participantId},user2_id.eq.${payerId})`)
          .single();

        if (friendshipError || !friendship) {
          console.warn(`No friendship found between ${payerId} and ${participantId}`);
          continue;
        }

        // Update balances based on who is user1 and user2
        const updates: any = {};
        
        if (friendship.user1_id === payerId) {
          // Payer is user1, participant owes money to user1
          updates.user1_balance = (friendship.user1_balance || 0) + shareAmount;
        } else {
          // Payer is user2, participant owes money to user2
          updates.user2_balance = (friendship.user2_balance || 0) + shareAmount;
        }

        await supabase
          .from('friendships')
          .update(updates)
          .eq('id', friendship.id);
      }
    } catch (error) {
      console.error('Error updating friendship balances:', error);
    }
  }

  // Helper method to recalculate participant shares
  private static async recalculateParticipantShares(expenseId: string, newAmount: number): Promise<void> {
    try {
      // Get all participants
      const { data: participants, error } = await supabase
        .from('expense_participants')
        .select('user_id')
        .eq('expense_id', expenseId);

      if (error || !participants) {
        throw createError('Failed to fetch participants', 500);
      }

      const shareAmount = newAmount / participants.length;

      // Update all participants with new share amount
      const { error: updateError } = await supabase
        .from('expense_participants')
        .update({ share_amount: shareAmount })
        .eq('expense_id', expenseId);

      if (updateError) {
        throw createError('Failed to update participant shares', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Create activity for expense
  private static async createExpenseActivity(expense: any, participants: any[], creatorId: string): Promise<void> {
    try {
      const { ActivityService } = await import('./activityService');
      
      const isIndividual = participants.length === 1;
      const amount = parseFloat(expense.amount);
      
      if (isIndividual) {
        // Individual expense
        await ActivityService.createActivity(
          creatorId,
          'expense_created',
          'Added individual expense',
          `Added ${expense.description} for $${amount.toFixed(2)}`,
          {
            amount,
            description: expense.description,
            category: expense.category,
            expense_id: expense.id,
            expense_type: 'individual'
          }
        );
      } else {
        // Shared expense
        const participantNames = participants
          .filter(p => p.user_id !== creatorId)
          .map(p => p.user_name)
          .join(', ');
        
        const creatorShare = participants.find(p => p.user_id === creatorId)?.share_amount || 0;
        
        await ActivityService.createActivity(
          creatorId,
          'expense_created',
          'Added shared expense',
          `Shared ${expense.description} ($${amount.toFixed(2)}) with ${participantNames}. Your share: $${creatorShare.toFixed(2)}`,
          {
            amount,
            description: expense.description,
            category: expense.category,
            expense_id: expense.id,
            expense_type: 'shared',
            participants: participants.length,
            participant_names: participantNames
          }
        );
      }
    } catch (error) {
      console.error('Failed to create expense activity:', error);
    }
  }

  // Send notifications for expense events
  private static async sendExpenseNotifications(expense: any, participants: any[], action: 'created' | 'updated' | 'deleted'): Promise<void> {
    try {
      const tokens: string[] = [];
      
      // Get FCM tokens for all participants except the creator
      for (const participant of participants) {
        if (participant.user_id !== expense.creator_id) {
          const { data: user } = await supabase
            .from('users')
            .select('fcm_token')
            .eq('id', participant.user_id)
            .single();
          
          if (user?.fcm_token) {
            tokens.push(user.fcm_token);
          }
        }
      }

      if (tokens.length > 0) {
        const title = action === 'created' ? 'New Expense Added' : 
                     action === 'updated' ? 'Expense Updated' : 'Expense Deleted';
        const body = `${expense.creator_name} ${action} "${expense.description}" - $${expense.amount}`;
        
        // await NotificationService.sendToUsers(
        //   participants.filter(p => p.user_id !== expense.creator_id).map(p => p.user_id),
        //   {
        //     title,
        //     body,
        //     data: {
        //       expenseId: expense.id,
        //       action
        //     }
        //   }
        // );
        console.log('📧 Notification would be sent:', { title, body });
      }
    } catch (error) {
      console.error('Failed to send expense notifications:', error);
    }
  }
}
