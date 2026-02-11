
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';



class ChangePasswordController extends DioClient {

  Future<Response?> changePassword(jsonData, token) async =>
      await requestPOST(
          path: " /app/change-password",
          body: jsonData,
          token: token);
}
