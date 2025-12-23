// File: lib/services/auth_service.dart

import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '/models/database_model.dart';


import 'dbhelper.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final DatabaseHelper _db = DatabaseHelper();

  // Current logged in user
  UserModel? _currentUser;

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // Get current user
  UserModel? get currentUser => _currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  // Get current user ID
  String? get currentUserId => _currentUser?.userId;

  // ========== SIGNUP ==========

  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'Please fill all fields',
        };
      }

      // Check email format
      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'message': 'Invalid email format',
        };
      }

      // Check if email already exists
      final allUsers = await _db.getAllUsers();
      if (allUsers.any((user) => user.email == email)) {
        return {
          'success': false,
          'message': 'Email already registered',
        };
      }

      // Check password strength
      if (password.length < 6) {
        return {
          'success': false,
          'message': 'Password must be at least 6 characters',
        };
      }

      // Create new user
      String userId = const Uuid().v4();
      String hashedPassword = _hashPassword(password);

      UserModel newUser = UserModel(
        userId: userId,
        name: name,
        email: email,
        password: hashedPassword,
        bio: '',
        rating: 0.0,
        swapsCompleted: 0,
        createdAt: DateTime.now(),
      );

      // Save to database
      await _db.insertUser(newUser);

      // Set current user
      _currentUser = newUser;

      print('✅ User registered successfully: $email');

      return {
        'success': true,
        'message': 'Account created successfully',
        'user': newUser,
      };
    } catch (e) {
      print('❌ Signup error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== LOGIN ==========

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'Please fill all fields',
        };
      }

      // Get all users
      final allUsers = await _db.getAllUsers();

      // Find user by email
      UserModel? user;
      for (var u in allUsers) {
        if (u.email == email) {
          user = u;
          break;
        }
      }

      // User not found
      if (user == null) {
        return {
          'success': false,
          'message': 'User not found',
        };
      }

      // Verify password
      String hashedPassword = _hashPassword(password);
      if (user.password != hashedPassword) {
        return {
          'success': false,
          'message': 'Incorrect password',
        };
      }

      // Set current user
      _currentUser = user;

      print('✅ User logged in successfully: $email');

      return {
        'success': true,
        'message': 'Login successful',
        'user': user,
      };
    } catch (e) {
      print('❌ Login error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== LOGOUT ==========

  Future<void> logout() async {
    try {
      _currentUser = null;
      print('✅ User logged out successfully');
    } catch (e) {
      print('❌ Logout error: $e');
    }
  }

  // ========== UPDATE PROFILE ==========

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String bio,
    String? profileImage,
  }) async {
    try {
      if (_currentUser == null) {
        return {
          'success': false,
          'message': 'User not logged in',
        };
      }

      // Update current user
      _currentUser = UserModel(
        userId: _currentUser!.userId,
        name: name,
        email: _currentUser!.email,
        password: _currentUser!.password,
        profileImage: profileImage ?? _currentUser!.profileImage,
        bio: bio,
        rating: _currentUser!.rating,
        swapsCompleted: _currentUser!.swapsCompleted,
        createdAt: _currentUser!.createdAt,
      );

      // Save to database
      await _db.updateUser(_currentUser!);

      print('✅ Profile updated successfully');

      return {
        'success': true,
        'message': 'Profile updated successfully',
        'user': _currentUser,
      };
    } catch (e) {
      print('❌ Profile update error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== ADD SKILLS ==========

  Future<Map<String, dynamic>> addSkill({
    required String skillName,
    required String skillType, // 'teach' or 'learn'
    String? level,
  }) async {
    try {
      if (_currentUser == null) {
        return {
          'success': false,
          'message': 'User not logged in',
        };
      }

      // Validate inputs
      if (skillName.isEmpty) {
        return {
          'success': false,
          'message': 'Please enter skill name',
        };
      }

      if (skillType != 'teach' && skillType != 'learn') {
        return {
          'success': false,
          'message': 'Invalid skill type',
        };
      }

      // Add skill to database
      await _db.addUserSkill(
        _currentUser!.userId,
        skillName,
        skillType,
        level,
      );

      print('✅ Skill added: $skillName ($skillType)');

      return {
        'success': true,
        'message': 'Skill added successfully',
      };
    } catch (e) {
      print('❌ Add skill error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== GET USER SKILLS ==========

  Future<List<String>> getUserTeachSkills(String userId) async {
    try {
      return await _db.getUserSkills(userId, 'teach');
    } catch (e) {
      print('❌ Error getting teach skills: $e');
      return [];
    }
  }

  Future<List<String>> getUserLearnSkills(String userId) async {
    try {
      return await _db.getUserSkills(userId, 'learn');
    } catch (e) {
      print('❌ Error getting learn skills: $e');
      return [];
    }
  }

  // ========== HELPER FUNCTIONS ==========

  // Email validation
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // Password hashing (SHA256)
  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // ========== RESET PASSWORD ==========

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // Get user by email
      final allUsers = await _db.getAllUsers();
      UserModel? user;

      for (var u in allUsers) {
        if (u.email == email) {
          user = u;
          break;
        }
      }

      if (user == null) {
        return {
          'success': false,
          'message': 'User not found',
        };
      }

      // Verify old password
      String hashedOldPassword = _hashPassword(oldPassword);
      if (user.password != hashedOldPassword) {
        return {
          'success': false,
          'message': 'Old password is incorrect',
        };
      }

      // Validate new password
      if (newPassword.length < 6) {
        return {
          'success': false,
          'message': 'New password must be at least 6 characters',
        };
      }

      // Update password
      String hashedNewPassword = _hashPassword(newPassword);
      UserModel updatedUser = UserModel(
        userId: user.userId,
        name: user.name,
        email: user.email,
        password: hashedNewPassword,
        profileImage: user.profileImage,
        bio: user.bio,
        rating: user.rating,
        swapsCompleted: user.swapsCompleted,
        createdAt: user.createdAt,
      );

      await _db.updateUser(updatedUser);

      print('✅ Password reset successfully');

      return {
        'success': true,
        'message': 'Password reset successfully',
      };
    } catch (e) {
      print('❌ Reset password error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== DELETE ACCOUNT ==========

  Future<Map<String, dynamic>> deleteAccount({
    required String password,
  }) async {
    try {
      if (_currentUser == null) {
        return {
          'success': false,
          'message': 'User not logged in',
        };
      }

      // Verify password
      String hashedPassword = _hashPassword(password);
      if (_currentUser!.password != hashedPassword) {
        return {
          'success': false,
          'message': 'Incorrect password',
        };
      }

      // Delete user
      await _db.deleteUser(_currentUser!.userId);

      // Clear current user
      _currentUser = null;

      print('✅ Account deleted successfully');

      return {
        'success': true,
        'message': 'Account deleted successfully',
      };
    } catch (e) {
      print('❌ Delete account error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // ========== GET USER BY ID ==========

  Future<UserModel?> getUserById(String userId) async {
    try {
      return await _db.getUser(userId);
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  // ========== CHECK EMAIL EXISTS ==========

  Future<bool> emailExists(String email) async {
    try {
      final allUsers = await _db.getAllUsers();
      return allUsers.any((user) => user.email == email);
    } catch (e) {
      print('❌ Error checking email: $e');
      return false;
    }
  }
}