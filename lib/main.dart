import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/splash_screen.dart';  
import 'screens/onboarding_screen.dart';
import 'utils/rate_review_helper.dart';
import 'widgets/rate_review_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'screens/favorites_screen.dart';  

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }  

  Future<bool> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    return !hasSeenOnboarding; // true if first launch
  }

  @override
  void initState() {
    super.initState();
    _checkRatePrompt();
  }

  void _checkRatePrompt() async {
    await Future.delayed(Duration(seconds: 3)); // Wait for app to load
    bool shouldShow = await RateReviewHelper.shouldShowRatePrompt();
    
    if (shouldShow && mounted) {
      await Future.delayed(Duration(seconds: 2)); // Small delay
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => RateReviewDialog(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LocaLens',
      theme: _isDarkMode ? _buildDarkTheme() : _buildLightTheme(),
      home: FutureBuilder<bool>(
        future: _checkFirstLaunch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SplashScreen();
          } else {
            return snapshot.data == true ? OnboardingScreen() : SplashScreen();
          }
        },
      ),
      routes: {
        '/home': (context) => MainNavigation(
          toggleTheme: _toggleTheme,
          isDarkMode: _isDarkMode,
        ),
      },
      debugShowCheckedModeBanner: false,
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.blue,
      primaryColor: Color(0xFF2563EB),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        secondary: Color(0xFF10B981),
      ),
      scaffoldBackgroundColor: Colors.grey[50],
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: Color(0xFF2563EB),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData.dark().copyWith(
      primaryColor: Color(0xFF2563EB),
      scaffoldBackgroundColor: Color(0xFF121212),
      appBarTheme: AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Color(0xFF1E1E1E),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF2D2D2D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        hintStyle: TextStyle(color: Colors.grey[400]),
        labelStyle: TextStyle(color: Colors.grey[400]),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Color(0xFF2563EB),
        unselectedItemColor: Colors.grey[400],
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final Function toggleTheme;
  final bool isDarkMode;

  MainNavigation({required this.toggleTheme, required this.isDarkMode});

  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentScreen(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return HomeScreen(
          toggleTheme: widget.toggleTheme,
          isDarkMode: widget.isDarkMode,
        );
      case 1:
        return ProfileScreen();
      case 2:
        return FavoritesScreen();
      case 3:
        return EmergencyScreen();
      default:
        return HomeScreen(
          toggleTheme: widget.toggleTheme,
          isDarkMode: widget.isDarkMode,
        );
    }
  }

  BottomNavigationBar _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      backgroundColor: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
      selectedItemColor: Color(0xFF2563EB),
      unselectedItemColor: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500),
      type: BottomNavigationBarType.fixed,
      elevation: 4,
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.emergency),
          label: 'Emergency',
        ),
      ],
    );
  }
}