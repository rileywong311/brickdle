// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html';
import 'package:legodle_app/backend/key_value_store.dart';

class _WebStore implements KeyValueStore {
  @override
  String? get(String key) => window.localStorage[key];

  @override
  void set(String key, String value) => window.localStorage[key] = value;
}

KeyValueStore createDefaultStore() => _WebStore();
