import 'package:shared_preferences/shared_preferences.dart';

class FavoritesManager {
  static const String _favoritesKey = 'favorite_stores';

  // Add store to favorites
  static Future<void> addToFavorites(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    Set<String> favorites = getFavoritesFromString(prefs.getString(_favoritesKey) ?? '');
    favorites.add(storeId);
    await prefs.setString(_favoritesKey, favorites.join(','));
  }

  // Remove store from favorites
  static Future<void> removeFromFavorites(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    Set<String> favorites = getFavoritesFromString(prefs.getString(_favoritesKey) ?? '');
    favorites.remove(storeId);
    await prefs.setString(_favoritesKey, favorites.join(','));
  }

  // Get all favorite store IDs
  static Future<Set<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return getFavoritesFromString(prefs.getString(_favoritesKey) ?? '');
  }

  // Check if store is favorite
  static Future<bool> isFavorite(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    Set<String> favorites = getFavoritesFromString(prefs.getString(_favoritesKey) ?? '');
    return favorites.contains(storeId);
  }

  // Helper function to convert string to Set
  static Set<String> getFavoritesFromString(String favoritesString) {
    if (favoritesString.isEmpty) return Set<String>();
    return favoritesString.split(',').toSet();
  }
}