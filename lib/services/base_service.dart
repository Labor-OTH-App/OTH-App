import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_http2_adapter/dio_http2_adapter.dart';
import 'package:oth_app/helpers/api_config_helper.dart';

enum ResponseError { Other, Timeout }

class BaseService {
  factory BaseService() => _singleton;
  static final BaseService _singleton = BaseService._();

  BaseService._();

  Dio _getDio() {
    Dio dio = Dio();

    dio.options = BaseOptions(
      baseUrl: ApiConfigHelper.getApiUrl(),
      contentType: ContentType.json.toString(),
      responseType: ResponseType.json,
      connectTimeout: 220000,
      receiveTimeout: 220000,
    );

    dio.httpClientAdapter = Http2Adapter(
      ConnectionManager(
          // currently uses default settings, 'The main responsibility of ConnectionManager is to implement a connection reuse strategy for http2.'
          ),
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
        if (error == ResponseError.Timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            return get(path, query: query, requestCount: --requestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }

  Future<Response> post(String path, Map<String, dynamic> data,
      {int requestCount = 0}) async {
    try {
      return await _getDio().post(path, data: data);
    } catch (error, stacktrace) {
      final parsedError = _parseError(error, stacktrace);
      if (error is ResponseError) {
        if (error == ResponseError.Timeout) {
          if (requestCount > 0) {
            await Future.delayed(const Duration(milliseconds: 50));
            return post(path, data, requestCount: --requestCount);
          }
        }
      }
      return Future.error(parsedError);
    }
  }

  dynamic _parseError(error, stacktrace) {
    if (error is DioError) {
      if (error.type == DioErrorType.RESPONSE) {
        return error;
      } else if (error.type == DioErrorType.CONNECT_TIMEOUT ||
          error.type == DioErrorType.SEND_TIMEOUT ||
          error.type == DioErrorType.RECEIVE_TIMEOUT) {
        return ResponseError.Timeout;
      } else if (error.type == DioErrorType.DEFAULT) {
        if (error.error is SocketException) {
          if (error.error.osError.errorCode == 7) {
            return ResponseError.Timeout;
          }
        }
      }
    }
    return error;
  }

  Future<Response> postUrlEncoded(String path, String data, {int requestCount = 0}) async {
    try {
      var dio = Dio(BaseOptions(
        baseUrl: path,
        connectTimeout: 5000,
        receiveTimeout: 100000,
      ));

      Response response;
      var postData = utf8.encode(data);

      response = await dio.post(
        '/post',
        data: Stream.fromIterable([postData]),
        // Send data with "application/x-www-form-urlencoded" format
        options: Options(
            headers: {
              // Set content-length
              HttpHeaders.contentLengthHeader: postData.length,
            },
            contentType: Headers.formUrlEncodedContentType
        ),
      );
      return response;
    } catch (error, stacktrace) {
        final parsedError = _parseError(error, stacktrace);
        if (error is ResponseError) {
          if (error == ResponseError.Timeout) {
            if (requestCount > 0) {
              await Future.delayed(const Duration(milliseconds: 50));
              return postUrlEncoded(path, data, requestCount: --requestCount);
            }
          }
        }
        return Future.error(parsedError);
    }
  }
}
