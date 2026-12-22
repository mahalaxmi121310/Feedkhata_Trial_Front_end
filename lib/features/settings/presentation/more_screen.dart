import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/presentation/auth_controller.dart';
import 'settings_providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(authControllerProvider.notifier).logout();
  }

  static const _items = <_MoreItem>[
    _MoreItem(
      label: AppStrings.customers,
      emoji: '🧑‍🌾',
      path: '/more/customers',
    ),
    _MoreItem(
      label: AppStrings.suppliers,
      emoji: '🚚',
      path: '/more/suppliers',
    ),
    _MoreItem(label: AppStrings.books, emoji: '📒', path: '/more/books'),
    _MoreItem(label: AppStrings.reports, emoji: '📊', path: '/more/reports'),
    _MoreItem(label: AppStrings.settings, emoji: '⚙️', path: '/more/settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(shopSettingsProvider).asData?.value;
    final shopName = settings?.name?.trim().isNotEmpty == true
        ? settings!.name!
        : AppStrings.appName;
    final owner = settings?.ownerName?.trim() ?? '';

    return Scaffold(
      appBar: GradientAppBar(title: const Text(AppStrings.more)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(shopSettingsProvider);
          await ref.read(shopSettingsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AnimatedEntrance(
              child: HeroCard(
                onTap: () => context.push('/more/settings'),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text('🌾', style: TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeroTitle(shopName),
                          if (owner.isNotEmpty) HeroLabel(owner),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedEntrance(
              index: 1,
              child: SectionCard(
                children: [
                  for (final item in _items)
                    ListRow(
                      title: item.label,
                      avatarEmoji: item.emoji,
                      trailing: Text(
                        '›',
                        style: TextStyle(
                          fontSize: 22,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      onTap: () => context.push(item.path),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: AppStrings.logout,
              destructive: true,
              onPressed: () => _logout(context, ref),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Text(
                AppStrings.appVersionLabel(AppConfig.appVersion),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreItem {
  const _MoreItem({
    required this.label,
    required this.emoji,
    required this.path,
  });

  final String label;
  final String emoji;
  final String path;
}
