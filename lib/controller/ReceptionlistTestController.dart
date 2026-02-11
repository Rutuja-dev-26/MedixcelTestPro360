import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class ReceptionlistTestController extends DioClient {
  Future<Response?> getReceptionlist(jsonData, token) async {
    print("Token: $token");
    return await requestPOST(
      path: "/app/search-tests",
      body: jsonData,
      token: token,
    );
  }

  Future<Response?> getTodaysRegistredPatientsTestsList(jsonData, token) async {
    print("Token: $token");
    return await requestPOST(
      path: "/app/getTodaysRegistredPatientsTests",
      body: jsonData,
      token: token,
    );
  }
  Future<Response?> searchProfile(jsonData, token) async =>
      await requestPOST(
          path: "/app/profile/search-profiles",
          body: jsonData,
          token: token);
}