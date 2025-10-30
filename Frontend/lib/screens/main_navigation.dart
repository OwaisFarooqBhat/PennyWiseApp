import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'groups_screen.dart';
import 'expenses_screen.dart';
import 'friends_screen.dart';
import 'activity_screen.dart';
import 'account_screen.dart';
import '../widgets/ai_expense_assistant_modal.dart';
import '../widgets/app_header.dart';
import '../config/app_theme.dart';
import '../services/auth_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const GroupsScreen(),
    const ExpensesScreen(),
    const FriendsScreen(),
    const ActivityScreen(),
    const AccountScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Clear any lingering recovery mode when main navigation loads
    AuthService.setPasswordRecoveryMode(false);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildModernNavItem(Icons.home_outlined, Icons.home, 'Home', 0),
            _buildModernNavItem(Icons.group_outlined, Icons.group, 'Groups', 1),
            _buildModernNavItem(Icons.receipt_long_outlined, Icons.receipt_long, 'Bills', 2),
            _buildModernNavItem(Icons.people_outline, Icons.people, 'Friends', 3),
            _buildModernNavItem(Icons.show_chart_outlined, Icons.show_chart, 'Stats', 4),
            _buildModernNavItem(Icons.account_circle_outlined, Icons.account_circle, 'Account', 5),
          ],
        ),
      ),
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF20B2AA), Color(0xFF17A2B8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF20B2AA).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const AIExpenseAssistantModal(),
              );
            },
            borderRadius: BorderRadius.circular(28),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernNavItem(IconData outlinedIcon, IconData filledIcon, String label, int index) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Icon(
            isActive ? filledIcon : outlinedIcon,
            color: isActive ? const Color(0xFF20B2AA) : Colors.grey.shade600,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const AppHeader(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: AppTheme.getSubtitleColor(context),
            ),
            const SizedBox(height: 16),
            Text(
              '$title Page',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppTheme.getTextColor(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppTheme.getSubtitleColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
