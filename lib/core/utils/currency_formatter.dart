import 'package:flutter/services.dart';

class CurrencyFormatter {
  static String formatRupiah(double amount) {
    // Custom robust formatting using regular expressions to avoid locale loading issues on some devices
    final String str = amount.round().abs().toString();
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final String formattedDigits = str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
    final String sign = amount < 0 ? '-' : '';
    return '${sign}Rp $formattedDigits';
  }
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    // Remove all non-digits
    String cleanText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (cleanText.isEmpty) {
      return newValue.copyWith(text: '', selection: const TextSelection.collapsed(offset: 0));
    }

    // Insert dots every 3 digits from the right
    String newText = cleanText.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
