import 'dart:io';
import 'package:flutter/material.dart';
import '../core/api_service.dart';
import 'package:dio/dio.dart';

class AddFeedController with ChangeNotifier {
  File? pickedVideo;
  File? pickedImage;
  List<int> selectedCategories = [];
  String desc = '';
  bool uploading = false;

  void setVideo(File file) { pickedVideo = file; notifyListeners(); }
  void setImage(File file) { pickedImage = file; notifyListeners(); }
  void setDesc(String d) { desc = d; notifyListeners(); }
  void setCategories(List<int> cats) { selectedCategories = cats; notifyListeners(); }

  Future<bool> uploadFeed() async {
    if (pickedVideo == null || pickedImage == null || desc.isEmpty || selectedCategories.isEmpty) {
      return false;
    }
    uploading = true; notifyListeners();
    try {
      final form = FormData.fromMap({
        'video': await MultipartFile.fromFile(pickedVideo!.path, filename: pickedVideo!.path.split('/').last),
        'image': await MultipartFile.fromFile(pickedImage!.path, filename: pickedImage!.path.split('/').last),
        'desc': desc,
        'category': selectedCategories, // server expects list -> Dio handles
      });
      final resp = await ApiService.instance.post('my_feed', form: form, requiresAuth: true);
      uploading = false; notifyListeners();
      return resp.statusCode == 200 || resp.statusCode == 201;
    } catch (e) {
      uploading = false; notifyListeners();
      rethrow;
    }
  }
}
