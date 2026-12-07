import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:flutterapp/service/dto/comment.dart';
import 'package:flutterapp/widgets/modal/guestrestrictionmodal.dart';
import 'package:flutterapp/widgets/modal/restrictionmodal.dart';
import 'package:flutterapp/widgets/postfeed/postactionbutton.dart';
import 'package:flutterapp/widgets/postfeed/profileinfo.dart';
import 'package:timeago/timeago.dart' as timeago;

class SingleComment extends StatelessWidget {
  final Comment comment;
  final String postId;

  const SingleComment({
    super.key,
    required this.comment,
    required this.postId,
  });

  @override
  Widget build(BuildContext context) {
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
                    }
                  },
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        const Text(
                          'Show Replies',
                          style: TextStyle(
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
                          child: const Icon(
                            Icons.arrow_drop_down_circle_outlined,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
