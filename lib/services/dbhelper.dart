// File: lib/services/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '/models/database_model.dart';
import '/utils/constants.dart';

import '../models/database_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('Creating database tables...');

    // 1. Users Table
    await db.execute('''
      CREATE TABLE ${AppConstants.usersTable} (
        user_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT,
        profile_image TEXT,
        bio TEXT,
        rating REAL DEFAULT 0.0,
        swaps_completed INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
    print('✅ Users table created');

    // 2. Skills Table
    await db.execute('''
      CREATE TABLE ${AppConstants.skillsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        skill_name TEXT NOT NULL,
        skill_type TEXT NOT NULL,
        level TEXT,
        created_at TEXT,
        FOREIGN KEY(user_id) REFERENCES ${AppConstants.usersTable}(user_id)
      )
    ''');
    print('✅ Skills table created');

    // 3. Requests Table
    await db.execute('''
      CREATE TABLE ${AppConstants.requestsTable} (
        request_id TEXT PRIMARY KEY,
        from_user_id TEXT NOT NULL,
        from_user_name TEXT NOT NULL,
        from_user_image TEXT,
        to_user_id TEXT NOT NULL,
        to_user_name TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY(from_user_id) REFERENCES ${AppConstants.usersTable}(user_id),
        FOREIGN KEY(to_user_id) REFERENCES ${AppConstants.usersTable}(user_id)
      )
    ''');
    print('✅ Requests table created');

    // 4. Request Skills Table
    await db.execute('''
      CREATE TABLE ${AppConstants.requestSkillsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        request_id TEXT NOT NULL,
        skill_name TEXT NOT NULL,
        skill_type TEXT NOT NULL,
        FOREIGN KEY(request_id) REFERENCES ${AppConstants.requestsTable}(request_id)
      )
    ''');
    print('✅ Request Skills table created');

    // 5. Chats Table
    await db.execute('''
      CREATE TABLE ${AppConstants.chatsTable} (
        chat_id TEXT PRIMARY KEY,
        sender_id TEXT NOT NULL,
        sender_name TEXT NOT NULL,
        sender_image TEXT,
        receiver_id TEXT NOT NULL,
        receiver_name TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        message_type TEXT DEFAULT 'text',
        FOREIGN KEY(sender_id) REFERENCES ${AppConstants.usersTable}(user_id),
        FOREIGN KEY(receiver_id) REFERENCES ${AppConstants.usersTable}(user_id)
      )
    ''');
    print('✅ Chats table created');

    // 6. Conversation Cache Table
    await db.execute('''
      CREATE TABLE ${AppConstants.conversationCacheTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        other_user_id TEXT NOT NULL,
        other_user_name TEXT NOT NULL,
        other_user_image TEXT,
        last_message TEXT,
        last_timestamp TEXT,
        unread_count INTEGER DEFAULT 0,
        FOREIGN KEY(user_id) REFERENCES ${AppConstants.usersTable}(user_id),
        FOREIGN KEY(other_user_id) REFERENCES ${AppConstants.usersTable}(user_id)
      )
    ''');
    print('✅ Conversation Cache table created');

    // 7. Discover Users Table
    await db.execute('''
      CREATE TABLE ${AppConstants.discoverUsersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        image TEXT,
        status TEXT,
        can_teach TEXT,
        wants_to_learn TEXT,
        badge TEXT,
        added_at TEXT NOT NULL
      )
    ''');
    print('✅ Discover Users table created');

    print('✅ All tables created successfully!');
  }

  // ========== USER OPERATIONS ==========

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    try {
      await db.insert(
        AppConstants.usersTable,
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ User inserted: ${user.name}');
    } catch (e) {
      print('❌ Error inserting user: $e');
    }
  }

  Future<UserModel?> getUser(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.usersTable,
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      if (result.isNotEmpty) {
        print('✅ User found: ${result.first['name']}');
        return UserModel.fromMap(result.first);
      }
      print('⚠️ User not found: $userId');
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    try {
      final result = await db.query(AppConstants.usersTable);
      print('✅ Retrieved ${result.length} users');
      return result.map((map) => UserModel.fromMap(map)).toList();
    } catch (e) {
      print('❌ Error getting all users: $e');
      return [];
    }
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    try {
      await db.update(
        AppConstants.usersTable,
        user.toMap(),
        where: 'user_id = ?',
        whereArgs: [user.userId],
      );
      print('✅ User updated: ${user.name}');
    } catch (e) {
      print('❌ Error updating user: $e');
    }
  }

  Future<void> deleteUser(String userId) async {
    final db = await database;
    try {
      await db.delete(
        AppConstants.usersTable,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      print('✅ User deleted: $userId');
    } catch (e) {
      print('❌ Error deleting user: $e');
    }
  }

  // ========== SKILL OPERATIONS ==========

  Future<void> addUserSkill(
      String userId,
      String skillName,
      String skillType,
      String? level,
      ) async {
    final db = await database;
    try {
      await db.insert(AppConstants.skillsTable, {
        'user_id': userId,
        'skill_name': skillName,
        'skill_type': skillType,
        'level': level,
        'created_at': DateTime.now().toIso8601String(),
      });
      print('✅ Skill added: $skillName');
    } catch (e) {
      print('❌ Error adding skill: $e');
    }
  }

  Future<List<String>> getUserSkills(String userId, String skillType) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.skillsTable,
        where: 'user_id = ? AND skill_type = ?',
        whereArgs: [userId, skillType],
      );
      final skills = result.map((map) => map['skill_name'] as String).toList();
      print('✅ Retrieved ${skills.length} $skillType skills for $userId');
      return skills;
    } catch (e) {
      print('❌ Error getting skills: $e');
      return [];
    }
  }

  Future<void> deleteSkill(int skillId) async {
    final db = await database;
    try {
      await db.delete(
        AppConstants.skillsTable,
        where: 'id = ?',
        whereArgs: [skillId],
      );
      print('✅ Skill deleted');
    } catch (e) {
      print('❌ Error deleting skill: $e');
    }
  }

  // ========== REQUEST OPERATIONS ==========

  Future<void> insertRequest(RequestModel request) async {
    final db = await database;
    try {
      // Insert main request
      await db.insert(
        AppConstants.requestsTable,
        request.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Insert skills
      for (var skill in request.canTeach) {
        await db.insert(AppConstants.requestSkillsTable, {
          'request_id': request.requestId,
          'skill_name': skill,
          'skill_type': 'teach',
        });
      }

      for (var skill in request.wantsToLearn) {
        await db.insert(AppConstants.requestSkillsTable, {
          'request_id': request.requestId,
          'skill_name': skill,
          'skill_type': 'learn',
        });
      }

      print('✅ Request inserted: ${request.requestId}');
    } catch (e) {
      print('❌ Error inserting request: $e');
    }
  }

  Future<List<RequestModel>> getUserRequests(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.requestsTable,
        where: 'to_user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );

      List<RequestModel> requests = [];
      for (var map in result) {
        final request = RequestModel.fromMap(map);
        final canTeach =
        await _getRequestSkills(request.requestId, 'teach');
        final wantsToLearn =
        await _getRequestSkills(request.requestId, 'learn');
        request.canTeach = canTeach;
        request.wantsToLearn = wantsToLearn;
        requests.add(request);
      }

      print('✅ Retrieved ${requests.length} requests for $userId');
      return requests;
    } catch (e) {
      print('❌ Error getting requests: $e');
      return [];
    }
  }

  Future<List<String>> _getRequestSkills(
      String requestId,
      String skillType,
      ) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.requestSkillsTable,
        where: 'request_id = ? AND skill_type = ?',
        whereArgs: [requestId, skillType],
      );
      return result.map((map) => map['skill_name'] as String).toList();
    } catch (e) {
      print('❌ Error getting request skills: $e');
      return [];
    }
  }

  Future<void> updateRequestStatus(
      String requestId,
      String newStatus,
      ) async {
    final db = await database;
    try {
      await db.update(
        AppConstants.requestsTable,
        {
          'status': newStatus,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'request_id = ?',
        whereArgs: [requestId],
      );
      print('✅ Request status updated: $newStatus');
    } catch (e) {
      print('❌ Error updating request status: $e');
    }
  }

  Future<void> deleteRequest(String requestId) async {
    final db = await database;
    try {
      // Delete skills first
      await db.delete(
        AppConstants.requestSkillsTable,
        where: 'request_id = ?',
        whereArgs: [requestId],
      );
      // Delete request
      await db.delete(
        AppConstants.requestsTable,
        where: 'request_id = ?',
        whereArgs: [requestId],
      );
      print('✅ Request deleted: $requestId');
    } catch (e) {
      print('❌ Error deleting request: $e');
    }
  }

  // ========== CHAT OPERATIONS ==========

  Future<void> insertChat(ChatModel chat) async {
    final db = await database;
    try {
      await db.insert(
        AppConstants.chatsTable,
        chat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ Chat inserted');
    } catch (e) {
      print('❌ Error inserting chat: $e');
    }
  }

  Future<List<ChatModel>> getChatsBetweenUsers(
      String userId1,
      String userId2,
      ) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.chatsTable,
        where:
        '(sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?)',
        whereArgs: [userId1, userId2, userId2, userId1],
        orderBy: 'timestamp ASC',
      );

      final chats = result.map((map) => ChatModel.fromMap(map)).toList();
      print('✅ Retrieved ${chats.length} chats between $userId1 and $userId2');
      return chats;
    } catch (e) {
      print('❌ Error getting chats: $e');
      return [];
    }
  }

  Future<List<ConversationModel>> getUserConversations(String userId) async {
    final db = await database;
    try {
      final result = await db.query(
        AppConstants.conversationCacheTable,
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'last_timestamp DESC',
      );

      final conversations =
      result.map((map) => ConversationModel.fromMap(map)).toList();
      print('✅ Retrieved ${conversations.length} conversations for $userId');
      return conversations;
    } catch (e) {
      print('❌ Error getting conversations: $e');
      return [];
    }
  }

  Future<void> markChatAsRead(String chatId) async {
    final db = await database;
    try {
      await db.update(
        AppConstants.chatsTable,
        {'is_read': 1},
        where: 'chat_id = ?',
        whereArgs: [chatId],
      );
      print('✅ Chat marked as read');
    } catch (e) {
      print('❌ Error marking chat as read: $e');
    }
  }

  Future<void> deleteChat(String chatId) async {
    final db = await database;
    try {
      await db.delete(
        AppConstants.chatsTable,
        where: 'chat_id = ?',
        whereArgs: [chatId],
      );
      print('✅ Chat deleted');
    } catch (e) {
      print('❌ Error deleting chat: $e');
    }
  }

  // ========== DISCOVER OPERATIONS ==========

  Future<void> insertDiscoverUser(DiscoverUserModel user) async {
    final db = await database;
    try {
      await db.insert(
        AppConstants.discoverUsersTable,
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ Discover user inserted: ${user.name}');
    } catch (e) {
      print('❌ Error inserting discover user: $e');
    }
  }

  Future<List<DiscoverUserModel>> getDiscoverUsers() async {
    final db = await database;
    try {
      final result = await db.query(AppConstants.discoverUsersTable);
      final users =
      result.map((map) => DiscoverUserModel.fromMap(map)).toList();
      print('✅ Retrieved ${users.length} discover users');
      return users;
    } catch (e) {
      print('❌ Error getting discover users: $e');
      return [];
    }
  }

  Future<void> clearDiscoverCache() async {
    final db = await database;
    try {
      await db.delete(AppConstants.discoverUsersTable);
      print('✅ Discover cache cleared');
    } catch (e) {
      print('❌ Error clearing discover cache: $e');
    }
  }

  // ========== UTILITY OPERATIONS ==========

  Future<void> clearAllData() async {
    final db = await database;
    try {
      await db.delete(AppConstants.chatsTable);
      await db.delete(AppConstants.requestSkillsTable);
      await db.delete(AppConstants.requestsTable);
      await db.delete(AppConstants.skillsTable);
      await db.delete(AppConstants.conversationCacheTable);
      await db.delete(AppConstants.discoverUsersTable);
      await db.delete(AppConstants.usersTable);
      print('✅ All data cleared');
    } catch (e) {
      print('❌ Error clearing data: $e');
    }
  }

  Future<int> getDatabaseSize() async {
    final db = await database;
    int totalRecords = 0;
    try {
      totalRecords += (await db.rawQuery('SELECT COUNT(*) FROM ${AppConstants.usersTable}'))
          .first
          .values
          .first as int;
      totalRecords += (await db.rawQuery('SELECT COUNT(*) FROM ${AppConstants.chatsTable}'))
          .first
          .values
          .first as int;
      totalRecords += (await db.rawQuery('SELECT COUNT(*) FROM ${AppConstants.requestsTable}'))
          .first
          .values
          .first as int;
      print('✅ Total records in database: $totalRecords');
      return totalRecords;
    } catch (e) {
      print('❌ Error getting database size: $e');
      return 0;
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('✅ Database closed');
    }
  }
}