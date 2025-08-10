// lib/data/repositories/auth_repository.dart
import 'dart:convert';
import '../models/user.dart';
import 'package:miniecommerceapp/data/services/api_services.dart';
import 'package:miniecommerceapp/data/services/storage_services.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<String?> login(String username, String password) async {
    try {
      final response = await _apiService.post(ApiConstants.login, {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final token = data['token'];

        // Save login state
        await _storageService.saveBool(AppConstants.keyIsLoggedIn, true);
        await _storageService.saveString(AppConstants.keyUsername, username);

        return token;
      } else {
        throw Exception('Invalid credentials');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<User?> getUserProfile(String userId) async {
    try {
      final response = await _apiService.get('${ApiConstants.users}/$userId');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception('Failed to load user profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching user profile: $e');
    }
  }

  Future<List<User>> getAllUsers() async {
    try {
      final response = await _apiService.get(ApiConstants.users);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    return _storageService.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  String? getStoredUsername() {
    return _storageService.getString(AppConstants.keyUsername);
  }

  String? getStoredUserId() {
    return _storageService.getString(AppConstants.keyUserId);
  }

  Future<void> logout() async {
    await _storageService.remove(AppConstants.keyIsLoggedIn);
    await _storageService.remove(AppConstants.keyUsername);
    await _storageService.remove(AppConstants.keyUserId);
  }

  // Mock login for demo purposes
  Future<bool> mockLogin(String username, String password) async {
    // Simulate network delay
    await Future.delayed(Duration(seconds: 1));

    if (username.isNotEmpty && password.isNotEmpty) {
      await _storageService.saveBool(AppConstants.keyIsLoggedIn, true);
      await _storageService.saveString(AppConstants.keyUsername, username);
      await _storageService.saveString(AppConstants.keyUserId, '1');
      return true;
    }
    return false;
  }
}