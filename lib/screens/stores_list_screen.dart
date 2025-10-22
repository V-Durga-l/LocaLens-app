import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/demo_stores.dart';
import '../data/favorites_manager.dart';
import 'package:share_plus/share_plus.dart'; 
class StoresListScreen extends StatefulWidget {
  final String category;
  
  StoresListScreen({required this.category});

  @override
  _StoresListScreenState createState() => _StoresListScreenState();
}

class _StoresListScreenState extends State<StoresListScreen> {
  Set<String> favoriteStoreIds = Set();
  
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() async {
    Set<String> favorites = await FavoritesManager.getFavorites();
    setState(() {
      favoriteStoreIds = favorites;
    });
  }

  void _toggleFavorite(String storeId) async {
    if (favoriteStoreIds.contains(storeId)) {
      await FavoritesManager.removeFromFavorites(storeId);
    } else {
      await FavoritesManager.addToFavorites(storeId);
    }
    
    // Reload favorites
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> stores = DemoStores.getStoresByType(widget.category);
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Nearby ${widget.category}'),
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: stores.isEmpty
          ? Center(
              child: Text(
                'No stores found for ${widget.category}',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: stores.length,
              itemBuilder: (context, index) {
                final store = stores[index];
                return _buildStoreCard(context, store, isDarkMode);
              },
            ),
    );
  }

  Widget _buildStoreCard(BuildContext context, Map<String, dynamic> store, bool isDarkMode) {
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
              store['address'],
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16),
                SizedBox(width: 4),
                Text(
                  '${store['rating']}',
                  style: TextStyle(color: Colors.amber),
                ),
                SizedBox(width: 16),
                Icon(Icons.location_on, color: Colors.green, size: 16),
                SizedBox(width: 4),
                Text(
                  store['distance'],
                  style: TextStyle(color: Colors.green),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Heart Icon for Favorites
            IconButton(
              icon: Icon(
                favoriteStoreIds.contains(store['id']) 
                    ? Icons.favorite 
                    : Icons.favorite_border,
                color: favoriteStoreIds.contains(store['id']) 
                    ? Colors.red 
                    : Colors.grey,
                size: 20,
              ),
              onPressed: () {
                _toggleFavorite(store['id']);
              },
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
        onTap: () {
          _showStoreDetails(context, store, isDarkMode);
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

  void _showStoreDetails(BuildContext context, Map<String, dynamic> store, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                store['name'],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: 10),
              Text(
                store['type'],
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 15),
              _buildDetailRow(Icons.location_on, store['address']),
              _buildDetailRow(Icons.phone, store['phone']),
              _buildDetailRow(Icons.access_time, store['openTime']),
              _buildDetailRow(Icons.star, 'Rating: ${store['rating']}'),
              _buildDetailRow(Icons.directions_walk, 'Distance: ${store['distance']}'),
              SizedBox(height: 20),
              Row(
  children: [
    Expanded(
      child: ElevatedButton.icon(
        onPressed: () => _showNavigationOptions(context, store['lat'], store['lng']),
        icon: Icon(Icons.directions),
        label: Text('Navigate'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
    ),
    SizedBox(width: 8),
    Expanded(
      child: ElevatedButton.icon(
        onPressed: () => _makePhoneCall(store['phone']),
        icon: Icon(Icons.call),
        label: Text('Call'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
    ),
    SizedBox(width: 8),
    Expanded(
      child: ElevatedButton.icon(
        onPressed: () => _shareStoreDetails(store),
        icon: Icon(Icons.share),
        label: Text('Share'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          ),
        ),
      ),
    ],
  ),
            ],
          ),
        );
      },
    );
  }
void _showNavigationOptions(BuildContext context, double lat, double lng) {
  bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
  
  showModalBottomSheet(
    context: context,
    backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Choose Travel Mode',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            SizedBox(height: 15),
            Text(
              'Get directions from your current location',
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTravelModeButton(
                  context, 
                  Icons.directions_car, 
                  'Drive', 
                  'driving', 
                  lat, 
                  lng,
                  Colors.blue
                ),
                _buildTravelModeButton(
                  context, 
                  Icons.directions_walk, 
                  'Walk', 
                  'walking', 
                  lat, 
                  lng,
                  Colors.green
                ),
                _buildTravelModeButton(
                  context, 
                  Icons.directions_bus, 
                  'Transit', 
                  'transit', 
                  lat, 
                  lng,
                  Colors.orange
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildTravelModeButton(BuildContext context, IconData icon, String label, String mode, double lat, double lng, Color color) {
  return Column(
    children: [
      Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: IconButton(
          icon: Icon(icon, size: 30, color: color),
          onPressed: () {
            Navigator.pop(context);
            _launchNavigationWithMode(lat, lng, mode);
          },
        ),
      ),
      SizedBox(height: 8),
      Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
        ),
      ),
    ],
  );
}

void _launchNavigationWithMode(double lat, double lng, String travelMode) async {
  String url = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=$travelMode';
  
  if (await canLaunch(url)) {
    await launch(url);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open navigation')),
    );
  }
}
  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
  void _launchNavigation(double lat, double lng) async {
  // TRY MULTIPLE URL FORMATS - ONE WILL WORK!
  String url1 = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
  String url2 = 'https://maps.google.com/?q=$lat,$lng';
  String url3 = 'https://www.google.com/maps/dir//$lat,$lng';
  
  if (await canLaunch(url1)) {
    await launch(url1);
  } else if (await canLaunch(url2)) {
    await launch(url2);
  } else if (await canLaunch(url3)) {
    await launch(url3);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Install Google Maps for better navigation'),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: 'Install',
          onPressed: () {
            launch('https://play.google.com/store/apps/details?id=com.google.android.apps.maps');
          },
        ),
      ),
    );
  }
}

  void _makePhoneCall(String phone) async {
    String url = 'tel:$phone';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      ScaffoldMessenger.of(GlobalKey<ScaffoldState>().currentContext!).showSnackBar(
        SnackBar(content: Text('Could not make call')),
      );
    }
  }
}
void _shareStoreDetails(Map<String, dynamic> store) {
  String mapUrl = 'https://www.google.com/maps/dir/?api=1&destination=${store['lat']},${store['lng']}';
  
  String shareText = '''
📍 LocaLens - Store Details

🏪 ${store['name']}
📞 ${store['phone']}
🏠 ${store['address']}
⭐ Rating: ${store['rating']}/5
🕒 ${store['openTime']}
🗺️ Navigate: $mapUrl

📱 Shared via LocaLens App - Your Local Guide
''';

  Share.share(shareText);
}