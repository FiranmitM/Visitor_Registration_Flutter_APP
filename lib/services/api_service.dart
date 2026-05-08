import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import '../models/models.dart';

class ApiService {
  String? _token;
  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null && _currentUser != null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.tokenKey);
    final userData = prefs.getString(AppConstants.userKey);
    if (userData != null) {
      try {
        _currentUser = UserProfile.fromJson(jsonDecode(userData));
      } catch (_) {
        _token = null;
        _currentUser = null;
      }
    }
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
  }

  Future<void> _saveUser(UserProfile user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  Future<void> clearSession() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$path');
    debugPrint('$method $url');
    http.Response response;
    switch (method) {
      case 'GET':
        response = await http.get(url, headers: authenticated ? _headers : {});
        break;
      case 'POST':
        response = await http.post(
          url,
          headers: authenticated ? _headers : {'Content-Type': 'application/json'},
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case 'PUT':
        response = await http.put(
          url,
          headers: authenticated ? _headers : {'Content-Type': 'application/json'},
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case 'DELETE':
        response = await http.delete(
          url,
          headers: authenticated ? _headers : {'Content-Type': 'application/json'},
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      default:
        throw Exception('Unsupported method: $method');
    }
    final data = jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw Exception(data['error'] ?? data['message'] ?? 'Request failed');
    }
    if (data is Map<String, dynamic>) {
      return data;
    }
    return {'data': data};
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await _request('POST', '/api/auth/login', body: {
      'username': username,
      'password': password,
    }, authenticated: false);
    await _saveToken(res['token'] ?? '');
    final user = UserProfile.fromJson(res['user'] ?? {});
    await _saveUser(user);
    return res;
  }

  Future<Map<String, dynamic>> signup(Map<String, dynamic> data) async {
    return await _request('POST', '/api/auth/signup', body: data, authenticated: false);
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await _request('GET', '/api/auth/me');
    if (res['user'] != null) {
      final user = UserProfile.fromJson(res['user']);
      await _saveUser(user);
    }
    return res;
  }

  Future<Map<String, dynamic>> getDashboard() async {
    return await _request('GET', '/api/app-data');
  }

  Future<Map<String, dynamic>> getAdminOverview() async {
    return await _request('GET', '/api/admin/overview');
  }

  Future<List<ChatUser>> getChatUsers() async {
    final res = await _request('GET', '/api/team/users');
    final users = (res['users'] ?? res['data'] ?? []) as List;
    return users.map((u) => ChatUser.fromJson(u)).toList();
  }

  Future<List<TeamUser>> getTeam() async {
    final res = await _request('GET', '/api/team/users');
    final users = (res['users'] ?? res['data'] ?? []) as List;
    return users.map((u) => TeamUser.fromJson(u)).toList();
  }

  Future<List<TeamUser>> getPendingApprovals() async {
    final res = await _request('GET', '/api/team/users');
    final pending = (res['pending'] ?? []) as List;
    return pending.map((u) => TeamUser.fromJson(u)).toList();
  }

  Future<Map<String, dynamic>> approveUser(String userId) async {
    return await _request('POST', '/api/team/approve-user', body: {'id': userId});
  }

  Future<Map<String, dynamic>> rejectUser(String userId) async {
    return await _request('POST', '/api/team/reject-user', body: {'id': userId});
  }

  Future<Map<String, dynamic>> sendMessage({
    String? recipientUserId,
    bool broadcast = false,
    String? subject,
    required String body,
  }) async {
    return await _request('POST', '/api/admin/messages', body: {
      if (recipientUserId != null) 'recipientUserId': recipientUserId,
      'broadcast': broadcast,
      'subject': subject ?? 'NIVRS Message',
      'body': body,
    });
  }

  Future<Map<String, dynamic>> markMessageRead(String messageId) async {
    return await _request('POST', '/api/admin/messages/read', body: {
      'messageId': messageId,
    });
  }

  Future<Map<String, dynamic>> updateMessage({
    required String messageId,
    required String body,
    String? subject,
  }) async {
    return await _request('PUT', '/api/admin/messages', body: {
      'messageId': messageId,
      'body': body,
      if (subject != null) 'subject': subject,
    });
  }

  Future<Map<String, dynamic>> deleteMessage(String messageId) async {
    return await _request('DELETE', '/api/admin/messages', body: {
      'messageId': messageId,
    });
  }

  Future<Map<String, dynamic>> issueWarning({
    required String userId,
    required String reason,
  }) async {
    return await _request('POST', '/api/admin/warnings', body: {
      'userId': userId,
      'reason': reason,
    });
  }

  Future<Map<String, dynamic>> requestBan({
    required String targetUserId,
    required String reason,
  }) async {
    return await _request('POST', '/api/admin/ban-request', body: {
      'targetUserId': targetUserId,
      'reason': reason,
    });
  }

  Future<Map<String, dynamic>> reviewBanRequest({
    required String requestId,
    required String decision,
  }) async {
    return await _request('POST', '/api/admin/ban-request', body: {
      'requestId': requestId,
      'decision': decision,
    });
  }

  Future<Map<String, dynamic>> changeRole({
    required String userId,
    required String role,
  }) async {
    return await _request('POST', '/api/admin/change-role', body: {
      'userId': userId,
      'role': role,
    });
  }

  Future<Map<String, dynamic>> removeUser(String userId) async {
    return await _request('POST', '/api/admin/remove-user', body: {
      'userId': userId,
    });
  }

  Future<Map<String, dynamic>> registerCustomer(Map<String, dynamic> data) async {
    return await _request('POST', '/api/customers', body: data);
  }

  Future<List<CustomerRecord>> getCustomers() async {
    final res = await _request('GET', '/api/customers');
    final customers = (res['customers'] ?? res['data'] ?? []) as List;
    return customers.map((c) => CustomerRecord.fromJson(c)).toList();
  }

  Future<Map<String, dynamic>> requestNameChange({
    required String requestedName,
    String? reason,
  }) async {
    return await _request('POST', '/api/profile/name-request', body: {
      'requestedName': requestedName,
      if (reason != null) 'reason': reason,
    });
  }

  Future<Map<String, dynamic>> sendReport(String summary) async {
    return await _request('POST', '/api/admin/report/send', body: {
      'summary': summary,
    });
  }

  Future<void> logout() async {
    try {
      await _request('POST', '/api/auth/logout');
    } catch (_) {}
    await clearSession();
  }
}
