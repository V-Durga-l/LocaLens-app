import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class RateReviewHelper {
  static const String _appOpenedCountKey = 'app_opened_count';
  static const String _hasRatedKey = 'has_rated';
  static const int _promptAfterOpens = 5;

  // Check if should show rate prompt
  static Future<bool> shouldShowRatePrompt() async {
    final prefs = await SharedPreferences.getInstance();
    
    // If already rated, don't show again
    bool hasRated = prefs.getBool(_hasRatedKey) ?? false;
    if (hasRated) return false;
    
    // Increment app open count
    int appOpenedCount = prefs.getInt(_appOpenedCountKey) ?? 0;
    appOpenedCount++;
    await prefs.setInt(_appOpenedCountKey, appOpenedCount);
    
    // Show prompt after certain number of opens
    return appOpenedCount >= _promptAfterOpens && appOpenedCount % _promptAfterOpens == 0;
  }

  // Mark as rated
  static Future<void> markAsRated() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasRatedKey, true);
  }

  // Open store for rating
  static Future<void> openStoreForRating() async {
    // For web, open generic feedback
    const String url = 'https://play.google.com/store/apps/details?id=com.example.locallens';
    
    if (await canLaunch(url)) {
      await launch(url);
    }
  }

  // Show feedback email
  static Future<void> sendFeedback() async {
    const String email = 'mailto:feedback@locallens.com?subject=LocaLens App Feedback';
    
    if (await canLaunch(email)) {
      await launch(email);
    }
  }
}