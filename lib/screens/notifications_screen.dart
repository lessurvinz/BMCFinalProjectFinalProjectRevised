import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Track which notification IDs we've already processed
  final Set<String> _processedNotificationIds = {};
  bool _isMarkingRead = false;

  // Mark unread notifications as read
  Future<void> _markNotificationsAsRead(List<QueryDocumentSnapshot> docs) async {
    // Prevent concurrent executions
    if (_isMarkingRead) return;

    final batch = _firestore.batch();
    final List<String> idsToProcess = [];

    for (var doc in docs) {
      // Only process if we haven't already processed this notification
      if (doc['isRead'] == false && !_processedNotificationIds.contains(doc.id)) {
        batch.update(doc.reference, {'isRead': true});
        idsToProcess.add(doc.id);
      }
    }

    if (idsToProcess.isEmpty) return;

    _isMarkingRead = true;

    // Add to processed set BEFORE the batch commit
    _processedNotificationIds.addAll(idsToProcess);

    try {
      await batch.commit();
    } catch (e) {
      // If failed, remove from processed set so we can retry
      _processedNotificationIds.removeAll(idsToProcess);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark notifications read: $e')),
        );
      }
    } finally {
      _isMarkingRead = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: _user == null
          ? const Center(child: Text('Please log in.'))
          : StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('notifications')
            .where('userId', isEqualTo: _user!.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('You have no notifications.'));
          }

          final docs = snapshot.data!.docs;

          // Check if there are any unread notifications that haven't been processed
          final hasUnprocessedUnread = docs.any((doc) =>
          doc['isRead'] == false && !_processedNotificationIds.contains(doc.id)
          );

          // Only mark as read if there are unprocessed unread notifications
          if (hasUnprocessedUnread && !_isMarkingRead) {
            // Use Future.microtask instead of addPostFrameCallback
            Future.microtask(() => _markNotificationsAsRead(docs));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final timestamp = (data['createdAt'] as Timestamp?);
              final formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yy hh:mm a').format(timestamp.toDate())
                  : '';

              // Check if this notification is in our processed set OR already read in Firestore
              final bool isUnread = data['isRead'] == false &&
                  !_processedNotificationIds.contains(doc.id);

              return ListTile(
                leading: isUnread
                    ? const Icon(Icons.circle, color: Colors.deepPurple, size: 12)
                    : const Icon(Icons.circle_outlined, color: Colors.grey, size: 12),
                title: Text(
                  data['title'] ?? 'No Title',
                  style: TextStyle(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text('${data['body'] ?? ''}\n$formattedDate'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}