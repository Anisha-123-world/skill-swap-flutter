import 'package:flutter/material.dart';

class AppConstants {
  // Database
  static const String dbName = 'skillswap.db';
  static const int dbVersion = 1;

  // Table Names
  static const String usersTable = 'users';
  static const String skillsTable = 'user_skills';
  static const String requestsTable = 'requests';
  static const String requestSkillsTable = 'request_skills';
  static const String chatsTable = 'chats';
  static const String conversationCacheTable = 'conversation_cache';
  static const String discoverUsersTable = 'discover_users';

  // App Info
  static const String appName = 'SkillSwap';
  static const String appVersion = '1.0.0';
}