import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class LabTechnicianHomeController extends DioClient {
  Future<Response?> getlabTechnicianDetails(jsonData, token) async =>
      await requestGET(
          path: "/app/dailyStatistics?from_date=${jsonData['fromdate']}&to_date=${jsonData['todate']}",
          token: token);

  Future<Response?> getAvailableSamples(jsonData, token) async =>
      await requestGET(
          path: "/app/avialableSamples?from_date=${jsonData['fromdate']}&to_date=${jsonData['todate']}",
          token: token);

  Future<Response?> assignSample(jsonData, token) async =>
      await requestPOST(
          path: "/app/assign-sample",
          body: jsonData,
          token: token);
}