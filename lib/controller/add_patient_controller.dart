import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class AddPatientController extends DioClient {
  Future<Response?> addPatientResponse(
      String authToken, dynamic jsonData) async {
    try {
      final options = Options(
        headers: {
          "Authorization": "Bearer $authToken",
          "Content-Type": "application/json",
        },
      );

      var response = await dio.post(
        "/app/patient",
        data: jsonData,
        options: options,
      );

      if (kDebugMode) {
        log(jsonEncode(response.data),
            name: '/app/patient - ${response.statusCode}');
      }

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError: ${ex.message}');
      throw Exception(ex.message);
    }
  }
}
