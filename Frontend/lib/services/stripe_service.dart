// STRIPE INTEGRATION COMMENTED OUT
// All Stripe payment functionality has been disabled

import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'supabase_service.dart';

class StripeService {
  // static const String _publishableKey = 'pk_test_51SNeDZK5sqFYsXbSKDdFrkGNwR1l7IwlbzJcWhWhSlGrouXmxWrinbSm0N6peieQkyZyfQC2KuJhkAIbsTwZcYwS00Qw8MQa1G'; // Replace with your actual publishable key
  // static const String _baseUrl = 'http://localhost:3000/api'; // Your backend URL

  static Future<void> init() async {
    // Stripe.publishableKey = _publishableKey;
    // Stripe initialization disabled
  }

  static Future<bool> processProSubscription({
    required String userId,
    required String email,
    required BuildContext context,
  }) async {
    // Stripe payment processing disabled
    _showError(context, 'Payment processing is currently disabled.');
    return false;
    
    /*
    // Show web platform message
    if (kIsWeb) {
      _showError(context, 'Stripe payments not supported on web. Please use mobile app.');
      return false;
    }
    
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 1. Create payment intent on backend
      final paymentIntent = await _createPaymentIntent(userId, email);
      
      // 2. Initialize payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['client_secret'],
          merchantDisplayName: 'PennyWise',
          style: ThemeMode.system,
          billingDetails: BillingDetails(email: email),
        ),
      );

      // Close loading dialog
      Navigator.pop(context);

      // 3. Present payment sheet
      await Stripe.instance.presentPaymentSheet();

      // 4. Save subscription to Supabase
      await SupabaseService.saveProSubscription(
        userId: userId,
        email: email,
        stripePaymentReference: paymentIntent['id'],
        stripeCustomerId: paymentIntent['customer'],
        amount: 9.99,
      );

      return true;
    } catch (e) {
      // Close loading dialog if still open
      if (Navigator.canPop(context)) Navigator.pop(context);
      
      if (e is StripeException) {
        _showError(context, 'Payment failed: ${e.error.localizedMessage}');
      } else {
        _showError(context, 'Subscription failed: $e');
      }
      return false;
    }
    */
  }

  /*
  static Future<Map<String, dynamic>> _createPaymentIntent(String userId, String email) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/create-payment-intent'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': 999, // $9.99 in cents
        'currency': 'usd',
        'userId': userId,
        'email': email,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to create payment intent');
    }

    return jsonDecode(response.body);
  }
  */

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}