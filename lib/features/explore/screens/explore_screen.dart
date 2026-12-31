import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/constants/app_assets.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/explore/providers/explore_provider.dart';
import 'package:summora/features/explore/screens/expedition_category_screen.dart';
import 'package:summora/features/explore/screens/expedition_detail_screen.dart';
import 'package:summora/features/explore/widgets/explore_filter_pills.dart';
import 'package:summora/shared/widgets/expedition_card.dart';

class ExploreScreen extends StatefulWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ExploreScreen({super.key, required this.controller, required this.onGoTab});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _provider = ExploreProvider();

  AppController get controller => widget.controller;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _openDetail(BuildContext context, e) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ExpeditionDetailScreen(expedition: e, controller: controller, onGoTab: widget.onGoTab)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, _provider]),
      builder: (context, _) {
        final list = _provider.results;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text('Explore', style: displayStyle(30)),
            const SizedBox(height: 4),
            Text('Real treks and custom challenges, walked from wherever you are.', style: bodyStyle(14.5, color: AppColors.muted, height: 1.45)),
            const SizedBox(height: 16),
            TextField(
              controller: _provider.searchController,
              onChanged: _provider.setQuery,
              style: bodyStyle(15),
              decoration: InputDecoration(
                hintText: 'Search expeditions…',
                hintStyle: bodyStyle(15, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AppColors.pine)),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _categoryCard(context, 'Himalayas', 'Real-world routes', img(everestCover), ExpeditionRepository.realWorld)),
              const SizedBox(width: 12),
              Expanded(child: _categoryCard(context, 'Custom Challenges', 'Distance-based journeys', img(ridgeCover), ExpeditionRepository.custom)),
            ]),
            const SizedBox(height: 16),
            ExploreFilterPills(selected: _provider.filter, onSelected: _provider.setFilter),
            const SizedBox(height: 20),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Column(children: [
                  const Icon(Icons.explore_outlined, size: 44, color: AppColors.stone),
                  const SizedBox(height: 12),
                  Text('No expeditions match your search', style: displayStyle(18)),
                  const SizedBox(height: 6),
                  Text('Try a different name or filter.', style: bodyStyle(13.5, color: AppColors.muted)),
                ]),
              )
            else
              for (final e in list) ...[
                ExpeditionCard(expedition: e, onTap: () => _openDetail(context, e)),
                const SizedBox(height: 18),
              ],
          ],
        );
      },
    );
  }

  Widget _categoryCard(BuildContext context, String title, String subtitle, String imageUrl, List expeditions) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ExpeditionCategoryScreen(
            title: title,
            subtitle: subtitle,
            expeditions: List.castFrom(expeditions),
            controller: controller,
            onGoTab: widget.onGoTab,
          ),
        ),
      ),
      child: Container(
        height: 104,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          NetworkPhoto(url: imageUrl, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withValues(alpha: 0.62)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.fraunces(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white, height: 1.15)),
              Text(subtitle, style: bodyStyle(11.5, color: Colors.white.withValues(alpha: 0.85))),
            ]),
          ),
        ]),
      ),
    );
  }
}
