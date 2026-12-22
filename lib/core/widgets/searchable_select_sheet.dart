import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import 'empty_state.dart';
import 'search_field.dart';

/// Bottom sheet with search for picking a customer, supplier, product, etc.
class SearchableSelectSheet<T> extends StatefulWidget {
  const SearchableSelectSheet({
    super.key,
    required this.title,
    required this.items,
    required this.labelOf,
    this.subtitleOf,
    this.selected,
    this.searchHint = AppStrings.searchHint,
    this.listHeader,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<T> items;
  final String Function(T item) labelOf;
  final String Function(T item)? subtitleOf;
  final T? selected;
  final String searchHint;

  /// Optional tile(s) above the searchable list (e.g. Walk-in).
  final Widget? listHeader;

  /// Optional action under the list (e.g. Add new customer).
  final String? actionLabel;
  final VoidCallback? onAction;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required String Function(T item) labelOf,
    String Function(T item)? subtitleOf,
    T? selected,
    String searchHint = AppStrings.searchHint,
    Widget? listHeader,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SearchableSelectSheet<T>(
        title: title,
        items: items,
        labelOf: labelOf,
        subtitleOf: subtitleOf,
        selected: selected,
        searchHint: searchHint,
        listHeader: listHeader,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  @override
  State<SearchableSelectSheet<T>> createState() =>
      _SearchableSelectSheetState<T>();
}

class _SearchableSelectSheetState<T> extends State<SearchableSelectSheet<T>> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<T> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items.where((item) {
      final label = widget.labelOf(item).toLowerCase();
      final subtitle = widget.subtitleOf?.call(item).toLowerCase() ?? '';
      return label.contains(q) || subtitle.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final height = MediaQuery.sizeOf(context).height * 0.75;

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.title, style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SearchField(
              controller: _searchController,
              hintText: widget.searchHint,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: filtered.isEmpty && widget.listHeader == null
                ? const EmptyState(
                    message: AppStrings.noResults,
                    icon: Icons.search_off,
                  )
                : ListView(
                    children: [
                      if (widget.listHeader != null) widget.listHeader!,
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: EmptyState(
                            message: AppStrings.noResults,
                            icon: Icons.search_off,
                          ),
                        )
                      else
                        for (var i = 0; i < filtered.length; i++) ...[
                          if (i > 0 || widget.listHeader != null)
                            const Divider(height: 1),
                          Builder(
                            builder: (context) {
                              final item = filtered[i];
                              final selected = widget.selected != null &&
                                  widget.selected == item;
                              return ListTile(
                                title: Text(widget.labelOf(item)),
                                subtitle: widget.subtitleOf != null
                                    ? Text(widget.subtitleOf!(item))
                                    : null,
                                selected: selected,
                                trailing: selected
                                    ? Icon(
                                        Icons.check,
                                        color: theme.colorScheme.primary,
                                      )
                                    : null,
                                onTap: () =>
                                    Navigator.of(context).pop(item),
                              );
                            },
                          ),
                        ],
                    ],
                  ),
          ),
          if (widget.actionLabel != null && widget.onAction != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: OutlinedButton.icon(
                  onPressed: () {
                    final action = widget.onAction!;
                    Navigator.of(context).pop();
                    WidgetsBinding.instance
                        .addPostFrameCallback((_) => action());
                  },
                  icon: const Icon(Icons.add),
                  label: Text(widget.actionLabel!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
