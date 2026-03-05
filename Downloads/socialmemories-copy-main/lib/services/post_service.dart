import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post.dart';
import 'firebase_service.dart';

/// Service for managing memory posts in Firestore
class PostService {
  final FirebaseService _firebaseService = FirebaseService.instance;

  /// Get all posts from Firestore
  Future<List<PostModel>> getAllPosts() async {
    try {
      final snapshot = await _firebaseService.postsCollection
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => PostModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch posts: $e');
    }
  }

  /// Get posts for a specific user
  Future<List<PostModel>> getUserPosts(String userId) async {
    try {
      final snapshot = await _firebaseService.postsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => PostModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user posts: $e');
    }
  }

  /// Create a new post in Firestore
  Future<void> createPost(PostModel post) async {
    try {
      await _firebaseService.postsCollection.add(post.toFirestore());
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  /// Delete a post
  Future<void> deletePost(String postId) async {
    try {
      await _firebaseService.postsCollection.doc(postId).delete();
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }

  /// Update a post
  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    try {
      await _firebaseService.postsCollection.doc(postId).update({
        ...data,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  /// Like a post
  Future<void> likePost(String postId, String userId) async {
    try {
      // Add to likes collection
      await _firebaseService.likesCollection.add({
        'postId': postId,
        'userId': userId,
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Increment likes count on post
      await _firebaseService.postsCollection.doc(postId).update({
        'likesCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to like post: $e');
    }
  }

  /// Unlike a post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      // Remove from likes collection
      final likesSnapshot = await _firebaseService.likesCollection
          .where('postId', isEqualTo: postId)
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in likesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Decrement likes count on post
      await _firebaseService.postsCollection.doc(postId).update({
        'likesCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw Exception('Failed to unlike post: $e');
    }
  }

  /// Check if a post is liked by a user
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      final likesSnapshot = await _firebaseService.likesCollection
          .where('postId', isEqualTo: postId)
          .where('userId', isEqualTo: userId)
          .get();

      return likesSnapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check if post is liked: $e');
    }
  }
}
