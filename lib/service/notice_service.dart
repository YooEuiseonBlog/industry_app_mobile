import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class NoticeService {
  Future<List<Map<String, dynamic>>> selectNoticeList() async {
    try {
      final resp =
          await DioCookieClient.http.get<List<dynamic>>('/mobile/idst/notice');
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectNoticeList dio ex: $e');
      return [];
    }
  }
}
