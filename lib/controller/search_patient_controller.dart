import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class SearchPatientController extends DioClient {
  Future<Response?> getSearchPatient(jsonData, token) async =>
      await requestGET(
          path: "/app/patients?sKeyword=${jsonData['sKeyword']}&page=${jsonData['page']}",
      token: token);

  /*Future<Response?> addPatient(jsonData) async =>
      await requestPOST(
          path: "/app/patient",
          body: jsonData);*/

 /* Future<Response?> getDetails() async =>
      await requestGET(
          path: "/app/workorders?from_date=2024-09-14&to_date=2024-09-16");*/

}