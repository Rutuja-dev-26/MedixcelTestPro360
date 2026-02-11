
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';



class ReceptionistController extends DioClient {
  Future<Response?> getTestDetails(String token) async {
    return await requestGET(
      path: "/app/test-master",
      token: token,
    );
  }
  Future<Response?> getPaymentDetails(String token) async {
    return await requestGET(
      path: "/app/paymentModes",
      token: token,
    );
  }
  Future<Response?> getReferralDrDetails(String token) async {
    return await requestGET(
      path: "/app/referrals-master",
      token: token,
    );
  }

  Future<Response?> insertWorkOrder(jsonData, token) async =>
      await requestPOST(
          path: "/app/addWorkorder",
          body: jsonData,
          token: token);
}
