import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// App bar with the brand gradient and rounded bottom corners,
/// as in the prototype header. Drop-in for [AppBar].
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.bottom,
    this.automaticallyImplyLeading = true,
    this.centerTitle,
    this.toolbarHeight,
  });

  /// Prototype header "＋" button (replaces floating action buttons).
  static Widget addAction({
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: const Text(
        '＋',
        style: TextStyle(color: Colors.white, fontSize: 22, height: 1),
      ),
    );
  }

  final Widget? title;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final bool automaticallyImplyLeading;
  final bool? centerTitle;
  final double? toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(
        (toolbarHeight ?? kToolbarHeight) +
            (bottom?.preferredSize.height ?? 0) +
            8,
      );

  @override
  Widget build(BuildContext context) {
    // Same gradient in light and dark mode, as in the prototype `.hd`.
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x44089BB5),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
        gradient: AppColors.brandGradient,
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AppBar(
          title: title,
          actions: actions,
          leading: leading,
          bottom: bottom,
          automaticallyImplyLeading: automaticallyImplyLeading,
          centerTitle: centerTitle,
          toolbarHeight: toolbarHeight,
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: const RoundedRectangleBorder(),
        ),
      ),
    );
  }
}
