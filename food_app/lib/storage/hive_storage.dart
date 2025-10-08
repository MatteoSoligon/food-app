import 'package:hive_flutter/hive_flutter.dart';

/// Initializes Hive and opens the required boxes for this app.
///
/// This intentionally does not attempt to migrate any existing
/// SharedPreferences data; it only prepares Hive storage for use.
Future<void> initHive() async {
  await Hive.initFlutter();
  await Hive.openBox('foods');
  await Hive.openBox('week');
  await Hive.openBox('shopping_checked');
  await Hive.openBox('saved_weeks');
}

Box<dynamic> foodsBox() => Hive.box('foods');
Box<dynamic> weekBox() => Hive.box('week');
Box<dynamic> shoppingBox() => Hive.box('shopping_checked');
Box<dynamic> savedWeeksBox() => Hive.box('saved_weeks');
