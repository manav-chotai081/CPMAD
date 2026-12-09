import 'dart:async';
import '../models/comment_item.dart';

abstract class CommentsService {
  Stream<List<CommentItem>> getCommentsStream();
  Future<void> addComment(String userName, String content);
  Future<void> deleteComment(String commentId);
}

class MockFirestoreCommentsService implements CommentsService {
  final List<CommentItem> _comments = [
    CommentItem(
      id: 'c1',
      userName: 'Rahul',
      content: 'This Flutter + Firebase architecture is awesome!',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    CommentItem(
      id: 'c2',
      userName: 'Priya',
      content: 'StreamBuilder makes real-time updates so simple to build.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  final StreamController<List<CommentItem>> _controller =
      StreamController<List<CommentItem>>.broadcast();

  void _emit() {
    final sorted = List<CommentItem>.from(_comments)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Newest first
    _controller.add(sorted);
  }

  @override
  Stream<List<CommentItem>> getCommentsStream() async* {
    final sorted = List<CommentItem>.from(_comments)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield sorted;
    yield* _controller.stream;
  }

  @override
  Future<void> addComment(String userName, String content) async {
    final newComment = CommentItem(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      userName: userName,
      content: content,
      createdAt: DateTime.now(),
    );
    _comments.add(newComment);
    _emit();
  }

  @override
  Future<void> deleteComment(String commentId) async {
    _comments.removeWhere((c) => c.id == commentId);
    _emit();
  }
}

