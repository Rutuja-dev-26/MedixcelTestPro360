import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class sampleCollectionController extends DioClient {


  Future<Response?> getsampleCollectionData(jsonData, token) async =>
      await requestGET(
          path: "/app/workorders?from_date=${jsonData['fromdate']}&to_date=${jsonData['fromdate']}",
      token: token);

  Future<Response?> insertSampleCollection(jsonData, token) async =>
      await requestPOST(
          path: "/app/sample-collection",
          body: jsonData,
      token: token);

  Future<Response?> insertSampleCollectionBulk(jsonData, token) async =>
      await requestPOST(
          path: "/app/sample-collection-bulk",
          body: jsonData,
          token: token);


  Future<Response?> insertPaymentCollection(jsonData, token) async =>
      await requestPOST(
          path: "/app/collect-payment",
          body: jsonData,
          token: token);

  Future<Response?> getSuperuserSampleCollectionData(jsonData, token) async =>
      await requestGET(
          path: "/app/superuser/collect-sample-list?from_date=${jsonData['fromdate']}&to_date=${jsonData['fromdate']}",
          token: token);

 /* Future<Response?> getDetails() async =>
      await requestGET(
          path: "/app/workorders?from_date=2024-09-14&to_date=2024-09-16");*/

}