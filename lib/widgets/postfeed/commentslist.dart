import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/comment.dart';
import 'package:flutterapp/service/firestoreservice.dart';

class CommentsList extends StatefulWidget {
  final String postId;

  const CommentsList({super.key, required this.postId});

  @override
  State<CommentsList> createState() => _CommentsListState();
}

class _CommentsListState extends State<CommentsList> {
  late Stream<List<Comment>> _commentsStream;

  @override
  void initState() {
    super.initState();
    _commentsStream = Firestoreservice().getCommentsStream(widget.postId);
  }

  @override
  void didUpdateWidget(covariant CommentsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) {
      _commentsStream = Firestoreservice().getCommentsStream(widget.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Comment>>(
      stream: _commentsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Error loading comments',
              style: TextStyle(color: AppColors.error, fontSize: 13),
            ),
          );
        }

        final comments = snapshot.data ?? [];
        if (comments.isEmpty) {
          return const Padding(
            key: Appkeys.noCommentsPlaceholder,
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No Comments',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          );
        }

        return ListView.builder(
          key: Appkeys.commentsList,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: comments.length,
          itemBuilder: (context, index) {
            final comment = comments[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Text(
                comment.text,
                key: Appkeys.commentText,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                softWrap: true,
              ),
            );
          },
        );
      },
    );
  }
}
