import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../services/friend_service.dart';
import '../services/auth_service.dart';

class EnhancedAddFriendModal extends StatefulWidget {
  final VoidCallback? onFriendAdded;

  const EnhancedAddFriendModal({
    super.key,
    this.onFriendAdded,
  });

  @override
  State<EnhancedAddFriendModal> createState() => _EnhancedAddFriendModalState();
}

class _EnhancedAddFriendModalState extends State<EnhancedAddFriendModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  
  bool _isSearching = false;
  bool _isSending = false;
  bool _isLoadingContacts = false;
  Map<String, dynamic>? _foundUser;
  String? _errorMessage;
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  bool? _contactsGranted; // null = not decided, true = granted, false = denied

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == 1 && _contactsGranted == null) {
        _checkContactsPermission();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkContactsPermission() async {
    print('🔍 Checking contacts permission...');
    try {
      final granted = await FlutterContacts.requestPermission(readonly: true);
      print('📱 Contacts permission result: $granted');
      setState(() {
        _contactsGranted = granted;
      });
      if (granted) {
        _loadContacts();
      }
    } catch (e) {
      print('❌ Error requesting contacts permission: $e');
      setState(() {
        _contactsGranted = false;
        _errorMessage = 'Failed to request contacts permission: $e';
      });
    }
  }

  Future<void> _requestContactsPermission() async {
    print('🔍 Requesting contacts permission...');
    try {
      final granted = await FlutterContacts.requestPermission(readonly: true);
      print('📱 Contacts permission result: $granted');
      setState(() {
        _contactsGranted = granted;
        _errorMessage = null;
      });
      if (granted) {
        _loadContacts();
      }
    } catch (e) {
      print('❌ Error requesting contacts permission: $e');
      setState(() {
        _contactsGranted = false;
        _errorMessage = 'Failed to request contacts permission: $e';
      });
    }
  }

  Future<void> _loadContacts() async {
    print('📱 Loading contacts... (Permission: $_contactsGranted)');
    setState(() {
      _isLoadingContacts = true;
      _errorMessage = null;
    });

    try {
      // Try to load real contacts if permission is granted
      if (_contactsGranted == true) {
        final contacts = await FlutterContacts.getContacts(withProperties: true);
        print('📱 Loaded ${contacts.length} contacts');
        
        if (mounted) {
          final filteredContacts = contacts.where((contact) => 
            (contact.phones.isNotEmpty) || (contact.emails.isNotEmpty)
          ).toList();
          
          print('📱 Filtered to ${filteredContacts.length} contacts with phone/email');
          
          setState(() {
            _contacts = filteredContacts;
            _filteredContacts = filteredContacts;
            _isLoadingContacts = false;
          });
        }
      } else {
        // Load test contacts for debugging
        print('📱 Loading test contacts for debugging');
        final testContacts = [
          Contact(
            id: 'test1',
            displayName: 'John Doe',
            phones: [Phone('+1234567890')],
            emails: [Email('john@example.com')],
          ),
          Contact(
            id: 'test2', 
            displayName: 'Jane Smith',
            phones: [Phone('+0987654321')],
            emails: [Email('jane@example.com')],
          ),
          Contact(
            id: 'test3', 
            displayName: 'Bob Wilson',
            phones: [Phone('+1122334455')],
            emails: [Email('bob@example.com')],
          ),
        ];
        
        if (mounted) {
          setState(() {
            _contacts = testContacts;
            _filteredContacts = testContacts;
            _isLoadingContacts = false;
            _errorMessage = 'Using test contacts (permission not granted)';
          });
        }
      }
    } catch (e) {
      print('❌ Error loading contacts: $e');
      if (mounted) {
        // Add some test contacts as fallback for debugging
        final testContacts = [
          Contact(
            id: 'test1',
            displayName: 'John Doe',
            phones: [Phone('+1234567890')],
            emails: [Email('john@example.com')],
          ),
          Contact(
            id: 'test2', 
            displayName: 'Jane Smith',
            phones: [Phone('+0987654321')],
            emails: [Email('jane@example.com')],
          ),
        ];
        
        setState(() {
          _contacts = testContacts;
          _filteredContacts = testContacts;
          _isLoadingContacts = false;
          _errorMessage = 'Using test contacts. Real contacts failed: $e';
        });
      }
    }
  }

  void _filterContacts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _contacts;
      } else {
        _filteredContacts = _contacts.where((contact) {
          final name = (contact.displayName).toLowerCase();
          final phone = contact.phones.isNotEmpty ? contact.phones.first.number.toLowerCase() : '';
          final email = contact.emails.isNotEmpty ? contact.emails.first.address.toLowerCase() : '';
          return name.contains(query.toLowerCase()) ||
                 phone.contains(query.toLowerCase()) ||
                 email.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> _searchUserByEmail() async {
    final email = _emailController.text.trim();
    
    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter an email address';
        _foundUser = null;
      });
      return;
    }

    final emailError = AuthService.validateEmail(email);
    if (emailError != null) {
      setState(() {
        _errorMessage = emailError;
        _foundUser = null;
      });
      return;
    }

    await _searchUser(email, 'email');
  }

  Future<void> _searchUserByPhone() async {
    final phone = _phoneController.text.trim();
    
    if (phone.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a phone number';
        _foundUser = null;
      });
      return;
    }

    await _searchUser(phone, 'phone');
  }

  Future<void> _searchUser(String identifier, String type) async {
    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _foundUser = null;
    });

    try {
      final result = type == 'email' 
          ? await FriendService.searchUserByEmail(identifier)
          : await FriendService.searchUserByPhone(identifier);
      
      if (mounted) {
        setState(() {
          _isSearching = false;
          if (result['success']) {
            _foundUser = result['user'];
            _errorMessage = null;
          } else {
            _foundUser = null;
            _errorMessage = result['message'];
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _foundUser = null;
          _errorMessage = 'An error occurred while searching. Please try again.';
        });
      }
    }
  }

  Future<void> _sendFriendRequest() async {
    if (_foundUser == null) return;

    setState(() {
      _isSending = true;
    });

    try {
      final identifier = _foundUser!['email'] ?? _foundUser!['phone'];
      final result = await FriendService.sendFriendRequest(identifier);
      
      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result['message']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          
          widget.onFriendAdded?.call();
          Navigator.of(context).pop();
        } else {
          setState(() {
            _isSending = false;
            _errorMessage = result['message'];
          });
          
          if (result['message'].contains('already sent')) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('ℹ️ Friend request already sent to this user'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _errorMessage = 'Failed to send friend request. Please try again.';
        });
      }
    }
  }

  void _selectContact(Contact contact) {
    final String? phone = contact.phones.isNotEmpty ? contact.phones.first.number : null;
    final String? email = contact.emails.isNotEmpty ? contact.emails.first.address : null;
    
    if (phone != null) {
      _phoneController.text = phone;
      _searchUserByPhone();
    } else if (email != null) {
      _emailController.text = email;
      _searchUserByEmail();
    }
  }

  void _showAddNewContactModal() {
    showDialog(
      context: context,
      builder: (context) => _AddNewContactModal(
        onContactAdded: (name, contactInfo) {
          // Search for the user with the provided contact info
          if (contactInfo.contains('@')) {
            _emailController.text = contactInfo;
            _searchUserByEmail();
          } else {
            _phoneController.text = contactInfo;
            _searchUserByPhone();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('🎯 EnhancedAddFriendModal build() called');
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF20B2AA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_add,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add Friend',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Tab Bar
            Container(
              color: const Color(0xFFF8F9FA),
              child: TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF20B2AA),
                labelColor: const Color(0xFF20B2AA),
                unselectedLabelColor: const Color(0xFF8E8E93),
                onTap: (index) {
                  print('🎯 Tab tapped: $index');
                },
                tabs: const [
                  Tab(
                    icon: Icon(Icons.email, size: 20),
                    text: 'Email',
                  ),
                  Tab(
                    icon: Icon(Icons.phone, size: 20),
                    text: 'Phone & Contacts',
                  ),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEmailTab(),
                  _buildPhoneContactsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your friend\'s email address to send them a friend request.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF8E8E93),
            ),
          ),
          
          const SizedBox(height: 20),
          
          Text(
            'Email Address',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _errorMessage != null 
                    ? Colors.red 
                    : const Color(0xFFE5E5E7),
              ),
            ),
            child: TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchUserByEmail(),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                hintText: 'friend@example.com',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF8E8E93),
                ),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF20B2AA),
                          ),
                        ),
                      )
                    : IconButton(
                        onPressed: _searchUserByEmail,
                        icon: const Icon(
                          Icons.search,
                          color: Color(0xFF8E8E93),
                        ),
                      ),
              ),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),
          
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
          
          if (_foundUser != null) ...[
            const SizedBox(height: 20),
            _buildFoundUserCard(),
          ],
          
          const Spacer(),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildPhoneContactsTab() {
    print('📱 Building Phone & Contacts tab');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            onChanged: _filterContacts,
            decoration: InputDecoration(
              hintText: 'Enter name, email, or phone #',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF20B2AA)),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Add someone new button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showAddNewContactModal,
              icon: const Icon(Icons.person_add),
              label: const Text('Add someone new'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF20B2AA)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Content area
          if (_contactsGranted == null || _contactsGranted == false) ...[
            _buildPermissionRequest(),
          ] else ...[
            _buildContactsList(),
          ],
        ],
      ),
    );
  }

  Widget _buildPermissionRequest() {
    return Column(
      children: [
        Icon(
          Icons.contacts,
          size: 48,
          color: const Color(0xFF8E8E93),
        ),
        const SizedBox(height: 16),
        Text(
          'Access Contacts',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We need access to your contacts to help you find friends who are already using PennyWise.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: const Color(0xFF8E8E93),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _requestContactsPermission,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF20B2AA),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text(
              'Allow Access',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              print('🔄 Manual load contacts triggered');
              _loadContacts();
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.orange),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text(
              'Force Load Contacts (Debug)',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.orange,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButtons(),
      ],
    );
  }

  

  Widget _buildContactsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Text(
          'From your contacts',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Contacts list
        if (_isLoadingContacts) ...[
          const Center(
            child: Column(
              children: [
                CircularProgressIndicator(
                  color: Color(0xFF20B2AA),
                ),
                SizedBox(height: 16),
                Text(
                  'Loading your contacts',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_filteredContacts.isEmpty) ...[
          Center(
            child: Text(
              'No contacts found',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ),
        ] else ...[
          // Show first 5 contacts to avoid layout issues
          ..._filteredContacts.take(5).map((contact) => _buildContactItem(contact)),
        ],
      ],
    );
  }

  Widget _buildContactItem(Contact contact) {
    final String? phone = contact.phones.isNotEmpty ? contact.phones.first.number : null;
    final String? email = contact.emails.isNotEmpty ? contact.emails.first.address : null;
    final name = contact.displayName;
    
    return Container(
      height: 72, // Fixed height to prevent sizing issues
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E5E7)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _selectContact(contact),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF20B2AA),
                  child: Text(
                    _getInitials(name),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phone ?? email ?? 'No contact info',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF8E8E93),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.add,
                  color: Color(0xFF20B2AA),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFoundUserCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF20B2AA).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF20B2AA).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF20B2AA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                _getInitials(_foundUser!['name'] ?? _foundUser!['email'] ?? _foundUser!['phone']),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _foundUser!['name'] ?? 'User',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  _foundUser!['email'] ?? _foundUser!['phone'] ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
          
          const Icon(
            Icons.check_circle,
            color: Color(0xFF20B2AA),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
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
            onPressed: _foundUser != null && !_isSending
                ? _sendFriendRequest
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF20B2AA),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              disabledBackgroundColor: const Color(0xFF8E8E93),
            ),
            child: _isSending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Send Request',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  String _getInitials(String name) {
    try {
      final parts = name.trim().split(' ').where((part) => part.isNotEmpty).toList();
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return '${parts[0][0].toUpperCase()}${parts[1][0].toUpperCase()}';
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        return parts[0][0].toUpperCase();
      }
    } catch (e) {
      print('❌ Error getting initials from name "$name": $e');
    }
    return 'U';
  }
}

class _AddNewContactModal extends StatefulWidget {
  final Function(String name, String contactInfo) onContactAdded;

  const _AddNewContactModal({
    required this.onContactAdded,
  });

  @override
  State<_AddNewContactModal> createState() => _AddNewContactModalState();
}

class _AddNewContactModalState extends State<_AddNewContactModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF20B2AA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_add,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add friend',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name field
                  Text(
                    'Name',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF20B2AA)),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Contact field
                  Text(
                    'Phone number or email address',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contactController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E5E7)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF20B2AA)),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Info text
                  Text(
                    'Don\'t worry, nothing sends just yet. You will have another chance to review before sending.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF8E8E93),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Action buttons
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
                          onPressed: () {
                            final name = _nameController.text.trim();
                            final contact = _contactController.text.trim();
                            
                            if (name.isNotEmpty && contact.isNotEmpty) {
                              widget.onContactAdded(name, contact);
                              Navigator.of(context).pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF20B2AA),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Add',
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
