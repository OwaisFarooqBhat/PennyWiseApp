import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/text_styles.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_chip.dart';
import '../widgets/modern_empty_state.dart';
import '../widgets/modern_loading.dart';
import '../config/app_theme.dart';
import '../services/expense_service.dart';
import '../services/friend_service.dart';
import '../services/refresh_service.dart';
import '../models/expense.dart';
import '../models/friendship.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> with AutomaticKeepAliveClientMixin {
  String selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();
  List<Expense> _expenses = [];
  bool _isLoading = true;
  double _totalAmount = 0.0;
  Timer? _refreshTimer;
  StreamSubscription<String>? _refreshSubscription;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
    // Set up periodic refresh every 5 minutes instead of 30 seconds
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _loadExpenses();
    });
    
    // Listen for refresh events
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (event == 'expenses' || event == 'all') {
        _loadExpenses();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _refreshTimer?.cancel();
    _refreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    print('🔄 Loading expenses...');
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ExpenseService.getUserExpenses();
      print('📊 Expense service result: $result');
      
      if (result['success'] && mounted) {
        final expensesData = result['expenses'] ?? [];
        print('✅ Loaded ${expensesData.length} expenses successfully');
        print('📋 Raw expenses data: $expensesData');
        
        // Parse raw data into Expense objects
        final List<Expense> expenses = [];
        for (var data in expensesData) {
          try {
            final expense = Expense.fromJson(data as Map<String, dynamic>);
            expenses.add(expense);
          } catch (parseError) {
            print('❌ Error parsing expense: $parseError');
            print('📋 Problematic data: $data');
          }
        }
        
        setState(() {
          _expenses = expenses;
          _totalAmount = (result['totalAmount'] as num?)?.toDouble() ?? 0.0;
          _isLoading = false;
        });
        
        print('✅ Successfully parsed ${expenses.length} expenses');
      } else if (mounted) {
        print('❌ Failed to load expenses: ${result['message']}');
        setState(() {
          _isLoading = false;
        });
        
        // Check if it's an authentication error
        if (result['message']?.toString().contains('Authentication') == true ||
            result['message']?.toString().contains('token') == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Please log in to view expenses'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${result['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Exception loading expenses: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        String errorMessage = 'Error loading expenses';
        if (e.toString().contains('Server is not available')) {
          errorMessage = 'Backend server is not running. Please start the server.';
        } else if (e.toString().contains('Connection refused')) {
          errorMessage = 'Cannot connect to server. Check if backend is running on port 5000.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $errorMessage'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  List<Expense> get _filteredExpenses {
    List<Expense> filtered = _expenses;
    
    // Filter by status/type
    if (selectedFilter != 'All') {
      switch (selectedFilter) {
        case 'Unsettled':
          // Show expenses where not all participants have paid
          filtered = filtered.where((expense) => 
            expense.participants.any((p) => !p.isPaid)
          ).toList();
          break;
        case 'Settled':
          // Show expenses where all participants have paid
          filtered = filtered.where((expense) => 
            expense.participants.every((p) => p.isPaid)
          ).toList();
          break;
        case 'Recurring':
          // For now, show empty list (recurring functionality not implemented yet)
          filtered = [];
          break;
      }
    }
    
    // Filter by search query
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((expense) => 
        expense.description.toLowerCase().contains(query) ||
        expense.creatorName.toLowerCase().contains(query)
      ).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'Expenses'),
      body: RefreshIndicator(
        onRefresh: _loadExpenses,
        color: const Color(0xFF20B2AA),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Refresh Button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () {
                    print('🔄 Manual refresh triggered');
                    _loadExpenses();
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            
            // Add Expense Button
            ModernButton(
              text: 'Add Expense',
              icon: Icons.add,
              fullWidth: true,
              onPressed: () async {
                // Load real friends first
                final friendsResult = await FriendService.getFriends();
                if (friendsResult['success']) {
                  final friendsData = friendsResult['friends'] ?? [];
                  // Parse raw data into FriendInfo objects
                  final List<FriendInfo> friends = (friendsData as List)
                      .map((data) => FriendInfo.fromJson(data as Map<String, dynamic>))
                      .toList();
                  if (mounted) {
                    showDialog(
                      context: context,
                        builder: (context) => AddExpenseModal(
                          friends: friends,
                          onExpenseAdded: _loadExpenses,
                        ),
                      );
                    }
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to load friends: ${friendsResult['message']}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            
            const SizedBox(height: 24),
            
            // Search Bar - Clean design to match Figma
            SizedBox(
              height: 40,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search expenses...',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF8E8E93),
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF8E8E93),
                    size: 18,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E5E7),
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E5E7),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFF20B2AA),
                      width: 1,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF1A1A1A),
                ),
                onChanged: (value) {
                  setState(() {}); // Trigger rebuild for search filtering
                },
              ),
            ),
            
            const SizedBox(height: 16), // Reduced spacing
            
            // Filter Tabs - Positioned below search bar like in Figma
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterTab('All'),
                  const SizedBox(width: 12),
                  _buildFilterTab('Unsettled'),
                  const SizedBox(width: 12),
                  _buildFilterTab('Settled'),
                  const SizedBox(width: 12),
                  _buildFilterTab('Recurring'),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Horizontal Scrollable Table
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 1000,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 200,
                              child: Text(
                                'Description',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Text(
                                'Category',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Text(
                                'Group',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Text(
                                'Paid By',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text(
                                'Date',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 160,
                              child: Text(
                                'Amount',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Text(
                                'Status',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Table Content
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              if (_isLoading)
                                const SizedBox(
                                  height: 200,
                                  child: ModernLoading(message: 'Loading expenses...'),
                                )
                              else if (_filteredExpenses.isEmpty)
                                SizedBox(
                                  height: 300,
                                  child: ModernEmptyState(
                                    icon: Icons.receipt_long_outlined,
                                    title: 'No Expenses Yet',
                                    description: 'Add your first expense to start tracking',
                                  ),
                                )
                              else
                                ..._filteredExpenses.map((expense) => _buildExpenseCard(expense)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String title) {
    final isSelected = selectedFilter == title;
    return ModernChip(
      label: title,
      selected: isSelected,
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    // Determine status based on participants' payment status
    final isSettled = expense.participants.every((p) => p.isPaid);
    final statusText = isSettled ? 'settled' : 'unsettled';
    final statusColor = isSettled ? const Color(0xFF51CF66) : const Color(0xFFFF8C42);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE5E5E7),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Description Column
          SizedBox(
            width: 200,
            child: Row(
              children: [
                // Category Icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF20B2AA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    _getCategoryIcon(expense.category.name),
                    color: const Color(0xFF20B2AA),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    expense.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF1A1A1A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          
          // Category Column - With colored dot like Figma
          SizedBox(
            width: 120,
            child: Row(
              children: [
                // Colored dot
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(expense.category.name),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                // Category text
                Flexible(
                  child: Text(
                    expense.category.displayName,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF1A1A1A),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          
          // Group Column - Wrap text vertically
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Apartment',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  'Roommates',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          
          // Paid By Column - Wrap long names vertically
          SizedBox(
            width: 120,
            child: _buildPaidByText(expense.creatorName),
          ),
          
          // Date Column
          SizedBox(
            width: 80,
            child: Text(
              _formatDateShort(expense.createdAt),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ),
          
          // Amount Column - More space
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${expense.amount.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  '\$${(expense.amount / expense.participants.length).toStringAsFixed(2)} per person',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
          
          // Status Column - More space
          SizedBox(
            width: 100,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'entertainment':
        return Icons.movie;
      case 'shopping':
        return Icons.shopping_bag;
      case 'utilities':
        return Icons.electrical_services;
      default:
        return Icons.receipt;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatDateShort(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFF51CF66); // Green
      case 'transport':
        return const Color(0xFF339AF0); // Blue
      case 'entertainment':
        return const Color(0xFFFF8C42); // Orange
      case 'shopping':
        return const Color(0xFFE599F7); // Purple
      case 'utilities':
        return const Color(0xFFFFD43B); // Yellow
      default:
        return const Color(0xFF8E8E93); // Gray
    }
  }

  String _getCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return 'Food';
      case 'transport':
        return 'Transport';
      case 'entertainment':
        return 'Entertainment';
      case 'shopping':
        return 'Shopping';
      case 'utilities':
        return 'Utilities';
      default:
        return 'Other';
    }
  }

  Widget _buildPaidByText(String name) {
    // Split long names and display vertically if needed
    final words = name.split(' ');
    
    if (words.length > 1 && name.length > 12) {
      // If name is long, display vertically
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: words.map((word) => Text(
          word,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF1A1A1A),
          ),
          overflow: TextOverflow.ellipsis,
        )).toList(),
      );
    } else {
      // If name is short, display normally
      return Text(
        name,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF1A1A1A),
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
  }

}
