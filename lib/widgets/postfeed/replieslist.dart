import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/service/dto/reply.dart';
import 'package:flutterapp/service/firestoreservice.dart';
import 'package:flutterapp/widgets/postfeed/emptystate.dart';
import 'package:flutterapp/widgets/postfeed/singlereply.dart';

class RepliesList extends StatefulWidget {
  final String postId;
  final String commentId;

  const RepliesList({
    super.key,
    required this.postId,
    required this.commentId,
  });

  @override
  State<RepliesList> createState() => _RepliesListState();
}

class _RepliesListState extends State<RepliesList> {
  late Stream<List<Reply>> _repliesStream;

  @override
  void initState() {
    super.initState();
    _repliesStream = Firestoreservice().getRepliesStream(
      widget.postId,
      widget.commentId,
    );
  }

  @override
  void didUpdateWidget(covariant RepliesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId ||
        oldWidget.commentId != widget.commentId) {
      _repliesStream = Firestoreservice().getRepliesStream(
        widget.postId,
        widget.commentId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Reply>>(
      stream: _repliesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Error loading replies',
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
          );
        }

        final replies = snapshot.data ?? [];
        if (replies.isEmpty) {
          return const EmptyState(text: 'No Replies');
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: replies.length,
          itemBuilder: (context, index) {
            return SingleReply(
              reply: replies[index],
              postId: widget.postId,
              commentId: widget.commentId,
            );
          },
        );
      },
    );
  }
}
