import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/features/explore/models/explore_filters.dart';

class ExploreFilterPills extends StatelessWidget {
  final ExpeditionFilter selected;
  final ValueChanged<ExpeditionFilter> onSelected;
  const ExploreFilterPills({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final f in ExpeditionFilter.values) ...[
          GestureDetector(
            onTap: () => onSelected(f),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: selected == f ? AppColors.pine : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: selected == f ? AppColors.pine : AppColors.border),
              ),
              child: Text(f.label,
                  style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w600, color: selected == f ? Colors.white : AppColors.pineDark)),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ]),
    );
  }
}
