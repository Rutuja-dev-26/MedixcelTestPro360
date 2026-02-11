import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class VerificationLevelTwoController extends DioClient {
  Future<Response?> getVerificationLevelDetails(Map<String, dynamic> jsonData,
      String token, int verificationLevel) async {
    String url =
        "/app/test-verification-list?from_date=${jsonData['from_date']}&to_date=${jsonData['to_date']}&verification_level=$verificationLevel";
    print('Constructed URL: $url');
    return await requestGET(path: url, token: token);
  }

  Future<Response?> getLabParameters(jsonData, token) async {
    String url = "/app/lab-parameters";
    print("Request URL: $url");
    return await requestPOST(
        path: url,
        token: token,
        body: jsonData
    );
  }
  Future<Response?> saveProfileLabParameters(jsonData, token) async {
    String url = "/app/profile/lab-parameters";
    print("Request URL: $url");
    return await requestPOST(
        path: url,
        token: token,
        body: jsonData
    );
  }
}
