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
    // Celengan ayam (digambar khusus di ChickenBankIcon);
    // egg_alt hanya fallback bila konteksnya butuh IconData.
    'savings': Icons.egg_alt_rounded,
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

  /// Widget ikon dari [key]; 'savings' digambar sebagai celengan ayam.
  static Widget widget(String key, {double size = 24, Color? color}) {
    if (key == 'savings') return ChickenBankIcon(size: size, color: color);
    return Icon(fromKey(key), size: size, color: color);
  }
}

/// Ikon celengan ayam: ayam dengan koin masuk dari atas punggungnya.
/// Pengganti celengan babi (Icons.savings) di seluruh aplikasi.
class ChickenBankIcon extends StatelessWidget {
  const ChickenBankIcon({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Colors.black;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ChickenBankPainter(c)),
    );
  }
}

class _ChickenBankPainter extends CustomPainter {
  _ChickenBankPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final detail = Paint()
      ..color = color.computeLuminance() > 0.6
          ? const Color(0xFF280155)
          : Colors.white;

    // Ekor dua helai.
    for (final (a, b, c, d) in <(Offset, Offset, Offset, Offset)>[
      (
        const Offset(6.6, 12.8),
        const Offset(3.4, 10.6),
        const Offset(2, 6.4),
        const Offset(7.2, 11.6),
      ),
      (
        const Offset(6.2, 14.6),
        const Offset(3.2, 13.6),
        const Offset(1.6, 10.8),
        const Offset(7, 13.2),
      ),
    ]) {
      final feather = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(b.dx, b.dy, c.dx, c.dy)
        ..quadraticBezierTo(4.6, 8.6 + (a.dy - 12.8), d.dx, d.dy)
        ..close();
      canvas.drawPath(feather, fill);
    }

    // Badan.
    final body = Path()
      ..moveTo(6.2, 11.4)
      ..cubicTo(4.8, 15.8, 7.2, 20.4, 11.4, 20.7)
      ..cubicTo(16.2, 21, 20.5, 18.6, 20.3, 14.4)
      ..cubicTo(20.1, 11.2, 17.4, 9.6, 14, 9.9)
      ..cubicTo(10.4, 10.2, 7.4, 10.4, 6.2, 11.4)
      ..close();
    canvas.drawPath(body, fill);

    // Kepala, jengger, paruh — satu warna.
    canvas.drawCircle(const Offset(18.1, 8.8), 3.4, fill);
    canvas.drawCircle(const Offset(16.1, 5.9), 1.15, fill);
    canvas.drawCircle(const Offset(17.9, 5.3), 1.3, fill);
    canvas.drawCircle(const Offset(19.6, 6), 1.1, fill);
    final beak = Path()
      ..moveTo(21, 8)
      ..quadraticBezierTo(22.7, 8.7, 23.6, 9.6)
      ..quadraticBezierTo(22.4, 10.5, 20.9, 11)
      ..quadraticBezierTo(20.6, 9.5, 21, 8)
      ..close();
    canvas.drawPath(beak, fill);

    // Detail: lubang celengan, mata, garis sayap.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 10.1, 5, 1.3),
        const Radius.circular(0.65),
      ),
      detail,
    );
    canvas.drawCircle(const Offset(19.1, 8.5), 0.8, detail);
    final wing = Path()
      ..moveTo(8.4, 15.8)
      ..cubicTo(10.6, 13.9, 13.8, 14.2, 14.8, 16.4);
    canvas.drawPath(
      wing,
      Paint()
        ..color = detail.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ChickenBankPainter old) => old.color != color;
}
