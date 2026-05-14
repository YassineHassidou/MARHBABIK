import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:marhababik360/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  List<UserModel> _users = [];
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users');
      if (usersJson != null) {
        final List<dynamic> decoded = jsonDecode(usersJson);
        _users = decoded.map((json) => UserModel.fromJson(json)).toList();
      } else {
        _users = _getMockUsers();
        await _saveUsers();
      }

      final currentUserJson = prefs.getString('currentUser');
      if (currentUserJson != null) {
        _currentUser = UserModel.fromJson(jsonDecode(currentUserJson));
      }
    } catch (e) {
      debugPrint('Error loading users: $e');
      _users = _getMockUsers();
    }
    notifyListeners();
  }

  Future<void> _saveUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = jsonEncode(_users.map((u) => u.toJson()).toList());
      await prefs.setString('users', usersJson);
    } catch (e) {
      debugPrint('Error saving users: $e');
    }
  }

  Future<void> _saveCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentUser != null) {
        await prefs.setString('currentUser', jsonEncode(_currentUser!.toJson()));
      } else {
        await prefs.remove('currentUser');
      }
    } catch (e) {
      debugPrint('Error saving current user: $e');
    }
  }

  List<UserModel> _getMockUsers() => [
    UserModel(
      id: '1',
      fullName: 'John Visitor',
      email: 'visitor@example.com',
      password: 'password',
      age: 25,
      cn: '123456',
      role: 'visitor',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    UserModel(
      id: '2',
      fullName: 'Sarah Barber',
      email: 'barber@example.com',
      password: 'password',
      cn: '789012',
      role: 'worker',
      phone: '+1234567890',
      category: 'Barber',
      businessName: 'Sarah\'s Salon',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String role,
    int? age,
    String? cn,
    String? phone,
    String? category,
    String? businessName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_users.any((u) => u.email.toLowerCase() == email.toLowerCase())) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: fullName,
        email: email,
        password: password,
        role: role,
        age: age,
        cn: cn,
        phone: phone,
        category: category,
        businessName: businessName,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _users.add(newUser);
      _currentUser = newUser;
      await _saveUsers();
      await _saveCurrentUser();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error signing up: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String emailOrUsername, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _users.firstWhere(
            (u) => (u.email.toLowerCase() == emailOrUsername.toLowerCase()) && u.password == password,
        orElse: () => throw Exception('User not found'),
      );

      _currentUser = user;
      await _saveCurrentUser();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error logging in: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _saveCurrentUser();
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String fullName,
    int? age,
    String? cn,
    String? phone,
    String? businessName,
    String? profilePhoto,
  }) async {
    if (_currentUser == null) return false;

    try {
      final updatedUser = _currentUser!.copyWith(
        fullName: fullName,
        age: age,
        cn: cn,
        phone: phone,
        businessName: businessName,
        profilePhoto: profilePhoto,
        updatedAt: DateTime.now(),
      );

      final index = _users.indexWhere((u) => u.id == _currentUser!.id);
      if (index != -1) {
        _users[index] = updatedUser;
        _currentUser = updatedUser;
        await _saveUsers();
        await _saveCurrentUser();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  UserModel? getUserById(String id) => _users.firstWhere((u) => u.id == id, orElse: () => _users.first);
}
