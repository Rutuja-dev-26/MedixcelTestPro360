import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class CancelProfileTestController extends DioClient {
  Future<Response?> cancelProfileTest(jsonData, token) async =>
      await requestPOST(
          path: "/app/profile/cancle-test",
          body: jsonData,
          token: token);
}