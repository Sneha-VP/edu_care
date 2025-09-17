import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../models/category.dart';
import '../models/feed.dart';

class HomeController with ChangeNotifier {
  List<Category> categories = [];
  List<Feed> feeds = [];
  bool loading = false;
  int? currentlyPlayingFeedId;

  Future<void> fetchCategories() async {
    try {
      final resp = await ApiService.instance.get('category_list');
      if (resp.statusCode == 200 || resp.statusCode == 202) {
        final list = resp.data['category_dict'] as List<dynamic>;
        categories = list.map((e) => Category.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (e) {
      print("❌ Error fetching categories: $e");
    }
  }

  Future<void> fetchFeeds() async {
    try {
      loading = true;
      notifyListeners();
      print("🔹 Fetching feeds...");
      final resp = await ApiService.instance.get('home', requiresAuth: true);
      print("🔹 Feeds API status: ${resp.statusCode}");
      print("🔹 Feeds API response: ${resp.data}");

      if (resp.statusCode == 200 || resp.statusCode == 202) {
        final List<dynamic> data = resp.data['results'] ?? [];
        feeds = data.map((e) => Feed.fromJson(e)).toList();
      }
    } catch (e) {
      print("❌ Error fetching feeds: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void setCurrentlyPlaying(int? feedId){
    currentlyPlayingFeedId = feedId;
    notifyListeners();
  }
}
