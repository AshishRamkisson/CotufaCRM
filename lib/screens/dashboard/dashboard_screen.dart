import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../../models/interaction.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../leads/lead_detail_screen.dart';
import '../leads/leads_list_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedIndex = 0;

  Widget _buildBody() {
    if (_selectedIndex == 0) {
      return _buildInteractionsTab();
    } else {
      return const LeadsListScreen();
    }
  }

  Widget _buildInteractionsTab() {
    final user = _authService.currentUser;
    if (user == null) return const Center(child: Text('Not logged in'));

    return StreamBuilder<List<Interaction>>(
      stream: _firestoreService.getAllUserInteractions(user.uid, user.email ?? ''),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final interactions = snapshot.data ?? [];

        if (interactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event_note,
                  size: 80,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'No upcoming interactions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add interactions to your leads to see them here',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: interactions.length,
            itemBuilder: (context, index) {
              final interaction = interactions[index];
              return _InteractionCard(
                interaction: interaction,
                onTap: () => _navigateToLeadDetail(interaction.leadId),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _navigateToLeadDetail(String leadId) async {
    try {
      final lead = await _firestoreService.getLead(leadId);
      if (lead != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LeadDetailScreen(lead: lead),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error navigating to lead: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading lead: $e')),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await _authService.signOut();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error signing out: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Follow-ups' : 'My Leads'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Account'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Email: ${user?.email ?? 'Unknown'}'),
                      Text('Name: ${user?.displayName ?? 'No name'}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _handleSignOut();
                      },
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Follow-ups',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business),
            label: 'Leads',
          ),
        ],
      ),
    );
  }
}

class _InteractionCard extends StatelessWidget {
  final Interaction interaction;
  final VoidCallback onTap;

  const _InteractionCard({
    required this.interaction,
    required this.onTap,
  });

  Color _getFollowUpColor(DateTime followUpDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final followUp = DateTime(followUpDate.year, followUpDate.month, followUpDate.day);
    final difference = followUp.difference(today).inDays;

    if (difference < 0) return Colors.red; // Overdue
    if (difference == 0) return Colors.orange; // Today
    if (difference <= 3) return Colors.blue; // Within 3 days
    return Colors.green; // Future
  }

  String _getFollowUpLabel(DateTime followUpDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final followUp = DateTime(followUpDate.year, followUpDate.month, followUpDate.day);
    final difference = followUp.difference(today).inDays;

    if (difference < 0) return 'OVERDUE';
    if (difference == 0) return 'TODAY';
    if (difference == 1) return 'TOMORROW';
    if (difference <= 3) return 'IN $difference DAYS';
    return DateFormat('MMM dd').format(followUpDate);
  }

  @override
  Widget build(BuildContext context) {
    final followUpColor = _getFollowUpColor(interaction.followUpDate);
    final followUpLabel = _getFollowUpLabel(interaction.followUpDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: followUpColor.withValues(alpha: 0.3), width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Follow-up badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: followUpColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      followUpLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Subject
              Text(
                interaction.subject,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              
              // Notes preview
              if (interaction.notes.isNotEmpty)
                Text(
                  interaction.notes,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 8),
              
              // Created by
              Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      interaction.createdByEmail,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
