import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class HomeScreenController extends DioClient {
  Future<Response?> getMenuPermissions(jsonData, token) async {
    String url = "/app/getMenuPermissions";
    print("Request URL: $url");
    return await requestGET(
      path: url,
      token: token,
    );
  }

  Future<Response?> getBillMaster(Map<String, dynamic> jsonData, String token) async {
    String url = "/app/billing-master?from_date=${jsonData['from_date']}&to_date=${jsonData['to_date']}";

    if (jsonData.containsKey('bill_no')) {
      url += "&bill_no=${jsonData['bill_no']}";
    }

    if (jsonData.containsKey('patient_id')) {
      url += "&patient_id=${jsonData['patient_id']}";
    }

    if (jsonData.containsKey('bill_status')) {
      url += "&bill_status=${jsonData['bill_status']}";
    }

    print("Request URL: $url");

    return await requestGET(
      path: url,
      token: token,
    );
  }

  Future<Response?> getBillNo(Map<String, dynamic> jsonData, String token) async {
    String url = "/app/bill-no";
    if (jsonData.containsKey('sBillNo')) {
      url += "?sBillNo=${jsonData['sBillNo']}";
    }
    print("Request URL: $url");
    return await requestGET(
      path: url,
      token: token,
    );
  }
  Future<Response?> getPrintableBill(String iBillID, String token) async {
    String url = "/app/bill/$iBillID/print-bill";
    print("Request URL: $url");

    return await requestGET(
      path: url,
      token: token,
    );
  }


}