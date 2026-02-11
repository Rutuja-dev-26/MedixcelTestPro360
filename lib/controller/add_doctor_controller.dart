import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class AddDoctorController extends DioClient {

  Future<Response?> addDoctorDetails(jsonData, token) async =>
      await requestPOST(
          path: "/app/referral-doctor",
          body: jsonData,
          token: token);
}
