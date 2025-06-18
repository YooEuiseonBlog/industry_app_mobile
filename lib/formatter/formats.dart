import 'package:intl/intl.dart';

/// num 타입 금액을 “1,234,567” 형태로 포맷
String formatCurrency(num amount) {
  final formatter = NumberFormat.decimalPattern('ko_KR');
  return formatter.format(amount);
}

/// 문자열 금액을 파싱 후 포맷. 파싱 실패 시 원본 반환
String formatCurrencyFromString(String amountStr) {
  try {
    final value = num.parse(amountStr);
    return formatCurrency(value);
  } catch (_) {
    return amountStr;
  }
}
