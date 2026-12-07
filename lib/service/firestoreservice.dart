import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutterapp/service/Exceptions/firestoreexception.dart';
import 'package:flutterapp/service/dto/comment.dart';
import 'package:flutterapp/service/dto/post.dart';
import 'package:flutterapp/service/dto/user.dart';

class Firestoreservice {
  final CollectionReference<Post> _postsRef = FirebaseFirestore.instance
      .collection('posts')
      .withConverter<Post>(
        fromFirestore: (snapshot, _) => Post.fromFirestore(snapshot),
        toFirestore: (post, _) => post.toFirestore(),
      );

  final CollectionReference<UserDto> _usersRef = FirebaseFirestore.instance
      .collection('users')
      .withConverter<UserDto>(
        fromFirestore: (snapshot, _) => UserDto.fromFirestore(snapshot),
        toFirestore: (user, _) => user.toFirestore(),
      );

  CollectionReference<Comment> _commentsRef(String postId) {
    return _postsRef
        .doc(postId)
        .collection('comments')
        .withConverter<Comment>(
          fromFirestore: (snapshot, _) => Comment.fromFirestore(snapshot),
          toFirestore: (comment, _) => comment.toFirestore(),
        );
  }

  Stream<List<Post>> getPostsStream() {
    return _postsRef
        .orderBy('timeStamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Comment>> getCommentsStream(String postId) {
    return _commentsRef(postId)
        .orderBy('timeStamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> sendPost({
    required UserDto? userDto,
    required String text,
  }) async {
    final trimmedText = text.trim();

    if (trimmedText.isEmpty) {
      throw const FirestoreException('Post cannot be empty.');
    }
    if (trimmedText.length > 780) {
      throw const FirestoreException(
        'Post is too long! Keep it under 780 characters.',
      );
    }
    if (userDto == null) {
      throw const FirestoreException(
        'Could not send post, no user was found. Please log in again.',
      );
    }

    try {
      await _postsRef.add(
        Post(
          numberOfComments: 0,
          likes: const [],
          name: userDto.name,
          text: trimmedText,
          timeStamp: DateTime.now(),
          userFromUserTableId: userDto.id ?? userDto.uid,
          userId: userDto.uid,
          useremail: userDto.email,
          username: userDto.username,
        ),
      );
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const FirestoreException(
            'You do not have permission to publish a post.',
          );
        case 'unavailable':
          throw const FirestoreException(
            'Network error. Please check your internet connection.',
          );
        default:
          throw FirestoreException(
            'Could not send post: ${e.message ?? e.code}',
          );
      }
    } on FirestoreException {
      rethrow;
    } catch (_) {
      throw const FirestoreException(
        'Could not send post for an unknown reason, please try again.',
      );
    }
  }

  Future<void> likePost(String postId, String useremail) async {
    final docRef = _postsRef.doc(postId);
    final postSnapshot = await docRef.get();
    if (!postSnapshot.exists) return;

    final List<String> likes = postSnapshot.data()?.likes ?? [];

    if (likes.contains(useremail)) {
      await docRef.update({
        'likes': FieldValue.arrayRemove([useremail]),
      });
    } else {
      await docRef.update({
        'likes': FieldValue.arrayUnion([useremail]),
      });
    }
  }

  Future<void> sendComment({
    required String postId,
    required UserDto? userDto,
    required String text,
  }) async {
    final trimmedText = text.trim();

    if (postId.trim().isEmpty) {
      throw const FirestoreException(
        'Could not send comment: invalid post reference.',
      );
    }
    if (trimmedText.isEmpty) {
      throw const FirestoreException('Comment cannot be empty.');
    }
    if (trimmedText.length > 780) {
      throw const FirestoreException(
        'Comment is too long! Keep it under 780 characters.',
      );
    }
    if (userDto == null) {
      throw const FirestoreException(
        'Could not send comment, no user was found. Please log in again.',
      );
    }

    try {
      await _commentsRef(postId).add(
        Comment(
          numberOfReplies: 0,
          likes: const [],
          name: userDto.name,
          text: trimmedText,
          timeStamp: DateTime.now(),
          userFromUserTableId: userDto.id ?? userDto.uid,
          userId: userDto.uid,
          useremail: userDto.email,
          username: userDto.username,
        ),
      );

      await _postsRef.doc(postId).update({
        'NumberOfComments': FieldValue.increment(1),
      });
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const FirestoreException(
            'You do not have permission to post a comment.',
          );
        case 'not-found':
          throw const FirestoreException(
            'The post you are trying to comment on no longer exists.',
          );
        case 'unavailable':
          throw const FirestoreException(
            'Network error. Please check your internet connection.',
          );
        default:
          throw FirestoreException(
            'Could not send comment: ${e.message ?? e.code}',
          );
      }
    } on FirestoreException {
      rethrow;
    } catch (_) {
      throw const FirestoreException(
        'Could not send comment for an unknown reason, please try again.',
      );
    }
  }

  Future<void> createUser({
    required String uid,
    required String email,
    required String name,
    required String username,
  }) async {
    await _usersRef.add(
      UserDto(
        totalLikes: 0,
        uid: uid,
        email: email,
        name: name,
        username: username,
      ),
    );
  }

  Future<UserDto?> getUser(String uid) async {
    final snapshot = await _usersRef
        .where('UID', isEqualTo: uid)
        .limit(1)
        .get();
    return snapshot.docs.isEmpty ? null : snapshot.docs.first.data();
  }
}
