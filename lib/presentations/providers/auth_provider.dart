// lib/presentation/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _username;
  String? _userId;
  User? _currentUser;
  String? _errorMessage;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get username => _username;
  String? get userId => _userId;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isAuthenticated = await _authRepository.isLoggedIn();
      if (_isAuthenticated) {
        _username = _authRepository.getStoredUsername();
        _userId = _authRepository.getStoredUserId();

        // Load user profile if available
        if (_userId != null) {
          await loadUserProfile(_userId!);
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Using mock login for demo
      final success = await _authRepository.mockLogin(username, password);

      if (success) {
        _isAuthenticated = true;
        _username = username;
        _userId = '1'; // Mock user ID

        // Create a mock user profile
        _currentUser = User(
          id: '1',
          username: username,
          email: '$username@example.com',
          firstName: username.split(' ').first,
          lastName: username.split('').length > 1 ? username.split(' ').last : null,
        );
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load user profile
  Future<void> loadUserProfile(String userId) async {
    try {
      _currentUser = await _authRepository.getUserProfile(userId);
    } catch (e) {
      // Handle error silently or show notification
      debugPrint('Error loading user profile: $e');
    }
    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.logout();
      _isAuthenticated = false;
      _username = null;
      _userId = null;
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Update user profile
  void updateUserProfile(User user) {
    _currentUser = user;
    notifyListeners();
  }
}