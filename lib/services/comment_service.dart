import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/comment.dart';

class CommentService {
  // Enhancement 3: Render all comments based on each post
  Future<List<Comment>> getCommentsByPost(int postId) async {
    final uri = Uri.parse('$host/comments/post/$postId');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List commentsJson = data['comments'] ?? [];
      return commentsJson.map((c) => Comment.fromJson(c)).toList();
    }
    return [];
  }

  // Enhancement 3: Add comments on each post
  Future<Comment?> addComment(int postId, int userId, String body) async {
    final uri = Uri.parse('$host/comments/add');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'body': body,
        'postId': postId,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Comment.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}