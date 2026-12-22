import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'animated_entrance.dart';

/// Filter chip (prototype `.chip` / `.chip.on` with the brand gradient).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.onDeleted,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Optional emoji / short text before the label.
  final String? leading;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Theme.of(context).colorScheme.onSurface;
    final shape = BorderRadius.circular(20);
    return PressScale(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 40),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.brandGradient : null,
          color: selected ? null : AppColors.cardOf(context),
          borderRadius: shape,
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.dividerOf(context),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: onDeleted == null ? 16 : 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    Text(leading!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                  ],
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                  if (onDeleted != null)
                    IconButton(
                      onPressed: onDeleted,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close, size: 16, color: fg),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrolling chip row (prototype `.chips`).
class PillChipRow extends StatelessWidget {
  const PillChipRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            children[i],
          ],
        ],
      ),
    );
  }
}
