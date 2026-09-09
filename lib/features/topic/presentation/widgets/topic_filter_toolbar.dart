import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_sort_option.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_visuals.dart';

class TopicFilterToolbar extends StatelessWidget {
  final String allCategoryLabel;
  final List<String> categories;
  final String selectedCategory;
  final TopicSortOption selectedSort;
  final List<Topic> topics;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<TopicSortOption> onSortChanged;

  const TopicFilterToolbar({
    super.key,
    required this.allCategoryLabel,
    required this.categories,
    required this.selectedCategory,
    required this.selectedSort,
    required this.topics,
    required this.onCategoryChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModernPopupField<String>(
            icon: selectedCategory == allCategoryLabel
                ? Icons.grid_view_rounded
                : iconForCategory(selectedCategory, topics),
            label: selectedCategory,
            items: categories,
            itemLabel: (value) => value,
            itemIcon: (value) => value == allCategoryLabel
                ? Icons.grid_view_rounded
                : iconForCategory(value, topics),
            onSelected: onCategoryChanged,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModernPopupField<TopicSortOption>(
            icon: Icons.sort_rounded,
            label: selectedSort.label,
            items: TopicSortOption.values,
            itemLabel: (value) => value.label,
            itemIcon: _sortIcon,
            onSelected: onSortChanged,
          ),
        ),
      ],
    );
  }

  static IconData _sortIcon(TopicSortOption option) {
    return switch (option) {
      TopicSortOption.recommended => Icons.auto_awesome_rounded,
      TopicSortOption.titleAscending => Icons.sort_by_alpha_rounded,
      TopicSortOption.progressDescending => Icons.trending_up_rounded,
      TopicSortOption.chaptersDescending => Icons.account_tree_rounded,
      TopicSortOption.durationAscending => Icons.schedule_rounded,
    };
  }
}

class _ModernPopupField<T> extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<T> items;
  final String Function(T value) itemLabel;
  final IconData Function(T value) itemIcon;
  final ValueChanged<T> onSelected;

  const _ModernPopupField({
    required this.icon,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.itemIcon,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: label,
      color: context.appColors.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 14,
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.appColors.decorativeBorder),
      ),
      onSelected: onSelected,
      itemBuilder: (context) {
        return items
            .map(
              (item) => PopupMenuItem<T>(
                value: item,
                height: 44,
                child: Row(
                  children: [
                    Icon(
                      itemIcon(item),
                      size: 18,
                      color: context.colors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        itemLabel(item),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.appColors.onDecorative,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(growable: false);
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: context.appColors.surfaceRaised.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: context.appColors.decorativeBorder),
          boxShadow: [
            BoxShadow(
              color: context.colors.primary.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: context.colors.secondary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.appColors.onDecorative,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: context.appColors.onDecorativeMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
