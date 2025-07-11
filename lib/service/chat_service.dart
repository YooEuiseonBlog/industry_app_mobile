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

  Future<void> insertChatRoom({
    required String partnerCd,
    required int partnerId,
  }) async {
    try {
      await _client.dio.post(
        '/mobile/idst/chat',
        data: <String, dynamic>{
          'partnerCd': partnerCd,
          'partnerId': partnerId,
        },
      );
    } on DioException catch (e) {
      debugPrint('inserChatRoom err: $e');
      rethrow;
    }
  }

  Future<void> deleteChatRoom({required int chatRoomId}) async {
    try {
      await _client.dio.delete('/mobile/idst/chat/$chatRoomId');
    } on DioException catch (e) {
      debugPrint('deleteChatRoom err: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectChatPartnerList() async {
    try {
      final resp =
          await _client.dio.get<List<dynamic>>('/mobile/idst/chat/partner');
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectChatPartnerList ex: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectChatContent({
    required int chatRoomId,
  }) async {
    final resp = await _client.dio.get<List<dynamic>>('/chat/$chatRoomId');
    return (resp.data ?? []).cast<Map<String, dynamic>>();
  }
}
