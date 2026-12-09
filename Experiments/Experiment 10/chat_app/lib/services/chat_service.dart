import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' as fb_store;
import '../models/chat_message.dart';

abstract class ChatService {
  Stream<List<ChatMessage>> getMessagesStream();
  Future<void> sendMessage(String text, String sender);
  Future<void> editMessage(String messageId, String newText);
  Future<void> deleteMessage(String messageId);
}

/// ==========================================
/// REAL FIRESTORE REAL-TIME CHAT SERVICE
/// Streams messages live from Firestore
/// ==========================================
class RealFirestoreChatService implements ChatService {
  final fb_store.FirebaseFirestore _firestore = fb_store.FirebaseFirestore.instance;

  @override
  Stream<List<ChatMessage>> getMessagesStream() {
    return _firestore
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatMessage.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  @override
  Future<void> sendMessage(String text, String sender) async {
    final now = DateTime.now();
    await _firestore.collection('messages').add({
      'text': text,
      'sender': sender,
      'timestamp': now.toIso8601String(),
    });
  }

  @override
  Future<void> editMessage(String messageId, String newText) async {
    await _firestore.collection('messages').doc(messageId).update({
      'text': newText,
    });
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await _firestore.collection('messages').doc(messageId).delete();
  }
}

/// ==========================================
/// MOCK FIRESTORE SERVICE (For tests & fallback)
/// ==========================================
class MockFirestoreChatService implements ChatService {
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'msg_1',
      text: 'Hello, welcome to the real-time chat app!',
      sender: 'Teacher',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    ChatMessage(
      id: 'msg_2',
      text: 'Good morning! Excited for Cloud Firestore.',
      sender: 'Student',
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
  ];

  final StreamController<List<ChatMessage>> _controller =
      StreamController<List<ChatMessage>>.broadcast();

  MockFirestoreChatService() {
    _emit();
  }

  void _emit() {
    final sorted = List<ChatMessage>.from(_messages)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    _controller.add(sorted);
  }

  @override
  Stream<List<ChatMessage>> getMessagesStream() async* {
    final sorted = List<ChatMessage>.from(_messages)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    yield sorted;
    yield* _controller.stream;
  }

  @override
  Future<void> sendMessage(String text, String sender) async {
    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      sender: sender,
      timestamp: DateTime.now(),
    );
    _messages.add(newMsg);
    _emit();
  }

  @override
  Future<void> editMessage(String messageId, String newText) async {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      final old = _messages[index];
      _messages[index] = ChatMessage(
        id: old.id,
        text: newText,
        sender: old.sender,
        timestamp: old.timestamp,
      );
      _emit();
    }
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    _messages.removeWhere((m) => m.id == messageId);
    _emit();
  }
}
