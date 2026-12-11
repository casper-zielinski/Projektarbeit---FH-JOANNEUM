import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';

class EmptyState extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;

  const EmptyState({
    super.key,
    required this.text,
    this.padding = const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
