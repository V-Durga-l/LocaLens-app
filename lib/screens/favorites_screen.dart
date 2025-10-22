import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/demo_stores.dart';
import '../data/favorites_manager.dart';
import 'stores_list_screen.dart';

class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favoriteStores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() async {
    Set<String> favoriteIds = await FavoritesManager.getFavorites();
    
    List<Map<String, dynamic>> favorites = [];
    for (String id in favoriteIds) {
      var store = DemoStores.getStoreById(id);
      if (store != null) {
        favorites.add(store);
      }
    }

    setState(() {
      favoriteStores = favorites;
      _isLoading = false;
    });
  }

  void _removeFavorite(String storeId) async {
    await FavoritesManager.removeFromFavorites(storeId);
    _loadFavorites(); // Reload the list
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Favorite Stores'),
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : favoriteStores.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 60, color: Colors.grey),
                      SizedBox(height: 20),
                      Text(
                        'No Favorite Stores',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Tap the heart icon on any store to add it here',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: favoriteStores.length,
                  itemBuilder: (context, index) {
                    final store = favoriteStores[index];
                    return _buildFavoriteCard(context, store, isDarkMode);
                  },
                ),
    );
  }

  Widget _buildFavoriteCard(BuildContext context, Map<String, dynamic> store, bool isDarkMode) {
    return Card(
      margin: EdgeInsets.all(8.0),
      elevation: 3,
      color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getIconForStoreType(store['type']),
            color: Color(0xFF2563EB),
            size: 30,
          ),
        ),
        title: Text(
          store['name'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              store['type'],
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              store['address'],
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.favorite, color: Colors.red),
              onPressed: () => _removeFavorite(store['id']),
            ),
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoresListScreen(category: store['type']),
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForStoreType(String type) {
    switch (type) {
      case 'Medical Store':
        return Icons.local_pharmacy;
      case 'Vegetable Store':
        return Icons.eco;
      case 'Kirana Store':
        return Icons.local_grocery_store;
      case 'Hospitals':
        return Icons.local_hospital;
      case 'Post Office':
        return Icons.local_post_office;
      case 'Fire Station':
        return Icons.fire_truck;
      case 'ATM/Bank':
        return Icons.atm;
      case 'Hotels':
        return Icons.restaurant;
      default:
        return Icons.store;
    }
  }
}