import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import 'animated_entrance.dart';

/// Gradient hero card with the lime orb (prototype `.card.hero`).
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  static const double radius = 20;

  /// Text colour for `.hero .lbl`.
  static const Color labelColor = Color(0xFFE8FFF5);

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final card = Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: shape,
        boxShadow: const [
          BoxShadow(
            color: Color(0x470891B2),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: IgnorePointer(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lime.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: Colors.white),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return card;
    return PressScale(child: card);
  }
}

/// `.hero .lbl` — small light-mint caption.
class HeroLabel extends StatelessWidget {
  const HeroLabel(this.text, {super.key, this.maxLines = 2});

  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: HeroCard.labelColor, fontSize: 12),
    );
  }
}

/// `.hero .mid` — bold title.
class HeroTitle extends StatelessWidget {
  const HeroTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

/// `.hero .big` — large figure. Pass [amount] for a counting-up rupee value
/// or [text] for anything else (e.g. stock quantity).
class HeroValue extends StatelessWidget {
  const HeroValue({super.key, this.amount, this.text, this.fontSize = 24})
      : assert(amount != null || text != null);

  final num? amount;
  final String? text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget fit(String s) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(s, maxLines: 1, style: style),
        );
    if (amount == null) return fit(text!);
    return CountUp(
      value: amount!,
      builder: (context, v) => fit(CurrencyFormatter.format(v)),
    );
  }
}
