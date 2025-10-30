import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';

dotenv.config();

const supabaseUrl = process.env['SUPABASE_URL'];
const supabaseAnonKey = process.env['SUPABASE_ANON_KEY'];
const supabaseServiceKey = process.env['SUPABASE_SERVICE_ROLE_KEY'];
const supabaseJwtSecret = process.env['SUPABASE_JWT_SECRET'];

console.log('Supabase configuration check:', {
  url: supabaseUrl ? 'Set' : 'Missing',
  anonKey: supabaseAnonKey ? 'Set' : 'Missing',
  serviceKey: supabaseServiceKey ? 'Set' : 'Missing',
  jwtSecret: supabaseJwtSecret ? 'Set' : 'Missing'
});

// Test database connection
if (supabaseUrl && supabaseAnonKey) {
  console.log('🔍 Testing Supabase connection...');
  console.log('📍 Supabase URL:', supabaseUrl);
}

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase configuration. Please check your environment variables.');
}

if (!supabaseJwtSecret) {
  throw new Error('Missing Supabase JWT secret. Please check your environment variables.');
}

// Client for user operations (uses anon key)
export const supabase = createClient(supabaseUrl, supabaseAnonKey);

// Admin client for server-side operations (uses service role key)
export const supabaseAdmin = supabaseServiceKey 
  ? createClient(supabaseUrl, supabaseServiceKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false
      }
    })
  : null;

// Export JWT secret for token verification
export { supabaseJwtSecret };

export default supabase;
