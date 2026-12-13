import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/service/Exceptions/firestoreexception.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:flutterapp/service/dto/comment.dart';
import 'package:flutterapp/service/dto/post.dart';
import 'package:flutterapp/service/dto/reply.dart';
import 'package:flutterapp/service/dto/replyto.dart';
import 'package:flutterapp/service/dto/user.dart';
import 'package:flutterapp/service/toastservice.dart';
import 'package:flutterapp/widgets/modal/guestrestrictionmodal.dart';
import 'package:flutterapp/widgets/modal/restrictionmodal.dart';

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

  CollectionReference<Reply> _repliesRef(String postId, String commentId) {
    return _commentsRef(postId)
        .doc(commentId)
        .collection('replys')
        .withConverter<Reply>(
          fromFirestore: (snapshot, _) => Reply.fromFirestore(snapshot),
          toFirestore: (reply, _) => reply.toFirestore(),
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

  Stream<List<Reply>> getRepliesStream(String postId, String commentId) {
    return _repliesRef(postId, commentId)
        .orderBy('timeStamp', descending: false)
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

  Future<void> likeComment(
    String postId,
    String commentId,
    String useremail,
  ) async {
    if (postId.trim().isEmpty || commentId.trim().isEmpty) {
      throw const FirestoreException(
        'Could not like comment: invalid reference.',
      );
    }
    if (useremail.trim().isEmpty) {
      throw const FirestoreException(
        'Could not like comment, no user was found. Please log in again.',
      );
    }

    try {
      final docRef = _commentsRef(postId).doc(commentId);
      final commentSnapshot = await docRef.get();
      if (!commentSnapshot.exists) return;

      final List<String> likes = commentSnapshot.data()?.likes ?? [];

      if (likes.contains(useremail)) {
        await docRef.update({
          'likes': FieldValue.arrayRemove([useremail]),
        });
      } else {
        await docRef.update({
          'likes': FieldValue.arrayUnion([useremail]),
        });
      }
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const FirestoreException(
            'You do not have permission to like this comment.',
          );
        case 'not-found':
          throw const FirestoreException(
            'The comment you are trying to like no longer exists.',
          );
        case 'unavailable':
          throw const FirestoreException(
            'Network error. Please check your internet connection.',
          );
        default:
          throw FirestoreException(
            'Could not like comment: ${e.message ?? e.code}',
          );
      }
    } on FirestoreException {
      rethrow;
    } catch (_) {
      throw const FirestoreException(
        'Could not like comment for an unknown reason, please try again.',
      );
    }
  }

  Future<void> likeReply(
    String postId,
    String commentId,
    String replyId,
    String useremail,
  ) async {
    if (postId.trim().isEmpty ||
        commentId.trim().isEmpty ||
        replyId.trim().isEmpty) {
      throw const FirestoreException(
        'Could not like reply: invalid reference.',
      );
    }
    if (useremail.trim().isEmpty) {
      throw const FirestoreException(
        'Could not like reply, no user was found. Please log in again.',
      );
    }

    try {
      final docRef = _repliesRef(postId, commentId).doc(replyId);
      final replySnapshot = await docRef.get();
      if (!replySnapshot.exists) return;

      final List<String> likes = replySnapshot.data()?.likes ?? [];

      if (likes.contains(useremail)) {
        await docRef.update({
          'likes': FieldValue.arrayRemove([useremail]),
        });
      } else {
        await docRef.update({
          'likes': FieldValue.arrayUnion([useremail]),
        });
      }
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const FirestoreException(
            'You do not have permission to like this reply.',
          );
        case 'not-found':
          throw const FirestoreException(
            'The reply you are trying to like no longer exists.',
          );
        case 'unavailable':
          throw const FirestoreException(
            'Network error. Please check your internet connection.',
          );
        default:
          throw FirestoreException(
            'Could not like reply: ${e.message ?? e.code}',
          );
      }
    } on FirestoreException {
      rethrow;
    } catch (_) {
      throw const FirestoreException(
        'Could not like reply for an unknown reason, please try again.',
      );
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

  Future<void> sendReply({
    required String postId,
    required String commentId,
    required UserDto? userDto,
    required String text,
    required ReplyTo replyTo,
  }) async {
    final trimmedText = text.trim();

    if (postId.trim().isEmpty || commentId.trim().isEmpty) {
      throw const FirestoreException(
        'Could not send reply: invalid post or comment reference.',
      );
    }
    if (trimmedText.isEmpty) {
      throw const FirestoreException('Reply cannot be empty.');
    }
    if (trimmedText.length > 780) {
      throw const FirestoreException(
        'Reply is too long! Keep it under 780 characters.',
      );
    }
    if (userDto == null) {
      throw const FirestoreException(
        'Could not send reply, no user was found. Please log in again.',
      );
    }

    try {
      await _repliesRef(postId, commentId).add(
        Reply(
          numberOfReplies: 0,
          likes: const [],
          name: userDto.name,
          text: trimmedText,
          timeStamp: DateTime.now(),
          userFromUserTableId: userDto.id ?? userDto.uid,
          userId: userDto.uid,
          useremail: userDto.email,
          username: userDto.username,
          replyTo: ReplyTo(
            userId: replyTo.userId,
            userName: replyTo.userName,
            userUsername: replyTo.userUsername,
            textToReplyTo: replyTo.textToReplyTo,
            postId: postId,
            commentId: commentId,
            replyId: replyTo.replyId,
          ),
        ),
      );

      await _commentsRef(postId).doc(commentId).update({
        'NumberOfReplys': FieldValue.increment(1),
      });
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const FirestoreException(
            'You do not have permission to post a reply.',
          );
        case 'not-found':
          throw const FirestoreException(
            'The comment you are trying to reply to no longer exists.',
          );
        case 'unavailable':
          throw const FirestoreException(
            'Network error. Please check your internet connection.',
          );
        default:
          throw FirestoreException(
            'Could not send reply: ${e.message ?? e.code}',
          );
      }
    } on FirestoreException {
      rethrow;
    } catch (_) {
      throw const FirestoreException(
        'Could not send reply for an unknown reason, please try again.',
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

  Future<void> runIfAuthorized(
    BuildContext context,
    FutureOr<void> Function() action,
  ) async {
    if (Authorized.isGuest) {
      showDialog(
        context: context,
        barrierColor: AppColors.modalBarrier,
        builder: (context) => const Guestrestrictionmodal(),
      );
    } else if (!Authorized.isAuthenticated) {
      showDialog(
        context: context,
        barrierColor: AppColors.modalBarrier,
        builder: (context) => const Restrictionmodal(),
      );
    } else {
      await action();
    }
  }

  Future<bool> submitWithUser({
    required BuildContext context,
    required String successMessage,
    required String errorMessage,
    required Future<void> Function(UserDto? userDto) action,
    bool closeOnSuccess = true,
  }) async {
    bool succeeded = false;
    await runIfAuthorized(context, () async {
      succeeded = await Toastservice().useToast(
        context,
        successMessage,
        errorMessage,
        () async {
          final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
          final userDto = await getUser(uid);
          await action(userDto);
        },
        closeOnSuccess: closeOnSuccess,
      );
    });
    return succeeded;
  }

  Future<UserDto?> getUser(String uid) async {
    final snapshot = await _usersRef
        .where('UID', isEqualTo: uid)
        .limit(1)
        .get();
    return snapshot.docs.isEmpty ? null : snapshot.docs.first.data();
  }
}
