import 'package:flutter/material.dart';

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final Widget? trailing;

  StickyHeaderDelegate({required this.title, this.trailing});

  @override
  double get minExtent => 44.0;

  @override
  double get maxExtent => 44.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 44.0,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
              color: theme.colorScheme.primary,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyHeaderDelegate oldDelegate) {
    return oldDelegate.title != title || oldDelegate.trailing != trailing;
  }
}

