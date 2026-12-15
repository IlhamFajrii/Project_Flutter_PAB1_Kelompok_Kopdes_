import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/compare_service.dart';
import 'services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline local storage
  final storageService = await LocalStorageService.init();
  final compareService = CompareService();

  runApp(ClassicCarApp(
    storageService: storageService,
    compareService: compareService,
    showSplash: true,
  ));
}
