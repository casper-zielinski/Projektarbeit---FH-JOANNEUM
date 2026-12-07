import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/service/dto/authorized.dart';
import 'package:flutterapp/service/dto/post.dart';
import 'package:flutterapp/service/firestoreservice.dart';
import 'package:flutterapp/widgets/modal/commentmodal.dart';
import 'package:flutterapp/widgets/modal/guestrestrictionmodal.dart';
import 'package:flutterapp/widgets/modal/restrictionmodal.dart';
import 'package:flutterapp/widgets/postfeed/commentslist.dart';
import 'package:flutterapp/widgets/postfeed/postactionbutton.dart';
import 'package:flutterapp/widgets/postfeed/profileinfo.dart';
import 'package:timeago/timeago.dart' as timeago;

class Singlepost extends StatefulWidget {
  final Post post;
  final bool showBorder;
  const Singlepost({super.key, required this.post, required this.showBorder});

  @override
  State<Singlepost> createState() => _SinglepostState();
}

class _SinglepostState extends State<Singlepost> {
  bool _showComments = false;

  void _toggleComments() {
    setState(() => _showComments = !_showComments);
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Container(
      margin: EdgeInsets.all(0),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: widget.showBorder
            ? Border(bottom: BorderSide(width: 2, color: AppColors.border))
            : null,
      ),
      child: Column(
        spacing: 10,
        children: [
          Row(
            children: [
              Profileinfo(displayName: post.name, userName: post.username),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  post.text,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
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
                timeago.format(post.timeStamp),
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(post.likes.length.toString()),
                  PostActionButton(
                    icon: Icons.thumb_up,
                    key: Appkeys.likeButton,
                    color:
                        post.likes.contains(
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
                        await Firestoreservice().likePost(
                          post.id ?? "",
                          FirebaseAuth.instance.currentUser?.email ?? "",
                        );
                      }
                    },
                  ),
                ],
              ),
              PostActionButton(icon: Icons.repeat),
              PostActionButton(
                icon: Icons.chat_bubble,
                key: Appkeys.commentButton,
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
                    showDialog(
                      context: context,
                      barrierColor: AppColors.modalBarrier,
                      builder: (context) => Commentmodal(post: post),
                    );
                  }
                },
              ),
              PostActionButton(icon: Icons.visibility),
              PostActionButton(icon: Icons.bookmark_add),
              PostActionButton(icon: Icons.save_alt),
            ],
          ),
          InkWell(
            key: Appkeys.toggleCommentsButton,
            borderRadius: BorderRadius.circular(8),
            onTap: _toggleComments,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Text(
                    _showComments ? "Hide Comments" : "Show Comments",
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Badge(
                    backgroundColor: AppColors.info,
                    label: Text(
                      post.numberOfComments.toString(),
                      key: Appkeys.commentCountBadge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Transform.rotate(
                      angle: _showComments ? math.pi : 0,
                      child: const Icon(
                        Icons.arrow_drop_down_circle_outlined,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showComments && (post.id?.isNotEmpty ?? false))
            CommentsList(postId: post.id!),
        ],
      ),
    );
  }
}
