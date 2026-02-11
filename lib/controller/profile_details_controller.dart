
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';



class ProfileDetailsController extends DioClient {
  Future<Response?> getProfileDetails(String token) async {
    return await requestGET(
      path: "/app/getUserDetails",
      token: token,
    );
  }
}
