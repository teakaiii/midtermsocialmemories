import '../models/user.dart';
import '../models/follow.dart';
import '../models/comment.dart';
import 'mock_data_service.dart';

/// Service for managing social features locally using MockDataService
class SocialService {
  final MockDataService _mockService = MockDataService();

  /// Follow a user
  Future<void> followUser(String followerId, String followingId) async {
    try {
      await _mockService.followUser(followerId, followingId);
    } catch (e) {
      throw Exception('Failed to follow user: $e');
    }
  }

  /// Unfollow a user
  Future<void> unfollowUser(String followerId, String followingId) async {
    try {
      await _mockService.unfollowUser(followerId, followingId);
    } catch (e) {
      throw Exception('Failed to unfollow user: $e');
    }
  }

  /// Check if current user follows another user
  Future<bool> isFollowing(String followerId, String followingId) async {
    try {
      return await _mockService.isFollowing(followerId, followingId);
    } catch (e) {
      throw Exception('Failed to check follow status: $e');
    }
  }

  /// Get user's followers
  Future<List<UserModel>> getFollowers(String userId) async {
    // Note: MockDataService returns int count in its simple form.
    // For local-only, we'll return an empty list or implement if needed.
    return [];
  }

  /// Get users that current user follows
  Future<List<UserModel>> getFollowing(String userId) async {
    return [];
  }

  /// Add comment to a post
  Future<void> addComment({
    required String postId,
    required String userId,
    required String username,
    required String content,
    String? userProfileImage,
  }) async {
    try {
      final comment = CommentModel(
        id: '',
        postId: postId,
        userId: userId,
        username: username,
        userProfileImage: userProfileImage,
        content: content,
        createdAt: DateTime.now(),
      );
      await _mockService.addComment(comment);
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId, String postId) async {
    try {
      await _mockService.deleteComment(commentId);
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }

  /// Get comments for a post
  Future<List<CommentModel>> getComments(String postId) async {
    try {
      return await _mockService.getPostComments(postId);
    } catch (e) {
      throw Exception('Failed to get comments: $e');
    }
  }

  /// Like a post
  Future<void> likePost(String postId, String userId) async {
    try {
      await _mockService.likePost(postId, userId);
    } catch (e) {
      throw Exception('Failed to like post: $e');
    }
  }

  /// Unlike a post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await _mockService.unlikePost(postId, userId);
    } catch (e) {
      throw Exception('Failed to unlike post: $e');
    }
  }

  /// Check if user liked a post
  Future<bool> isPostLiked(String postId, String userId) async {
    try {
      return await _mockService.isPostLiked(postId, userId);
    } catch (e) {
      throw Exception('Failed to check like status: $e');
    }
  }
}
