import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutterapp/constants/appcolors.dart';

class ToggleCountButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final int count;
  final bool isExpanded;
  final Key? badgeKey;
  final double iconSize;
  final EdgeInsetsGeometry padding;

  const ToggleCountButton({
    super.key,
    required this.text,
    required this.onTap,
    required this.count,
    this.isExpanded = false,
    this.badgeKey,
    this.iconSize = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
            Badge(
              backgroundColor: AppColors.info,
              label: Text(
                count.toString(),
                key: badgeKey,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: Transform.rotate(
                angle: isExpanded ? math.pi : 0,
                child: Icon(
                  Icons.arrow_drop_down_circle_outlined,
                  size: iconSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
