import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/features/activity/models/activity_day.dart';

/// Minimal bar chart of daily steps. The last (today) bar is terracotta.
class ActivityBarChart extends StatelessWidget {
  final List<ActivityDay> days;
  const ActivityBarChart({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final maxV = days.fold<int>(1, (a, d) => d.steps > a ? d.steps : a);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < days.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Container(
                    height: 8 + (days[i].steps / maxV) * 84,
                    decoration: BoxDecoration(
                      color: i == days.length - 1
                          ? AppColors.accent
                          : AppColors.pine.withValues(alpha: days[i].steps == 0 ? 0.15 : 0.75),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(DateFormat('EEEE').format(days[i].date)[0], style: bodyStyle(10.5, color: AppColors.muted)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
