import 'package:app/core/network/api_client.dart';
import 'package:app/core/network/api_config.dart';
import 'package:app/core/network/api_error_handler.dart';
import 'package:dio/dio.dart';

class AiSupportService {
  final Dio _api = ApiClient().dio;

  Future<Map<String, dynamic>> getHistory({
    int limit = 25,
    String? beforeId,
  }) async {
    try {
      final query = <String, dynamic>{'limit': limit};
      if (beforeId != null && beforeId.isNotEmpty) {
        query['before_id'] = beforeId;
      }
      final res = await _api.get(
        ApiConfig.aiSupportHistory,
        queryParameters: query,
      );
      return {
        'is_success': true,
        'message': res.data['message'],
        'data': res.data['data'],
      };
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendMessage(String message) async {
    try {
      final res = await _api.post(
        ApiConfig.aiSupportMessages,
        data: {'message': message},
        // Gọi AI (kèm fallback nhiều provider nếu quá tải) có thể mất > 15s mặc định của ApiClient.
        options: Options(receiveTimeout: const Duration(seconds: 35)),
      );
      return {
        'is_success': true,
        'message': res.data['message'],
        'data': res.data['data'],
      };
    } on DioException catch (e) {
      final handled = ApiErrorHandler.handleError(e);
      final body = e.response?.data;
      if (body is Map && body['data'] != null) {
        handled['data'] = body['data'];
      }
      return handled;
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }

  Future<Map<String, dynamic>> clearHistory() async {
    try {
      final res = await _api.delete(ApiConfig.aiSupportHistory);
      return {
        'is_success': true,
        'message': res.data['message'],
        'data': res.data['data'],
      };
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }
}

