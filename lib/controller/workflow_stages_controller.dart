import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';


class WorkflowStagesController extends DioClient {

  Future<Response?> getWorkFlowDropDown(jsonData, token) async =>
      await requestPOST(
          path: "/app/nextWorkflowStages",
          body: jsonData,
          token: token);


}