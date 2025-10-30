// ignore_for_file: unnecessary_cast

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationsCenter extends StatelessWidget {
  final String? currentUserId; // Optional: filter by user if you want

  const NotificationsCenter({super.key, this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('notifications')
        .orderBy('createdAt', descending: true);

    final stream = currentUserId == null
        ? query.snapshots()
        : query.where('toUserId', isEqualTo: currentUserId).snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications Center'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF7B61FF),
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text('No notifications found'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final m = docs[i].data() as Map<String, dynamic>;
              final read = (m['read'] ?? false) as bool;
              final createdAt = (m['createdAt'] as Timestamp?)?.toDate();
              final meta = (m['meta'] ?? {}) as Map<String, dynamic>;
              final route = meta['route'] as String?;

              return ListTile(
                tileColor: read ? null : const Color(0xFFE9E4FF),
                leading: Icon(
                  _iconForType(m['type'] ?? 'in_app'),
                  color:
                      read ? Colors.grey : const Color(0xFF7B61FF), // Babyama tone
                ),
                title: Text(
                  m['title'] ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(m['message'] ?? ''),
                trailing: Text(
                  createdAt == null
                      ? ''
                      : "${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')} | ${createdAt.day}/${createdAt.month}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () async {
                  // mark as read
                  await docs[i].reference.update({'read': true});
                  // deep-link if meta has route
                  if (route != null && context.mounted) {
                    context.go(route);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  IconData _iconForType(String t) {
    switch (t) {
      case 'payment':
        return Icons.payments_outlined;
      case 'appointment':
        return Icons.event_available_outlined;
      case 'system':
        return Icons.security_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }
}
