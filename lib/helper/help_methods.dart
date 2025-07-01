import 'package:flutter/material.dart';
import 'package:industry_app_mobile/model/address_models.dart';
import 'package:industry_app_mobile/screen/mypage/industry/search_addr_screen.dart';

Future<DateTime?> pickDate({
  required BuildContext context,
  required DateTime initial,
  required String title,
}) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(now.year - 100),
    lastDate: DateTime(now.year + 100),
    helpText: title,
    cancelText: '취소',
    confirmText: '확인',
    locale: const Locale('ko'),
    useRootNavigator: true,
  );
  return picked;
}

/// 주소 검색 화면을 띄우고, 선택된 Juso 객체를 반환합니다.
Future<Juso?> showAddressSearch({
  required BuildContext context,
}) async {
  // SearchAddrScreen으로 이동해 결과를 받아옵니다.
  final Juso? result = await Navigator.push<Juso>(
    context,
    MaterialPageRoute(builder: (_) => const SearchAddrScreen()),
  );
  // 선택된 Juso를 반환
  return result;
}
