import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/pill_tabs.dart';

/// Theme switcher as prototype pill tabs (System / Light / Dark).
class ThemeModeSection extends ConsumerWidget {
  const ThemeModeSection({super.key});

  static String _label(ThemeMode mode) => switch (mode) {
        ThemeMode.system => AppStrings.themeSystem,
        ThemeMode.light => AppStrings.themeLight,
        ThemeMode.dark => AppStrings.themeDark,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return LabeledField(
      label: AppStrings.appearance,
      child: PillTabs<ThemeMode>(
        values: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
        labelOf: _label,
        selected: themeMode,
        onChanged: (mode) =>
            ref.read(themeModeProvider.notifier).setMode(mode),
      ),
    );
  }
}
