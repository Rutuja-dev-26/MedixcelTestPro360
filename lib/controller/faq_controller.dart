
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';



class FaqController extends DioClient {


  Future<Response?> addHelpDeskQuery(jsonData, token) async =>
      await requestPOST(
          path: "/app/addHelpdeskQuery",
          body: jsonData,
          token: token);
}
