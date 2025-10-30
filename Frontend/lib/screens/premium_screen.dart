import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_button.dart';
import '../config/app_theme.dart';
import '../config/text_styles.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String selectedTab = 'Subscription';
  
  // Dynamic subscription data - Free Trial User
  Map<String, dynamic> subscriptionData = {
    'plan': 'Free Trial',
    'price': 9.99,
    'currency': 'USD',
    'billing_cycle': 'monthly',
    'status': 'trial',
    'trial_end': DateTime.now().add(const Duration(days: 5)),
    'trial_used': false,
    'trial_start': DateTime.now().subtract(const Duration(days: 2)),
  };
  
  // Empty billing history for trial user
  List<Map<String, dynamic>> billingHistory = [];
  
  // No payment methods for trial user
  List<Map<String, dynamic>> paymentMethods = [];
  
  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'PennyWise Premium'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Premium Subscription',
              style: AppTextStyles.screenTitle(context),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your subscription and billing',
              style: AppTextStyles.caption(context),
            ),
            
            const SizedBox(height: 32),
            
            // Tab Navigation
            SizedBox(
              height: 50,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                child: Row(
                  children: [
                    _buildTab('Subscription'),
                    _buildTab('Billing History'),
                    _buildTab('Payment Methods'),
                    _buildTab('Upgrade Plans'),
                    _buildTab('Free Trial'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Content based on selected tab
            if (selectedTab == 'Subscription') _buildSubscriptionContent(),
            if (selectedTab == 'Billing') _buildBillingContent(),
            if (selectedTab == 'Payment') _buildPaymentContent(),
            if (selectedTab == 'Upgrade') _buildUpgradeContent(),
            if (selectedTab == 'Trial') _buildTrialContent(),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String title) {
    final shortTitle = {
      'Subscription': 'Subscription',
      'Billing History': 'Billing',
      'Payment Methods': 'Payment',
      'Upgrade Plans': 'Upgrade',
      'Free Trial': 'Trial',
    }[title] ?? title;
    
    final isSelected = selectedTab == shortTitle;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = shortTitle),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF20B2AA) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF20B2AA) : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Widget _buildSubscriptionContent() {
    return Column(
      children: [
        // Current Plan
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF20B2AA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'FREE TRIAL',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                subscriptionData['plan'],
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${subscriptionData['price'].toStringAsFixed(2)}/${subscriptionData['billing_cycle']}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF20B2AA),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Trial ends: ${_formatDate(subscriptionData['trial_end'])}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFFFF6B6B),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Plan Features
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Premium Features',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              _buildFeature('Unlimited expenses'),
              _buildFeature('Advanced analytics'),
              _buildFeature('Export to PDF/Excel'),
              _buildFeature('Priority support'),
              _buildFeature('Custom categories'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillingContent() {
    return Column(
      children: [
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Billing History',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              if (billingHistory.isEmpty)
                Text(
                  'No billing history yet. Your first bill will appear here after your trial ends.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                ...billingHistory.map((item) => _buildBillingItem(
                  _formatDate(item['date']),
                  '\$${item['amount'].toStringAsFixed(2)}',
                  item['status'].toString().toUpperCase(),
                )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentContent() {
    return Column(
      children: [
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Methods',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              if (paymentMethods.isEmpty)
                Text(
                  'No payment methods added yet. Add a payment method to continue after your trial.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                ...paymentMethods.map((method) => _buildPaymentMethod(
                  '•••• •••• •••• ${method['last_four']}',
                  method['type'],
                  method['is_default'],
                )),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ModernButton(
          text: 'Add Payment Method',
          icon: Icons.add,
          onPressed: () {},
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _buildUpgradeContent() {
    return Column(
      children: [
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upgrade Options',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              _buildPlanOption('Annual Plan', '\$${(subscriptionData['price'] * 10).toStringAsFixed(2)}/year', 'Save 17%', false, true),
              _buildPlanOption('Monthly Plan', '\$${subscriptionData['price'].toStringAsFixed(2)}/month', 'Popular', false, true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrialContent() {
    return Column(
      children: [
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Free Trial Information',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Trial Status: Active',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF10B981),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Days Remaining: ${subscriptionData['trial_end'].difference(DateTime.now()).inDays}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFFFF6B6B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Started: ${_formatDate(subscriptionData['trial_start'])}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ends: ${_formatDate(subscriptionData['trial_end'])}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF10B981),
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingItem(String date, String amount, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              Text(
                amount,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(String number, String type, bool isDefault) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            type == 'Visa' ? Icons.credit_card : Icons.credit_card,
            color: const Color(0xFF20B2AA),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  type,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          if (isDefault)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF20B2AA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Default',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlanOption(String title, String price, String badge, bool recommended, [bool isClickable = true]) {
    return Opacity(
      opacity: isClickable ? 1.0 : 0.6,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: recommended ? const Color(0xFF20B2AA) : const Color(0xFFE5E7EB),
            width: recommended ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isClickable ? const Color(0xFF1A1A1A) : const Color(0xFF9CA3AF),
                    ),
                  ),
                  Text(
                    price,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isClickable ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isClickable 
                    ? (recommended ? const Color(0xFF20B2AA) : const Color(0xFF6B7280))
                    : const Color(0xFF9CA3AF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}