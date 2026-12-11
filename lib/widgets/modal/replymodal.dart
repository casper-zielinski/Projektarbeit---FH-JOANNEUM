import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/service/dto/replyto.dart';
import 'package:flutterapp/service/firestoreservice.dart';
import 'package:flutterapp/service/toastservice.dart';
import 'package:flutterapp/widgets/rectangleiconbutton.dart';

class Replymodal extends StatefulWidget {
  final String postId;
  final String commentId;
  final ReplyTo replyTo;

  const Replymodal({
    super.key,
    required this.postId,
    required this.commentId,
    required this.replyTo,
  });

  @override
  State<Replymodal> createState() => _ReplymodalState();
}

class _ReplymodalState extends State<Replymodal> {
  final _textController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String _initialOf(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  Future<void> _submitReply() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final success = await Toastservice().useToast(
      context,
      'Reply sent successfully',
      'Error sending reply',
      () async {
        final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
        final userDto = await Firestoreservice().getUser(uid);
        await Firestoreservice().sendReply(
          postId: widget.postId,
          commentId: widget.commentId,
          userDto: userDto,
          text: text,
          replyTo: widget.replyTo,
        );
      },
      closeOnSuccess: true,
    );

    if (mounted) {
      if (success) {
        _textController.clear();
      }
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserName = FirebaseAuth.instance.currentUser?.displayName ?? '';

    return Dialog(
      key: Appkeys.replyModal,
      backgroundColor: AppColors.modalBackground,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                children: [
                  const Text(
                    'Reply',
                    style: TextStyle(
                      color: AppColors.modalTitle,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.modalTitle),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.avatarPlaceholder,
                          child: Text(
                            _initialOf(widget.replyTo.userName),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: AppColors.modalBorder,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  widget.replyTo.userName,
                                  style: const TextStyle(
                                    color: AppColors.modalTitle,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  widget.replyTo.userUsername,
                                  style: const TextStyle(
                                    color: AppColors.modalHint,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              widget.replyTo.textToReplyTo,
                              style: const TextStyle(
                                color: AppColors.modalText,
                                fontSize: 14,
                              ),
                              softWrap: true,
                            ),
                            Text(
                              'Replying to ${widget.replyTo.userName}',
                              style: const TextStyle(
                                color: AppColors.modalHint,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.avatarPlaceholder,
                    child: Text(
                      _initialOf(currentUserName),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      key: Appkeys.replyModalTextField,
                      controller: _textController,
                      minLines: 2,
                      maxLines: 6,
                      style: const TextStyle(color: AppColors.modalText),
                      cursorColor: AppColors.info,
                      decoration: const InputDecoration(
                        hintText: 'Write a reply...',
                        hintStyle: TextStyle(color: AppColors.modalHint),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: AppColors.modalBorder, thickness: 1),
              Row(
                spacing: 8,
                children: [
                  const Icon(
                    Icons.image,
                    color: AppColors.modalLabel,
                    size: 20,
                  ),
                  const Icon(Icons.gif, color: AppColors.modalLabel, size: 20),
                  const Icon(
                    Icons.emoji_emotions,
                    color: AppColors.modalLabel,
                    size: 20,
                  ),
                  const Icon(
                    Icons.location_on,
                    color: AppColors.modalLabel,
                    size: 20,
                  ),
                  const Spacer(),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _textController,
                    builder: (context, value, child) {
                      final canSubmit =
                          value.text.trim().isNotEmpty && !_isSubmitting;
                      return RectangleIconbutton(
                        key: Appkeys.replyModalSubmitButton,
                        buttonColor: canSubmit
                            ? AppColors.info
                            : AppColors.modalButtonDisabled,
                        icon: Icon(
                          Icons.email,
                          size: 20,
                          color: canSubmit
                              ? Colors.black
                              : AppColors.modalButtonDisabledText,
                        ),
                        onPressed: canSubmit ? _submitReply : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        constraints: const BoxConstraints(),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
