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
    'more': Icons.more_horiz_rounded,
    // Pengeluaran mendadak / tak terduga: petir, bukan tanda bahaya.
    'unexpected': Icons.bolt_rounded,
    // Pemasukan tak terduga: kilau bintang.
    'unexpected_income': Icons.auto_awesome_rounded,
    // Refreshing / main: spa & stik game (tanpa ikon orang/harta).
    'refreshing': Icons.spa_rounded,
    'game': Icons.sports_esports_rounded,
    'coffee': Icons.local_cafe_rounded,
    'park': Icons.park_rounded,
    'music': Icons.headphones_rounded,
    'fitness': Icons.fitness_center_rounded,
    'pets': Icons.pets_rounded,
    'work': Icons.work_rounded,
    'handshake': Icons.handshake_rounded,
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
    'refreshing',
    'game',
    'coffee',
    'park',
    'music',
    'fitness',
    'pets',
    'unexpected',
    'unexpected_income',
    'payments',
    'gift',
    'trending_up',
    'savings',
    'work',
    'handshake',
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
    'game',
    'refreshing',
    'park',
  ];

  static IconData fromKey(String key) {
    return _map[key] ?? Icons.category_rounded;
  }
}
