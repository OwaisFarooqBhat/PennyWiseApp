import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/text_styles.dart';
import '../services/friend_service.dart';
import '../models/friend_request.dart';
import '../models/friendship.dart';
import '../widgets/enhanced_add_friend_modal.dart';
import '../widgets/friend_request_card.dart';
import '../widgets/friend_list_item.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_button.dart';
import '../config/app_theme.dart';
import '../widgets/friends_list_popup.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => false; // Don't keep alive to allow fresh data loading

  List<FriendRequest> _pendingRequests = [];
  List<FriendInfo> _friends = [];
  bool _isLoading = true;
  int _totalFriends = 0;
  double _totalYouOwe = 0.0;
  double _totalOwedToYou = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when screen becomes visible
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load pending requests and friends in parallel
      final results = await Future.wait([
        FriendService.getPendingRequests(),
        FriendService.getFriends(),
      ]);

      final requestsResult = results[0];
      final friendsResult = results[1];

      if (mounted) {
        setState(() {
          if (requestsResult['success']) {
            final requestsData = requestsResult['requests'] ?? [];
            _pendingRequests = (requestsData as List)
                .map((data) => FriendRequest.fromJson(data as Map<String, dynamic>))
                .toList();
          }

          if (friendsResult['success']) {
            final friendsData = friendsResult['friends'] ?? [];
            _friends = (friendsData as List)
                .map((data) => FriendInfo.fromJson(data as Map<String, dynamic>))
                .toList();
            _totalFriends = friendsResult['totalFriends'] ?? 0;
            _totalYouOwe = friendsResult['totalYouOwe'] ?? 0.0;
            _totalOwedToYou = friendsResult['totalOwedToYou'] ?? 0.0;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAddFriendModal() {
    showDialog(
      context: context,
      builder: (context) => EnhancedAddFriendModal(
        onFriendAdded: () {
          _loadData(); // Refresh data when friend is added
        },
      ),
    );
  }

  void _showFriendsListPopup() {
    showDialog(
      context: context,
      builder: (context) => FriendsListPopup(
        friends: _friends,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'Friends'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // Add Friend Button
            ModernButton(
              text: 'Add Friend',
              icon: Icons.person_add,
              onPressed: _showAddFriendModal,
              fullWidth: true,
            ),
            
            const SizedBox(height: 32),
            
            // Summary Cards
            if (_isLoading) ...[
              // Loading skeleton for summary cards
              Row(
                children: [
                  Expanded(child: _buildLoadingSummaryCard()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildLoadingSummaryCard()),
                ],
              ),
              const SizedBox(height: 16),
              _buildLoadingSummaryCard(),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showFriendsListPopup(),
                      child: _buildSummaryCard(
                        title: 'Total Friends',
                        value: _totalFriends.toString(),
                        color: const Color(0xFF20B2AA),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'You Owe',
                      value: '\$${_totalYouOwe.toStringAsFixed(2)}',
                      color: const Color(0xFFFF6B6B),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildSummaryCard(
                title: 'You Are Owed',
                value: '\$${_totalOwedToYou.toStringAsFixed(2)}',
                color: const Color(0xFF51CF66),
              ),
            ],
            
            const SizedBox(height: 32),
            
            
            // Pending Friend Requests
            if (!_isLoading && _pendingRequests.isNotEmpty) ...[
              Text(
                'Pending Requests',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              ...(_pendingRequests.map((request) => FriendRequestCard(
                request: request,
                onRequestHandled: _loadData,
              ))),
              const SizedBox(height: 32),
            ] else if (!_isLoading && _pendingRequests.isEmpty) ...[
              Text(
                'No Pending Requests',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                  color: const Color(0xFF666666),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Friends Section
            if (!_isLoading) ...[
              if (_friends.isNotEmpty) ...[
                Text(
                  'Your Friends',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 16),
                ...(_friends.map((friend) => FriendListItem(
                  friend: friend,
                  onTap: () {
                    // TODO: Navigate to friend detail/expense screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Tapped on ${friend.name}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  onRemove: () {
                    // TODO: Implement remove friend functionality
                    _loadData();
                  },
                  onExpenseAdded: () {
                    // Refresh data when expense is added
                    _loadData();
                  },
                ))),
              ] else if (_pendingRequests.isEmpty) ...[
                // Empty State for Friends (only show if no pending requests either)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity( 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 48,
                        color: const Color(0xFF8E8E93),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Friends Yet',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w300,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add friends to start splitting expenses together',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w300,
                          color: const Color(0xFF8E8E93),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              // Loading state
              _buildLoadingList(),
            ],
            
            const SizedBox(height: 100), // Space for bottom navigation
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity( 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 60,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingList() {
    return Column(
      children: List.generate(3, (index) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity( 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 180,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      )),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity( 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              color: const Color(0xFF8E8E93),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

}
