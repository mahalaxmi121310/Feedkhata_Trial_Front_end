import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// 40px pastel tile showing a name's initial or an emoji (prototype `.av`).
class PartyAvatar extends StatelessWidget {
  const PartyAvatar({super.key, this.name, this.emoji, this.size = 40});

  final String? name;
  final String? emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name?.trim() ?? '';
    final glyph = emoji ??
        (trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first))
            .toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.avatarColor(emoji ?? trimmed),
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: Text(
        glyph,
        style: TextStyle(
          color: AppColors.avatarInk,
          fontWeight: FontWeight.w800,
          fontSize: emoji != null ? size * 0.48 : size * 0.4,
        ),
      ),
    );
  }
}
