
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

class WorkorderController extends DioClient {
  Future<Response?> getTestDetails(jsonData,token) async {
    print("/app/test-master?limit=${jsonData['limit']}&sKeywords=${jsonData['sKeywords']}&page={${jsonData['page']}");
    return await requestGET(
      path: "/app/test-master?limit=${jsonData['limit']}&sKeywords=${jsonData['sKeywords']}&page={${jsonData['page']}",
      token: token,
    );
  }
  Future<Response?> getPaymentDetails(String token) async {
    return await requestGET(
      path: "/app/paymentModes",
      token: token,
    );
  }
  /*
  Future<Response?> getReferralDrDetails(String token) async {
    return await requestGET(
      path: "/app/referrals-master",
      token: token,
    );
  }
  */
  Future<Response?> getReferralDrDetails(jsonData,String token) async {
    return await requestGET(
      path: "/app/referrals-master?limit=${jsonData['limit']}&sKeywords=${jsonData['sKeywords']}&page={${jsonData['page']}",
      token: token,
    );
  }

  Future<Response?> getProfileMaster(token) async =>
      await requestGET(
          path: "/app/profile-master",
          token: token);

  Future<Response?> insertWorkOrder(jsonData, token) async =>
      await requestPOST(
          path: "/app/addWorkorder",
          body: jsonData,
          token: token);
  Future<Response?> getWorkOrdersDataAll(jsonData, token) async =>
      await requestGET(
          path: "/app/workorders?from_date=${jsonData['fromdate']}&to_date=${jsonData['fromdate']}",
          token: token);

  Future<Response?> getWorkOrdersData(jsonData, token) async =>
      await requestGET(
          path: "/app/workorders/user?from_date=${jsonData['fromdate']}&to_date=${jsonData['fromdate']}",
          token: token);

  Future<Response?> getPhlebotomistsDetails(jsonData,String token) async {
    return await requestGET(
      path: "/app/phlebotomist-master-list",
      token: token,
    );
  }

  Future<Response?> getGroupReport(iScheduleID, token) async =>
      await requestGET(
          path: "/app/report/${iScheduleID}/group-report-print",
          token: token);

  Future<Response?> getCalculationRules(iServiceID, token) async =>
      await requestGET(
          path: "/app/test-parameter-calculation-rules/${iServiceID}",
          token: token);

}
