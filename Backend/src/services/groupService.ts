import { supabase } from '../config/database';
import { Group, CreateGroupRequest, GroupMember } from '../types';
import { createError } from '../middleware/errorHandler';

export class GroupService {
  // Create a new group
  static async createGroup(userId: string, groupData: CreateGroupRequest): Promise<Group> {
    try {
      const { name, description, memberIds } = groupData;

      // Get user profile for creator info
      const { data: userProfile, error: userError } = await supabase
        .from('users')
        .select('first_name, last_name')
        .eq('id', userId)
        .single();

      if (userError || !userProfile) {
        throw createError('User not found', 404);
      }

      const creatorName = `${userProfile.first_name} ${userProfile.last_name}`;

      // Create group
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .insert({
          name,
          description,
          creator_id: userId,
          creator_name: creatorName
        })
        .select()
        .single();

      if (groupError) {
        throw createError('Failed to create group', 500);
      }

      // Create group members
      const memberData: any[] = [];

      // Always add creator as member
      memberData.push({
        group_id: group.id,
        user_id: userId,
        user_email: '', // Will be filled below
        user_name: creatorName
      });

      // Add selected members
      for (const memberId of memberIds) {
        if (memberId !== userId) {
          const { data: memberProfile } = await supabase
            .from('users')
            .select('first_name, last_name, email')
            .eq('id', memberId)
            .single();

          if (memberProfile) {
            memberData.push({
              group_id: group.id,
              user_id: memberId,
              user_email: memberProfile.email,
              user_name: `${memberProfile.first_name} ${memberProfile.last_name}`
            });
          }
        }
      }

      // Insert group members
      const { error: membersError } = await supabase
        .from('group_members')
        .insert(memberData);

      if (membersError) {
        // Clean up group if members creation fails
        await supabase.from('groups').delete().eq('id', group.id);
        throw createError('Failed to create group members', 500);
      }

      // Get full group with members
      const { data: fullGroup, error: fullError } = await supabase
        .from('groups')
        .select(`
          *,
          group_members (
            user_id,
            user_email,
            user_name
          )
        `)
        .eq('id', group.id)
        .single();

      if (fullError) {
        throw createError('Failed to fetch created group', 500);
      }

      return {
        id: fullGroup.id,
        name: fullGroup.name,
        description: fullGroup.description,
        creatorId: fullGroup.creator_id,
        creatorName: fullGroup.creator_name,
        members: fullGroup.group_members.map((m: any) => ({
          userId: m.user_id,
          userEmail: m.user_email,
          userName: m.user_name
        })),
        createdAt: fullGroup.created_at,
        updatedAt: fullGroup.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Get user's groups
  static async getUserGroups(userId: string): Promise<Group[]> {
    try {
      // Get groups where user is a member
      const { data: groupMemberships, error: membershipError } = await supabase
        .from('group_members')
        .select('group_id')
        .eq('user_id', userId);

      if (membershipError) {
        console.error('❌ Error fetching group memberships:', membershipError);
        console.error('Error details:', JSON.stringify(membershipError, null, 2));
        throw createError(`Failed to fetch group memberships: ${membershipError.message || membershipError}`, 500);
      }

      const groupIds = groupMemberships.map(m => m.group_id);

      if (groupIds.length === 0) {
        return [];
      }

      // Get group details with members
      const { data: groups, error: groupsError } = await supabase
        .from('groups')
        .select(`
          *,
          group_members (
            user_id,
            user_email,
            user_name
          )
        `)
        .in('id', groupIds)
        .order('created_at', { ascending: false });

      if (groupsError) {
        console.error('❌ Error fetching groups:', groupsError);
        console.error('Error details:', JSON.stringify(groupsError, null, 2));
        throw createError(`Failed to fetch groups: ${groupsError.message || groupsError}`, 500);
      }

      return groups.map(group => ({
        id: group.id,
        name: group.name,
        description: group.description,
        creatorId: group.creator_id,
        creatorName: group.creator_name,
        members: group.group_members.map((m: any) => ({
          userId: m.user_id,
          userEmail: m.user_email,
          userName: m.user_name
        })),
        createdAt: group.created_at,
        updatedAt: group.updated_at
      }));
    } catch (error) {
      throw error;
    }
  }

  // Get group by ID
  static async getGroupById(groupId: string, userId: string): Promise<Group> {
    try {
      // Check if user is a member of the group
      const { data: membership, error: membershipError } = await supabase
        .from('group_members')
        .select('group_id')
        .eq('group_id', groupId)
        .eq('user_id', userId)
        .single();

      if (membershipError || !membership) {
        throw createError('Group not found or access denied', 404);
      }

      // Get group details with members
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select(`
          *,
          group_members (
            user_id,
            user_email,
            user_name
          )
        `)
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      return {
        id: group.id,
        name: group.name,
        description: group.description,
        creatorId: group.creator_id,
        creatorName: group.creator_name,
        members: group.group_members.map((m: any) => ({
          userId: m.user_id,
          userEmail: m.user_email,
          userName: m.user_name
        })),
        createdAt: group.created_at,
        updatedAt: group.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Get group expenses
  static async getGroupExpenses(groupId: string, userId: string): Promise<any[]> {
    try {
      // Check if user is a member of the group
      const { data: membership, error: membershipError } = await supabase
        .from('group_members')
        .select('group_id')
        .eq('group_id', groupId)
        .eq('user_id', userId)
        .single();

      if (membershipError || !membership) {
        throw createError('Group not found or access denied', 404);
      }

      // Get expenses for this group
      const { data: expenses, error: expensesError } = await supabase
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
        .eq('group_id', groupId)
        .order('created_at', { ascending: false });

      if (expensesError) {
        throw createError('Failed to fetch group expenses', 500);
      }

      return expenses.map(expense => ({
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

  // Add member to group
  static async addGroupMember(userId: string, groupId: string, memberId: string): Promise<void> {
    try {
      // Check if user is the creator of the group
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only the group creator can add members', 403);
      }

      // Check if member already exists
      const { data: existingMember, error: memberError } = await supabase
        .from('group_members')
        .select('id')
        .eq('group_id', groupId)
        .eq('user_id', memberId)
        .single();

      if (existingMember) {
        throw createError('User is already a member of this group', 409);
      }

      // Get member profile
      const { data: memberProfile, error: profileError } = await supabase
        .from('users')
        .select('first_name, last_name, email')
        .eq('id', memberId)
        .single();

      if (profileError || !memberProfile) {
        throw createError('User not found', 404);
      }

      // Add member to group
      const { error: addError } = await supabase
        .from('group_members')
        .insert({
          group_id: groupId,
          user_id: memberId,
          user_email: memberProfile.email,
          user_name: `${memberProfile.first_name} ${memberProfile.last_name}`
        });

      if (addError) {
        throw createError('Failed to add member to group', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Remove member from group
  static async removeGroupMember(userId: string, groupId: string, memberId: string): Promise<void> {
    try {
      // Check if user is the creator of the group
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only the group creator can remove members', 403);
      }

      // Don't allow removing the creator
      if (memberId === userId) {
        throw createError('Group creator cannot be removed', 400);
      }

      // Remove member from group
      const { error: removeError } = await supabase
        .from('group_members')
        .delete()
        .eq('group_id', groupId)
        .eq('user_id', memberId);

      if (removeError) {
        throw createError('Failed to remove member from group', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Delete group
  static async deleteGroup(userId: string, groupId: string): Promise<void> {
    try {
      // Check if user is the creator of the group
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only the group creator can delete the group', 403);
      }

      // Delete group (members will be deleted by cascade)
      const { error: deleteError } = await supabase
        .from('groups')
        .delete()
        .eq('id', groupId);

      if (deleteError) {
        throw createError('Failed to delete group', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Update group
  static async updateGroup(userId: string, groupId: string, updateData: { name?: string; description?: string }): Promise<Group> {
    try {
      // Check if user is the creator of the group
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only the group creator can update the group', 403);
      }

      // Update group
      const { data: updatedGroup, error: updateError } = await supabase
        .from('groups')
        .update(updateData)
        .eq('id', groupId)
        .select()
        .single();

      if (updateError) {
        throw createError('Failed to update group', 500);
      }

      // Get full group with members
      const { data: fullGroup, error: fullError } = await supabase
        .from('groups')
        .select(`
          *,
          group_members (
            user_id,
            user_email,
            user_name
          )
        `)
        .eq('id', groupId)
        .single();

      if (fullError) {
        throw createError('Failed to fetch updated group', 500);
      }

      return {
        id: fullGroup.id,
        name: fullGroup.name,
        description: fullGroup.description,
        creatorId: fullGroup.creator_id,
        creatorName: fullGroup.creator_name,
        members: fullGroup.group_members.map((m: any) => ({
          userId: m.user_id,
          userEmail: m.user_email,
          userName: m.user_name
        })),
        createdAt: fullGroup.created_at,
        updatedAt: fullGroup.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Add member to group
  static async addMemberToGroup(groupId: string, memberEmail: string, userId: string): Promise<void> {
    try {
      // Verify user has permission to add members
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only group creator can add members', 403);
      }

      // Get member user info
      const { data: memberUser, error: memberError } = await supabase
        .from('users')
        .select('id, first_name, last_name, email')
        .eq('email', memberEmail)
        .single();

      if (memberError || !memberUser) {
        throw createError('User not found', 404);
      }

      // Add member to group
      const { error: addError } = await supabase
        .from('group_members')
        .insert({
          group_id: groupId,
          user_id: memberUser.id,
          user_email: memberUser.email,
          user_name: `${memberUser.first_name} ${memberUser.last_name}`
        });

      if (addError) {
        throw createError('Failed to add member to group', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Remove member from group
  static async removeMemberFromGroup(groupId: string, memberId: string, userId: string): Promise<void> {
    try {
      // Verify user has permission to remove members
      const { data: group, error: groupError } = await supabase
        .from('groups')
        .select('creator_id')
        .eq('id', groupId)
        .single();

      if (groupError || !group) {
        throw createError('Group not found', 404);
      }

      if (group.creator_id !== userId) {
        throw createError('Only group creator can remove members', 403);
      }

      // Remove member from group
      const { error: removeError } = await supabase
        .from('group_members')
        .delete()
        .eq('group_id', groupId)
        .eq('user_id', memberId);

      if (removeError) {
        throw createError('Failed to remove member from group', 500);
      }
    } catch (error) {
      throw error;
    }
  }
}
