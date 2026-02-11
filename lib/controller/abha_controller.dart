import 'dart:async';
import 'package:dio/dio.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';

import '../common/utils.dart';


class ABHAController extends DioClient {

  Future<Response?> generateOTP(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/generateOTP",
          body: jsonData, token: token);


  Future<Response?> validateOTP(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/verifyOTP",
          body: jsonData, token: token);

  Future<Response?> verifyUserMobile(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/profile/verify/user",
          body: jsonData, token: token);

  Future<Response?> createAbhaMobile(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/createABHAWithDetails",
          body: jsonData, token: token);

  Future<Response?> createAbhaMobileSuggestion(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/suggestion",
          body: jsonData, token: token);


/*
  Future<Response?> generateOTP(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/health-ids/reg/mobile/generateOTP",
          body: jsonData, token: token);*/

  Future<Response?> resendOTP(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/health-ids/reg/mobile/resendOTP",
          body: jsonData, token: token);

  /* Future<Response?> validateOTP(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/health-ids/reg/mobile/validateOTP",
          body: jsonData, token: token);*/


  Future<Response?> userDetails(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/health-ids/reg/mobile/details",
          body: jsonData, token: token);



  Future<Response?> getProfile(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/health-ids/phr/profile",
          body: jsonData, token: token);

  Future<Response?> getABHACardMobile(jsonData, token) async =>
      await requestPOSTABHA(
          path: "/v3/health-ids/mobile/profile/getABHACard",
          body: jsonData, token: token);



  Future<Response?> getAbhaStates(jsonData, token) async {
    return await requestGETABHA(
      path: '/phr/states',
      token: token,
    );
  }

  Future<Response?> getAbhaDistricts(jsonData, token) async {
    return await requestGETABHA(
      path: '/phr/${jsonData['stateId']}/districts',
      token: token,
    );
  }

  //Adhar Card
  Future<Response?> generateOTPAadhar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/generateOTP",
          body: jsonData, token: token);

  //GetOtpAadharResposne

  Future<Response?> verifyOTPAadhar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/verifyOTP",
          body: jsonData, token: token);

  Future<Response?> verifyUdatedMobileAadhar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/mobile/verifyOTP",
          body: jsonData, token: token);

  Future<Response?> createAbhaAadhar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/abha-address/create",
          body: jsonData, token: token);

  //VerifyOtpAadhaarResposne

  Future<Response?> udateMobileAadhar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/mobile/update",
          body: jsonData, token: token);


  Future<Response?> getAbhaAadhaarSuggestion(jsonData, token) async {
    String url = "/v3/health-ids/aadhaar/suggestion/${jsonData['txnId']}";
    print("Request URL: $url");
    return await requestGETABHA(
      path: url,
      token: token,
    );
  }



//GetOtpAadharResposne

  Future<Response?> getABHACardAadhaar(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/abha-address/get-card",
          body: jsonData, token: token);

  //Link ABHA
  Future<Response?> fetchModes(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/fetch-modes",
          body: jsonData, token: token);

  Future<Response?> authGetOTP(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/auth/request/otp",
          body: jsonData, token: token);

  Future<Response?> authVerifyOTP(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/auth/verify",
          body: jsonData, token: token);

  Future<Response?> abhaProfile(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/auth/profile/abha-profile",
          body: jsonData, token: token);


  Future<Response?> getHealthIdPatients(jsonData, token) async {
    String url = "/app/health-ids/${jsonData['health_id']}/patients";
    print("Request URL: $url");
    return await requestGET(
      path: url,
      token: token,
    );
  }

  //Link abha
  Future<Response?> abhaLinkGenerate(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/patients/health-ids/generate/token",
          body: jsonData, token: token);

  Future<Response?> abhaLinkStatus(jsonData, token) async =>
      await requestGETABHA(
          path: "/patients/health-ids/generate/token/${jsonData['txnId']}",
          token: token);

  //

  Future<Response?> abhapatientAuth(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/patients/health-ids/auth",
          body: jsonData, token: token);

  Future<Response?> abhaAuthStatus(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/patients/health-ids/auth/status",
          body: jsonData, token: token);

  Future<Response?> abhaAuthConfirm(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/patients/health-ids/auth/confirm",
          body: jsonData, token: token);

  Future<Response?> abhaAadhaarPatientProfile(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/aadhaar/abha-address/profile",
          body: jsonData, token: token);

  Future<Response?> abhaMobilePatientProfile(jsonData, token) async =>
      await requestPOSTABHAUAT(
          path: "/v3/health-ids/mobile/profile",
          body: jsonData, token: token);

  Future<Response?> abhaShowProfile(Map<String, dynamic> params, String token) async {
    // Construct query string from params
    final queryString = Uri(queryParameters: {
      'start': params['start']?.toString() ?? '0',
      'length': params['length']?.toString() ?? '0',
      'search[value]': params['searchValue']?.toString() ?? '0',
      'search[regex]': params['searchRegex']?.toString() ?? '0',
      'start_date': params['startDate']?.toString() ?? '0',
      'end_date': params['endDate']?.toString() ?? '',
      'keyword': params['keyword']?.toString() ?? '0',
      'defaultTime': params['defaultTime']?.toString() ?? '00:00:00',
    }).query;
    final fullUrl = "/clinics/profiles/share?$queryString";

    // 🔥 Print the final URL for debugging
    print('Final API URL: $fullUrl');
    return await requestGET(
      path: fullUrl,
      token: token,
    );
  }



  Future<Response?> abhaPatientSuggestions(Map<String, dynamic> params, String token) async {
    // Construct query string from params
    final queryString = Uri(queryParameters: {
      'request_id': params['request_id']?.toString() ?? '0',
    }).query;
    final fullUrl = "/clinics/profiles/patient-suggestions?$queryString";

    // 🔥 Print the final URL for debugging
    print('Final API URL: $fullUrl');
    return await requestGET(
      path: fullUrl,
      token: token,
    );
  }


}