import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/reply.dart';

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      child: Text(
        reply.text,
        key: Appkeys.replyText,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        softWrap: true,
      ),
    );
  }
}
