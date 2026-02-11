import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class UpdateAppController extends DioClient {

  Future<Response?> updatedApp(jsonData, token) async {
    String url = "/app/checkAppVersion";
    print("Request URL: $url");
    return await requestPOST(
        path: url,
        token: token,
        body: jsonData
    );
  }
}
