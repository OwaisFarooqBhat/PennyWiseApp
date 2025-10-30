import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/photo_picker_service.dart';
import '../widgets/modern_app_bar.dart';
import 'dart:io';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_chip.dart';
import '../widgets/modern_input.dart';
import '../widgets/settings_dropdown.dart';
import '../config/app_theme.dart';
import '../config/text_styles.dart';

import 'auth_wrapper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String selectedTab = 'Profile';
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String selectedCurrency = 'USD (\$)';
  
  // User data
  Map<String, dynamic>? userData;
  bool isLoadingUserData = true;
  bool isEditMode = false;
  bool isSavingProfile = false;
  File? _profileImage;
  
  // Notification settings
  bool emailNotifications = true;
  bool pushNotifications = true;
  bool weeklySummary = false;
  bool paymentReminders = true;
  bool newExpenseAlerts = true;
  
  // Security settings
  bool enable2FA = false;
  
  // Edit mode states for different sections
  bool isEditingProfile = false;
  bool isEditingAppearance = false;
  bool isEditingNotifications = false;
  bool isEditingSecurity = false;
  
  // Field-specific highlighting states
  String? activeField;
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _currentPasswordFocus = FocusNode();
  final FocusNode _newPasswordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  final List<String> currencies = [
    'USD (\$)',
    'EUR (€)',
    'GBP (£)',
    'JPY (¥)',
    'CAD (\$)',
    'AUD (\$)',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _setupFocusListeners();
  }
  
  void _resetEditModes() {
    isEditingProfile = false;
    isEditingAppearance = false;
    isEditingNotifications = false;
    isEditingSecurity = false;
    isEditMode = false;
  }
  
  void _setupFocusListeners() {
    _firstNameFocus.addListener(() {
      setState(() {
        activeField = _firstNameFocus.hasFocus ? 'firstName' : null;
      });
    });
    _lastNameFocus.addListener(() {
      setState(() {
        activeField = _lastNameFocus.hasFocus ? 'lastName' : null;
      });
    });
    _phoneFocus.addListener(() {
      setState(() {
        activeField = _phoneFocus.hasFocus ? 'phone' : null;
      });
    });
    _currentPasswordFocus.addListener(() {
      setState(() {
        activeField = _currentPasswordFocus.hasFocus ? 'currentPassword' : null;
      });
    });
    _newPasswordFocus.addListener(() {
      setState(() {
        activeField = _newPasswordFocus.hasFocus ? 'newPassword' : null;
      });
    });
    _confirmPasswordFocus.addListener(() {
      setState(() {
        activeField = _confirmPasswordFocus.hasFocus ? 'confirmPassword' : null;
      });
    });
  }

  Future<void> _loadUserData() async {
    try {
      final result = await AuthService.getUserProfile();
      if (result['success'] && mounted) {
        setState(() {
          userData = result['user'];
          _firstNameController.text = userData?['firstName'] ?? '';
          _lastNameController.text = userData?['lastName'] ?? '';
          _emailController.text = userData?['email'] ?? '';
          _phoneController.text = userData?['phone'] ?? '';
          isLoadingUserData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoadingUserData = false;
        });
      }
    }
  }

  String _getInitials() {
    if (userData != null) {
      final firstName = userData!['firstName']?.toString() ?? '';
      final lastName = userData!['lastName']?.toString() ?? '';
      if (firstName.isNotEmpty && lastName.isNotEmpty) {
        return '${firstName[0].toUpperCase()}${lastName[0].toUpperCase()}';
      } else if (firstName.isNotEmpty) {
        return firstName[0].toUpperCase();
      }
    }
    return 'U';
  }

  Future<void> _saveUserData() async {
    // Validate input
    final firstNameError = AuthService.validateName(_firstNameController.text);
    final lastNameError = AuthService.validateName(_lastNameController.text);
    final phoneError = AuthService.validatePhone(_phoneController.text);
    
    if (firstNameError != null) {
      _showErrorMessage(firstNameError);
      return;
    }
    
    if (lastNameError != null) {
      _showErrorMessage(lastNameError);
      return;
    }
    
    if (phoneError != null) {
      _showErrorMessage(phoneError);
      return;
    }

    setState(() {
      isSavingProfile = true;
    });

    try {
      final result = await AuthService.updateProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      );

      if (mounted) {
        if (result['success']) {
          // Update local user data
          setState(() {
            userData = result['user'];
            isEditMode = false;
            isSavingProfile = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result['message']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          setState(() {
            isSavingProfile = false;
          });
          
          _showErrorMessage(result['message']);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSavingProfile = false;
        });
        _showErrorMessage('An unexpected error occurred. Please try again.');
      }
    }
  }
  
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $message'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  void _toggleEditMode() {
    setState(() {
      isEditMode = !isEditMode;
      
      if (!isEditMode) {
        // If canceling edit, reload original data
        _firstNameController.text = userData?['firstName'] ?? '';
        _lastNameController.text = userData?['lastName'] ?? '';
        _phoneController.text = userData?['phone'] ?? '';
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    _currentPasswordFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            
            // Tab Navigation
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ModernChip(
                  label: 'Profile',
                  selected: selectedTab == 'Profile',
                  onTap: () => setState(() {
                    selectedTab = 'Profile';
                    _resetEditModes();
                  }),
                ),
                ModernChip(
                  label: 'Appearance',
                  selected: selectedTab == 'Appearance',
                  onTap: () => setState(() {
                    selectedTab = 'Appearance';
                    _resetEditModes();
                  }),
                ),
                ModernChip(
                  label: 'Notifications',
                  selected: selectedTab == 'Notifications',
                  onTap: () => setState(() {
                    selectedTab = 'Notifications';
                    _resetEditModes();
                  }),
                ),
                ModernChip(
                  label: 'Security',
                  selected: selectedTab == 'Security',
                  onTap: () => setState(() {
                    selectedTab = 'Security';
                    _resetEditModes();
                  }),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Profile Content
            if (selectedTab == 'Profile') _buildProfileContent(),
            if (selectedTab == 'Appearance') _buildAppearanceContent(),
            if (selectedTab == 'Notifications') _buildNotificationsContent(),
            if (selectedTab == 'Security') _buildSecurityContent(),
            
            const SizedBox(height: 100), // Space for bottom navigation
          ],
        ),
      ),
    );
  }



  Widget _buildProfileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        
        // Edit/View Mode Toggle
        if (!isLoadingUserData)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isEditingProfile ? Border.all(
                color: const Color(0xFF20B2AA),
                width: 3.0,
              ) : Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isEditingProfile 
                      ? const Color(0xFF20B2AA).withOpacity(0.25)
                      : Colors.black.withOpacity(0.04),
                  blurRadius: isEditingProfile ? 16 : 8,
                  offset: Offset(0, isEditingProfile ? 6 : 2),
                ),
                if (isEditingProfile)
                  BoxShadow(
                    color: const Color(0xFF20B2AA).withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditMode ? 'Edit Profile' : 'Profile Information',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    if (isEditingProfile)
                      Text(
                        'Edit mode active',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF20B2AA),
                        ),
                      ),
                  ],
                ),
                if (!isSavingProfile)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        isEditMode = !isEditMode;
                        isEditingProfile = isEditMode;
                        
                        if (!isEditMode) {
                          _firstNameController.text = userData?['firstName'] ?? '';
                          _lastNameController.text = userData?['lastName'] ?? '';
                          _phoneController.text = userData?['phone'] ?? '';
                        }
                      });
                    },
                    icon: Icon(
                      isEditMode ? Icons.close : Icons.edit_outlined,
                      size: 16,
                      color: const Color(0xFF6B7280),
                    ),
                    label: Text(
                      isEditMode ? 'Cancel' : 'Edit',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
              ],
            ),
          ),

        // Loading or Form Fields
        if (isLoadingUserData)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(color: Color(0xFF20B2AA)),
            ),
          )
        else ...[
          ModernInput(
            label: 'First Name',
            controller: _firstNameController,
            enabled: isEditMode,
          ),
          const SizedBox(height: 20),
          ModernInput(
            label: 'Last Name',
            controller: _lastNameController,
            enabled: isEditMode,
          ),
          const SizedBox(height: 20),
          ModernInput(
            label: 'Email Address',
            controller: _emailController,
            enabled: false,
            suffixIcon: Icon(Icons.verified),
          ),
          const SizedBox(height: 20),
          ModernInput(
            label: 'Phone Number',
            controller: _phoneController,
            enabled: isEditMode,
          ),
          const SizedBox(height: 16),
        ],
        
        // Currency Dropdown - Modern Design
        CurrencyDropdown(
          label: 'Default Currency',
          value: selectedCurrency,
          items: currencies,
          onChanged: (value) {
            setState(() {
              selectedCurrency = value!;
            });
          },
          icon: Icons.attach_money_rounded,
        ),
        
        const SizedBox(height: 32),
        
        // Save Changes Button (only show in edit mode)
        if (!isLoadingUserData && isEditMode)
          ModernButton(
            text: isSavingProfile ? 'Saving...' : 'Save Changes',
            onPressed: isSavingProfile ? null : _saveUserData,
            fullWidth: true,
            isLoading: isSavingProfile,
          ),
        
        const SizedBox(height: 32),
        
        // Delete Account Section
        ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account Management',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Permanently delete your account and all associated data. This action cannot be undone.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ModernButton(
                text: 'Delete Account',
                icon: Icons.delete_forever_outlined,
                onPressed: _showDeleteAccountDialog,
                style: ModernButtonStyle.danger,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppearanceContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Edit Mode Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isEditingAppearance ? Border.all(
              color: const Color(0xFF20B2AA),
              width: 3.0,
            ) : Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isEditingAppearance 
                    ? const Color(0xFF20B2AA).withOpacity( 0.25)
                    : Colors.black.withOpacity( 0.04),
                blurRadius: isEditingAppearance ? 16 : 8,
                offset: Offset(0, isEditingAppearance ? 6 : 2),
              ),
              if (isEditingAppearance)
                BoxShadow(
                  color: const Color(0xFF20B2AA).withOpacity( 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance Settings',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  if (isEditingAppearance)
                    Text(
                      'Edit mode active',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF20B2AA),
                      ),
                    ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    isEditingAppearance = !isEditingAppearance;
                  });
                },
                icon: Icon(
                  isEditingAppearance ? Icons.close : Icons.edit_outlined,
                  size: 16,
                  color: const Color(0xFF6B7280),
                ),
                label: Text(
                  isEditingAppearance ? 'Cancel' : 'Edit',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Theme Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF20B2AA).withOpacity( 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.palette_outlined,
                  color: Color(0xFF20B2AA),
                  size: 20,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose your preferred theme',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Icon(
                Icons.wb_sunny_outlined,
                color: Color(0xFF8E8E93),
                size: 20,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Color Scheme Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Color Scheme',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The app uses a calming blue and green color palette designed to be easy on the eyes',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF8E8E93),
                ),
              ),
              
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Primary',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF20B2AA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4299E1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 20),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accent',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF51CF66),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF20B2AA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Edit Mode Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isEditingNotifications ? Border.all(
              color: const Color(0xFF20B2AA),
              width: 3.0,
            ) : Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isEditingNotifications 
                    ? const Color(0xFF20B2AA).withOpacity( 0.25)
                    : Colors.black.withOpacity( 0.04),
                blurRadius: isEditingNotifications ? 16 : 8,
                offset: Offset(0, isEditingNotifications ? 6 : 2),
              ),
              if (isEditingNotifications)
                BoxShadow(
                  color: const Color(0xFF20B2AA).withOpacity( 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notification Preferences',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  if (isEditingNotifications)
                    Text(
                      'Edit mode active',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF20B2AA),
                      ),
                    ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    isEditingNotifications = !isEditingNotifications;
                  });
                },
                icon: Icon(
                  isEditingNotifications ? Icons.close : Icons.edit_outlined,
                  size: 16,
                  color: const Color(0xFF6B7280),
                ),
                label: Text(
                  isEditingNotifications ? 'Cancel' : 'Edit',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Email Notifications
        _buildNotificationItem(
          icon: Icons.email_outlined,
          title: 'Email Notifications',
          subtitle: 'Receive email updates about expenses',
          value: emailNotifications,
          onChanged: (value) {
            setState(() {
              emailNotifications = value;
            });
          },
        ),
        
        const SizedBox(height: 16),
        
        // Push Notifications
        _buildNotificationItem(
          icon: Icons.notifications_outlined,
          title: 'Push Notifications',
          subtitle: 'Get notified on your device',
          value: pushNotifications,
          onChanged: (value) {
            setState(() {
              pushNotifications = value;
            });
          },
        ),
        
        const SizedBox(height: 16),
        

        
        // Weekly Summary
        _buildNotificationItem(
          icon: Icons.summarize_outlined,
          title: 'Weekly Summary',
          subtitle: 'Receive weekly expense summary',
          value: weeklySummary,
          onChanged: (value) {
            setState(() {
              weeklySummary = value;
            });
          },
        ),
        
        const SizedBox(height: 16),
        
        // Payment Reminders
        _buildNotificationItem(
          icon: Icons.payment_outlined,
          title: 'Payment Reminders',
          subtitle: 'Remind me about pending payments',
          value: paymentReminders,
          onChanged: (value) {
            setState(() {
              paymentReminders = value;
            });
          },
        ),
        
        const SizedBox(height: 16),
        
        // New Expense Alerts
        _buildNotificationItem(
          icon: Icons.add_alert_outlined,
          title: 'New Expense Alerts',
          subtitle: 'Alert when new expenses are added',
          value: newExpenseAlerts,
          onChanged: (value) {
            setState(() {
              newExpenseAlerts = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSecurityContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Edit Mode Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isEditingSecurity ? Border.all(
              color: const Color(0xFF20B2AA),
              width: 3.0,
            ) : Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isEditingSecurity 
                    ? const Color(0xFF20B2AA).withOpacity( 0.25)
                    : Colors.black.withOpacity( 0.04),
                blurRadius: isEditingSecurity ? 16 : 8,
                offset: Offset(0, isEditingSecurity ? 6 : 2),
              ),
              if (isEditingSecurity)
                BoxShadow(
                  color: const Color(0xFF20B2AA).withOpacity( 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Security Settings',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  if (isEditingSecurity)
                    Text(
                      'Edit mode active',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF20B2AA),
                      ),
                    ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    isEditingSecurity = !isEditingSecurity;
                  });
                },
                icon: Icon(
                  isEditingSecurity ? Icons.close : Icons.edit_outlined,
                  size: 16,
                  color: const Color(0xFF6B7280),
                ),
                label: Text(
                  isEditingSecurity ? 'Cancel' : 'Edit',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        
        // Change Password Section
        Text(
          'Change Password',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        
        const SizedBox(height: 24),
        
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormField('Current Password', _currentPasswordController, fieldKey: 'currentPassword', focusNode: _currentPasswordFocus, isPassword: true),
              const SizedBox(height: 20),
              _buildFormField('New Password', _newPasswordController, fieldKey: 'newPassword', focusNode: _newPasswordFocus, isPassword: true),
              const SizedBox(height: 20),
              _buildFormField('Confirm New Password', _confirmPasswordController, fieldKey: 'confirmPassword', focusNode: _confirmPasswordFocus, isPassword: true),
              
              const SizedBox(height: 24),
              
              SizedBox(
                width: 120,
                height: 32,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle password update
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF20B2AA),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(
                      color: const Color(0xFF1A9B94),
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Update Password',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Two-Factor Authentication Section
        Text(
          'Two-Factor Authentication',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        
        const SizedBox(height: 16),
        
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable 2FA',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add an extra layer of security to your account',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ),
              
              Switch(
                value: enable2FA,
                onChanged: (value) {
                  setState(() {
                    enable2FA = value;
                  });
                },
                activeTrackColor: const Color(0xFF20B2AA),
                activeThumbColor: Colors.white,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Active Sessions Section
        Text(
          'Active Sessions',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Chrome Session
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chrome on MacOS',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'San Francisco, CA • Active now',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ),
              
              TextButton(
                onPressed: () {},
                child: Text(
                  'Revoke',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFF6B6B),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Safari Session
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safari on iPhone',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'San Francisco, CA • 2 days ago',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
              ),
              
              TextButton(
                onPressed: () {},
                child: Text(
                  'Revoke',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFF6B6B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? const Color(0xFF20B2AA).withOpacity( 0.2) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: value 
                ? const Color(0xFF20B2AA).withOpacity( 0.08)
                : Colors.black.withOpacity( 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: value 
                  ? const LinearGradient(
                      colors: [Color(0xFF20B2AA), Color(0xFF4299E1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: value ? null : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: value ? Colors.white : const Color(0xFF6B7280),
              size: 22,
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: value,
              onChanged: isEditingNotifications ? onChanged : null,
              activeTrackColor: const Color(0xFF20B2AA),
              activeThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE5E7EB),
              inactiveThumbColor: const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller, {String? fieldKey, FocusNode? focusNode, IconData? suffixIcon, bool isPassword = false, bool isEditable = true}) {
    final isActive = fieldKey != null && activeField == fieldKey && isEditable;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: isEditable,
          obscureText: isPassword,
          decoration: InputDecoration(
            border: isActive 
                ? OutlineInputBorder(
                    borderSide: BorderSide(
                      color: const Color(0xFF20B2AA),
                      width: 3.0,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  )
                : isEditable
                    ? OutlineInputBorder(
                        borderSide: BorderSide(
                          color: const Color(0xFFE5E7EB),
                          width: 2.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : OutlineInputBorder(
                        borderSide: BorderSide(
                          color: const Color(0xFFE0E4E7),
                          width: 2.0,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: const Color(0xFFE5E7EB),
                width: 2.5,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: const Color(0xFF20B2AA),
                width: 3.0,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            suffixIcon: suffixIcon != null 
              ? Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    suffixIcon,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              : null,
          ),
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isEditable ? const Color(0xFF1A1A1A) : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Account',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be lost.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF8E8E93),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF8E8E93),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                
                // TODO: Implement account deletion
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account deletion - Coming Soon'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B6B),
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Delete Account',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to sign out of your account?',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF8E8E93),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF8E8E93),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                
                try {
                  print('🔄 Starting logout process...');
                  final result = await AuthService.signOut();
                  print('🔄 Logout result: $result');
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✅ Logged out successfully'),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    
                    // Force navigation to AuthWrapper which will show login
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthWrapper()),
                      (route) => false,
                    );
                  }
                } catch (e) {
                  print('❌ Logout error: $e');
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Logout failed: $e'),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B6B),
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Logout',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
