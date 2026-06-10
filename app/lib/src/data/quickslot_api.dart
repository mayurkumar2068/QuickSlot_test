import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../core/config.dart';
import '../domain/entities/models.dart';
import '../domain/exceptions/api_exception.dart';

export '../domain/exceptions/api_exception.dart';

class QuickSlotApi {
  QuickSlotApi({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;
  final _dateFormatter = DateFormat('yyyy-MM-dd');
  String? _accessToken;

  static Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    if (AppEnvironment.enableVerboseLogs) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: false),
      );
    }
    return dio;
  }

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await _safeCall(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'username': username, 'password': password},
      ),
    );
    return AuthSession.fromJson(response.data!);
  }

  Future<AuthSession> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _safeCall(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name,
          'username': username,
          'email': email,
          'password': password,
        },
      ),
    );
    return AuthSession.fromJson(response.data!);
  }

  Future<AppUser> getMe() async {
    final response = await _safeCall(
      () => _dio.get<Map<String, dynamic>>('/auth/me', options: _authOptions()),
    );
    return AppUser.fromJson(response.data!);
  }

  Future<List<Venue>> getVenues() async {
    final response = await _safeCall(
      () => _dio.get<List<dynamic>>('/venues', options: _authOptions()),
    );
    final list = response.data ?? <dynamic>[];
    return list
        .map((item) => Venue.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<SlotStatus>> getSlots({
    required int venueId,
    required DateTime date,
  }) async {
    final response = await _safeCall(
      () => _dio.get<List<dynamic>>(
        '/venues/$venueId/slots',
        queryParameters: {'date': _dateFormatter.format(date)},
        options: _authOptions(),
      ),
    );
    final list = response.data ?? <dynamic>[];
    return list
        .map((item) => SlotStatus.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> bookSlot({
    required int venueId,
    required int slotId,
    required DateTime date,
  }) async {
    final response = await _safeCall(
      () => _dio.post<Map<String, dynamic>>(
        '/bookings',
        data: {
          'venue_id': venueId,
          'slot_id': slotId,
          'booking_date': _dateFormatter.format(date),
        },
        options: _authOptions(),
      ),
    );
    return Booking.fromJson(response.data!);
  }

  Future<List<Booking>> getUserBookings({required int userId}) async {
    final response = await _safeCall(
      () => _dio.get<List<dynamic>>(
        '/users/$userId/bookings',
        options: _authOptions(),
      ),
    );
    final list = response.data ?? <dynamic>[];
    return list
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> cancelBooking({required int bookingId}) async {
    await _safeCall(
      () => _dio.delete<void>('/bookings/$bookingId', options: _authOptions()),
    );
  }

  Future<void> logout() async {
    await _safeCall(
      () => _dio.post<void>('/auth/logout', options: _authOptions()),
    );
  }

  Options _authOptions() {
    if (_accessToken == null || _accessToken!.isEmpty) {
      throw const ApiException(message: 'Session expired. Please login again.');
    }
    return Options(headers: {'Authorization': 'Bearer $_accessToken'});
  }

  Future<Response<T>> _safeCall<T>(Future<Response<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      String message = 'Something went wrong. Please try again.';
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        message = 'Cannot connect to backend right now. Please try again.';
      } else if (data is Map<String, dynamic>) {
        final detail = data['detail'];
        if (detail is String) {
          message = detail;
        } else if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map && first['msg'] is String) {
            message = first['msg'] as String;
          } else {
            message = detail.join(', ');
          }
        }
      } else if (error.message != null) {
        message = error.message!;
      }
      throw ApiException(message: message, statusCode: statusCode);
    }
  }
}
