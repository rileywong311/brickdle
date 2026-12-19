/// Where saved game state lives. The web build uses localStorage; tests use [MemoryStore].
abstract class KeyValueStore {
  String? get(String key);
  void set(String key, String value);
}

class MemoryStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  String? get(String key) => _data[key];

  @override
  void set(String key, String value) => _data[key] = value;
}
