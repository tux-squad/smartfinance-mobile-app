import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Descriptor for a single Kanban status tab with an optional live item count.
class SfKanbanTabItem {
  const SfKanbanTabItem({
    required this.label,
    this.count = 0,
  });

  final String label;
  final int count;
}

/// Minimalist underline tab bar matching the DriveOS Kanban status-column
/// navigation pattern using the SmartFinance Drive color palette.
class SfKanbanTabBar extends StatelessWidget {
  const SfKanbanTabBar({
    required this.controller,
    required this.tabs,
    super.key,
  });

  final TabController controller;
  final List<SfKanbanTabItem> tabs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface0,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        indicatorColor: AppColors.brandPrimary,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.surface200.withValues(alpha: 0.7),
        labelColor: AppColors.brandPrimary,
        unselectedLabelColor: AppColors.surface700,
        labelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        tabs: tabs
            .map(
              (item) => Tab(
                height: 44,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(item.label),
                    if (item.count > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '${item.count}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
