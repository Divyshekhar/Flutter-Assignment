import 'package:shared_preferences/shared_preferences.dart';

class WishlistStore {
  static const String _key = 'wishlist_ids';

  Future<Set<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key)?.map(int.parse).toSet() ?? <int>{};
  }

  Future<void> save(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((id) => '$id').toList());
  }
}
