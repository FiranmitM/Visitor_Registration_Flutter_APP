import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/widgets.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  int _currentTab = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this, initialIndex: 0);
    _tabController.addListener(() {
      setState(() => _currentTab = _tabController.index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppState>(context, listen: false).refresh();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.loading && state.user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.teal)),
          );
        }
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF07131D), AppColors.deepNavy],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(state),
                  Expanded(
                    child: IndexedStack(
                      index: _currentTab,
                      children: [
                        _DashboardTab(state: state),
                        _AdminsTab(state: state),
                        _CustomersTab(state: state),
                        _ChatTab(state: state),
                        _WarningsTab(state: state),
                        _SettingsTab(state: state),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(AppState state) {
    final user = state.user;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const BrandWidget(compact: true),
              Row(
                children: [
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white70),
                        onPressed: () {},
                      ),
                      if (state.warningCount > 0)
                        Positioned(right: 6, top: 6, child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text('${state.warningCount}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                        )),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _showProfileMenu(context, state),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.teal.withAlpha(40),
                      child: Text(
                        (user?.fullName ?? '?')[0].toUpperCase(),
                        style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: AppColors.teal,
            labelColor: AppColors.teal,
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            tabs: [
              const Tab(icon: Icon(Icons.dashboard, size: 20), text: 'Dashboard'),
              if (user?.role == 'super_admin' || user?.role == 'manager') const Tab(icon: Icon(Icons.people, size: 20), text: 'Admins'),
              const Tab(icon: Icon(Icons.visibility, size: 20), text: 'Customers'),
              const Tab(icon: Icon(Icons.chat, size: 20), text: 'Chat'),
              if (user?.role == 'super_admin' || user?.role == 'manager') const Tab(icon: Icon(Icons.warning_amber, size: 20), text: 'Warn'),
              const Tab(icon: Icon(Icons.settings, size: 20), text: 'Settings'),
            ],
          ),
        ],
      ),
    );
  }

  void _showProfileMenu(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A2A3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.teal.withAlpha(40),
              child: Text(
                (state.user?.fullName ?? '?')[0].toUpperCase(),
                style: const TextStyle(color: AppColors.teal, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(state.user?.fullName ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(RoleLabels.labels[state.user?.role ?? ''] ?? '', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  state.logout().then((_) {
                    if (mounted) Navigator.pushReplacementNamed(context, '/login');
                  });
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withAlpha(40),
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Dashboard Tab
class _DashboardTab extends StatelessWidget {
  final AppState state;
  const _DashboardTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final user = state.user;
    return RefreshIndicator(
      onRefresh: () => state.refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome, ${user?.fullName ?? 'Admin'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(RoleLabels.labels[user?.role ?? ''] ?? '', style: TextStyle(color: AppColors.teal, fontSize: 14)),
            const SizedBox(height: 20),
            _statRow('Total Admins', '${state.team.length}', Icons.people),
            if (state.pending.isNotEmpty) ...[
              const SizedBox(height: 12),
              _statRow('Pending Approvals', '${state.pending.length}', Icons.hourglass_empty, color: AppColors.gold),
            ],
            const SizedBox(height: 20),
            if (state.activities.isNotEmpty) ...[
              const Text('Recent Activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...state.activities.take(10).map((a) => _activityTile(a)),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value, IconData icon, {Color? color}) {
    return GlassCard(
      child: Row(
        children: [
          Icon(icon, color: color ?? AppColors.teal, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.white.withAlpha(150), fontSize: 13)),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _activityTile(ActivityRecord a) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.circle, color: AppColors.teal.withAlpha(100), size: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.action, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(a.detail, style: TextStyle(fontSize: 11, color: Colors.white.withAlpha(150))),
              ],
            ),
          ),
          Text(a.createdAt.length >= 10 ? a.createdAt.substring(0, 10) : a.createdAt,
              style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(100))),
        ],
      ),
    );
  }
}

// Admins Tab
class _AdminsTab extends StatelessWidget {
  final AppState state;
  const _AdminsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final isSuper = state.user?.role == 'super_admin';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.pending.isNotEmpty && isSuper) ...[
            const Text('Pending Approvals', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...state.pending.map((u) => GlassCard(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('@${u.username} - ${RoleLabels.labels[u.role] ?? u.role}', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          label: 'Approve',
                          icon: Icons.check,
                          colors: [Colors.green, Colors.greenAccent],
                          onPressed: () async {
                            try {
                              await state.api.approveUser(u.id);
                              state.refresh();
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GradientButton(
                          label: 'Reject',
                          icon: Icons.close,
                          colors: [Colors.red, Colors.redAccent],
                          onPressed: () => _confirmReject(context, u.id, u.fullName, state),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],
          const Text('All Admins', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...state.team.map((u) => GlassCard(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.teal.withAlpha(30),
                  child: Text(u.fullName[0].toUpperCase(), style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${RoleLabels.labels[u.role] ?? u.role} - ${u.status}', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
          if (state.user?.role == 'super_admin')
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white54),
                    color: const Color(0xFF1A2A3A),
                    onSelected: (v) async {
                      try {
                        if (v == 'promote') {
                          final newRole = await _pickRole(context);
                          if (newRole != null) {
                            await state.api.changeRole(userId: u.id, role: newRole);
                            state.refresh();
                          }
                        } else if (v == 'remove') {
                          final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                            backgroundColor: const Color(0xFF1A2A3A),
                            title: const Text('Remove Admin?'),
                            content: Text('Remove ${u.fullName}?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove', style: TextStyle(color: Colors.red))),
                            ],
                          ));
                          if (ok == true) {
                            await state.api.removeUser(u.id);
                            state.refresh();
                          }
                        }
                      } catch (e) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'promote', child: ListTile(leading: Icon(Icons.swap_horiz), title: Text('Change Role'), dense: true)),
                      const PopupMenuItem(value: 'remove', child: ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text('Remove', style: TextStyle(color: Colors.red)), dense: true)),
                    ],
                  ),
              ],
            ),
          )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _confirmReject(BuildContext context, String userId, String name, AppState state) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1A2A3A),
      title: const Text('Reject Admin?'),
      content: Text('Are you sure you want to reject $name? This action cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              await state.api.rejectUser(userId);
              state.refresh();
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
            }
          },
          child: const Text('Reject', style: TextStyle(color: Colors.red)),
        ),
      ],
    ));
  }

  Future<String?> _pickRole(BuildContext context) async {
    final roles = ['super_admin', 'manager', 'security', 'network', 'waiter'];
    return showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1A2A3A),
      title: const Text('Change Role'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: roles.map((r) => ListTile(
          title: Text(RoleLabels.labels[r] ?? r),
          onTap: () => Navigator.pop(ctx, r),
        )).toList(),
      ),
    ));
  }
}

// Customers Tab
class _CustomersTab extends StatelessWidget {
  final AppState state;
  const _CustomersTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Registered Customers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/register-customer'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(colors: [AppColors.teal, Color(0xFF00B4D8)]),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 18),
                      SizedBox(width: 4),
                      Text('Register', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...state.customers.map((c) => GlassCard(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, color: AppColors.teal, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(c.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(c.orgType, style: const TextStyle(color: AppColors.gold, fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${c.idType}: ${c.idNumber}', style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 13)),
                if (c.stayDuration != null) Text('Duration: ${c.stayDuration}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                if (c.governmentRegion != null) Text('Region: ${c.governmentRegion}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                if (c.originCountry != null) Text('Origin: ${c.originCountry}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                Text('Registered: ${c.createdAt.length >= 10 ? c.createdAt.substring(0, 10) : c.createdAt}',
                    style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 11)),
              ],
            ),
          )),
          if (state.customers.isEmpty) const EmptyState(text: 'No customers registered yet.', icon: Icons.people_outline),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// Chat Tab
class _ChatTab extends StatefulWidget {
  final AppState state;
  const _ChatTab({required this.state});

  @override
  State<_ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<_ChatTab> {
  String? _selectedUserId;
  final _inputCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  String? _editingMessageId;
  bool _sending = false;

  bool get _isSuper => widget.state.user?.role == 'super_admin';

  @override
  void dispose() {
    _inputCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  List<MessageRecord> get _conversation {
    final inbox = widget.state.inbox;
    if (_selectedUserId == null) return [];
    if (_selectedUserId == 'broadcast') {
      return inbox.where((m) => m.broadcast == 1 && m.senderId == widget.state.user?.id)
          .toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    return inbox.where((m) => m.broadcast == 0 && (
      (m.senderId == widget.state.user?.id && m.recipientId == _selectedUserId) ||
      (m.senderId == _selectedUserId && m.recipientId == widget.state.user?.id)
    )).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  void _markAsRead() {
    final unread = widget.state.inbox.where((m) =>
      !m.isRead && m.senderId != widget.state.user?.id &&
      (_selectedUserId == 'broadcast' ? m.broadcast == 1 : (m.senderId == _selectedUserId || m.recipientId == _selectedUserId))
    );
    for (final msg in unread) {
      widget.state.api.markMessageRead(msg.id);
    }
  }

  Future<void> _send() async {
    if (_inputCtrl.text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      if (_editingMessageId != null) {
        await widget.state.api.updateMessage(
          messageId: _editingMessageId!,
          body: _inputCtrl.text.trim(),
          subject: _subjectCtrl.text.trim().isEmpty ? null : _subjectCtrl.text.trim(),
        );
        setState(() => _editingMessageId = null);
      } else {
        final isBroadcast = _selectedUserId == 'broadcast';
        await widget.state.api.sendMessage(
          recipientUserId: isBroadcast ? null : _selectedUserId,
          broadcast: isBroadcast,
          subject: isBroadcast ? (_subjectCtrl.text.trim().isEmpty ? 'Broadcast Message' : _subjectCtrl.text.trim()) : 'NIVRS Message',
          body: _inputCtrl.text.trim(),
        );
      }
      _inputCtrl.clear();
      _subjectCtrl.clear();
      widget.state.refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _selectedUserId == null ? _buildUserList() : _buildChat(),
        ),
      ],
    );
  }

  Widget _buildUserList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select a conversation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (_isSuper)
            GlassCard(
              onTap: () => setState(() => _selectedUserId = 'broadcast'),
              child: const Row(
                children: [
                  Icon(Icons.campaign, color: AppColors.gold, size: 24),
                  SizedBox(width: 12),
                  Text('Broadcast Message', style: TextStyle(fontWeight: FontWeight.w600)),
                  Spacer(),
                  Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
                ],
              ),
            ),
          ...widget.state.chatUsers.where((u) => u.id != widget.state.user?.id).map((u) => GlassCard(
            onTap: () {
              setState(() => _selectedUserId = u.id);
              _markAsRead();
            },
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.teal.withAlpha(30),
                  child: Text(u.fullName[0].toUpperCase(), style: const TextStyle(color: AppColors.teal)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(RoleLabels.labels[u.role] ?? u.role, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildChat() {
    final chatUser = _selectedUserId == 'broadcast' ? null : widget.state.chatUsers.where((u) => u.id == _selectedUserId).firstOrNull;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedUserId = null),
                child: const Icon(Icons.arrow_back, color: Colors.white70),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  chatUser?.fullName ?? (_selectedUserId == 'broadcast' ? 'Broadcast' : 'Chat'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _conversation.length,
            itemBuilder: (ctx, i) {
              final item = _conversation[i];
              final mine = item.senderId == widget.state.user?.id;
              final canEdit = mine && !item.isRead;
              return GestureDetector(
                onLongPress: canEdit ? () {
                  showDialog(context: context, builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF1A2A3A),
                    title: const Text('Message Options'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.edit, color: AppColors.teal),
                          title: const Text('Edit'),
                          onTap: () {
                            Navigator.pop(ctx);
                            setState(() {
                              _editingMessageId = item.id;
                              _inputCtrl.text = item.body;
                              _subjectCtrl.text = item.subject;
                            });
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete, color: Colors.red),
                          title: const Text('Delete', style: TextStyle(color: Colors.red)),
                          onTap: () async {
                            Navigator.pop(ctx);
                            try {
                              await widget.state.api.deleteMessage(item.id);
                              widget.state.refresh();
                            } catch (e) {
                              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
                            }
                          },
                        ),
                      ],
                    ),
                  ));
                } : null,
                child: Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: mine ? AppColors.teal.withAlpha(80) : Colors.white.withAlpha(15),
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.subject.isNotEmpty && !mine)
                          Text(item.subject, style: const TextStyle(color: AppColors.teal, fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(item.body, style: const TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.createdAt.length >= 16 ? item.createdAt.substring(11, 16) : '',
                              style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(120)),
                            ),
                            if (mine) ...[
                              const SizedBox(width: 4),
                              Icon(
                                item.isRead ? Icons.done_all : Icons.done,
                                size: 14,
                                color: item.isRead ? AppColors.teal : Colors.white54,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_editingMessageId != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.green.withAlpha(30),
            child: Row(
              children: [
                const Icon(Icons.edit, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                const Expanded(child: Text('Editing message', style: TextStyle(color: Colors.green, fontSize: 13))),
                GestureDetector(
                  onTap: () => setState(() {
                    _editingMessageId = null;
                    _inputCtrl.clear();
                    _subjectCtrl.clear();
                  }),
                  child: const Icon(Icons.close, color: Colors.white54, size: 18),
                ),
              ],
            ),
          ),
        if (_selectedUserId == 'broadcast')
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _subjectCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Broadcast subject (required)',
                filled: true, fillColor: Colors.white.withAlpha(15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: _editingMessageId != null ? 'Edit message...' : 'Type a message...',
                    filled: true, fillColor: Colors.white.withAlpha(15),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sending ? null : _send,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [AppColors.teal, Color(0xFF00B4D8)]),
                  ),
                  child: _sending
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(
                          _editingMessageId != null ? Icons.save : Icons.send,
                          color: Colors.white,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Warnings Tab
class _WarningsTab extends StatefulWidget {
  final AppState state;
  const _WarningsTab({required this.state});

  @override
  State<_WarningsTab> createState() => _WarningsTabState();
}

class _WarningsTabState extends State<_WarningsTab> {
  String _selectedUserId = '';
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLeader = widget.state.user?.role == 'super_admin' || widget.state.user?.role == 'manager';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLeader) ...[
            const Text('Issue Warning', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SelectField(
                    label: 'Select admin',
                    value: _selectedUserId,
                    options: widget.state.team.where((m) => m.id != widget.state.user?.id).map((m) => m.id).toList(),
                    onChanged: (v) => setState(() => _selectedUserId = v),
                    labels: {for (final m in widget.state.team) m.id: m.fullName},
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _reasonCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Warning reason...',
                      filled: true, fillColor: Colors.white.withAlpha(15),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientButton(
                    label: 'Issue Warning',
                    icon: Icons.warning_amber,
                    colors: [const Color(0xFFE6A817), const Color(0xFFFF6B35)],
                    onPressed: _selectedUserId.isEmpty || _reasonCtrl.text.trim().isEmpty ? null : () async {
                      try {
                        await widget.state.api.issueWarning(userId: _selectedUserId, reason: _reasonCtrl.text.trim());
                        _reasonCtrl.clear();
                        widget.state.refresh();
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Warning issued!'), backgroundColor: Colors.green));
                      } catch (e) {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(isLeader ? 'All Warnings' : 'Warnings', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...widget.state.warnings.where((w) => isLeader || w.targetId == widget.state.user?.id).map((w) => GlassCard(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Color(0xFFE6A817), size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(w.targetName, style: const TextStyle(fontWeight: FontWeight.bold))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6A817).withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Warning', style: TextStyle(color: Color(0xFFE6A817), fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(w.reason, style: TextStyle(color: Colors.white.withAlpha(180))),
                const SizedBox(height: 4),
                Text('Issued by ${w.issuedBy} - ${w.createdAt.length >= 16 ? w.createdAt.substring(0, 16) : w.createdAt}',
                    style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 11)),
                if (w.targetId == widget.state.user?.id && w.status != 'acknowledged')
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: GradientButton(
                      label: 'Accept Warning',
                      colors: [Colors.green, Colors.greenAccent],
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Warning acknowledged'), backgroundColor: Colors.green));
                      },
                    ),
                  ),
              ],
            ),
          )),
          if (widget.state.warnings.isEmpty) const EmptyState(text: 'No warnings', icon: Icons.check_circle_outline),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// Settings Tab
class _SettingsTab extends StatelessWidget {
  final AppState state;
  const _SettingsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final user = state.user;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.teal.withAlpha(40),
                  child: Text(
                    (user?.fullName ?? '?')[0].toUpperCase(),
                    style: const TextStyle(color: AppColors.teal, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.fullName ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(RoleLabels.labels[user?.role ?? ''] ?? '', style: const TextStyle(color: AppColors.teal)),
                const SizedBox(height: 8),
                _infoRow('Username', user?.username ?? ''),
                _infoRow('Email', '${user?.username}@innovii.com'),
                _infoRow('Company', user?.companyName ?? ''),
                _infoRow('Job Title', user?.jobTitle ?? ''),
                _infoRow('Status', user?.status ?? ''),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Appearance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GlassCard(
            child: Row(
              children: [
                const Icon(Icons.palette, color: AppColors.teal),
                const SizedBox(width: 12),
                const Text('Color Theme'),
                const Spacer(),
                Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.teal, shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.gold, shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.purple, shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(color: Colors.white.withAlpha(120), fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
