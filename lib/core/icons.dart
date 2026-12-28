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
    final k = size.width / 24;
    canvas.scale(k);
    final fill = Paint()..color = color;
    // Detail kontras: putih di atas ungu, ungu di atas putih.
    final detail = Paint()
      ..color = color.computeLuminance() > 0.6
          ? const Color(0xFF280155)
          : Colors.white;

    Path poly(List<Offset> pts) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final pt in pts.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      return path..close();
    }

    // Ekor di kiri.
    canvas.drawPath(
      poly(const [Offset(5.5, 13), Offset(1.2, 7.6), Offset(7, 10.6)]),
      fill,
    );
    canvas.drawPath(
      poly(const [Offset(5.2, 15.4), Offset(0.9, 11.8), Offset(6.4, 12.6)]),
      fill,
    );
    // Badan.
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(11.5, 15.2), width: 15, height: 10.4),
      fill,
    );
    // Kepala + jengger + paruh.
    canvas.drawCircle(const Offset(18.4, 10.2), 3.7, fill);
    canvas.drawCircle(const Offset(16.6, 6.9), 1.35, fill);
    canvas.drawCircle(const Offset(18.5, 6.3), 1.45, fill);
    canvas.drawCircle(const Offset(20.2, 7), 1.3, fill);
    canvas.drawPath(
      poly(const [Offset(21.6, 9.6), Offset(24, 11), Offset(21.5, 12.4)]),
      fill,
    );
    // Kaki.
    final leg = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9.5, 19.8), const Offset(9.5, 22.6), leg);
    canvas.drawLine(const Offset(13.5, 19.8), const Offset(13.5, 22.6), leg);
    canvas.drawLine(const Offset(8.2, 22.8), const Offset(10.8, 22.8), leg);
    canvas.drawLine(const Offset(12.2, 22.8), const Offset(14.8, 22.8), leg);
    // Koin di atas punggung + lubang celengan.
    canvas.drawCircle(const Offset(11, 4.6), 3.1, fill);
    canvas.drawCircle(
      const Offset(11, 4.6),
      1.9,
      Paint()
        ..color = detail.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: const Offset(11, 10.6), width: 5.4, height: 1.5),
        const Radius.circular(0.75),
      ),
      detail,
    );
    // Sayap + mata.
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(10.8, 15.6), width: 7.4, height: 4.6),
      Paint()
        ..color = detail.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(const Offset(19.4, 9.7), 0.75, detail);
  }

  @override
  bool shouldRepaint(_ChickenBankPainter old) => old.color != color;
}
