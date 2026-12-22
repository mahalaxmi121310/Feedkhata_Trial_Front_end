import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_card.dart';
import 'party_avatar.dart';

/// Prototype `tile()` row: avatar, bold title + caption, right-aligned
/// value with an optional tag underneath. Min height 56.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.avatarName,
    this.avatarEmoji,
    this.leading,
    this.trailingText,
    this.trailingColor,
    this.trailingTag,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String title;
  final String? subtitle;

  /// Initial shown in the avatar. Ignored when [avatarEmoji] or [leading] set.
  final String? avatarName;
  final String? avatarEmoji;
  final Widget? leading;
  final String? trailingText;
  final Color? trailingColor;
  final Widget? trailingTag;

  /// Replaces [trailingText]/[trailingTag] entirely.
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lead = leading ??
        (avatarEmoji != null || avatarName != null
            ? PartyAvatar(name: avatarName ?? title, emoji: avatarEmoji)
            : null);
    final right = trailing ??
        (trailingText == null && trailingTag == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (trailingText != null)
                    Text(
                      trailingText!,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: trailingColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  if (trailingTag != null) ...[
                    const SizedBox(height: 4),
                    trailingTag!,
                  ],
                ],
              ));

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              if (lead != null) ...[lead, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (right != null) ...[const SizedBox(width: 12), right],
            ],
          ),
        ),
      ),
    );
  }
}

/// Card holding a bold heading and a divided list of rows (prototype
/// `<div class="card"><div class="mid">Title</div>rows…</div>`).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.action,
    required this.children,
  });

  final String? title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final divider = AppColors.dividerOf(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) Divider(height: 1, color: divider),
          ],
        ],
      ),
    );
  }
}

/// Wraps one item of a long list so consecutive items read as a single card
/// with dividers (prototype lists inside one `.card`).
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.child,
  });

  final bool isFirst;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(AppCard.radius);
    final radius = BorderRadius.vertical(
      top: isFirst ? r : Radius.zero,
      bottom: isLast ? r : Radius.zero,
    );
    final side = BorderSide(color: AppColors.dividerOf(context));
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: radius,
        boxShadow: isLast ? AppColors.cardShadow(context) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: isLast ? null : Border(bottom: side),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
