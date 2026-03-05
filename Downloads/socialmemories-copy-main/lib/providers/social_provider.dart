import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/user.dart';
import '../services/social_service.dart';

/// Provider for managing social features
class SocialProvider extends ChangeNotifier {
  final SocialService _socialService = SocialService();
  
  List<CommentModel> _comments = [];
  List<PostModel> _likedPosts = [];
  int _userPostCount = 0;
  int _followersCount = 0;
  int _followingCount = 0;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CommentModel> get comments => _comments;
  List<PostModel> get likedPosts => _likedPosts;
  int get userPostCount => _userPostCount;
  int get followersCount => _followersCount;
  int get followingCount => _followingCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load follow stats for a user
  Future<void> loadFollowStats(String userId) async {
    _setLoading(true);
    try {
      final followers = await _socialService.getFollowers(userId);
      final following = await _socialService.getFollowing(userId);
      _followersCount = followers.length;
      _followingCount = following.length;
      _setError(null);
    } catch (e) {
      _setError('Failed to load follow stats: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load comments for a post
  Future<void> loadPostComments(String postId) async {
    _setLoading(true);
    try {
      _comments = await _socialService.getComments(postId);
      _setError(null);
    } catch (e) {
      _setError('Failed to load comments: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Add a comment to a post
  Future<void> addComment({
    required String postId,
    required String userId,
    required String username,
    required String content,
    String? userProfileImage,
  }) async {
    _setLoading(true);
    try {
      await _socialService.addComment(
        postId: postId,
        userId: userId,
        username: username,
        content: content,
        userProfileImage: userProfileImage,
      );
      await loadPostComments(postId);
    } catch (e) {
      _setError('Failed to add comment: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId, String postId) async {
    _setLoading(true);
    try {
      await _socialService.deleteComment(commentId, postId);
      _comments.removeWhere((comment) => comment.id == commentId);
      _setError(null);
    } catch (e) {
      _setError('Failed to delete comment: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Follow a user
  Future<void> followUser(String followerId, String followingId) async {
    _setLoading(true);
    try {
      await _socialService.followUser(followerId, followingId);
      _followersCount++;
      _setError(null);
    } catch (e) {
      _setError('Failed to follow user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Unfollow a user
  Future<void> unfollowUser(String followerId, String followingId) async {
    _setLoading(true);
    try {
      await _socialService.unfollowUser(followerId, followingId);
      if (_followersCount > 0) _followersCount--;
      _setError(null);
    } catch (e) {
      _setError('Failed to unfollow user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Check if following a user
  Future<bool> isFollowing(String followerId, String followingId) async {
    try {
      return await _socialService.isFollowing(followerId, followingId);
    } catch (e) {
      _setError('Failed to check follow status: $e');
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _setError(null);
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
