// ignore_for_file: avoid_catches_without_on_clauses

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:oth_app/helpers/api_config_helper.dart';

enum ResponseError { other, timeout }

class BaseService {
  factory BaseService() => _singleton;
  static final BaseService _singleton = BaseService._();

  BaseService._();

  Dio _getDio() {
    final Dio dio = Dio();

    dio.options = BaseOptions(
      baseUrl: getApiUrl(),
      contentType: ContentType.json.toString(),
      connectTimeout: 220000,
      receiveTimeout: 220000,
    );

    // Currently uses default settings, 'The main responsibility of
    // ConnectionManager is to implement a connection reuse strategy for http2.'
    dio.httpClientAdapter = Http2Adapter(
      ConnectionManager(),
    );

    return dio;
  }

  Future<Response> get(String path, {Map query, int requestCount = 0}) async {
    try {
      return await _getDio().get(
        path,
        queryParameters: query,
        options: Options(
          contentType: ContentType.json.toString(),
        ),
      );
    } catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (error is ResponseError) {
        if (error == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final int newRequestCount = requestCount - 1;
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
    } catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (error is ResponseError) {
        if (error == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final int newRequestCount = requestCount - 1;
            return post(path, data, requestCount: newRequestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }

  dynamic _parseError(Exception error, stacktrace) {
    if (error is DioError) {
      if (error.type == DioErrorType.response) {
        return error;
      } else if (error.type == DioErrorType.connectTimeout ||
          error.type == DioErrorType.sendTimeout ||
          error.type == DioErrorType.receiveTimeout) {
        return ResponseError.timeout;
      } else if (error.type == DioErrorType.other) {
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
          connectTimeout: 5000,
          receiveTimeout: 100000,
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
    } catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (error is ResponseError) {
        if (error == ResponseError.timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            final int newRequestCount = requestCount - 1;
            return postUrlEncoded(path, data, requestCount: newRequestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }
}
