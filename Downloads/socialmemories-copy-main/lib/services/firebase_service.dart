import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../firebase_options.dart';

/// Firebase service class to initialize and manage Firebase services
class FirebaseService {
  FirebaseService._();
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  /// Initialize Firebase services
  Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('Firebase initialized successfully');
    } catch (e) {
      print('Failed to initialize Firebase: $e');
      rethrow;
    }
  }

  /// Get FirebaseAuth instance
  FirebaseAuth get auth => FirebaseAuth.instance;

  /// Get Firestore instance
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Get FirebaseStorage instance
  FirebaseStorage get storage => FirebaseStorage.instance;

  /// Reference to users collection
  CollectionReference<Map<String, dynamic>> get usersCollection => 
      firestore.collection('users');

  /// Reference to posts collection
  CollectionReference<Map<String, dynamic>> get postsCollection => 
      firestore.collection('posts');

  /// Reference to comments collection
  CollectionReference<Map<String, dynamic>> get commentsCollection => 
      firestore.collection('comments');

  /// Reference to followers collection
  CollectionReference<Map<String, dynamic>> get followersCollection => 
      firestore.collection('followers');

  /// Reference to following collection
  CollectionReference<Map<String, dynamic>> get followingCollection => 
      firestore.collection('following');

  /// Reference to likes collection
  CollectionReference<Map<String, dynamic>> get likesCollection => 
      firestore.collection('likes');
}
