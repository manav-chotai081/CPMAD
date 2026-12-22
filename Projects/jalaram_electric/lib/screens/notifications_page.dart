import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/auth_state.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!isLoggedIn.value || uid == null) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('notifications'))),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sign in required', style: TextStyle(color: cs.onSurface)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/signin'),
                child: Text(tr('sign_in')),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(tr('notifications'))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('notifications')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load notifications.',
                style: TextStyle(color: Colors.red.shade700),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text(
                tr('no_notifications'),
                style: TextStyle(color: cs.onSurface),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notification = docs[index].data();
              final unread = (notification['read'] as bool?) != true;
              return Card(
                color: unread
                    ? cs.primary.withValues(alpha: 0.08)
                    : Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: cs.onSurface.withValues(alpha: 0.16)),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: navyBlue,
                    child: Icon(
                      unread
                          ? Icons.notifications_active
                          : Icons.notifications_none,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    (notification['title'] as String?) ?? 'Notification',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    (notification['body'] as String?) ?? '',
                    style: TextStyle(color: cs.onSurface.withValues(alpha: 0.75)),
                  ),
                  trailing: unread
                      ? TextButton(
                          onPressed: () =>
                              docs[index].reference.update({'read': true}),
                          child: const Text('Mark read'),
                        )
                      : const Icon(
                          Icons.check_circle_outline,
                          color: Colors.grey,
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
