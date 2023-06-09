import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:oth_app/helpers/api_config_helper.dart';

enum ResponseError { other, timeout }

class BaseService {
  factory BaseService() => _singleton;

  BaseService._();

  static final BaseService _singleton = BaseService._();

  Dio _getDio() => Dio()
    ..options = BaseOptions(
      baseUrl: getApiUrl(),
      contentType: ContentType.json.toString(),
      connectTimeout: const Duration(seconds: 220),
      receiveTimeout: const Duration(seconds: 220),
    )
    ..httpClientAdapter = Http2Adapter(
      // Currently uses default settings, 'The main responsibility of
      // ConnectionManager is to implement a connection reuse strategy for
      // http2.'
      ConnectionManager(),
    );

  Future<Response> get(String path, {Map query, int requestCount = 0}) async {
    try {
      return await _getDio().get(
        path,
        queryParameters: query,
        options: Options(
          contentType: ContentType.json.toString(),
        ),
      );
    } on Exception catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (parsedError is ResponseError) {
        if (parsedError == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final newRequestCount = requestCount - 1;
            return get(path, query: query, requestCount: newRequestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }

  Future<Response> post(
    String path,
    Map<String, dynamic> data, {
    int requestCount = 0,
  }) async {
    try {
      return await _getDio().post(path, data: data);
    } on Exception catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (parsedError is ResponseError) {
        if (parsedError == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final newRequestCount = requestCount - 1;
            return post(path, data, requestCount: newRequestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }

  dynamic _parseError(Exception error, stacktrace) {
    if (error is DioException) {
      if (error.type == DioExceptionType.badResponse) {
        return error;
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return ResponseError.timeout;
      } else if (error.type == DioExceptionType.unknown) {
        if (error.error is SocketException) {
          final SocketException socketException = error.error;
          if (socketException.osError.errorCode == 7) {
            return ResponseError.timeout;
          }
        }
      }
    }
    return error;
  }

  Future<Response> postUrlEncoded(
    String path,
    String data, {
    int requestCount = 0,
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: path,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 100),
        ),
      );

      final postData = utf8.encode(data);

      return await dio.post(
        '/post',
        data: Stream.fromIterable([postData]),
        // Send data with "application/x-www-form-urlencoded" format
        options: Options(
          headers: {
            // Set content-length
            HttpHeaders.contentLengthHeader: postData.length,
          },
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
    } on Exception catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (parsedError is ResponseError) {
        if (parsedError == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final newRequestCount = requestCount - 1;
            return postUrlEncoded(path, data, requestCount: newRequestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }
}
