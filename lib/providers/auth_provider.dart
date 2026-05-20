import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'dart:io';

class AppAuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final UserService _userService = UserService();
  UserModel? _user;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialLoading => _isInitialLoading;
  String? get errorMessage => _errorMessage;

  AppAuthProvider() {
    _authRepository.user.listen((user) {
      _user = user;
      _isInitialLoading = false;
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    if (message == null || message == 'null' || message.isEmpty) {
      _errorMessage = null;
    } else {
      _errorMessage = message.replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<bool> signUp(String name, String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authRepository.signUp(name, email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authRepository.login(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authRepository.loginWithGoogle();
      _setLoading(false);
      return _user != null;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    notifyListeners();
    try {
      await _authRepository.logout();
    } catch (e) {
      debugPrint('Logout repository error: $e');
    }
  }

  Future<void> forgotPassword(String email) async {
    await _authRepository.forgetPassword(email);
  }

  Future<void> uploadProfileImage(File file) async {
    if (_user == null) return;
    _setLoading(true);
    _setError(null);
    try {
      await _userService.changeProfileImage(_user!.uid, file);
      // No need to manually update _user, the stream in AuthRepository will sync it automatically
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  Future<void> updateProfileName(String name) async {
    if (_user == null) return;
    _setLoading(true);
    _setError(null);
    try {
      await _userService.updateProfileName(_user!.uid, name);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword(String newPassword) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authRepository.changePassword(newPassword);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> updatePreferences({String? language, String? currency}) async {
    if (_user == null) return;
    _setLoading(true);
    _setError(null);
    try {
      await _userService.updateUserPreferences(_user!.uid, language: language, currency: currency);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
