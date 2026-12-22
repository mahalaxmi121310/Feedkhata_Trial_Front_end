import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Lime rounded-square logo tile with the 🌾 mark (prototype splash/login).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 88, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: glow
            ? const [BoxShadow(color: Color(0x33000000), blurRadius: 16)]
            : null,
      ),
      child: Text('🌾', style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
