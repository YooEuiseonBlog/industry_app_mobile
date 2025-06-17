import 'package:flutter/services.dart';

/// 전화번호 자동 포맷터: 숫자만 입력받아 즉시 포맷팅 (예: 01012345678 → "010-1234-5678")
class PhoneNumberFormatter extends TextInputFormatter {
  static const maxLength = 11; // 최대 11자리

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length > maxLength) {
      return oldValue;
    }

    String formatted = digitsOnly;
    if (digitsOnly.length >= 4 && digitsOnly.length < 8) {
      formatted = '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}';
    } else if (digitsOnly.length >= 8) {
      formatted =
          '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 7)}-${digitsOnly.substring(7)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
