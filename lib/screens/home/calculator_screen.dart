import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/calculator.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../transactions/add_transaction_screen.dart';

/// Kalkulator simpel praktis: ketik, lihat hasil langsung,
/// salin hasil, atau langsung catat jadi transaksi.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String? _error;

  double? get _result {
    if (_expression.trim().isEmpty) return null;
    try {
      return evaluateExpression(_expression);
    } on FormatException {
      return null;
    }
  }

  void _press(String key) {
    setState(() {
      _error = null;
      switch (key) {
        case 'C':
          _expression = '';
        case '⌫':
          if (_expression.isNotEmpty) {
            _expression = _expression.substring(0, _expression.length - 1);
          }
        case '=':
          final result = _result;
          if (result == null) {
            _error = 'Hitungannya belum valid.';
          } else {
            _expression = formatCalculatorResult(result)
                .replaceAll('.', '')
                .replaceAll(',', '.');
          }
        case '000':
          _expression = _expression.isEmpty ? '' : '${_expression}000';
        default:
          _expression += key;
      }
    });
  }

  Future<void> _copyResult() async {
    final result = _result;
    if (result == null) return;
    await Clipboard.setData(
      ClipboardData(text: formatCalculatorResult(result)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Hasil disalin.')));
  }

  void _recordAsTransaction() {
    final result = _result;
    if (result == null || result <= 0) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(initialAmount: result.round()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _expression.isEmpty ? '0' : _expression,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _error ??
                            (result == null
                                ? 'Hasil muncul di sini'
                                : '= ${formatCalculatorResult(result)}'),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: _error != null
                              ? MoneyLogColors.expense
                              : MoneyLogColors.primary,
                        ),
                      ),
                      if (result != null && result > 0)
                        Text(
                          Money.format(result.round()),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13,
                            color: MoneyLogColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: result == null ? null : _copyResult,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Salin hasil'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (result == null || result <= 0)
                          ? null
                          : _recordAsTransaction,
                      icon: const Icon(Icons.receipt_long_rounded, size: 18),
                      label: const Text('Catat transaksi'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.35,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final key in const [
                      'C',
                      '(',
                      ')',
                      '÷',
                      '7',
                      '8',
                      '9',
                      '×',
                      '4',
                      '5',
                      '6',
                      '-',
                      '1',
                      '2',
                      '3',
                      '+',
                      '0',
                      '000',
                      ',',
                      '⌫',
                      '%',
                      '=',
                    ])
                      _CalcKey(
                        label: key,
                        wide: key == '=',
                        onTap: () => _press(key),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalcKey extends StatelessWidget {
  const _CalcKey({required this.label, required this.onTap, this.wide = false});

  final String label;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final isOperator = '÷×-+()%'.contains(label);
    final isClear = label == 'C' || label == '⌫';
    final isEquals = label == '=';
    return Material(
      color: isEquals
          ? MoneyLogColors.primary
          : isOperator || isClear
              ? MoneyLogColors.primarySoft
              : MoneyLogColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isEquals
                  ? Colors.white
                  : isClear
                      ? MoneyLogColors.expense
                      : MoneyLogColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
