import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';





class LoginUserController extends DioClient {
  Future<Response?> getLoginResponse(jsonData) async =>
      await requestPOST(
          path: "/app/authenticateUser",
          body: jsonData,
      token: '');


  Future<Response?> getForgotPassResponse(jsonData) async =>
      await requestPOST(
          path: "/app/forgotPassword",
          body: jsonData,
          token: '');

  Future<Response?> getLoginOTPResponse(jsonData) async =>
      await requestPOST(
          path: "/app/loginUserViaOtp",
          body: jsonData,
          token: '');

  Future<Response?> verifyOTPResponse(jsonData) async =>
      await requestPOST(
          path: "/app/loginUserViaOtp-challenge",
          body: jsonData,
          token: '');

  Future<Response?> getRefreshToken(jsonData) async =>
      await requestPOST(
          path: "/app/refresh-token",
          body: jsonData,
          token: '');
}