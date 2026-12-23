import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 收藏列表，保存在本机。
class Favorites extends ChangeNotifier {
  Favorites._(this._prefs, this._ids);

  static const _key = 'favorites';

  final SharedPreferences _prefs;
  final Set<String> _ids;

  static Future<Favorites> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? const ['unit', 'wc'];
    return Favorites._(prefs, saved.toSet());
  }

  bool has(String id) => _ids.contains(id);

  int get count => _ids.length;

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    _save();
  }

  void clear() {
    _ids.clear();
    _save();
  }

  void _save() {
    _prefs.setStringList(_key, _ids.toList());
    notifyListeners();
  }
}

class FavoritesScope extends InheritedNotifier<Favorites> {
  const FavoritesScope({
    super.key,
    required Favorites favorites,
    required super.child,
  }) : super(notifier: favorites);

  static Favorites of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    return scope!.notifier!;
  }
}
