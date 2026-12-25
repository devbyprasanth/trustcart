import 'package:dio/dio.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/network/api_error_handler.dart';

/// Call anywhere with `ApiService.get(url)`, `ApiService.post(url, payload: ...)`, etc.
class ApiService {
  ApiService._();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(_interceptor());

  static InterceptorsWrapper _interceptor() => InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers.putIfAbsent('Content-Type', () => 'application/json');
          options.headers.putIfAbsent('Accept', () => 'application/json');
          handler.next(options);
        },
        onResponse: (res, handler) {
          handler.next(res);
        },
        onError: (err, handler) {
          handler.next(
            DioException(
              requestOptions: err.requestOptions,
              response: err.response,
              type: err.type,
              error: ApiErrorHandler.handle(err),
            ),
          );
        },
      );

  static Future<Response<dynamic>> get(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) =>
      _dio.get(url, queryParameters: queryParameters);

  static Future<Response<dynamic>> post(String url, {dynamic payload}) =>
      _dio.post(url, data: payload);

  static Future<Response<dynamic>> put(String url, {dynamic payload}) =>
      _dio.put(url, data: payload);

  static Future<Response<dynamic>> delete(String url, {dynamic payload}) =>
      _dio.delete(url, data: payload);
}
