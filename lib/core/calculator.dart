/// Kalkulator sederhana yang aman: hanya angka dan + - × ÷ % ( ).
/// Mendukung desimal koma maupun titik, dan persen ala kalkulator
/// (50% = 0,5). Melempar [FormatException] bila ekspresi tidak valid.
double evaluateExpression(String input) {
  final tokens = _tokenize(input);
  if (tokens.isEmpty) throw const FormatException('Ekspresi kosong.');
  final parser = _Parser(tokens);
  final value = parser.parseExpression();
  if (!parser.atEnd) {
    throw const FormatException('Ekspresi tidak valid.');
  }
  if (value.isNaN || value.isInfinite) {
    throw const FormatException('Hasil tidak valid (pembagian nol?).');
  }
  return value;
}

/// Format hasil: bilangan bulat tanpa desimal, selain itu maks 6 desimal
/// dengan koma, tanpa nol ekor. Ribuan dipisah titik.
String formatCalculatorResult(double value) {
  final negative = value < 0;
  final abs = value.abs();
  String raw;
  if (abs == abs.roundToDouble() && abs < 1e15) {
    raw = abs.round().toString();
  } else {
    raw = abs
        .toStringAsFixed(6)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
  final parts = raw.split('.');
  final intPart = parts.first;
  final grouped = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) grouped.write('.');
    grouped.write(intPart[i]);
  }
  final result = parts.length > 1 && parts[1].isNotEmpty
      ? '$grouped,${parts[1]}'
      : grouped.toString();
  return negative ? '-$result' : result;
}

sealed class _Token {}

class _Number extends _Token {
  _Number(this.value);
  final double value;
}

class _Op extends _Token {
  _Op(this.symbol);
  final String symbol;
}

List<_Token> _tokenize(String input) {
  final s = input
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('−', '-')
      .replaceAll(' ', '');
  final tokens = <_Token>[];
  var i = 0;
  while (i < s.length) {
    final ch = s[i];
    if ('+-*/%()'.contains(ch)) {
      tokens.add(_Op(ch));
      i++;
    } else if (RegExp(r'[0-9.,]').hasMatch(ch)) {
      final start = i;
      var seenDecimal = false;
      while (i < s.length && RegExp(r'[0-9.,]').hasMatch(s[i])) {
        if (s[i] == '.' || s[i] == ',') {
          // Titik ribuan ala Indonesia: 1.500 -> 1500 bila diikuti 3 digit
          // dan tidak ada desimal lain; selain itu anggap desimal.
          final rest = s.substring(i + 1);
          final isThousands = s[i] == '.' &&
              !seenDecimal &&
              RegExp(r'^\d{3}(\D|$)').hasMatch(rest);
          if (!isThousands) {
            if (seenDecimal) {
              throw const FormatException('Angka tidak valid.');
            }
            seenDecimal = true;
          }
        }
        i++;
      }
      var text = s.substring(start, i);
      if (seenDecimal) {
        // Pisahkan ribuan dari desimal: buang titik ribuan, koma -> titik.
        final decimalIndex = text.lastIndexOf(RegExp(r'[.,]'));
        final intPart = text
            .substring(0, decimalIndex)
            .replaceAll('.', '')
            .replaceAll(',', '');
        final fracPart = text.substring(decimalIndex + 1);
        text = '$intPart.$fracPart';
      } else {
        text = text.replaceAll('.', '').replaceAll(',', '');
      }
      final value = double.tryParse(text);
      if (value == null) throw const FormatException('Angka tidak valid.');
      tokens.add(_Number(value));
    } else {
      throw FormatException('Karakter tidak dikenal: $ch');
    }
  }
  return tokens;
}

class _Parser {
  _Parser(this.tokens);

  final List<_Token> tokens;
  var _pos = 0;

  bool get atEnd => _pos >= tokens.length;

  _Token? get _peek => atEnd ? null : tokens[_pos];

  bool _eat(String symbol) {
    final t = _peek;
    if (t is _Op && t.symbol == symbol) {
      _pos++;
      return true;
    }
    return false;
  }

  double parseExpression() {
    var value = _parseTerm();
    while (true) {
      if (_eat('+')) {
        value += _parseTerm();
      } else if (_eat('-')) {
        value -= _parseTerm();
      } else {
        return value;
      }
    }
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (true) {
      if (_eat('*')) {
        value *= _parseFactor();
      } else if (_eat('/')) {
        final divisor = _parseFactor();
        if (divisor == 0) {
          throw const FormatException('Tidak bisa dibagi nol.');
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  double _parseFactor() {
    var value = _parseUnary();
    while (_eat('%')) {
      value /= 100;
    }
    return value;
  }

  double _parseUnary() {
    if (_eat('-')) return -_parseUnary();
    if (_eat('+')) return _parseUnary();
    return _parsePrimary();
  }

  double _parsePrimary() {
    final t = _peek;
    if (t is _Number) {
      _pos++;
      return t.value;
    }
    if (_eat('(')) {
      final value = parseExpression();
      if (!_eat(')')) {
        throw const FormatException('Kurung tidak ditutup.');
      }
      return value;
    }
    throw const FormatException('Ekspresi tidak valid.');
  }
}
