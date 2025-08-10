// lib/data/services/storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveString(String key, String value) async {
    await init();
    await _prefs!.setString(key, value);
  }

  Future<void> saveBool(String key, bool value) async {
    await init();
    await _prefs!.setBool(key, value);
  }

  Future<void> saveInt(String key, int value) async {
    await init();
    await _prefs!.setInt(key, value);
  }

  Future<void> saveDouble(String key, double value) async {
    await init();
    await _prefs!.setDouble(key, value);
  }

  Future<void> saveObject(String key, Map<String, dynamic> value) async {
    await init();
    final jsonString = json.encode(value);
    await _prefs!.setString(key, jsonString);
  }

  Future<void> saveList(String key, List<Map<String, dynamic>> value) async {
    await init();
    final jsonString = json.encode(value);
    await _prefs!.setString(key, jsonString);
  }

  String? getString(String key) {
    return _prefs?.getString(key);
  }

  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  double? getDouble(String key) {
    return _prefs?.getDouble(key);
  }

  Map<String, dynamic>? getObject(String key) {
    final jsonString = _prefs?.getString(key);
    if (jsonString != null) {
      return json.decode(jsonString);
    }
    return null;
  }

  List<Map<String, dynamic>>? getList(String key) {
    final jsonString = _prefs?.getString(key);
    if (jsonString != null) {
      return List<Map<String, dynamic>>.from(json.decode(jsonString));
    }
    return null;
  }

  Future<void> remove(String key) async {
    await init();
    await _prefs!.remove(key);
  }

  Future<void> clear() async {
    await init();
    await _prefs!.clear();
  }
}