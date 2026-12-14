import 'package:flutter/material.dart';

final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier<ThemeMode>(
  ThemeMode.light,
);

final ValueNotifier<String> appLanguage = ValueNotifier<String>('English');

const Map<String, Map<String, String>> _translations = {
  'English': {
    'app_title': 'Jalaram Electric',
    'settings': 'Settings',
    'dark_mode': 'Dark Mode',
    'language': 'Language',
    'all_products': 'All Products',
    'cart': 'Cart',
    'wishlist': 'Wishlist',
    'my_orders': 'My Orders',
    'account': 'Account',
  },
  'Gujarati': {
    'app_title': 'જલારામ ઇલેક્ટ્રિક',
    'settings': 'સેટિંગ્સ',
    'dark_mode': 'ડાર્ક મોડ',
    'language': 'ભાષા',
    'all_products': 'બધા ઉત્પાદનો',
    'cart': 'કાર્ટ',
    'wishlist': 'વિશલિસ્ટ',
    'my_orders': 'મારા ઓર્ડર',
    'account': 'ખાતું',
  },
  'Hindi': {
    'app_title': 'जलाराम इलेक्ट्रिक',
    'settings': 'सेटिंग्स',
    'dark_mode': 'डार्क मोड',
    'language': 'भाषा',
    'all_products': 'सभी उत्पाद',
    'cart': 'कार्ट',
    'wishlist': 'विशलिस्ट',
    'my_orders': 'मेरे ऑर्डर',
    'account': 'खाता',
  },
};

String tr(String key) {
  final lang = appLanguage.value;
  return _translations[lang]?[key] ?? _translations['English']?[key] ?? key;
}

