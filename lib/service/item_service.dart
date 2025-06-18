import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class ItemService {
  final DioCookieClient _client;

  ItemService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  Future<List<Map<String, dynamic>>> getItemList({
    String? itemNm,
    String? mainCtgry,
    String? midCtgry,
    String? subCtgry,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final res = await _client.dio.get('/mobile/idst/item', queryParameters: {
        'itemNm': itemNm,
        'mainCtgry': mainCtgry,
        'midCtgry': midCtgry,
        'subCtgry': subCtgry,
        'minPrice': minPrice,
        'maxPrice': maxPrice,
      });

      // 방법1: cast
      final items = (res.data as List).cast<Map<String, dynamic>>();

      // // 방법2: map + Map.from
      // final items2 = (res.data as List<dynamic>)
      //     .map((e) => Map<String, dynamic>.from(e))
      //     .toList();

      return items;
    } on Exception catch (e) {
      debugPrint('$e');
      rethrow;
    }
  }
}
