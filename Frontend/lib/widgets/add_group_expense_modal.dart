import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/group.dart';
import '../services/expense_service.dart';
import '../widgets/modern_dropdown.dart';

class AddGroupExpenseModal extends StatefulWidget {
  final Group group;
  final VoidCallback? onExpenseAdded;

  const AddGroupExpenseModal({
    super.key,
    required this.group,
    this.onExpenseAdded,
  });

  @override
  State<AddGroupExpenseModal> createState() => _AddGroupExpenseModalState();
}

class _AddGroupExpenseModalState extends State<AddGroupExpenseModal> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  
  String _selectedCategory = 'Food & Dining';
  String _selectedPaidBy = '';
  String _splitType = 'equally'; // equally, unequally, percentage
  final Map<String, double> _memberShares = {};
  bool _isCreating = false;
  String? _errorMessage;

  final List<String> _categories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Entertainment',
    'Bills & Utilities',
    'Travel',
    'Healthcare',
    'Education',
    'Groceries',
    'Other',
  ];

  final List<String> _splitTypes = [
    'equally',
    'unequally',
    'percentage',
  ];

  @override
  void initState() {
    super.initState();
    // Set default paid by to current user (first member for now)
    if (widget.group.members.isNotEmpty) {
      _selectedPaidBy = widget.group.members.first.userId;
    }
    _initializeMemberShares();
  }

  void _initializeMemberShares() {
    for (final member in widget.group.members) {
      _memberShares[member.userId] = 0.0;
    }
  }

  void _calculateEqualShares() {
    if (_amountController.text.isEmpty) return;
    
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final sharePerMember = amount / widget.group.members.length;
    
    setState(() {
      for (final member in widget.group.members) {
        _memberShares[member.userId] = sharePerMember;
      }
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String? _getPaidByDisplayName() {
    final member = widget.group.members.firstWhere(
      (m) => m.userId == _selectedPaidBy,
      orElse: () => widget.group.members.first,
    );
    return member.userName;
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

  Future<void> _createExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate shares
    final totalAmount = double.tryParse(_amountController.text) ?? 0.0;
    final totalShares = _memberShares.values.fold(0.0, (sum, share) => sum + share);
    
    if ((totalShares - totalAmount).abs() > 0.01) {
      setState(() {
        _errorMessage = 'Total shares must equal the expense amount';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    try {
      print('🔍 DEBUG: Creating group expense');
      print('🔍 DEBUG: Group: ${widget.group.name}');
      print('🔍 DEBUG: Amount: ${_amountController.text}');
      print('🔍 DEBUG: Paid by: $_selectedPaidBy');
      print('🔍 DEBUG: Shares: $_memberShares');

      // Prepare participants list
      final participants = <Map<String, dynamic>>[];
      for (final member in widget.group.members) {
        final share = _memberShares[member.userId] ?? 0.0;
        if (share > 0) {
          participants.add({
            'user_id': member.userId,
            'user_email': member.userEmail,
            'user_name': member.userName,
            'share_amount': share,
            'is_paid': member.userId == _selectedPaidBy,
          });
        }
      }

      final result = await ExpenseService.createExpense(
        description: _descriptionController.text.trim(),
        amount: totalAmount,
        participantIds: [], // Not used for group expenses
        category: _selectedCategory,
        paidByUserId: _selectedPaidBy,
        customParticipants: participants,
        groupId: widget.group.id,
        groupName: widget.group.name,
      );

      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result['message']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          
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
          _errorMessage = 'Failed to create expense: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF20B2AA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Group Expense',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.group.name,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Error Message
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.red,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Description Field
                      Text(
                        'Description',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          hintText: 'What was this expense for?',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFF20B2AA)),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a description';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Amount Field
                      Text(
                        'Amount',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '0.00',
                          prefixText: '\$ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFF20B2AA)),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an amount';
                          }
                          final amount = double.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return 'Please enter a valid amount';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if (_splitType == 'equally') {
                            _calculateEqualShares();
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      ModernDropdown(
                        value: _selectedCategory,
                        items: _categories,
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                        label: 'Category',
                        prefixIcon: Icons.category,
                      ),

                      const SizedBox(height: 20),

                      ModernDropdown(
                        value: _getPaidByDisplayName(),
                        items: widget.group.members.map((member) => member.userName).toList(),
                        onChanged: (value) {
                          final member = widget.group.members.firstWhere(
                            (m) => m.userName == value,
                          );
                          setState(() {
                            _selectedPaidBy = member.userId;
                          });
                        },
                        label: 'Paid By',
                        prefixIcon: Icons.person,
                      ),

                      const SizedBox(height: 20),

                      ModernDropdown(
                        value: _getSplitTypeDisplayName(),
                        items: const ['Split Equally', 'Split Unequally', 'Split by Percentage'],
                        onChanged: (value) {
                          final splitType = _getSplitTypeFromDisplayName(value!);
                          setState(() {
                            _splitType = splitType;
                            if (_splitType == 'equally') {
                              _calculateEqualShares();
                            }
                          });
                        },
                        label: 'Split Type',
                        prefixIcon: Icons.pie_chart,
                      ),

                      const SizedBox(height: 20),

                      // Member Shares
                      Text(
                        'Split Details',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      ...widget.group.members.map((member) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE5E5E7)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              // Member Avatar
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF20B2AA).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    member.userName.isNotEmpty 
                                        ? member.userName[0].toUpperCase()
                                        : '?',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF20B2AA),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Member Name
                              Expanded(
                                child: Text(
                                  member.userName,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                              
                              // Share Input
                              SizedBox(
                                width: 80,
                                child: TextFormField(
                                  initialValue: _memberShares[member.userId]?.toStringAsFixed(2) ?? '0.00',
                                  keyboardType: TextInputType.number,
                                  enabled: _splitType != 'equally',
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
                                        _memberShares[member.userId] = (amount * share) / 100;
                                      } else {
                                        _memberShares[member.userId] = share;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 24),

                      // Create Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isCreating ? null : _createExpense,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF20B2AA),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isCreating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  'Create Expense',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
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
    );
  }
}
