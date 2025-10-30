import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/friendship.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';
import '../services/auth_service.dart';
import '../services/refresh_service.dart';
import '../widgets/modern_dropdown.dart';

class AddExpenseModal extends StatefulWidget {
  final List<FriendInfo> friends;
  final FriendInfo? selectedFriend;
  final VoidCallback? onExpenseAdded;

  const AddExpenseModal({
    super.key,
    required this.friends,
    this.selectedFriend,
    this.onExpenseAdded,
  });

  @override
  State<AddExpenseModal> createState() => _AddExpenseModalState();
}

class _AddExpenseModalState extends State<AddExpenseModal> {
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  ExpenseCategory _selectedCategory = ExpenseCategory.other;
  final Set<String> _selectedParticipants = {};
  String? _paidById; // Who paid for the expense
  bool _isShared = false; // Toggle between Individual and Shared
  String? _selectedGroupId; // Selected group ID
  bool _isCreating = false;
  String? _errorMessage;
  List<Map<String, String>> _userGroups = []; // Dynamic groups list
  String _splitType = 'equally'; // equally, unequally, percentage
  final Map<String, double> _memberShares = {}; // Custom shares for unequal/percentage splits

  @override
  void initState() {
    super.initState();
    
    // Debug: Print available friends
    print('🔍 DEBUG: Available friends: ${widget.friends.length}');
    for (final friend in widget.friends) {
      print('🔍 DEBUG: Friend - ID: ${friend.id}, Name: ${friend.name}, Email: ${friend.email}');
    }
    
    // Pre-select the friend if provided
    if (widget.selectedFriend != null) {
      _selectedParticipants.add(widget.selectedFriend!.id);
      print('🔍 DEBUG: Pre-selected friend: ${widget.selectedFriend!.id}');
    }
    // Default to current user paying
    _paidById = 'current_user';
    // Load user groups
    _loadUserGroups();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadUserGroups() async {
    try {
      // TODO: Replace with actual API call to fetch user's groups
      // For now, simulate empty groups since user has no groups yet
      setState(() {
        _userGroups = []; // Empty list - no groups exist
      });
    } catch (e) {
      print('Error loading groups: $e');
      setState(() {
        _userGroups = []; // Fallback to empty list
      });
    }
  }

  Future<void> _createIndividualExpense() async {
    // Validate inputs
    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a description';
      });
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() {
        _errorMessage = 'Please enter a valid amount';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    try {
      final currentUser = await AuthService.getUserProfile();
      if (!currentUser['success']) {
        throw Exception('Failed to get user profile');
      }

      final currentUserId = currentUser['user']['id'];
      
      final result = await ExpenseService.createExpense(
        description: _descriptionController.text.trim(),
        amount: amount,
        participantIds: [currentUserId], // Only current user
        category: _selectedCategory.toString().split('.').last,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        paidByUserId: currentUserId,
      );

      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result['message']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          
          RefreshService().refreshExpenses();
          RefreshService().refreshActivities();
          RefreshService().refreshHome();
          
          widget.onExpenseAdded?.call();
          Navigator.of(context).pop();
        } else {
          setState(() {
            _isCreating = false;
            _errorMessage = result['message'];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _errorMessage = 'Failed to create expense. Please try again.';
        });
      }
    }
  }

  Future<void> _createExpense() async {
    // Validate inputs
    if (_descriptionController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a description';
      });
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() {
        _errorMessage = 'Please enter a valid amount';
      });
      return;
    }

    if (_isShared && _selectedParticipants.isEmpty) {
      setState(() {
        _errorMessage = 'Please select at least one friend';
      });
      return;
    }

    if (_isShared && _paidById == null) {
      setState(() {
        _errorMessage = 'Please select who paid for this expense';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    try {
      // Debug: Print selected participants
      print('🔍 DEBUG: Selected participants: $_selectedParticipants');
      print('🔍 DEBUG: Selected friends count: ${_selectedParticipants.length}');
      
      // Add current user to participants
      final currentUser = await AuthService.getUserProfile();
      if (!currentUser['success']) {
        throw Exception('Failed to get user profile');
      }

      final participantIds = [..._selectedParticipants];
      final currentUserId = currentUser['user']['id'];
      if (!participantIds.contains(currentUserId)) {
        participantIds.add(currentUserId);
      }
      
      print('🔍 DEBUG: Final participant IDs: $participantIds');
      print('🔍 DEBUG: Current user ID: $currentUserId');

      // Determine who paid based on selection
      String? actualPaidByUserId;
      if (_paidById == 'current_user') {
        actualPaidByUserId = currentUserId;
      } else {
        actualPaidByUserId = _paidById; // This should be the friend's ID
      }
      
      print('🔍 DEBUG: Paid by selection: $_paidById');
      print('🔍 DEBUG: Actual paid by user ID: $actualPaidByUserId');

      final result = await ExpenseService.createExpense(
        description: _descriptionController.text.trim(),
        amount: amount,
        participantIds: participantIds,
        category: _selectedCategory.toString().split('.').last,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        paidByUserId: actualPaidByUserId,
      );

      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result['message']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          
          // Trigger refresh for all relevant screens
          RefreshService().refreshExpenses();
          RefreshService().refreshActivities();
          RefreshService().refreshHome();
          
          widget.onExpenseAdded?.call();
          Navigator.of(context).pop();
        } else {
          setState(() {
            _isCreating = false;
            _errorMessage = result['message'];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _errorMessage = 'Failed to create expense. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(vertical: 80, horizontal: 0), // More vertical space to make modal smaller
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7, // Limit modal to 70% of screen height
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FFFE), // Light teal background
          borderRadius: BorderRadius.circular(16), // Slightly smaller radius to match Figma
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Add New Expense',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF20B2AA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'AI Powered',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add a new expense and split it with your group members',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF8E8E93),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF8E8E93),
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scan Receipt Button
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Implement AI receipt scanning
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('📸 AI Receipt Scanning - Coming Soon!'),
                              backgroundColor: Color(0xFF20B2AA),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                          color: Color(0xFF20B2AA),
                          size: 18,
                        ),
                        label: Text(
                          'Scan Receipt with AI',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF20B2AA),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF20B2AA)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    
                    // Description
                    _buildTextField(
                      label: 'Description',
                      controller: _descriptionController,
                      hint: 'e.g., Dinner at restaurant',
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Amount and Category Row
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Amount
                        Flexible(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Amount',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 32,
                                child: TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                                    hintText: '0.00',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: const Color(0xFF8E8E93),
                                    ),
                                    prefixText: '\$',
                                    prefixStyle: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: const Color(0xFF1A1A1A),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Category
                        Flexible(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Category',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ModernDropdown(
                                value: _selectedCategory.displayName,
                                items: ExpenseCategory.values.map((category) => category.displayName).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    final category = ExpenseCategory.values.firstWhere(
                                      (cat) => cat.displayName == value,
                                    );
                                    setState(() {
                                      _selectedCategory = category;
                                    });
                                  }
                                },
                                hint: 'Select category',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Individual/Shared Toggle
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E5E7)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isShared = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: !_isShared ? const Color(0xFF20B2AA) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Individual',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: !_isShared ? Colors.white : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isShared = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _isShared ? const Color(0xFF20B2AA) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Shared',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _isShared ? Colors.white : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Individual Mode Content
                    if (!_isShared) ...[
                      // Notes (optional)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes (optional)',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE5E5E7)),
                            ),
                            child: TextField(
                              controller: _notesController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Add notes...',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF8E8E93),
                                ),
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Individual Mode Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFE5E5E7)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF8E8E93),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: !_isCreating ? _createIndividualExpense : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF20B2AA),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: _isCreating
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Add Expense',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    // Shared Mode Content
                    if (_isShared) ...[
                      ModernDropdown(
                      value: _selectedGroupId,
                      items: _userGroups.isEmpty
                          ? ['No groups available']
                          : _userGroups.map((group) => group['name'] ?? 'Unknown Group').toList(),
                      onChanged: (value) {
                        setState(() {
                          if (value != 'No groups available') {
                            final group = _userGroups.firstWhere(
                              (g) => g['name'] == value,
                              orElse: () => {},
                            );
                            _selectedGroupId = group['id'];
                            if (_selectedGroupId != null && _userGroups.isNotEmpty) {
                              _selectedParticipants.clear();
                              final groupMembers = _getGroupMembers(_selectedGroupId!);
                              for (final member in groupMembers) {
                                _selectedParticipants.add(member['id']!);
                              }
                            }
                          }
                        });
                      },
                      hint: 'Select group',
                      label: 'Select Group',
                      prefixIcon: Icons.group,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Friend Selection
                    Text(
                      'Select Friends',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (widget.friends.isEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E5E7)),
                        ),
                        child: Text(
                          'No friends available. Add friends first to split expenses.',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: const Color(0xFF8E8E93),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else ...[
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5E5E7)),
                          ),
                          child: Column(
                            children: widget.friends.map((friend) {
                              final isSelected = _selectedParticipants.contains(friend.id);
                              return CheckboxListTile(
                                value: isSelected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedParticipants.add(friend.id);
                                      print('🔍 DEBUG: Added friend ${friend.name} (${friend.id}) to participants');
                                    } else {
                                      _selectedParticipants.remove(friend.id);
                                      print('🔍 DEBUG: Removed friend ${friend.name} (${friend.id}) from participants');
                                    }
                                    print('🔍 DEBUG: Current selected participants: $_selectedParticipants');
                                  });
                                },
                                title: Text(
                                  friend.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                                subtitle: Text(
                                  friend.email,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFF8E8E93),
                                  ),
                                ),
                                activeColor: const Color(0xFF20B2AA),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    
                    const SizedBox(height: 16),
                    

                    ModernDropdown(
                      value: _getPaidByDisplayName(),
                      items: _buildPaidByDisplayNames(),
                      onChanged: (value) {
                        setState(() {
                          _paidById = _getPaidByIdFromDisplayName(value);
                        });
                      },
                      hint: 'Select person',
                      label: 'Paid By',
                      prefixIcon: Icons.person,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    ModernDropdown(
                      value: _getSplitTypeDisplayName(),
                      items: const ['Split Equally', 'Split Unequally', 'Split by Percentage'],
                      onChanged: (value) {
                        final splitType = _getSplitTypeFromDisplayName(value!);
                        setState(() {
                          _splitType = splitType;
                        });
                      },
                      label: 'Split Type',
                      prefixIcon: Icons.pie_chart,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Custom Share Inputs for Unequal/Percentage splits
                    if (_splitType != 'equally' && _selectedParticipants.isNotEmpty) ...[
                      Text(
                        'Custom Amounts',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Current user share input
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E5E7)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'You',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: TextFormField(
                                initialValue: _memberShares['current_user']?.toStringAsFixed(2) ?? '0.00',
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  prefixText: _splitType == 'percentage' ? '' : '\$ ',
                                  suffixText: _splitType == 'percentage' ? '%' : '',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                ),
                                onChanged: (value) {
                                  final share = double.tryParse(value) ?? 0.0;
                                  setState(() {
                                    if (_splitType == 'percentage') {
                                      final amount = double.tryParse(_amountController.text) ?? 0.0;
                                      _memberShares['current_user'] = (amount * share) / 100;
                                    } else {
                                      _memberShares['current_user'] = share;
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Friend share inputs
                      ...widget.friends.where((friend) => _selectedParticipants.contains(friend.id)).map((friend) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E5E7)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  friend.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 80,
                                child: TextFormField(
                                  initialValue: _memberShares[friend.id]?.toStringAsFixed(2) ?? '0.00',
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    prefixText: _splitType == 'percentage' ? '' : '\$ ',
                                    suffixText: _splitType == 'percentage' ? '%' : '',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    final share = double.tryParse(value) ?? 0.0;
                                    setState(() {
                                      if (_splitType == 'percentage') {
                                        final amount = double.tryParse(_amountController.text) ?? 0.0;
                                        _memberShares[friend.id] = (amount * share) / 100;
                                      } else {
                                        _memberShares[friend.id] = share;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      
                      const SizedBox(height: 16),
                    ],
                    
                    // Split With Section
                    Text(
                      'Split With',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E5E7)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Always include current user
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: const Color(0xFF20B2AA),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'You',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                              Text(
                                '\$${_getShareAmount().toStringAsFixed(2)}',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF20B2AA),
                                ),
                              ),
                            ],
                          ),
                          
                          // Show participants based on selection
                          if (_isShared && _selectedGroupId != null) ...[
                            const SizedBox(height: 8),
                            const Divider(color: Color(0xFFE5E5E7)),
                            const SizedBox(height: 8),
                            ..._getGroupMembers(_selectedGroupId!).map((member) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: const Color(0xFF20B2AA),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        member['name'] ?? '',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: const Color(0xFF1A1A1A),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$${_getCustomShareAmount(member['id'] ?? '').toStringAsFixed(2)}',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF20B2AA),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ] else if (_isShared && _selectedParticipants.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Divider(color: Color(0xFFE5E5E7)),
                            const SizedBox(height: 8),
                            ...widget.friends.where((friend) => _selectedParticipants.contains(friend.id)).map((friend) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: const Color(0xFF20B2AA),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        friend.name,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: const Color(0xFF1A1A1A),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$${_getCustomShareAmount(friend.id).toStringAsFixed(2)}',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF20B2AA),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE5E5E7)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: const Color(0xFF20B2AA),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _getSplitInfoText(),
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: const Color(0xFF8E8E93),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Notes (optional)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes (optional)',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: TextField(
                            controller: _notesController,
                            maxLines: 3,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(8),
                              hintText: 'Add notes...',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF8E8E93),
                              ),
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    // Error Message
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.red,
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 24),
                    
                    // Shared Mode Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFE5E5E7)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF8E8E93),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: !_isCreating ? _createExpense : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF20B2AA),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: _isCreating
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Add Expense',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                    
                    // Error Message
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.red,
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 24),
                    

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _buildPaidByDisplayNames() {
    final options = <String>['You'];
    
    if (_isShared && _selectedGroupId != null) {
      final groupMembers = _getGroupMembers(_selectedGroupId!);
      for (final member in groupMembers) {
        options.add(member['name'] ?? '');
      }
    } else {
      for (final friend in widget.friends) {
        options.add(friend.name);
      }
    }
    
    return options;
  }

  String? _getPaidByDisplayName() {
    if (_paidById == 'current_user') return 'You';
    
    if (_isShared && _selectedGroupId != null) {
      final groupMembers = _getGroupMembers(_selectedGroupId!);
      final member = groupMembers.firstWhere(
        (m) => m['id'] == _paidById,
        orElse: () => {},
      );
      return member['name'];
    } else {
      final friend = widget.friends.firstWhere(
        (f) => f.id == _paidById,
        orElse: () => FriendInfo(id: '', name: '', email: '', balance: 0.0, friendshipId: ''),
      );
      return friend.name.isNotEmpty ? friend.name : null;
    }
  }

  String? _getPaidByIdFromDisplayName(String? displayName) {
    if (displayName == 'You') return 'current_user';
    
    if (_isShared && _selectedGroupId != null) {
      final groupMembers = _getGroupMembers(_selectedGroupId!);
      final member = groupMembers.firstWhere(
        (m) => m['name'] == displayName,
        orElse: () => {},
      );
      return member['id'];
    } else {
      final friend = widget.friends.firstWhere(
        (f) => f.name == displayName,
        orElse: () => FriendInfo(id: '', name: '', email: '', balance: 0.0, friendshipId: ''),
      );
      return friend.id.isNotEmpty ? friend.id : null;
    }
  }

  List<Map<String, String>> _getGroupMembers(String groupId) {
    // Mock group members - in real app, fetch from database
    switch (groupId) {
      case 'europe_trip':
        return [
          {'id': 'alex_id', 'name': 'Alex'},
          {'id': 'sarah_id', 'name': 'Sarah'},
          {'id': 'mike_id', 'name': 'Mike'},
        ];
      case 'apartment_roommates':
        return [
          {'id': 'john_id', 'name': 'John'},
          {'id': 'emma_id', 'name': 'Emma'},
        ];
      case 'office_lunch':
        return [
          {'id': 'david_id', 'name': 'David'},
          {'id': 'lisa_id', 'name': 'Lisa'},
          {'id': 'tom_id', 'name': 'Tom'},
        ];
      default:
        return [];
    }
  }

  int _getTotalParticipants() {
    if (!_isShared) {
      return 1; // Only current user for individual expenses
    }
    if (_selectedGroupId != null) {
      return _getGroupMembers(_selectedGroupId!).length + 1; // +1 for current user
    } else {
      return _selectedParticipants.length + 1; // +1 for current user
    }
  }

  double _getShareAmount() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final totalPeople = _getTotalParticipants();
    return totalPeople > 0 ? amount / totalPeople : 0.0;
  }

  String _getSplitTypeDisplayName() {
    switch (_splitType) {
      case 'equally':
        return 'Split Equally';
      case 'unequally':
        return 'Split Unequally';
      case 'percentage':
        return 'Split by Percentage';
      default:
        return 'Split Equally';
    }
  }

  String _getSplitTypeFromDisplayName(String displayName) {
    switch (displayName) {
      case 'Split Equally':
        return 'equally';
      case 'Split Unequally':
        return 'unequally';
      case 'Split by Percentage':
        return 'percentage';
      default:
        return 'equally';
    }
  }

  double _getCustomShareAmount(String userId) {
    if (_splitType == 'equally') {
      return _getShareAmount();
    } else {
      return _memberShares[userId] ?? 0.0;
    }
  }

  String _getSplitInfoText() {
    switch (_splitType) {
      case 'equally':
        return 'Split equally among ${_getTotalParticipants()} people';
      case 'unequally':
        return 'Split unequally - enter custom amounts';
      case 'percentage':
        return 'Split by percentage - enter percentages';
      default:
        return 'Split equally among ${_getTotalParticipants()} people';
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    String? prefix,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: maxLines > 1 ? 80.0 : 32.0,
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 0, 
                vertical: maxLines > 1 ? 8.0 : 4.0,
              ),
              hintText: hint,
              hintMaxLines: maxLines > 1 ? maxLines : 1,
              hintStyle: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF8E8E93),
              ),
              isDense: true,
              prefixText: prefix,
              prefixStyle: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF1A1A1A),
                fontWeight: FontWeight.w500,
              ),
            ),
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
      ],
    );
  }
}
