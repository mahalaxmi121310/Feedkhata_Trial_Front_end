import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_entrance.dart';

/// Row of quick-action tiles (prototype `.qa`): emoji in a lime tile + label.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key});

  static const _actions = <_QuickAction>[
    _QuickAction(label: AppStrings.newSale, emoji: '🧾', path: '/sales/new'),
    _QuickAction(
      label: AppStrings.newPurchase,
      emoji: '🚚',
      path: '/purchases/new',
    ),
    _QuickAction(
      label: AppStrings.addCustomer,
      emoji: '🧑‍🌾',
      path: '/more/customers/new',
    ),
    _QuickAction(label: AppStrings.addProduct, emoji: '📦', path: '/stock/new'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        const minWidth = 76.0;
        final fit = (constraints.maxWidth - gap * (_actions.length - 1)) /
            _actions.length;
        final width = fit < minWidth ? minWidth : fit;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (var i = 0; i < _actions.length; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                SizedBox(
                  width: width,
                  child: _QuickActionTile(action: _actions[i]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.emoji,
    required this.path,
  });

  final String label;
  final String emoji;
  final String path;
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final card = AppColors.cardOf(context);
    final shape = BorderRadius.circular(18);

    return PressScale(
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        decoration: BoxDecoration(
          color: card,
          borderRadius: shape,
          border: dark ? Border.all(color: AppColors.dividerDark) : null,
          boxShadow: dark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x1417251F),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(action.path),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        AppColors.lime.withValues(alpha: 0.55),
                        card,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      action.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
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
