import 'package:flutter/material.dart';
import '../utils/rate_review_helper.dart';

class RateReviewDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(Icons.star, color: Colors.amber, size: 28),
          SizedBox(width: 10),
          Text(
            'Enjoying LocaLens?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Would you like to rate our app? Your feedback helps us improve!',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          SizedBox(height: 10),
          Row(
            children: List.generate(5, (index) => Icon(Icons.star, color: Colors.amber)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            RateReviewHelper.markAsRated();
          },
          child: Text('No Thanks', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            RateReviewHelper.sendFeedback();
          },
          child: Text('Send Feedback', style: TextStyle(color: Colors.blue)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            RateReviewHelper.markAsRated();
            RateReviewHelper.openStoreForRating();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: Text('Rate Now'),
        ),
      ],
    );
  }
}