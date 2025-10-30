import 'package:flutter/material.dart';
import '../widgets/modern_app_bar.dart';
import '../config/text_styles.dart';
import '../widgets/create_group_modal.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_chip.dart';
import '../widgets/modern_empty_state.dart';
import '../widgets/modern_loading.dart';
import '../config/app_theme.dart';
import '../services/friend_service.dart';
import '../services/group_service.dart';
import '../services/refresh_service.dart';
import '../models/friendship.dart';
import '../models/group.dart';
import 'group_details_screen.dart';
import 'dart:async';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> with AutomaticKeepAliveClientMixin {
  List<Group> _groups = [];
  bool _isLoading = false;
  StreamSubscription<String>? _refreshSubscription;

  @override
  bool get wantKeepAlive => true;


  Future<void> _showCreateGroupModal() async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🔄 Loading friends...'),
            duration: Duration(seconds: 1),
          ),
        );
      }

      // Load friends first
      final friendsResult = await FriendService.getFriends();
      if (friendsResult['success']) {
        final friendsData = friendsResult['friends'] ?? [];
        final List<FriendInfo> friends = (friendsData as List)
            .map((data) => FriendInfo.fromJson(data as Map<String, dynamic>))
            .toList();
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => CreateGroupModal(
              friends: friends,
              onGroupCreated: _loadGroups,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Network Error: ${friendsResult['message']}\n\nPlease check your internet connection and try again.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _showCreateGroupModal,
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Connection Failed: $e\n\nCheck your internet connection and Supabase configuration.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _showCreateGroupModal,
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadGroups() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('🔍 DEBUG: Loading user groups...');
      
      final result = await GroupService.getUserGroups();
      
      if (result['success'] && mounted) {
        final groupsData = result['groups'] ?? [];
        final List<Group> groups = (groupsData as List)
            .map((data) => Group.fromJson(data as Map<String, dynamic>))
            .toList();
        setState(() {
          _groups = groups;
          _isLoading = false;
        });
        print('✅ Loaded ${_groups.length} groups');
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('❌ Failed to load groups: ${result['message']}');
      }
    } catch (e) {
      print('❌ Error loading groups: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadGroups();
    
    // Listen for refresh events
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (event == 'groups' || event == 'all') {
        _loadGroups();
      }
    });
  }

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: const ModernAppBar(title: 'Groups'),
      body: SingleChildScrollView(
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
                    _loadGroups();
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            
            // Create Group Button
            ModernButton(
              text: 'Create Group',
              icon: Icons.add,
              onPressed: _showCreateGroupModal,
              fullWidth: true,
            ),
            
            const SizedBox(height: 32),
            
            // Groups Content
            if (_isLoading)
              const ModernLoading(message: 'Loading groups...')
            else if (_groups.isEmpty)
              ModernEmptyState(
                icon: Icons.group_outlined,
                title: 'No Groups Yet',
                description: 'Create your first group to split expenses with friends',
                actionText: 'Create Group',
                onAction: _showCreateGroupModal,
              )
            else
              Column(
                children: _groups.map((group) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ModernCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GroupDetailsScreen(group: group),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.lightPrimary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.group,
                                color: AppTheme.lightPrimary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.name,
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  if (group.description != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      group.description!,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppTheme.lightSubtitle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ModernChip(
                          label: '${group.members.length} members',
                          icon: Icons.people,
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              ),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
