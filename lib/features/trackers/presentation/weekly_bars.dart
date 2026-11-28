import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';

const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// 7 simple bars. [data] is (yyyy-MM-dd, value), oldest first.
class WeeklyBars extends StatelessWidget {
  final List<(String, int)> data;
  final int? goal;

  const WeeklyBars({super.key, required this.data, this.goal});

  @override
  Widget build(BuildContext context) {
    var maxValue = goal ?? 1;
    for (final d in data) {
      if (d.$2 > maxValue) maxValue = d.$2;
    }
    if (maxValue <= 0) maxValue = 1;

    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (date, value) in data)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    key: ValueKey('bar-$date'),
                    height: 80 * (value / maxValue),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: value == 0
                          ? AppColors.surfaceVariant
                          : AppColors.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _dayLetters[DateTime.parse(date).weekday - 1],
                    style: AppTypography.labelSmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
