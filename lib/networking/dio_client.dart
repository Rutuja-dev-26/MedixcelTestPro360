import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:developer';

import 'package:medixcel_test_pro360/networking/api_endpoints.dart';

import '../common/constant.dart';

class DioClient {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  final Dio dio_ABHA = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl_ABHA,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  final Dio dio_ABHAUAT = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl_ABHAUAT,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

 Future<Response?> requestPOST({required String path, dynamic body, required String token}) async {
    try {
      var response = await dio.post(path, data: body, options: Options(headers:{'Content-Type': 'application/json',
        "Authorization":"Bearer ${token}"},));

      if (kDebugMode) {
        log(jsonEncode(response.data), name: '$path - ${response.statusCode}');
      }
      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      throw Exception((ex.message));
    }
  }

  Future<Response?> requestGET({required String path, required String token}) async {
   //var token = 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMVc0cnVOS2U4VVVHYW03VHRYRnBWIiwiaWF0IjoxNzI4MzA0MzgxLCJuYmYiOjE3MjgzMDQzODEsImV4cCI6MTcyODMwNzk4MSwic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMTYifQ.Eamqvc_KyWshxOtWsIYJdDcB1osBNIqBv2WwxWef4rM';
    try {
      var response = await dio.get(path , options: Options(headers:{"Authorization":"Bearer $token"},));

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      throw Exception((ex.message));
    }
  }

  Future<Response?> requestPOSTABHA({required String path, dynamic body, required String token}) async {
    try {
      var response = await dio_ABHA.post(path, data: body, options: Options(headers:{'Content-Type': 'application/json',
        "Authorization":"Bearer ${Constant.tokenMobile}"},));

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      var res = ex.response;
      return res;
    }
  }


  Future<Response?> requestGETABHA({required String path, required String token}) async {
    //var token = 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMVc0cnVOS2U4VVVHYW03VHRYRnBWIiwiaWF0IjoxNzI4MzA0MzgxLCJuYmYiOjE3MjgzMDQzODEsImV4cCI6MTcyODMwNzk4MSwic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMTYifQ.Eamqvc_KyWshxOtWsIYJdDcB1osBNIqBv2WwxWef4rM';
    try {
      var response = await dio_ABHA.get(path , options: Options(headers:{"Authorization":"Bearer ${Constant.tokenMobile}"},));

      if (kDebugMode) {
        log(jsonEncode(response.data), name: '$path - ${response.statusCode}');
      }
      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      throw Exception((ex.message));
    }
  }

  Future<Response?> requestPOSTABHAUAT({required String path, dynamic body, required String token}) async {
    try {
      var response = await dio_ABHAUAT.post(path, data: body, options: Options(headers:{'Content-Type': 'application/json',
        "Authorization":"Bearer ${Constant.tokenMobile}"},));

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError${ex.message}');
      var res = ex.response;
      return res;
    }
  }

}
