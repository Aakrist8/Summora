import 'package:flutter/material.dart';

class SocialProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  String query = '';
  bool leaderboardShowsClubs = false;

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setLeaderboardShowsClubs(bool value) {
    leaderboardShowsClubs = value;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
