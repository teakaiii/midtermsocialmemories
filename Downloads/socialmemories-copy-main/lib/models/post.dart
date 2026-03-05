import 'package:cloud_firestore/cloud_firestore.dart';

/// Post model representing a memory post
class PostModel {

  const PostModel({
    required this.id,
    required this.userId,
    required this.username,
    this.userProfileImage,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.likesCount,
    required this.commentsCount,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from map
  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userProfileImage: map['userProfileImage'],
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      likesCount: map['likesCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  /// Create from Firestore document
  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return PostModel.fromMap(data).copyWith(id: doc.id);
  }
  final String id;
  final String userId;
  final String username;
  final String? userProfileImage;
  final String title;
  final String content;
  final String? imageUrl;
  final double latitude;
  final double longitude;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Create a copy with updated fields
  PostModel copyWith({
    String? id,
    String? userId,
    String? username,
    String? userProfileImage,
    String? title,
    String? content,
    String? imageUrl,
    double? latitude,
    double? longitude,
    int? likesCount,
    int? commentsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );

  /// Convert to map for storage
  Map<String, dynamic> toMap() => {
      'id': id,
      'userId': userId,
      'username': username,
      'userProfileImage': userProfileImage,
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() => toMap();

  @override
  String toString() => 'PostModel(id: $id, title: $title, userId: $userId)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
