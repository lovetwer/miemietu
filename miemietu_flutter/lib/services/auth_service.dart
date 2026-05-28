import 'package:flutter/foundation.dart';
import '../models/index.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  User? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<void> init() async {
    await ApiService.init();
    if (ApiService.token != null) {
      await fetchMe();
    }
  }

  Future<Map<String, dynamic>> login(String account, String password) async {
    final res = await ApiService.post('/auth/login', body: {
      if (account.contains('@')) 'email': account else 'username': account,
      'password': password,
    });
    if (res['code'] == 0 && res['data'] != null) {
      final data = res['data'] as Map<String, dynamic>;
      await ApiService.setToken(data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      notifyListeners();
    }
    return res;
  }

  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password, {
    String? inviteCode,
  }) async {
    final res = await ApiService.post('/auth/register', body: {
      'username': username,
      'email': email,
      'password': password,
      if (inviteCode != null && inviteCode.trim().isNotEmpty)
        'inviteCode': inviteCode.trim(),
    });
    if (res['code'] == 0 && res['data'] != null) {
      final data = res['data'] as Map<String, dynamic>;
      await ApiService.setToken(data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      notifyListeners();
    }
    return res;
  }

  Future<void> fetchMe() async {
    try {
      final res = await ApiService.get('/auth/me');
      if (res['code'] == 0 && res['data'] != null) {
        _user = User.fromJson(res['data'] as Map<String, dynamic>);
        _isLoggedIn = true;
        notifyListeners();
      } else {
        await logout();
      }
    } catch (e) {
      await logout();
    }
  }

  void updateUser(dynamic userData) {
    if (userData is Map<String, dynamic>) {
      _user = User.fromJson(userData);
      _isLoggedIn = true;
      notifyListeners();
    }
  }

  Future<void> updatePoints(int points) async {
    if (_user != null) {
      _user = _user!.copyWith(points: points);
      notifyListeners();
    }
  }

  Future<void> updateAvatar(String avatar) async {
    if (_user != null) {
      _user = _user!.copyWith(avatar: avatar);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await ApiService.setToken(null);
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}