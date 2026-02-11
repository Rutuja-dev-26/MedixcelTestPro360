import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class AllUserHomeController extends DioClient {

  Future<Response?> readyForVerification(token) async =>
      await requestGET(
          path: "/app/lab-configurations",
          token: token);
}