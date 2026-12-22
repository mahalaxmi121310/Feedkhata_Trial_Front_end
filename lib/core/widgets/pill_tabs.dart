import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pill-shaped segmented switcher (prototype `.tabs`).
class PillTabs<T> extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final List<T> values;
  final String Function(T value) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return _PillTrack(
      labels: [for (final v in values) labelOf(v)],
      selectedIndex: values.indexOf(selected),
      onTap: enabled ? (i) => onChanged(values[i]) : null,
    );
  }
}

/// [PillTabs] driven by the nearest [DefaultTabController], for use with a
/// [TabBarView] in the body instead of a [TabBar] in the app bar.
class PillTabBar extends StatelessWidget {
  const PillTabBar({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => _PillTrack(
        labels: labels,
        selectedIndex: controller.index,
        onTap: controller.animateTo,
      ),
    );
  }
}

class _PillTrack extends StatelessWidget {
  const _PillTrack({
    required this.labels,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final card = AppColors.cardOf(context);
    final text = Theme.of(context).colorScheme.onSurface;
    return Opacity(
      opacity: onTap == null ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.dividerOf(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selectedIndex,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap == null ? null : () => onTap!(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: i == selectedIndex ? card : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: i == selectedIndex
                              ? AppColors.primaryLight
                              : text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
