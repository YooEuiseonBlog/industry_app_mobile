import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class PoService {
  final DioCookieClient _client;

  PoService({DioCookieClient? client}) : _client = client ?? DioCookieClient();

  /// industCd에 해당하는 PO 아이템 리스트를 필터와 함께 가져옵니다.
  Future<List<Map<String, dynamic>>> getPoItemList({
    List<String>? supplyTypes,
    List<String>? mainCategories,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final query = <String, dynamic>{
        if (supplyTypes != null && supplyTypes.isNotEmpty)
          'supplyTypes': supplyTypes,
        if (mainCategories != null && mainCategories.isNotEmpty)
          'mainCategories': mainCategories,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
      };

      final Response<List<dynamic>> res = await _client.dio.get<List<dynamic>>(
        '/mobile/idst/po',
        queryParameters: query,
      );

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
          'getPoItemList DioError: ${e.response?.statusCode} ${e.message}');
      return [];
    } catch (e) {
      debugPrint('getPoItemList Unexpected error: $e');
      return [];
    }
  }
}
