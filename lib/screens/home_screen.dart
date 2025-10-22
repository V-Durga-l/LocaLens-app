import 'package:flutter/material.dart';
import 'stores_list_screen.dart';
import '../data/demo_stores.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
class HomeScreen extends StatefulWidget {
  final Function toggleTheme;
  final bool isDarkMode;

  HomeScreen({required this.toggleTheme, required this.isDarkMode});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> categories = [
    {'icon': Icons.local_grocery_store, 'name': 'Kirana Store'},
    {'icon': Icons.local_pharmacy, 'name': 'Medical Store'},
    {'icon': Icons.eco, 'name': 'Vegetable Store'},
    {'icon': Icons.shopping_cart, 'name': 'Market'},
    {'icon': Icons.set_meal, 'name': 'Fish Market'},
    {'icon': Icons.restaurant, 'name': 'Hotels'},
    {'icon': Icons.atm, 'name': 'ATM/Bank'},
    {'icon': Icons.directions_bus, 'name': 'Public Transport'},
    {'icon': Icons.local_hospital, 'name': 'Hospitals'},
    {'icon': Icons.local_post_office, 'name': 'Post Office'},
    {'icon': Icons.fire_truck, 'name': 'Fire Station'},
    {'icon': Icons.water_damage, 'name': 'Water Plant'},
    {'icon': Icons.local_police, 'name': 'Police Station'},
    {'icon': Icons.bolt, 'name': 'Electricity Office'},
    {'icon': Icons.gas_meter, 'name': 'Gas Office'},
    {'icon': Icons.chair, 'name': 'Furniture Stores'},
    {'icon': Icons.checkroom, 'name': 'Boutiques'},
    {'icon': Icons.directions_car, 'name': 'Showrooms'},
    {'icon': Icons.shopping_bag, 'name': 'Shopping Malls'},
  ];

  List<Map<String, dynamic>> filteredCategories = [];
  TextEditingController searchController = TextEditingController();
  
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _voiceText = '';

  @override
  void initState() {
    super.initState();
    filteredCategories = categories;
    searchController.addListener(_filterCategories);
    _initSpeech();
  }
  void _initSpeech() {
    _speech = stt.SpeechToText();
  }

 void _filterCategories() {
  setState(() {
    if (searchController.text.isEmpty) {
      filteredCategories = categories;
    } else {
      String searchText = searchController.text.toLowerCase();
      
      // 1. First try category search
      List<Map<String, dynamic>> categoryResults = categories.where((category) {
        return category['name'].toLowerCase().contains(searchText);
      }).toList();
      
      // 2. If no category results, search in store names
      if (categoryResults.isEmpty) {
        List<Map<String, dynamic>> storeResults = [];
        Set<String> foundCategories = Set();
        
        // Search in all stores
        for (var store in DemoStores.stores) {
          if (store['name'].toLowerCase().contains(searchText) ||
              store['type'].toLowerCase().contains(searchText) ||
              store['address'].toLowerCase().contains(searchText)) {
            
            // Add the store's category to results
            if (!foundCategories.contains(store['type'])) {
              foundCategories.add(store['type']);
              
              // Find the category from categories list
              var category = categories.firstWhere(
                (cat) => cat['name'] == store['type'],
                orElse: () => {'icon': Icons.store, 'name': store['type']},
              );
              
              storeResults.add(category);
            }
          }
        }
        
        filteredCategories = storeResults;
      } else {
        filteredCategories = categoryResults;
      }
    }
  });
}
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('LocaLens - Find Nearby Places'),
        backgroundColor: widget.isDarkMode ? Color(0xFF1E1E1E) : Color(0xFF2563EB),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              widget.toggleTheme();
            },
          ),
          IconButton(
            icon: Icon(Icons.mic),
            onPressed: () {
              _showVoiceSearchDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Enhanced Search Bar
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Search for places,stores,markets...',
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  prefixIcon: Icon(Icons.search, color: Colors.blue),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            searchController.clear();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.0),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                ),
              ),
            ),
          ),
// Search Results Info
if (searchController.text.isNotEmpty)
  Padding(
    padding: EdgeInsets.symmetric(horizontal: 20.0),
    child: Row(
      children: [
        Text(
          searchController.text.isEmpty 
              ? '${filteredCategories.length} categories'
              : '${filteredCategories.length} results for "${searchController.text}"',  // ⭐⭐ NEW TEXT ⭐⭐
          style: TextStyle(
            color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Spacer(),
        TextButton(
          onPressed: () {
            searchController.clear();
          },
          child: Text(
            'Clear search',
            style: TextStyle(color: Colors.blue),
          ),
        ),
      ],
    ),
  ),

          // Categories Grid
          Expanded(
            child: filteredCategories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No categories found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try different keywords',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(16.0),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10.0,
                      mainAxisSpacing: 10.0,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: widget.isDarkMode
                                  ? [Colors.blue.shade900.withOpacity(0.3), Color(0xFF2D2D2D)]
                                  : [Colors.blue.shade50, Colors.white],
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: InkWell(
                            onTap: () {
                              _showCategoryDialog(context, filteredCategories[index]['name']);
                            },
                            borderRadius: BorderRadius.circular(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    filteredCategories[index]['icon'],
                                    size: 28,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  filteredCategories[index]['name'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: widget.isDarkMode ? Colors.white : Colors.grey[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

 void _showVoiceSearchDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.mic, color: Colors.blue),
              SizedBox(width: 10),
              Text('Voice Search'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isListening 
                    ? 'Listening... Speak now' 
                    : 'Tap mic and say "Find medical stores"',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 10),
              if (_voiceText.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'You said: "$_voiceText"',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _stopListening();
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _isListening ? _stopListening : _startListening,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isListening ? Colors.red : Colors.blue,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_isListening ? Icons.stop : Icons.mic),
                  SizedBox(width: 5),
                  Text(_isListening ? 'Stop' : 'Start'),
                ],
              ),
            ),
            if (_voiceText.isNotEmpty)
              ElevatedButton(
                onPressed: () {
                  _applyVoiceSearch();
                  Navigator.pop(context);
                },
                child: Text('Search'),
              ),
          ],
        );
      },
    ),
  );
}

void _startListening() async {
  bool available = await _speech.initialize(
    onStatus: (status) {
      setState(() {
        _isListening = status == 'listening';
      });
    },
    onError: (error) {
      setState(() {
        _isListening = false;
      });
    },
  );

  if (available) {
    setState(() {
      _isListening = true;
      _voiceText = '';
    });

    _speech.listen(
      onResult: (result) {
        setState(() {
          _voiceText = result.recognizedWords;
        });
      },
    );
  }
}

void _stopListening() {
  _speech.stop();
  setState(() {
    _isListening = false;
  });
}

void _applyVoiceSearch() {
  if (_voiceText.isNotEmpty) {
    searchController.text = _voiceText;
    _filterCategories();
  }
}

  void _showCategoryDialog(BuildContext context, String category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Nearby $category'),
        content: Text('Find nearby $category with directions and contact details.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StoresListScreen(category: category),
                ),
              );
            },
            child: Text('Find Stores'),
          ),
        ],
      ),
    );
  }
}  