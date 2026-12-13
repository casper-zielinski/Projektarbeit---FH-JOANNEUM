import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';
import 'package:flutterapp/constants/appkeys.dart';
import 'package:flutterapp/constants/textconstants.dart';
import 'package:flutterapp/service/firestoreservice.dart';
import 'package:flutterapp/service/toastservice.dart';
import 'package:flutterapp/widgets/postfeed/profileinfo.dart';
import 'package:flutterapp/widgets/rectangleiconbutton.dart';

class Poster extends StatefulWidget {
  final User? user;
  const Poster({super.key, required this.user});

  @override
  State<Poster> createState() => _PosterState();
}

class _PosterState extends State<Poster> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: "");
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Appkeys.poster,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [
          Row(
            spacing: 12,
            children: [
              Profileinfo(
                userName:
                    widget.user?.displayName ??
                    Textconstants.usernamePlaceholder,
                displayName:
                    widget.user?.displayName ??
                    Textconstants.displaynamePlaceholder,
                hideName: true,
              ),
              Expanded(
                child: TextField(
                  key: Appkeys.posterTextField,
                  controller: _textController,
                  minLines: 1,
                  maxLines: 8,
                  cursorColor: AppColors.info,
                  decoration: InputDecoration(
                    hintText: "Whats happening...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Icon(Icons.image),
              Icon(Icons.gif),
              Icon(Icons.emoji_emotions),
              Icon(Icons.location_on),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _textController,
                  builder: (context, value, child) {
                    return RectangleIconbutton(
                      key: Appkeys.posterSubmitButton,
                      buttonColor: value.text.isNotEmpty
                          ? AppColors.info
                          : AppColors.secondary,
                      icon: Icon(Icons.email, size: 20),
                      onPressed: () async {
                        if (value.text.isNotEmpty) {
                          final success = await Toastservice().useToast(
                            context,
                            "Post send successfully",
                            "Error sending Post",
                            () async {
                              await Firestoreservice().sendPost(
                                userDto: await Firestoreservice().getUser(
                                  widget.user?.uid ?? "",
                                ),
                                text: value.text,
                              );
                            },
                          );
                          if (success && mounted) {
                            _textController.clear();
                          }
                        }
                      },
                      padding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      constraints: const BoxConstraints(),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
