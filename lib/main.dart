import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/star_core_app.dart';
import 'core/storage/app_local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final storage = AppLocalStorage(preferences);
  final desktopSettings = storage.loadDesktopSettings();
  runApp(
    StarCoreApp(storage: storage, initialDesktopSettings: desktopSettings),
  );
}
