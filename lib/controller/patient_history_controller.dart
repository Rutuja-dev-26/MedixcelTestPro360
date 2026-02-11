import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class PatientHistoryController extends DioClient {
  Future<Response?> getpatientHistoryDetails(Map<String, String> jsonData, String token) async {
    String patientID = jsonData['patientID'] ?? '';
    String url = "/app/patient/$patientID/workorders";
    print("Request URL: $url");

    return await requestGET(
      path: url,
      token: token,
    );
  }
}
