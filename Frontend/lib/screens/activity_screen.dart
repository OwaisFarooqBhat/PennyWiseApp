import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_chip.dart';
import '../widgets/modern_empty_state.dart';
import '../widgets/modern_loading.dart';
import '../config/app_theme.dart';
import '../config/text_styles.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';
import '../services/refresh_service.dart';
import 'dart:async';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> with AutomaticKeepAliveClientMixin {
  String selectedTab = 'All Activity';
  List<Activity> _activities = [];
  bool _isLoading = false;
  StreamSubscription<String>? _refreshSubscription;

  @override
  bool get wantKeepAlive => true;

  List<Activity> get filteredActivities {
    switch (selectedTab) {
      case 'Expenses':
        return _activities.where((activity) => activity.isExpenseActivity).toList();
      case 'Groups':
        return _activities.where((activity) => activity.isGroupActivity).toList();
      case 'Friends':
        return _activities.where((activity) => activity.isFriendActivity).toList();
      case 'Payments':
        return _activities.where((activity) => activity.isPaymentActivity).toList();
      default:
        return _activities;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadActivities();
    
    // Listen for refresh events
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (event == 'activities' || event == 'all') {
        _loadActivities();
      }
    });
  }

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('🔍 DEBUG: Loading user activities...');
      
      final result = await ActivityService.getUserActivities(limit: 50);
      
      if (result['success'] && mounted) {
        final activitiesData = result['activities'] ?? [];
        final List<Activity> activities = (activitiesData as List)
            .map((data) => Activity.fromJson(data as Map<String, dynamic>))
            .toList();
        setState(() {
          _activities = activities;
          _isLoading = false;
        });
        print('✅ Loaded ${_activities.length} activities');
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('❌ Failed to load activities: ${result['message']}');
      }
    } catch (e) {
      print('❌ Error loading activities: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshActivities() async {
    await _loadActivities();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'Activity'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Activity Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Activity',
                      style: AppTextStyles.screenTitle(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track your expense activity',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
                ModernButton(
                  text: 'Test',
                  onPressed: () async {
                    await ActivityService.createTestActivity();
                    RefreshService().refreshActivities();
                  },
                  style: ModernButtonStyle.secondary,
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Tab Navigation
            Wrap(
              spacing: 12,
              children: [
                ModernChip(
                  label: 'All Activity',
                  selected: selectedTab == 'All Activity',
                  onTap: () => setState(() => selectedTab = 'All Activity'),
                ),
                ModernChip(
                  label: 'Expenses',
                  selected: selectedTab == 'Expenses',
                  onTap: () => setState(() => selectedTab = 'Expenses'),
                ),
                ModernChip(
                  label: 'Groups',
                  selected: selectedTab == 'Groups',
                  onTap: () => setState(() => selectedTab = 'Groups'),
                ),
                ModernChip(
                  label: 'Friends',
                  selected: selectedTab == 'Friends',
                  onTap: () => setState(() => selectedTab = 'Friends'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Activity List
            if (_isLoading)
              const ModernLoading(message: 'Loading activities...')
            else if (filteredActivities.isNotEmpty)
              // Activities List
              Column(
                children: filteredActivities.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildActivityItem(activity),
                )).toList(),
              )
            else
              const ModernEmptyState(
                icon: Icons.timeline,
                title: 'No Activity Yet',
                description: 'Your recent activities will appear here as you use the app',
              ),
            
            const SizedBox(height: 100), // Space for bottom navigation
          ],
        ),
      ),
    );
  }



  Widget _buildActivityItem(Activity activity) {
    return ModernCard(
      child: Row(
        children: [
          // Activity Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getActivityColor(activity.colorCode).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getActivityIcon(activity.iconName),
              color: _getActivityColor(activity.colorCode),
              size: 24,
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Activity Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        activity.title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    Text(
                      _formatTime(activity.createdAt),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                // Description
                Text(
                  activity.description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
                
                // Amount (if applicable)
                if (activity.metadata['amount'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '\$${(activity.metadata['amount'] as num).toDouble().toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getActivityColor(activity.colorCode),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getActivityColor(String colorCode) {
    return Color(int.parse(colorCode.replaceFirst('#', '0xFF')));
  }

  IconData _getActivityIcon(String iconName) {
    switch (iconName) {
      case 'receipt_long':
        return Icons.receipt_long;
      case 'edit':
        return Icons.edit;
      case 'delete':
        return Icons.delete;
      case 'group_add':
        return Icons.group_add;
      case 'person_add':
        return Icons.person_add;
      case 'person_remove':
        return Icons.person_remove;
      case 'payment':
        return Icons.payment;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
