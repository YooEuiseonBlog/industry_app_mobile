import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class ChatService {
  final DioCookieClient _client;

  ChatService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  Future<List<Map<String, dynamic>>> selectChatRoomList() async {
    try {
      final resp = await _client.dio.get<List<dynamic>>('/mobile/idst/chat');
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectChatRoomList ex: $e');
      rethrow;
    }
  }
}
