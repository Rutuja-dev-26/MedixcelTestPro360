import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class PhlebotomistassignworkorderlistController extends DioClient {

  Future<Response?> getList(jsonData, token) async =>
      await requestGET(
          path: "/app/phlebotomists-assigned-tasks?page=1&limit=100&bIsAccepted=${jsonData['bIsAccepted']}",
          token: token);
}