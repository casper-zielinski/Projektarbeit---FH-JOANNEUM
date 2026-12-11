import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:flutterapp/service/dto/comment.dart';
import 'package:flutterapp/service/dto/replyto.dart';
import 'package:flutterapp/widgets/modal/guestrestrictionmodal.dart';
import 'package:flutterapp/widgets/modal/replymodal.dart';
import 'package:flutterapp/widgets/modal/restrictionmodal.dart';
import 'package:flutterapp/widgets/postfeed/postactionbutton.dart';
import 'package:flutterapp/widgets/postfeed/profileinfo.dart';
import 'package:flutterapp/widgets/postfeed/replieslist.dart';
import 'package:timeago/timeago.dart' as timeago;

class SingleComment extends StatefulWidget {
  final Comment comment;
  final String postId;

  const SingleComment({
    super.key,
    required this.comment,
    required this.postId,
  });

  @override
  State<SingleComment> createState() => _SingleCommentState();
}

class _SingleCommentState extends State<SingleComment> {
  bool _showReplies = false;

  void _toggleReplies() {
    setState(() => _showReplies = !_showReplies);
  }

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(width: 1.5, color: AppColors.borderSecondary),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Flexible(
                child: Profileinfo(
                  key: Appkeys.commentProfileName,
                  displayName: comment.name.isNotEmpty ? comment.name : '?',
                  userName: comment.username,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  comment.text,
                  key: Appkeys.commentText,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                  softWrap: true,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                timeago.format(comment.timeStamp),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      comment.likes.length.toString(),
                      key: Appkeys.commentLikeCount,
                    ),
                    PostActionButton(
                      icon: Icons.thumb_up,
                      key: Appkeys.commentLikeButton,
                      color:
                          comment.likes.contains(
                            FirebaseAuth.instance.currentUser?.email,
                          )
                          ? AppColors.primaryBlue
                          : null,
                      onPressed: () {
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
                        }
                      },
                    ),
                  ],
                ),
                PostActionButton(
                  icon: Icons.chat_bubble,
                  key: Appkeys.commentReplyButton,
                  onPressed: () {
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
                    } else if (comment.id != null && comment.id!.isNotEmpty) {
                      showDialog(
                        context: context,
                        barrierColor: AppColors.modalBarrier,
                        builder: (context) => Replymodal(
                          postId: widget.postId,
                          commentId: comment.id!,
                          replyTo: ReplyTo(
                            userId: comment.userId,
                            userName: comment.name,
                            userUsername: comment.username,
                            textToReplyTo: comment.text,
                            postId: widget.postId,
                            commentId: comment.id,
                          ),
                        ),
                      );
                    }
                  },
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _toggleReplies,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Text(
                          _showReplies ? 'Hide Replies' : 'Show Replies',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Badge(
                          backgroundColor: AppColors.info,
                          label: Text(
                            comment.numberOfReplies.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Transform.rotate(
                            angle: _showReplies ? math.pi : 0,
                            child: const Icon(
                              Icons.arrow_drop_down_circle_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showReplies && (comment.id?.isNotEmpty ?? false))
            RepliesList(postId: widget.postId, commentId: comment.id!),
        ],
      ),
    );
  }
}
