import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class ReadyForVerificationController extends DioClient {
  Future<Response?> getReadyForVerification(jsonData, token) async =>
      await requestPOST(
          path: "/app/ready-for-verification",
          body: jsonData,
          token: token);

  Future<Response?> readyForProfileVerification(jsonData,token) async =>
      await requestPOST(
          path: "/app/profile/ready-for-verification",
          body: jsonData,
          token: token);

  Future<Response?> bulkTestVerification(jsonData,token) async =>
      await requestPOST(
          path: "/app/test-verification-bulk",
          body: jsonData,
          token: token);

  Future<Response?> bulkAutoTestVerification(jsonData,token) async =>
      await requestPOST(
          path: "/app/test-verification-bulk-auto",
          body: jsonData,
          token: token);

}