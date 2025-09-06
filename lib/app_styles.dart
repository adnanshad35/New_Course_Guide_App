// app_styles.dart
import 'package:flutter/material.dart';

class AppStyles {
  // Colors
  static final primaryColor = Colors.blue.shade800;
  static final secondaryColor = Colors.blue.shade600;
  static final lightBlue = Colors.blue.shade50;
  static final greyColor = Colors.grey.shade600;
  static final lightGrey = Colors.grey.shade400;
  static final darkGrey = Colors.grey.shade800;
  static final white = Colors.white;
  static final black = Colors.black87;
  static final orange = Colors.orange.shade800;
  static final orangeLight = Colors.orange.shade50;
  static final red = Colors.red.shade700;
  
  // Text Styles
  static const titleLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );
  
  static const titleMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );
  
  static const titleSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  
  static const bodyLarge = TextStyle(
    fontSize: 18,
  );
  
  static const bodyMedium = TextStyle(
    fontSize: 16,
  );
  
  static const bodySmall = TextStyle(
    fontSize: 14,
  );
  
  static TextStyle bodyMediumGrey = TextStyle(
    fontSize: 16,
    color: greyColor,
  );
  
  static TextStyle bodySmallGrey = TextStyle(
    fontSize: 14,
    color: greyColor,
  );
  
  static const buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  
  // Button Styles
  static final primaryButton = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: white,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );
  
  static final outlinedButton = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    side: BorderSide(width: 1.5, color: primaryColor),
  );
  
  // Input Decoration
  static final inputDecoration = InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: primaryColor, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
  
  // Card Style
  static final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  
  // App Bar Theme
  static final appBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    iconTheme: IconThemeData(color: primaryColor),
    titleTextStyle: TextStyle(
      color: primaryColor,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  );
  
  // Padding
  static const screenPadding = EdgeInsets.all(20);
  static const cardPadding = EdgeInsets.all(16);
  static const buttonPadding = EdgeInsets.symmetric(vertical: 16);
  
  // Spacing
  static const spacingXS = SizedBox(height: 8);
  static const spacingS = SizedBox(height: 12);
  static const spacingM = SizedBox(height: 16);
  static const spacingL = SizedBox(height: 20);
  static const spacingXL = SizedBox(height: 24);
  static const spacingXXL = SizedBox(height: 32);
  
  // Helper method for feature icons
  static Widget buildFeatureIcon(IconData icon, String text) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: lightBlue,
          child: Icon(icon, color: primaryColor),
        ),
        spacingXS,
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: darkGrey,
          ),
        ),
      ],
    );
  }
  
  // Helper method for info rows in profile
  static Widget buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: bodySmall.copyWith(color: greyColor)),
              spacingXS,
              Text(value, style: bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}