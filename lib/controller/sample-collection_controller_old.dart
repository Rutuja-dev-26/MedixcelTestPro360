// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:medixcel_test_pro360/model/SampleCollectionDetails/sample_collection_data.dart';
//
// class ApiService {
//   Future<SampleCollectionData?> fetchSampleCollectionData(String fromDate, String toDate, String authToken) async {
//     final url = Uri.parse('https://api.medixcel.in/api/v6/app/workorders?from_date=$fromDate&to_date=$toDate');
//
//     final response = await http.get(
//       url,
//       headers: {
//         'Authorization': 'Bearer $authToken',
//       },
//     );
//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       return SampleCollectionData.fromJson(data);
//     } else {
//       throw Exception('Failed to load data');
//     }
//   }
// }

import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';


class ApiService {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.medixcel.in/api/v6'));

  Future<Response?> getDetails(DateTime fromDate, DateTime toDate, String authToken) async {
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    String formattedToDate = '${toDate.toIso8601String().split('T')[0]}';

    return await requestGET(fromDate: formattedFromDate, toDate: formattedToDate, authToken: authToken);
  }

  Future<Response?> requestGET({required String fromDate, required String toDate, required String authToken}) async {
    final path = "/app/workorders?from_date=$fromDate&to_date=$toDate";

    try {
      var response = await dio.get(
        path,
        options: Options(headers: {"Authorization": "Bearer $authToken"}),
      );

      if (kDebugMode) {
        log(jsonEncode(response.data), name: '$path - ${response.statusCode}');
      }
      return response;
    } on DioError catch (ex) {
      if (ex.type == DioErrorType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      log('DioError: ${ex.message}'); 
      throw Exception(ex.message);
    }
  }

}


