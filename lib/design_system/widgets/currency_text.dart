import 'package:flutter/material.dart';

/// Displays an integer amount formatted as Indonesian Rupiah (e.g. `Rp 25.000`)
/// using tabular numeric figures for clean alignment in carts and summaries.
class CurrencyText extends StatelessWidget {
  const CurrencyText(
    this.amount, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.symbol = 'Rp ',
  });

  final int amount;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final String symbol;

  /// Formats [amount] with `.` as thousands separator, matching `id-ID` style.
  static String format(int amount, {String symbol = 'Rp '}) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }

    final prefix = isNegative ? '-$symbol' : symbol;
    return '$prefix${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? Theme.of(context).textTheme.titleSmall;
    final existingFeatures = baseStyle?.fontFeatures ?? const <FontFeature>[];
    final effectiveStyle = (baseStyle ?? const TextStyle()).copyWith(
      fontFeatures: <FontFeature>[
        ...existingFeatures,
        const FontFeature.tabularFigures(),
      ],
    );

    return Text(
      format(amount, symbol: symbol),
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
