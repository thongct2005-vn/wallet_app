import 'dart:io';
import 'package:app/core/network/api_client.dart';
import 'package:app/core/network/api_config.dart';
import 'package:app/core/network/api_error_handler.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final api = ApiClient().dio;
  static const _storage = FlutterSecureStorage();
  static const Duration _mailTimeout = Duration(seconds: 30);

  Options get _public => Options(extra: {'skipAuth': true});

  Options get _publicMail => Options(
    extra: {'skipAuth': true},
    sendTimeout: _mailTimeout,
    receiveTimeout: _mailTimeout,
  );

  // otp_token gửi qua header, không gửi trong body
  Options _withOtpToken(String otpToken, {Duration? timeout}) => Options(
    extra: {'skipAuth': true},
    headers: {'x-otp-token': otpToken},
    sendTimeout: timeout,
    receiveTimeout: timeout,
  );

  Map<String, dynamic> _errorWithStatus(Object e) {
    final result = <String, dynamic>{...ApiErrorHandler.handleError(e)};
    if (e is DioException) {
      result['status_code'] = e.response?.statusCode;
    }
    return result;
  }

  Future<Map<String, dynamic>> checkPhoneExist(String phone) async {
    try {
      final result = await api.post(
        ApiConfig.checkPhoneExists,
        data: {'phone': phone},
        options: _public,
      );
      return {
        'is_success': true,
        'message': result.data['message'],
        'data': result.data['data'],
      };
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }

  Future<Map<String, dynamic>> loginWithPhoneAndPassword(
    String phone,
    String password,
  ) async {
    try {
      final result = await api.post(
        ApiConfig.login,
        data: {'phone': phone, 'password': password},
        options: _publicMail,
      );

      return {
        'is_success': true,
        'message': result.data['message'],
        'otp_token': result.data['data']['otp_token'],
        'masked_email': result.data['data']['masked_email'],
        // 'email' (mặc định) hoặc 'totp' khi tài khoản đã bật Google Authenticator
        'otp_method': result.data['data']['otp_method'] ?? 'email',
        'require_cccd_last4':
            result.data['data']['require_cccd_last4'] == true,
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> verifyLoginOtp(
    String otpToken,
    String otp, {
    String? cccdLast4,
  }) async {
    try {
      final result = await api.post(
        ApiConfig.verifyLoginOtp,
        data: {
          'otp': otp,
          if (cccdLast4 != null && cccdLast4.isNotEmpty)
            'cccd_last4': cccdLast4,
        },
        options: _withOtpToken(otpToken),
      );

      final data = result.data['data'];
      if (data['must_change_password'] == true) {
        final user = Map<String, dynamic>.from(data['user_info'] ?? const {});
        return {
          'is_success': true,
          'must_change_password': true,
          'change_password_token': data['change_password_token'],
          'user_id': user['user_id'],
          'full_name': user['full_name'],
          'phone': user['phone'],
          'user_info': user,
          'message': result.data['message'],
        };
      }

      await _storage.write(
        key: 'access_token',
        value: data['token']['access_token'],
      );
      await _storage.write(
        key: 'refresh_token',
        value: data['token']['refresh_token'],
      );

      final user = data['user_info'];
      return {
        'is_success': true,
        'message': result.data['message'],
        'user_id': user['user_id'],
        'full_name': user['full_name'],
        'phone': user['phone'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  /// Đổi mật khẩu bắt buộc ở lần đăng nhập đầu tiên cho tài khoản do ADMIN tạo.
  Future<Map<String, dynamic>> changeFirstLoginPassword({
    required String changePasswordToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final result = await api.patch(
        ApiConfig.firstLoginChangePassword,
        data: {
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
        options: Options(
          extra: {'skipAuth': true},
          headers: {'x-change-password-token': changePasswordToken},
        ),
      );
      return {
        'is_success': true,
        'message': result.data['message'],
        'data': result.data['data'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Lấy mã QR (otpauth uri) để thêm tài khoản vào Google Authenticator.
  // Server kiểm tra số điện thoại + mật khẩu; chưa bật chính thức cho tới khi
  // người dùng đăng nhập xong và nhập mã đầu tiên (enableTotp).
  Future<Map<String, dynamic>> setupTotp({
    required String phone,
    required String password,
  }) async {
    try {
      final result = await api.post(
        ApiConfig.totpSetup,
        data: {'phone': phone, 'password': password},
        options: _public,
      );
      final data = result.data['data'];
      return {
        'is_success': true,
        'message': result.data['message'],
        'otpauth_uri': data['otpauth_uri'],
        'secret': data['secret'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Khôi phục khi mất Google Authenticator:
  // Bước 1: kiểm tra SĐT + mật khẩu và gửi OTP về email.
  Future<Map<String, dynamic>> requestTotpRecover({
    required String phone,
    required String password,
  }) async {
    try {
      final result = await api.post(
        ApiConfig.totpRecoverRequest,
        data: {'phone': phone, 'password': password},
        options: _publicMail,
      );
      final data = result.data['data'];
      return {
        'is_success': true,
        'message': result.data['message'],
        'otp_token': data['otp_token'],
        'masked_email': data['masked_email'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> resendTotpRecoverOtp(String otpToken) async {
    try {
      final result = await api.post(
        ApiConfig.totpRecoverResendOtp,
        data: {},
        options: _withOtpToken(otpToken, timeout: _mailTimeout),
      );
      return {'is_success': true, 'message': result.data['message']};
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Bước 2: xác thực OTP email (nếu chưa KYC thì tắt TOTP luôn; đã KYC thì trả về face_token).
  Future<Map<String, dynamic>> verifyTotpRecoverOtp({
    required String otpToken,
    required String otp,
  }) async {
    try {
      final result = await api.post(
        ApiConfig.totpRecoverVerifyOtp,
        data: {'otp': otp},
        options: _withOtpToken(otpToken),
      );
      final data = result.data['data'];
      return {
        'is_success': true,
        'message': result.data['message'],
        'disabled': data['disabled'] == true,
        'require_face': data['require_face'] == true,
        'face_token': data['face_token'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Bước 3 (nếu đã KYC): đối chiếu khuôn mặt rồi tắt Google Authenticator.
  Future<Map<String, dynamic>> verifyTotpRecoverFace({
    required String faceToken,
    required File faceImage,
  }) async {
    try {
      final formData = FormData.fromMap({
        'face': await MultipartFile.fromFile(faceImage.path),
      });
      final result = await api.post(
        ApiConfig.totpRecoverVerifyFace,
        data: formData,
        options: Options(
          extra: {'skipAuth': true},
          headers: {'x-recover-token': faceToken},
          sendTimeout: const Duration(seconds: 90),
          receiveTimeout: const Duration(seconds: 90),
        ),
      );
      return {
        'is_success': true,
        'message': result.data['message'],
        'disabled': result.data['data']?['disabled'] == true,
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Gọi sau khi đăng nhập (có access token): xác nhận mã đầu tiên để bật TOTP
  Future<Map<String, dynamic>> enableTotp(String code) async {
    try {
      final result = await api.post(ApiConfig.totpEnable, data: {'code': code});
      return {'is_success': true, 'message': result.data['message']};
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  // Gọi sau khi đăng nhập: tắt Google Authenticator, quay lại OTP qua email
  Future<Map<String, dynamic>> disableTotp() async {
    try {
      final result = await api.post(ApiConfig.totpDisable, data: {});
      return {'is_success': true, 'message': result.data['message']};
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> resendLoginOtp(String otpToken) async {
    try {
      final result = await api.post(
        ApiConfig.resendLoginOtp,
        data: {},
        options: _withOtpToken(otpToken, timeout: _mailTimeout),
      );
      return {'is_success': true, 'message': result.data['message']};
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> checkEmailExist(String email) async {
    try {
      final result = await api.post(
        ApiConfig.checkEmailExists,
        data: {'email': email},
        options: _public,
      );
      return {
        'is_success': true,
        'message': result.data['message'],
        'data': result.data['data'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> registerWithEmail({
    required String otpToken,
    required String otp,
    required String password,
  }) async {
    try {
      final result = await api.post(
        ApiConfig.verifyRegister,
        data: {'otp': otp, 'password': password},
        options: _withOtpToken(otpToken),
      );

      final data = result.data['data'];
      await _storage.write(
        key: 'access_token',
        value: data['token']['access_token'],
      );
      await _storage.write(
        key: 'refresh_token',
        value: data['token']['refresh_token'],
      );

      final user = data['user_info'];
      return {
        'is_success': true,
        'message': result.data['message'],
        'user_id': user['user_id'],
        'email': user['email'],
        'phone': user['phone'],
      };
    } catch (e) {
      return _errorWithStatus(e);
    }
  }

  Future<Map<String, dynamic>> register(String phone, String email) async {
    try {
      final result = await api.post(
        ApiConfig.register,
        data: {'phone': phone, 'email': email},
        options: _publicMail,
      );
      return {'is_success': true, 'message': result.data['message'], 'data':result.data['data']};
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final result = await api.post(ApiConfig.logout);
      return {'is_success': true, 'message': result.data['message']};
    } catch (e) {
      return ApiErrorHandler.handleError(e);
    }
  }
}