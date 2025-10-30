import { supabase, supabaseAdmin } from '../config/database';
import { User, CreateUserRequest, LoginRequest, AuthResponse, UpdateUserRequest } from '../types';
import { createError } from '../middleware/errorHandler';

export class AuthService {
  // Register a new user
  static async register(userData: CreateUserRequest): Promise<AuthResponse> {
    try {
      const { firstName, lastName, email, password, phone } = userData;

      // Create user in Supabase Auth
      console.log('Attempting to create user in Supabase Auth:', { email, firstName, lastName });
      
      const { data: authData, error: authError } = await supabase.auth.signUp({
        email,
        password,
        options: {
          data: {
            firstName,
            lastName,
            fullName: `${firstName} ${lastName}`,
            phone
          }
        }
      });

      console.log('Supabase Auth signup result:', { authData, authError });

      if (authError) {
        console.log('Supabase auth error:', authError);
        throw createError(authError.message, 400);
      }

      if (!authData.user) {
        console.log('No user returned from Supabase Auth signup');
        throw createError('Failed to create user', 500);
      }

      console.log('User created in Supabase Auth:', {
        id: authData.user.id,
        email: authData.user.email,
        emailConfirmed: authData.user.email_confirmed_at
      });

      // Create user profile in database
      const fullName = `${firstName} ${lastName}`;
      const profileData: any = {
        id: authData.user.id,
        email,
        first_name: firstName,
        last_name: lastName,
        full_name: fullName,
        phone,
        email_confirmed: authData.user.email_confirmed_at ? true : false
      };

      console.log('Registration: Attempting to create user profile with data:', profileData);

      if (!supabaseAdmin) {
        console.log('Admin client is null - checking configuration');
        throw createError('Admin client not configured', 500);
      }

      console.log('Admin client is available, attempting to create user profile');

      const { data: userProfile, error: profileError } = await supabaseAdmin
        .from('users')
        .insert(profileData)
        .select()
        .single();

      console.log('Registration: Profile creation result:', { userProfile, profileError });

      if (profileError) {
        console.log('Registration: Profile creation failed:', profileError);
        // If profile creation fails, we should clean up the auth user
        await supabaseAdmin.auth.admin.deleteUser(authData.user.id);
        throw createError('Failed to create user profile', 500);
      }

      const user: User = {
        id: userProfile.id,
        email: userProfile.email,
        firstName: userProfile.first_name,
        lastName: userProfile.last_name,
        fullName: userProfile.full_name,
        phone: userProfile.phone,
        emailConfirmed: userProfile.email_confirmed,
        createdAt: userProfile.created_at,
        updatedAt: userProfile.updated_at
      };

      return {
        success: true,
        message: authData.session ? 'Account created and signed in successfully!' : 'Account created! Please check your email for verification.',
        user,
        accessToken: authData.session?.access_token || '',
        refreshToken: authData.session?.refresh_token || '',
        requiresConfirmation: !authData.session
      };
    } catch (error) {
      if (error instanceof Error && error.message.includes('already registered')) {
        throw createError('This email is already registered. Try signing in instead.', 409);
      }
      throw error;
    }
  }

  // Login user
  static async login(credentials: LoginRequest): Promise<AuthResponse> {
    try {
      const { email, password } = credentials;

      const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
        email,
        password
      });

      if (authError) {
        throw createError('Invalid email or password', 401);
      }

      if (!authData.user) {
        throw createError('Login failed', 500);
      }

      // Get user profile
      let { data: userProfile, error: profileError } = await supabase
        .from('users')
        .select('*')
        .eq('id', authData.user.id)
        .single();

      console.log('Profile query result:', { userProfile, profileError });

      // If user profile doesn't exist, create it from auth data
      if (profileError && (profileError.code === 'PGRST116' || profileError.message?.includes('No rows found'))) {
        console.log('Creating user profile for user:', authData.user.id);
        const userMetadata = authData.user.user_metadata || {};
        const fullName = userMetadata['fullName'] || `${userMetadata['firstName'] || ''} ${userMetadata['lastName'] || ''}`.trim() || authData.user.email?.split('@')[0] || 'User';
        
        const profileData: any = {
          id: authData.user.id,
          email: authData.user.email!,
          first_name: userMetadata['firstName'] || fullName.split(' ')[0] || 'User',
          last_name: userMetadata['lastName'] || fullName.split(' ').slice(1).join(' ') || '',
          full_name: fullName,
          phone: userMetadata['phone'] || null,
          email_confirmed: authData.user.email_confirmed_at ? true : false
        };

        console.log('Attempting to create user profile with data:', profileData);

        if (!supabaseAdmin) {
          throw createError('Admin client not configured', 500);
        }

        const { data: newUserProfile, error: profileCreateError } = await supabaseAdmin
          .from('users')
          .insert(profileData)
          .select()
          .single();

        console.log('Profile creation result:', { newUserProfile, profileCreateError });

        if (profileCreateError) {
          console.log('Profile creation failed:', profileCreateError);
          throw createError('Failed to create user profile', 500);
        }
        
        userProfile = newUserProfile;
      } else if (profileError) {
        throw createError('Failed to get user profile', 500);
      }

      const user: User = {
        id: userProfile.id,
        email: userProfile.email,
        firstName: userProfile.first_name,
        lastName: userProfile.last_name,
        fullName: userProfile.full_name,
        phone: userProfile.phone,
        emailConfirmed: userProfile.email_confirmed,
        createdAt: userProfile.created_at,
        updatedAt: userProfile.updated_at
      };

      return {
        success: true,
        message: 'Signed in successfully!',
        user,
        accessToken: authData.session?.access_token || '',
        refreshToken: authData.session?.refresh_token || ''
      };
    } catch (error) {
      throw error;
    }
  }

  // Get user profile
  static async getUserProfile(userId: string): Promise<User> {
    try {
      const { data: userProfile, error } = await supabase
        .from('users')
        .select('*')
        .eq('id', userId)
        .single();

      if (error || !userProfile) {
        throw createError('User not found', 404);
      }

      return {
        id: userProfile.id,
        email: userProfile.email,
        firstName: userProfile.first_name,
        lastName: userProfile.last_name,
        fullName: userProfile.full_name,
        phone: userProfile.phone,
        emailConfirmed: userProfile.email_confirmed,
        createdAt: userProfile.created_at,
        updatedAt: userProfile.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Update user profile
  static async updateUserProfile(userId: string, updateData: UpdateUserRequest): Promise<User> {
    try {
      const { firstName, lastName, phone } = updateData;
      
      const updateFields: any = {};
      if (firstName !== undefined) updateFields.first_name = firstName;
      if (lastName !== undefined) updateFields.last_name = lastName;
      if (phone !== undefined) updateFields.phone = phone;
      
      // Update full name if either first or last name is being updated
      if (firstName !== undefined || lastName !== undefined) {
        const currentProfile = await this.getUserProfile(userId);
        const newFirstName = firstName ?? currentProfile.firstName;
        const newLastName = lastName ?? currentProfile.lastName;
        updateFields.full_name = `${newFirstName} ${newLastName}`;
      }

      const { data: userProfile, error } = await supabase
        .from('users')
        .update(updateFields)
        .eq('id', userId)
        .select()
        .single();

      if (error || !userProfile) {
        throw createError('Failed to update profile', 500);
      }

      return {
        id: userProfile.id,
        email: userProfile.email,
        firstName: userProfile.first_name,
        lastName: userProfile.last_name,
        fullName: userProfile.full_name,
        phone: userProfile.phone,
        emailConfirmed: userProfile.email_confirmed,
        createdAt: userProfile.created_at,
        updatedAt: userProfile.updated_at
      };
    } catch (error) {
      throw error;
    }
  }

  // Refresh access token
  static async refreshToken(refreshToken: string): Promise<{ accessToken: string; refreshToken: string }> {
    try {
      const { data, error } = await supabase.auth.refreshSession({
        refresh_token: refreshToken
      });

      if (error || !data.session) {
        throw createError('Invalid or expired refresh token', 401);
      }

      return {
        accessToken: data.session.access_token,
        refreshToken: data.session.refresh_token
      };
    } catch (error) {
      throw createError('Invalid or expired refresh token', 401);
    }
  }

  // Logout user
  static async logout(accessToken: string): Promise<void> {
    try {
      // For server-side logout, we don't need to call supabase.auth.signOut()
      // The client will handle clearing tokens locally
      // This endpoint is mainly for logging purposes or token blacklisting if needed
      console.log('User logged out successfully');
    } catch (error) {
      throw error;
    }
  }

  // Reset password
  static async resetPassword(email: string): Promise<void> {
    try {
      const { error } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: `${process.env['FRONTEND_URL'] || 'http://localhost:8080'}/reset-password`
      });

      if (error) {
        throw createError('Failed to send password reset email', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Update password
  static async updatePassword(userId: string, newPassword: string): Promise<void> {
    try {
      if (!supabaseAdmin) {
        throw createError('Admin access not available', 500);
      }

      const { error } = await supabaseAdmin.auth.admin.updateUserById(userId, {
        password: newPassword
      });

      if (error) {
        throw createError('Failed to update password', 500);
      }
    } catch (error) {
      throw error;
    }
  }

  // Verify email
  static async verifyEmail(token: string): Promise<void> {
    try {
      const { error } = await supabase.auth.verifyOtp({
        token_hash: token,
        type: 'email'
      });

      if (error) {
        throw createError('Invalid or expired verification token', 400);
      }
    } catch (error) {
      throw error;
    }
  }

  // Check if user exists by email
  static async userExists(email: string): Promise<boolean> {
    try {
      const { data } = await supabase
        .from('users')
        .select('id')
        .eq('email', email)
        .single();

      return !!data;
    } catch (error) {
      return false;
    }
  }
}
