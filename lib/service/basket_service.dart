import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/service/dio_service.dart';
import 'package:provider/provider.dart';

class BasketService {
  Future<List<Map<String, dynamic>>> selectBasketList() async {
    final res =
        await DioCookieClient.http.get<List<dynamic>>('/mobile/idst/basket');
    return (res.data ?? []).cast<Map<String, dynamic>>();
  }

  Future<int> countBasketList() async {
    final res = await DioCookieClient.http.get<int>('/mobile/idst/count');
    return res.data ?? 0;
  }

  Future<void> fetchBasketCount({required BuildContext cxt}) async {
    final count = await countBasketList();
    if (cxt.mounted) {
      cxt.read<AppStateProvider>().setBasketCount(count);
    }
  }

  Future<bool> existBasket({
    required String partnerCd,
    required int itemId,
  }) async {
    final queryParam = <String, dynamic>{
      'partnerCd': partnerCd,
      'itemId': itemId,
    };
    final res = await DioCookieClient.http.get<bool>(
      '/mobile/idst/exist',
      queryParameters: queryParam,
    );
    return res.data ?? false;
  }

  Future<void> upsertBasket({
    required String partnerCd,
    required int itemId,
    required double bkQty,
  }) async {
    try {
      final data = <String, dynamic>{
        'partnerCd': partnerCd,
        'itemId': itemId,
        'bkQty': bkQty,
      };
      await DioCookieClient.http.post(
        '/mobile/idst/basket',
        data: data,
      );
    } on DioException catch (e) {
      debugPrint('upsert fail: $e');
      rethrow;
    }
  }

  Future<void> updateBasket({
    required String partnerCd,
    required int itemId,
    required double bkQty,
  }) async {
    try {
      final data = <String, dynamic>{
        'partnerCd': partnerCd,
        'itemId': itemId,
        'bkQty': bkQty,
      };
      await DioCookieClient.http.patch(
        '/mobile/idst/basket',
        data: data,
      );
    } on DioException catch (e) {
      debugPrint('update fail: $e');
      rethrow;
    }
  }

  Future<void> deleteBasket({
    required String partnerCd,
    required int itemId,
  }) async {
    try {
      final data = <String, dynamic>{
        'partnerCd': partnerCd,
        'itemId': itemId,
      };
      await DioCookieClient.http.delete(
        '/mobile/idst/basket',
        data: data,
      );
    } catch (e) {
      debugPrint('delete fail: $e');
      rethrow;
    }
  }
}
