import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class ApiService {
  final String baseUrl = "https://jsonplaceholder.typicode.com/posts";

  // CREATE
  Future<Post?> createPost(String title, String body) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"title": title, "body": body, "userId": 1}),
      );

      if (response.statusCode == 201) {
        return Post.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // UPDATE
  Future<Post?> updatePost(int id, String title, String body) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/1"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": 1,
          "title": title,
          "body": body,
          "userId": 1,
        }),
      );

      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // DELETE
  Future<bool> deletePost(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/$id"));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
