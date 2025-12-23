// File: lib/screens/Main/chat.dart
// INTEGRATED WITH OFFLINE DATABASE

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';
import '/models/database_model.dart';
import '/services/dbhelper.dart';
import '/services/auth_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;
  final TextEditingController _messageController = TextEditingController();

  final DatabaseHelper _db = DatabaseHelper();
  final AuthService _auth = AuthService();

  List<ConversationModel> conversations = [];
  List<ChatModel> currentChatMessages = [];
  String? selectedChatOtherId;
  String? selectedChatName;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _loadConversations();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    try {
      if (_auth.currentUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final convs = await _db.getUserConversations(_auth.currentUser!.userId);
      setState(() {
        conversations = convs;
        isLoading = false;
      });
      print('✅ Loaded ${convs.length} conversations');
    } catch (e) {
      print('❌ Error loading conversations: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadChatMessages(String otherId) async {
    try {
      if (_auth.currentUser == null) return;

      final messages = await _db.getChatsBetweenUsers(
        _auth.currentUser!.userId,
        otherId,
      );

      setState(() {
        currentChatMessages = messages;
      });
      print('✅ Loaded ${messages.length} messages');
    } catch (e) {
      print('❌ Error loading messages: $e');
    }
  }

  Future<void> _sendMessage(String message) async {
    try {
      if (_auth.currentUser == null || selectedChatOtherId == null) return;

      final chatMessage = ChatModel(
        chatId: const Uuid().v4(),
        senderId: _auth.currentUser!.userId,
        senderName: _auth.currentUser!.name,
        senderImage: _auth.currentUser!.profileImage,
        receiverId: selectedChatOtherId!,
        receiverName: selectedChatName ?? 'Unknown',
        message: message,
        timestamp: DateTime.now(),
        isRead: false,
        messageType: 'text',
      );

      await _db.insertChat(chatMessage);
      _messageController.clear();
      _loadChatMessages(selectedChatOtherId!);

      print('✅ Message sent');
    } catch (e) {
      print('❌ Error sending message: $e');
    }
  }

  Future<void> _addSampleChats() async {
    try {
      if (_auth.currentUser == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')),
        );
        return;
      }

      final sampleChats = [
        ChatModel(
          chatId: const Uuid().v4(),
          senderId: 'user1',
          senderName: 'Alex Chen',
          senderImage: 'https://via.placeholder.com/100',
          receiverId: _auth.currentUser!.userId,
          receiverName: _auth.currentUser!.name,
          message: 'Hi! How are you?',
          timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
          isRead: true,
          messageType: 'text',
        ),
        ChatModel(
          chatId: const Uuid().v4(),
          senderId: _auth.currentUser!.userId,
          senderName: _auth.currentUser!.name,
          senderImage: _auth.currentUser!.profileImage,
          receiverId: 'user1',
          receiverName: 'Alex Chen',
          message: 'I\'m doing great! Ready for the session?',
          timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
          isRead: true,
          messageType: 'text',
        ),
        ChatModel(
          chatId: const Uuid().v4(),
          senderId: 'user2',
          senderName: 'Sam Rivera',
          senderImage: 'https://via.placeholder.com/100',
          receiverId: _auth.currentUser!.userId,
          receiverName: _auth.currentUser!.name,
          message: 'Thanks for teaching me Guitar basics! 🎸',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: false,
          messageType: 'text',
        ),
      ];

      for (var chat in sampleChats) {
        await _db.insertChat(chat);
      }

      _loadConversations();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample chats added')),
      );
      print('✅ Sample chats added');
    } catch (e) {
      print('❌ Error adding sample chats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -60,
          child: AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                  40 * sin(_bgController.value * 2 * 3.14159),
                  60 * cos(_bgController.value * 2 * 3.14159),
                ),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.purpleAccent.withOpacity(0.25),
                        Colors.purpleAccent.withOpacity(0.05),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        selectedChatOtherId == null
            ? _buildChatsList()
            : _buildChatDetail(),
      ],
    );
  }

  Widget _buildChatsList() {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Messages',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chat with your skill swap partners',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search chats...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                  BorderSide(color: Colors.grey.shade300, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.purpleAccent,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.purpleAccent,
                ),
              ),
            ),
          if (!isLoading && conversations.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No chats yet',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _addSampleChats,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                      ),
                      child: const Text('Load Sample Chats'),
                    ),
                  ],
                ),
              ),
            ),
          if (!isLoading && conversations.isNotEmpty)
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final conv = conversations[index];
                  return _buildChatTile(conv);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChatTile(ConversationModel conv) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedChatOtherId = conv.otherUserId;
          selectedChatName = conv.otherUserName;
        });
        _loadChatMessages(conv.otherUserId);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade50,
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: conv.otherUserImage != null
                      ? NetworkImage(conv.otherUserImage!)
                      : null,
                  child: conv.otherUserImage == null
                      ? const Icon(Icons.person)
                      : null,
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        conv.otherUserName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        conv.lastTimestamp != null
                            ? _formatTime(conv.lastTimestamp!)
                            : '',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          conv.lastMessage ?? 'No messages',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (conv.unreadCount > 0)
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.purpleAccent,
                          ),
                          child: Center(
                            child: Text(
                              '${conv.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatDetail() {
    final conv = conversations.firstWhere(
          (c) => c.otherUserId == selectedChatOtherId,
      orElse: () => ConversationModel(
        userId: _auth.currentUser?.userId ?? '',
        otherUserId: selectedChatOtherId ?? '',
        otherUserName: selectedChatName ?? 'Unknown',
      ),
    );

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      selectedChatOtherId = null;
                      selectedChatName = null;
                    });
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                ),
                CircleAvatar(
                  radius: 24,
                  backgroundImage: conv.otherUserImage != null
                      ? NetworkImage(conv.otherUserImage!)
                      : null,
                  child: conv.otherUserImage == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conv.otherUserName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const Text(
                      'Online',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.call, color: Colors.purpleAccent),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.videocam, color: Colors.purpleAccent),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: currentChatMessages.isEmpty
                ? Center(
              child: Text(
                'No messages yet',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: currentChatMessages.length,
              itemBuilder: (context, index) {
                final msg = currentChatMessages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.add, color: Colors.purpleAccent),
                  splashRadius: 24,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Colors.purpleAccent,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Colors.purpleAccent, Colors.purple],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purpleAccent.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: IconButton(
                    onPressed: () {
                      if (_messageController.text.isNotEmpty) {
                        _sendMessage(_messageController.text);
                      }
                    },
                    icon: const Icon(Icons.send, color: Colors.white),
                    splashRadius: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatModel msg) {
    bool isOwn = msg.senderId == _auth.currentUser?.userId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
        isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isOwn) const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment:
              isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isOwn
                        ? Colors.purpleAccent
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    msg.message,
                    style: TextStyle(
                      color: isOwn ? Colors.white : Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(msg.timestamp),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (isOwn) const SizedBox(width: 8),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
