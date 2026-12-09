import 'package:flutter/material.dart';
import '../models/comment_item.dart';
import '../services/comments_service.dart';

class PostCommentsScreen extends StatefulWidget {
  final CommentsService? commentsService;

  const PostCommentsScreen({super.key, this.commentsService});

  @override
  State<PostCommentsScreen> createState() => _PostCommentsScreenState();
}

class _PostCommentsScreenState extends State<PostCommentsScreen> {
  late CommentsService _service;
  final TextEditingController _nameController = TextEditingController(text: 'John Doe');
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _service = widget.commentsService ?? MockFirestoreCommentsService();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment() {
    final name = _nameController.text.trim();
    final text = _commentController.text.trim();
    if (name.isEmpty || text.isEmpty) return;

    _service.addComment(name, text);
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Discussions'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Original Post Card
          Card(
            margin: const EdgeInsets.all(12),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.teal,
                        child: Icon(Icons.flutter_dash, color: Colors.white),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mobile Development Club',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text('Posted 2 hours ago', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Excited to launch our semester project on Cloud Firestore real-time streams! Drop your thoughts and suggestions below.',
                    style: TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.comment, size: 20, color: Colors.teal),
                SizedBox(width: 8),
                Text(
                  'Real-Time Comments',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          const Divider(),

          // Comments List via StreamBuilder
          Expanded(
            child: StreamBuilder<List<CommentItem>>(
              stream: _service.getCommentsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final comments = snapshot.data ?? [];
                if (comments.isEmpty) {
                  return const Center(
                    child: Text('No comments yet. Be the first to reply!'),
                  );
                }

                return ListView.builder(
                  key: const Key('comments_list_view'),
                  itemCount: comments.length,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemBuilder: (context, index) {
                    final item = comments[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade100,
                          child: Text(
                            item.userName.isNotEmpty ? item.userName[0].toUpperCase() : '?',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                        ),
                        title: Text(item.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(item.content),
                        trailing: IconButton(
                          key: Key('delete_comment_${item.id}'),
                          icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                          onPressed: () => _service.deleteComment(item.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Input form for comment
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('comment_input_field'),
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                      onSubmitted: (_) => _submitComment(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const Key('post_comment_button'),
                    icon: const Icon(Icons.send, color: Colors.teal),
                    onPressed: _submitComment,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

