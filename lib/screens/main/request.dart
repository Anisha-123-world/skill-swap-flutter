// File: lib/screens/Main/request.dart
// INTEGRATED WITH OFFLINE DATABASE

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';
import '/models/database_model.dart';
import '/services/dbhelper.dart';
import '/services/auth_service.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;

  final DatabaseHelper _db = DatabaseHelper();
  final AuthService _auth = AuthService();

  List<RequestModel> receivedRequests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _loadRequests();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    try {
      if (_auth.currentUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final requests = await _db.getUserRequests(_auth.currentUser!.userId);
      setState(() {
        receivedRequests = requests;
        isLoading = false;
      });
      print('✅ Loaded ${requests.length} requests');
    } catch (e) {
      print('❌ Error loading requests: $e');
      setState(() => isLoading = false);
    }
  }

  // Add sample requests for testing
  Future<void> _addSampleRequests() async {
    try {
      if (_auth.currentUser == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')),
        );
        return;
      }

      final sampleRequests = [
        RequestModel(
          requestId: const Uuid().v4(),
          fromUserId: 'user1',
          fromUserName: 'Emma Wilson',
          fromUserImage: 'https://via.placeholder.com/100',
          toUserId: _auth.currentUser!.userId,
          toUserName: _auth.currentUser!.name,
          canTeach: ['Graphic Design', 'UI/UX'],
          wantsToLearn: ['Python', 'Web Development'],
          status: 'pending',
          createdAt: DateTime.now(),
        ),
        RequestModel(
          requestId: const Uuid().v4(),
          fromUserId: 'user2',
          fromUserName: 'Marcus Johnson',
          fromUserImage: 'https://via.placeholder.com/100',
          toUserId: _auth.currentUser!.userId,
          toUserName: _auth.currentUser!.name,
          canTeach: ['Guitar', 'Music Theory'],
          wantsToLearn: ['Photography'],
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ];

      for (var req in sampleRequests) {
        await _db.insertRequest(req);
      }

      _loadRequests();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample requests added')),
      );
      print('✅ Sample requests added');
    } catch (e) {
      print('❌ Error adding sample requests: $e');
    }
  }

  Future<void> _acceptRequest(String requestId, int index) async {
    try {
      await _db.updateRequestStatus(requestId, 'accepted');
      setState(() {
        final oldReq = receivedRequests[index];
        receivedRequests[index] = RequestModel(
            requestId: oldReq.requestId,
            fromUserId: oldReq.fromUserId,
            fromUserName: oldReq.fromUserName,
            fromUserImage: oldReq.fromUserImage,
            toUserId: oldReq.toUserId,
            toUserName: oldReq.toUserName,
            canTeach: oldReq.canTeach,
            wantsToLearn: oldReq.wantsToLearn,
            status: 'accepted',
            createdAt: oldReq.createdAt
        );
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Request accepted!')),
      );
      print('✅ Request accepted: $requestId');
    } catch (e) {
      print('❌ Error accepting request: $e');
    }
  }

  Future<void> _declineRequest(String requestId, int index) async {
    try {
      await _db.deleteRequest(requestId);
      setState(() {
        receivedRequests.removeAt(index);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request declined')),
      );
      print('✅ Request declined: $requestId');
    } catch (e) {
      print('❌ Error declining request: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animated Background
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

        // Main Content
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Requests',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Skill swap requests',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Loading indicator
              if (isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.purpleAccent,
                    ),
                  ),
                ),

              // Empty state
              if (!isLoading && receivedRequests.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.mail_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No requests yet',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _addSampleRequests,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                          ),
                          child: const Text('Load Sample Requests'),
                        ),
                      ],
                    ),
                  ),
                ),

              // Requests List
              if (!isLoading && receivedRequests.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: receivedRequests.length,
                    itemBuilder: (context, index) {
                      final request = receivedRequests[index];
                      return _buildRequestCard(request, index);
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(RequestModel request, int index) {
    bool isPending = request.status == 'pending';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPending
                ? [Colors.white, Colors.grey.shade50]
                : [Colors.green.shade50, Colors.green.shade100.withOpacity(0.3)],
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: request.fromUserImage != null
                      ? NetworkImage(request.fromUserImage!)
                      : null,
                  child: request.fromUserImage == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.fromUserName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(request.createdAt),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPending)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Pending',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  )
                else
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Accepted',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Skills Exchange Info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Can offer:',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children:
                        request.canTeach.take(2).map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.purpleAccent.withOpacity(0.2),
                              border: Border.all(
                                color: Colors.purpleAccent,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                color: Colors.purpleAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wants:',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children:
                        request.wantsToLearn.take(2).map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              border: Border.all(
                                color: Colors.blue,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Accept/Decline buttons (only for pending)
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _declineRequest(request.requestId, index),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Colors.red,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'Decline',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _acceptRequest(request.requestId, index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
