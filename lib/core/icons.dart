import 'package:flutter/material.dart';

class MoneyLogIcons {
  MoneyLogIcons._();

  static const Map<String, IconData> _map = {
    'restaurant': Icons.restaurant_rounded,
    'shopping_basket': Icons.shopping_basket_rounded,
    'directions_car': Icons.directions_car_rounded,
    'receipt': Icons.receipt_long_rounded,
    'medical': Icons.medical_services_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'home': Icons.home_rounded,
    'school': Icons.school_rounded,
    'movie': Icons.movie_rounded,
    'wallet': Icons.account_balance_wallet_rounded,
    'payments': Icons.payments_rounded,
    'gift': Icons.card_giftcard_rounded,
    'trending_up': Icons.trending_up_rounded,
    'savings': Icons.savings_rounded,
    'shield': Icons.shield_rounded,
    'lock': Icons.lock_rounded,
    'star': Icons.star_rounded,
    'phone': Icons.smartphone_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'flight': Icons.flight_takeoff_rounded,
    'favorite': Icons.favorite_rounded,
    'unexpected_expense': Icons.warning_amber_rounded,
    'unexpected_income': Icons.celebration_rounded,
    'refreshing': Icons.spa_rounded,
    'more': Icons.more_horiz_rounded,
  };

  static const List<String> categoryKeys = [
    'restaurant',
    'shopping_basket',
    'directions_car',
    'receipt',
    'medical',
    'shopping_bag',
    'home',
    'school',
    'movie',
    'payments',
    'gift',
    'trending_up',
    'savings',
    'unexpected_expense',
    'unexpected_income',
    'refreshing',
    'more',
  ];

  static const List<String> wishlistKeys = [
    'star',
    'laptop',
    'phone',
    'flight',
    'shopping_bag',
    'home',
    'school',
    'favorite',
    'savings',
    'refreshing',
  ];

  static const List<String> protectedFundKeys = [
    'shield',
    'lock',
    'savings',
    'medical',
    'home',
    'school',
    'wallet',
  ];

  static IconData fromKey(String key) {
    return _map[key] ?? Icons.category_rounded;
  }
}
