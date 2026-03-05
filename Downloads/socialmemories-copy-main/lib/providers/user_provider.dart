import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/constants.dart';

/// Provider for managing user state locally without Firebase cloud dependencies
class UserProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = true;
  String? _error;

  UserProvider() {
    _init();
  }

  Future<void> _init() async {
    await loadUserData();
    _isLoading = false;
    notifyListeners();
  }

  // Getters
  UserModel? get currentUser => _currentUser;
  String get userName => _currentUser?.username ?? 'Guest';
  String get userId => _currentUser?.uid ?? 'guest';
  String? get userProfileImage => _currentUser?.profileImageUrl;
  
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load user data from local storage
  Future<void> loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(AppConstants.userNameKey);
      final savedBio = prefs.getString('user_bio');
      final savedImage = prefs.getString(AppConstants.userProfileImageKey);

      if (savedName != null && savedName.isNotEmpty) {
        final docId = savedName.toLowerCase().replaceAll(' ', '_');
        _currentUser = UserModel(
          uid: docId,
          username: savedName,
          email: '$docId@local.app',
          bio: savedBio,
          profileImageUrl: savedImage,
          followersCount: 0,
          followingCount: 0,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Simple local-only login with just a Name
  Future<void> login(String name) async {
    _setLoading(true);
    try {
      final docId = name.toLowerCase().replaceAll(' ', '_');
      
      final prefs = await SharedPreferences.getInstance();
      final savedBio = prefs.getString('user_bio');
      final savedImage = prefs.getString(AppConstants.userProfileImageKey);

      _currentUser = UserModel(
        uid: docId,
        username: name,
        email: '$docId@local.app',
        bio: savedBio,
        profileImageUrl: savedImage,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );

      // Save to local storage for persistence
      await prefs.setBool(AppConstants.isLoggedInKey, true);
      await prefs.setString(AppConstants.userNameKey, name);
      
      _setError(null);
    } catch (e) {
      debugPrint('Login Error: $e');
      _setError('Login failed');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user profile image locally
  Future<void> uploadProfileImage(File imageFile) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final imagePath = imageFile.path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userProfileImageKey, imagePath);

      _currentUser = _currentUser!.copyWith(profileImageUrl: imagePath);
      notifyListeners();
    } catch (e) {
      _setError('Failed to update image: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update bio locally
  Future<void> updateBio(String bio) async {
    if (_currentUser == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_bio', bio);
      
      _currentUser = _currentUser!.copyWith(bio: bio);
      notifyListeners();
    } catch (e) {
      _setError('Failed to update bio: $e');
    }
  }

  /// Logout (Local-only)
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
