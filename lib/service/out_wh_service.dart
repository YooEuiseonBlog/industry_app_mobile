import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class OutWhService {
  Future<List<Map<String, dynamic>>> selectFixSoItemList() async {
    try {
      final resp =
          await DioCookieClient.http.get<List<dynamic>>('/mobile/idst/outwh');
      return (resp.data ?? []).cast();
    } on DioException catch (e) {
      debugPrint('selectFixSoItemList:$e');
      rethrow;
    }
  }

  Future<void> submitOutWhList({
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) throw Exception('items에 data가 없습니다.');
    try {
      await DioCookieClient.http
          .post('/mobile/idst/outwh', data: {'items': items});
    } on DioException catch (e) {
      debugPrint('submitOutWhList error: $e');
      rethrow;
    }
  }
}
