import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class DailyReportController extends DioClient {

  Future<Response?> getTestDetailsReport(dynamic fromDate, dynamic toDate, String token) async {
    return await requestGET(
      path: "/app/mis/test-detail-report?from_date=$fromDate&to_date=$toDate",
      token: token,
    );
  }
  Future<Response?> getAccessionTrendsReport(dynamic fromDate, dynamic toDate, String token) async {
    String url = "/app/mis/accession-trends-report?from_date=$fromDate&to_date=$toDate";

    print("API Request URL: $url");
    print("Token: $token");

    return await requestGET(
      path: url,
      token: token,
    );
  }

  Future<Response?> getAccessionStatisticsReport(dynamic fromDate, dynamic toDate, dynamic status, String token) async {
    String url = "/app/mis/accession-statistics-report?from_date=$fromDate&to_date=$toDate";
    if (status != null && status.isNotEmpty) {
      url += "&status=$status";
    }
    print("API URL: $url");

    return await requestGET(
      path: url,
      token: token,
    );
  }


  Future<Response?> getAbhaLinkageReport(dynamic fromDate, dynamic toDate, String token) async {
    return await requestGET(
      path: "/app/mis/abha-linkage-report?from_date=$fromDate&to_date=$toDate",
      token: token,
    );
  }

  Future<Response?> getBillingReportReport(dynamic fromDate, dynamic toDate, String token) async {
    return await requestGET(
      path: "/app/mis/billing-report?from_date=$fromDate&to_date=$toDate",
      token: token,
    );
  }
  Future<Response?> getWorkflowStages(String token) async {
    return await requestGET(
      path: "/app/workflow-stages",
      token: token,
    );
  }}
