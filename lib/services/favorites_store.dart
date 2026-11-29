import 'dart:convert';

import 'package:pokemon/models/pokemon_list_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStore {
  static const key = 'favorite_pokemon_items';

  static Future<List<PokemonListItem>> getItems() async {
    //await Future.delayed(const Duration(seconds: 2)); // simulate a delay
    final prefs = await SharedPreferences.getInstance();
    final rawItems = prefs.getStringList(key) ?? [];

    // convert the list of strings to a list of PokemonListItem
    final items = rawItems
        .map(
          (item) => PokemonListItem.fromJson(
            jsonDecode(item) as Map<String, dynamic>,
          ),
        )
        .toList();

    return items;
  }

  static Future<bool> isFavorite(int id) async {
    final items = await getItems();

    return items.any((e) => e.id == id);
  }

  static Future<void> toggleItem(PokemonListItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getItems();
    final draftItems = [...items];
    final itemId = item.id;

    final itemIndex = draftItems.indexWhere((e) => e.id == itemId);

    if (itemIndex != -1) {
      draftItems.removeAt(itemIndex);
    } else {
      draftItems.insert(0, item);
    }

    // convert the list of PokemonListItem to a list of strings
    final encodedItems = draftItems
        .map((e) => jsonEncode({'name': e.name, 'url': e.url}))
        .toList();

    // save the list of encoded items to the shared preferences
    await prefs.setStringList(key, encodedItems);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
