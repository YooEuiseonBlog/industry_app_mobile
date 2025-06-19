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

/// 주어진 DateTime 또는 현재 시각을 "yyyyMMdd" 형태의 문자열로 반환합니다.
String toYyyyMMdd([DateTime? date]) {
  final dt = date ?? DateTime.now();
  return DateFormat('yyyyMMdd').format(dt);
}

/// "yyyyMMdd" 형태의 문자열을 구분자(sep)를 사용해 "yyyy{sep}MM{sep}dd" 형태로 반환합니다.
String formatYyyyMMdd(String ymd, String sep) {
  if (ymd.length != 8) {
    // 길이가 8이 아니면 원본 그대로 반환
    return ymd;
  }
  final y = ymd.substring(0, 4);
  final m = ymd.substring(4, 6);
  final d = ymd.substring(6, 8);
  return [y, m, d].join(sep);
}

/// "yyyyMMdd" 형태의 문자열 [ymd]를 DateTime 객체로 변환합니다.
/// 유효하지 않은 형식이거나 파싱 실패 시 null을 반환합니다.
/// 예시: parseYyyyMMdd("20250528") -> DateTime(2025, 5, 28)
DateTime? parseYyyyMMdd(String? ymd) {
  if (ymd == null || ymd.length != 8) return null;
  final y = int.tryParse(ymd.substring(0, 4));
  final m = int.tryParse(ymd.substring(4, 6));
  final d = int.tryParse(ymd.substring(6, 8));
  if (y != null && m != null && d != null) {
    return DateTime(y, m, d);
  }
  return null;
}
