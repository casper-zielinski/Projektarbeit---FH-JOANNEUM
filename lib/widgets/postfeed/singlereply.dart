import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:flutterapp/service/dto/reply.dart';
import 'package:flutterapp/service/dto/replyto.dart';
import 'package:flutterapp/service/firestoreservice.dart';
import 'package:flutterapp/widgets/modal/guestrestrictionmodal.dart';
import 'package:flutterapp/widgets/modal/replymodal.dart';
import 'package:flutterapp/widgets/modal/restrictionmodal.dart';
import 'package:flutterapp/widgets/postfeed/postactionbutton.dart';
import 'package:flutterapp/widgets/postfeed/profileinfo.dart';
import 'package:timeago/timeago.dart' as timeago;

class SingleReply extends StatelessWidget {
  final Reply reply;
  final String postId;
  final String commentId;

  const SingleReply({
    super.key,
    required this.reply,
    required this.postId,
    required this.commentId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(width: 1.5, color: AppColors.borderSecondary),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Profileinfo(
                key: Appkeys.replyAuthorProfileName,
                displayName: reply.name.isNotEmpty ? reply.name : '?',
                userName: reply.username,
              ),
              const Icon(
                Icons.arrow_right,
                size: 22,
                color: AppColors.textPrimary,
              ),
              Profileinfo(
                key: Appkeys.replyTargetProfileName,
                displayName: reply.replyTo.userName.isNotEmpty
                    ? reply.replyTo.userName
                    : '?',
                userName: reply.replyTo.userUsername,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  reply.text,
                  key: Appkeys.replyText,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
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
                timeago.format(reply.timeStamp),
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
                      reply.likes.length.toString(),
                      key: Appkeys.replyLikeCount,
                    ),
                    PostActionButton(
                      icon: Icons.thumb_up,
                      key: Appkeys.replyLikeButton,
                      color:
                          reply.likes.contains(
                            FirebaseAuth.instance.currentUser?.email,
                          )
                          ? AppColors.primaryBlue
                          : null,
                      onPressed: () async {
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
                          await Firestoreservice().likeReply(
                            postId,
                            commentId,
                            reply.id ?? '',
                            FirebaseAuth.instance.currentUser?.email ?? '',
                          );
                        }
                      },
                    ),
                  ],
                ),
                PostActionButton(
                  icon: Icons.chat_bubble,
                  key: Appkeys.replyCommentButton,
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
                    } else {
                      showDialog(
                        context: context,
                        barrierColor: AppColors.modalBarrier,
                        builder: (context) => Replymodal(
                          postId: postId,
                          commentId: commentId,
                          replyTo: ReplyTo(
                            userId: reply.userId,
                            userName: reply.name,
                            userUsername: reply.username,
                            textToReplyTo: reply.text,
                            postId: postId,
                            commentId: commentId,
                            replyId: reply.id,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
