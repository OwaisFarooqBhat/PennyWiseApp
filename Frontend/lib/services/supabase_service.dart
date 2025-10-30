import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String _url = 'https://ztortncylqweitedprut.supabase.co';
  static const String _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp0b3J0bmN5bHF3ZWl0ZWRwcnV0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA0Njk4OTYsImV4cCI6MjA3NjA0NTg5Nn0.vaCLPgZJPIyvQVCv23pU-AJzOvkmHlElReTligQbnzk';
  
  static SupabaseClient? _client;
  
  static SupabaseClient get client {
    _client ??= SupabaseClient(_url, _anonKey);
    return _client!;
  }

  static Future<void> init() async {
    // Supabase initialization disabled to prevent build errors
    // await Supabase.initialize(url: _url, anonKey: _anonKey);
    print('Supabase initialization skipped');
  }

  // STRIPE SUBSCRIPTION METHODS COMMENTED OUT
  /*
  static Future<void> saveProSubscription({
    required String userId,
    required String email,
    required String stripePaymentReference,
    required String stripeCustomerId,
    required double amount,
  }) async {
    try {
      // Check if subscription already exists
      final existing = await client
          .from('pro_subscribers')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) {
        // Update existing subscription
        await client.from('pro_subscribers').update({
          'payment_status': 'active',
          'stripe_payment_reference': stripePaymentReference,
          'stripe_customer_id': stripeCustomerId,
          'amount_paid': amount,
          'subscription_date': DateTime.now().toIso8601String(),
          'next_billing_date': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
        }).eq('user_id', userId);
      } else {
        // Insert new subscription
        await client.from('pro_subscribers').insert({
          'user_id': userId,
          'email': email,
          'payment_status': 'active',
          'stripe_payment_reference': stripePaymentReference,
          'stripe_customer_id': stripeCustomerId,
          'subscription_type': 'monthly',
          'amount_paid': amount,
          'currency': 'USD',
          'next_billing_date': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Failed to save subscription: $e');
    }
  }

  static Future<bool> isUserPro(String userId) async {
    try {
      final subscription = await client
          .from('pro_subscribers')
          .select()
          .eq('user_id', userId)
          .eq('payment_status', 'active')
          .maybeSingle();
      
      return subscription != null;
    } catch (e) {
      return false;
    }
  }
  */
  
  // Placeholder methods to prevent compilation errors
  static Future<void> saveProSubscription({
    required String userId,
    required String email,
    required String stripePaymentReference,
    required String stripeCustomerId,
    required double amount,
  }) async {
    throw Exception('Stripe subscription functionality is disabled');
  }

  static Future<bool> isUserPro(String userId) async {
    // Always return false since Stripe is disabled
    return false;
  }
}