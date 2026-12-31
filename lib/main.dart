import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/game_app.dart';
import 'services/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage(await SharedPreferences.getInstance());
  runApp(GameApp(storage: storage));
}
