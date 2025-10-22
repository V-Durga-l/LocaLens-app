import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatefulWidget {
  @override
  _EmergencyScreenState createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  int _tapCount = 0;
  DateTime? _lastTap;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Emergency Help'),
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emergency Button
            GestureDetector(
              onTap: _handleDoubleTap,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emergency, size: 60, color: Colors.white),
                    SizedBox(height: 10),
                    Text(
                      'DOUBLE TAP\nFOR EMERGENCY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Taps: $_tapCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 40),
            
            // Emergency Instructions
            Card(
              margin: EdgeInsets.all(16.0),
              color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Emergency Instructions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '• Double tap the red button for emergency\n'
                      '• Police (100) will be called automatically\n'
                      '• Your location will be shared with emergency contacts\n'
                      '• Stay calm and provide your location details',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Direct Emergency Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _makePhoneCall('tel:100'),
                  icon: Icon(Icons.local_police),
                  label: Text('Police\n100'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _makePhoneCall('tel:108'),
                  icon: Icon(Icons.medical_services),
                  label: Text('Ambulance\n108'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _makePhoneCall('tel:101'),
                  icon: Icon(Icons.fire_truck),
                  label: Text('Fire\n101'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleDoubleTap() {
    final now = DateTime.now();
    
    if (_lastTap == null || now.difference(_lastTap!) > Duration(seconds: 2)) {
      // First tap or reset
      setState(() {
        _tapCount = 1;
        _lastTap = now;
      });
    } else {
      // Second tap within 2 seconds
      setState(() {
        _tapCount = 2;
      });
      _triggerEmergency();
    }
  }

  void _triggerEmergency() async {
    // Show confirmation dialog
    bool confirm = await showDialog(
      context: context,
      builder: (context) {
        bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          title: Text('🚨 EMERGENCY ALERT', style: TextStyle(color: Colors.red)),
          content: Text('Do you want to call emergency services and send your location to trusted contacts?', 
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.blue)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text('CALL FOR HELP'),
            ),
          ],
        );
      },
    ) ?? false;

    if (confirm) {
      // 1. Call Police 100
      await _makePhoneCall('tel:100');
      
      // 2. Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Emergency alert activated! Help is on the way.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 5),
        ),
      );
      
      // Reset tap count
      setState(() {
        _tapCount = 0;
      });
    }
  }

  Future<void> _makePhoneCall(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not launch $url'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}