import 'package:flutter/material.dart';

import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/explore/models/explore_filters.dart';

class ExploreProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  ExpeditionFilter filter = ExpeditionFilter.all;
  String query = '';

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setFilter(ExpeditionFilter value) {
    filter = value;
    notifyListeners();
  }

  List<Expedition> get results =>
      ExpeditionRepository.all.where((e) => filter.matches(e, query)).toList();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
