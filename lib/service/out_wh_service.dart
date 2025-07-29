import 'package:industry_app_mobile/service/dio_service.dart';

class OutWhService {
  Future<List<Map<String, dynamic>>> selectFixSoItemList() async {
    final resp =
        await DioCookieClient.http.get<List<dynamic>>('/mobile/idst/outwh');
    return (resp.data ?? []).cast();
  }
}
