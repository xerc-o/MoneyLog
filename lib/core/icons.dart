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

  static const _dark = Color(0xFF1F2937);
  static const _body = Color(0xFFFDBA3B);
  static const _orange = Color(0xFFF97316);
  static const _red = Color(0xFFEF4444);
  static const _coin = Color(0xFFFDE68A);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final outline = Paint()
      ..color = _dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..strokeJoin = StrokeJoin.round;
    Paint fill(Color c) => Paint()..color = c;

    void text(String value, Offset center, double fontSize) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            color: _dark,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
    }

    // Satu koin di atas lubang celengan.
    canvas.drawCircle(const Offset(8.6, 4.2), 2.9, fill(_coin));
    canvas.drawCircle(const Offset(8.6, 4.2), 2.9, outline);
    canvas.drawCircle(
      const Offset(8.6, 4.2),
      2,
      Paint()
        ..color = _dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
    text('1', const Offset(8.6, 4.35), 2.7);

    // Badan ayam duduk, oranye dengan pita bawah lebih gelap.
    final body = Path()
      ..moveTo(4.6, 11.2)
      ..quadraticBezierTo(9, 10.2, 14.6, 9.9)
      ..quadraticBezierTo(19.4, 10.2, 19.6, 14.6)
      ..quadraticBezierTo(19.7, 19.6, 16.8, 20.9)
      ..quadraticBezierTo(10, 21.5, 6.6, 20.9)
      ..quadraticBezierTo(4.4, 20.2, 4.5, 16.5)
      ..quadraticBezierTo(4.5, 13, 4.6, 11.2)
      ..close();
    canvas.drawPath(body, fill(_body));
    canvas.save();
    canvas.clipPath(body);
    final band = Path()
      ..moveTo(4.4, 18.6)
      ..quadraticBezierTo(11, 20.2, 19.8, 18.4)
      ..lineTo(19.8, 21.6)
      ..lineTo(4.4, 21.6)
      ..close();
    canvas.drawPath(band, fill(_orange));
    canvas.restore();
    canvas.drawPath(body, outline);

    // Kepala, jengger merah, paruh, mata X.
    canvas.drawCircle(const Offset(17.9, 8.3), 3.5, fill(_body));
    canvas.drawCircle(const Offset(17.9, 8.3), 3.5, outline);
    for (final (center, radius) in <(Offset, double)>[
      (const Offset(15.9, 5.5), 1.15),
      (const Offset(17.8, 4.9), 1.3),
      (const Offset(19.6, 5.6), 1.1),
    ]) {
      canvas.drawCircle(center, radius, fill(_red));
      canvas.drawCircle(center, radius, outline);
    }
    final beak = Path()
      ..moveTo(21.1, 7.6)
      ..quadraticBezierTo(22.7, 8.4, 23.5, 9.3)
      ..quadraticBezierTo(22.3, 10.2, 21, 10.7)
      ..quadraticBezierTo(20.8, 9.1, 21.1, 7.6)
      ..close();
    canvas.drawPath(beak, fill(_orange));
    canvas.drawPath(beak, outline);
    final eye = Paint()
      ..color = _dark
      ..strokeWidth = 0.65
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(18.3, 7.5), const Offset(19.5, 8.7), eye);
    canvas.drawLine(const Offset(19.5, 7.5), const Offset(18.3, 8.7), eye);

    // Lubang celengan, garis sayap, tulisan Rp.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6.2, 10, 5, 1.2),
        const Radius.circular(0.6),
      ),
      fill(_dark),
    );
    final wing = Path()
      ..moveTo(6.4, 14.4)
      ..cubicTo(8.6, 13.2, 11.2, 13.8, 11.8, 15.8)
      ..cubicTo(11, 17.8, 7.8, 17.9, 6.7, 16.4);
    canvas.drawPath(
      wing,
      Paint()
        ..color = _dark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.55
        ..strokeCap = StrokeCap.round,
    );
    text('Rp', const Offset(16, 16.5), 4.3);
  }

  @override
  bool shouldRepaint(_ChickenBankPainter old) => false;
}
