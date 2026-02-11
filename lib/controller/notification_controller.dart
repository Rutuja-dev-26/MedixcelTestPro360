import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class NotificationScreenController extends DioClient {
  Future<Response?> getNotificationDetails(jsonData, token) async {
    String url = "/app/notifications";
    print("Request URL: $url");
    return await requestGET(
      path: url,
      token: token,
    );
  }
}