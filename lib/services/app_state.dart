import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService api;

  bool loading = false;
  UserProfile? user;
  String? error;
  Map<String, dynamic>? _dashboardData;
  Map<String, dynamic>? _adminOverview;
  List<ChatUser> _chatUsers = [];
  List<CustomerRecord> _customers = [];
  List<TeamUser> _team = [];
  List<TeamUser> _pending = [];

  AppState(this.api);

  UserProfile? get currentUser => user;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  Map<String, dynamic>? get adminOverview => _adminOverview;
  List<ChatUser> get chatUsers => _chatUsers;
  List<CustomerRecord> get customers => _customers;
  List<TeamUser> get team => _team;
  List<TeamUser> get pending => _pending;
  bool get isLoggedIn => user != null;

  List<MessageRecord> get inbox {
    final messages = _adminOverview?['messages'];
    if (messages is Map && messages['inbox'] is List) {
      return (messages['inbox'] as List).map((m) => MessageRecord.fromJson(m)).toList();
    }
    if (_dashboardData?['messages'] is Map) {
      final msgs = _dashboardData!['messages'];
      if (msgs['inbox'] is List) {
        return (msgs['inbox'] as List).map((m) => MessageRecord.fromJson(m)).toList();
      }
    }
    return [];
  }

  List<WarningRecord> get warnings {
    final warns = _adminOverview?['warnings'];
    if (warns is List) {
      return warns.map((w) => WarningRecord.fromJson(w)).toList();
    }
    return [];
  }

  List<ActivityRecord> get activities {
    final acts = _adminOverview?['activities'];
    if (acts is List) {
      return acts.map((a) => ActivityRecord.fromJson(a)).toList();
    }
    return [];
  }

  int get unreadMessageCount {
    return inbox.where((m) => !m.isRead && m.recipientId == user?.id).length;
  }

  int get warningCount {
    return warnings.where((w) => w.targetId == user?.id && w.status != 'acknowledged').length;
  }

  Future<void> init() async {
    await api.init();
    user = api.currentUser;
    if (user != null) {
      await refresh();
    }
  }

  Future<void> refresh() async {
    loading = true;
    notifyListeners();
    try {
      await api.getMe();
      user = api.currentUser;
      await Future.wait([
        api.getAdminOverview(),
        api.getCustomers(),
      ], eagerError: false);
      await getTeamAndPending();
      final overview = await api.getAdminOverview();
      _adminOverview = overview;
      notifyListeners();
      try {
        _dashboardData = await api.getDashboard();
      } catch (_) {}
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> getTeamAndPending() async {
    try {
      final res = await api.getAdminOverview();
      if (res['users'] is List) {
        _team = (res['users'] as List).map((u) => TeamUser.fromJson(u)).toList();
      }
      if (res['pending'] is List) {
        _pending = (res['pending'] as List).map((u) => TeamUser.fromJson(u)).toList();
      }
      if (res['chatUsers'] is List) {
        _chatUsers = (res['chatUsers'] as List).map((u) => ChatUser.fromJson(u)).toList();
      }
    } catch (_) {
      try {
        final usersData = await api.getChatUsers();
        _chatUsers = usersData;
      } catch (_) {}
    }
  }

  Future<String?> login(String username, String password) async {
    try {
      loading = true;
      notifyListeners();
      await api.login(username, password);
      user = api.currentUser;
      await refresh();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String?> signup(Map<String, dynamic> data) async {
    try {
      await api.signup(data);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> logout() async {
    await api.logout();
    user = null;
    _dashboardData = null;
    _adminOverview = null;
    _chatUsers = [];
    _customers = [];
    _team = [];
    _pending = [];
    notifyListeners();
  }
}
