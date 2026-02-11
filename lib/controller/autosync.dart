import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/AddPatient/add_patient_offline_details_table.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/add_patient_controller.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/controller/sample_collection_controller.dart';
import 'package:medixcel_test_pro360/networking/dio_client.dart';
import 'package:medixcel_test_pro360/offline_screen.dart';

import '../Database/LabTechnician/LevelOneRequestSaveData.dart';
import '../Database/LabTechnician/sample_accession_viewdetails_table.dart';
import '../Database/Phlebotomist/TestDetailsRequestDB.dart';
import '../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../Database/labManager/Pathologist_review_offline_details.dart';
import '../model/addPatient/add_patient.dart';
import '../model/labTechnician/available_samples.dart';
import '../model/labTechnician/submit_test_verification.dart';
import '../model/labTechnician/verification_leveltwo_details.dart';
import '../model/lab_manager/verification_leveltwo_details.dart';
import '../screen/pathologist/view_save_pathologist_details.dart';
import '../screen/patient/view_offline_added_patient.dart';
import '../screen/workorder/OfflineWorkOrderData.dart';
import 'package:http/http.dart' as http;

class AutosyncController extends DioClient {
  Future<void> syncdata() async {
    _saveOfflinePatientDetail();
    saveOfflineDataSampleCollection();
    _saveOfflineSampleDetail();
    saveOfflineData();
    saveOfflinePathologistDetail();
    saveOfflineDataWO();
  }

  //Patient data
  List<AddPatientDetailsOfflineData> offlinePatientDataList = [];
  Future<void> _saveOfflinePatientDetail() async {
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        final AddPatientController addPatientController = AddPatientController();
        String userId = box.read('iUserTypeId') ?? '';
        List<Map<String, dynamic>> results =
        await AddPatientOfflineDetailsTable.fetchRecordsByOrder(
            'user_id = ?',
            [userId], 'isactive Desc'
        );

        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          offlinePatientDataList.add(
            AddPatientDetailsOfflineData(
                id: row['AddPatientOfflineDetailsTable_id'].toString(),
                user_id: row['user_id'].toString(),
                patient_id: row['patient_id'].toString(),
                patient_no: row['patient_no'].toString(),
                request: row['request'],
                isactive: row['isactive'].toString()
            ),
          );
        }
        for (var row in offlinePatientDataList) {
          String patientNo = row.patient_no;

          String id = row.patient_id;
          if (id == null || id == '') {
            try {
              // Decode stored JSON request data for the patient
              Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

              // Check for internet connection before each upload attempt
              if (await Utils.isConnected()) {
                //_onLoading(); // Show loading indicator for sync process
                try {
                  String authToken = box.read('token') ?? '';

                  // Attempt to send data to the API
                  final response = await addPatientController
                      .addPatientResponse(
                      authToken, jsonRequestBody);

                  // Check for successful response
                  if (response != null && response.statusCode == 200) {
                    final jsonResponse = response.data;
                    AddPatient submitAddPatientResponse =
                    AddPatient.fromJson(jsonResponse);
                    // Verify successful API response code
                    if (submitAddPatientResponse.sCode == 200) {
                      // Check if the record exists in the local DB and mark as synced
                      bool recordExists =
                      await AddPatientOfflineDetailsTable.checkExistence(
                        "patient_no = ? AND isactive = ?",
                        [patientNo, '1'],
                      );

                      if (recordExists) {
                        // Update the record to mark it as inactive (synced)
                        Map<String, dynamic> updatedData = {
                          'patient_no': submitAddPatientResponse.sPatientNo,
                          'patient_id': submitAddPatientResponse.iPatientId,
                          'isactive': '0'
                        };
                        int result = await AddPatientOfflineDetailsTable.update(
                          updatedData,
                          "patient_no = ? AND isactive = ?",
                          [patientNo, '1'],
                        );
                        print(
                            "Record for Patient ID $patientNo marked as synced, rows affected: $result");
                      }

                      List<Map<String, dynamic>> resultss =
                      await WorkorderRequestTable.fetchRecords(
                          "patientNumber= ?  AND isactive=?", [patientNo, 1]);

                      for (var row in resultss) {
                        Map<String, dynamic> reque = jsonDecode(row['request']);

                        reque['iPatientID'] =
                            submitAddPatientResponse.iPatientId;

                        bool isrecordExists =
                        await WorkorderRequestTable.checkExistence(
                            "patientNumber= ?  AND isactive=?", [patientNo, 1]);

                        print('recordExists $recordExists');

                        String enReq = jsonEncode(reque);
                        if (isrecordExists) {
                          Map<String, dynamic> updatedData = {
                            'patientNumber': submitAddPatientResponse
                                .sPatientNo,
                            'iPatientID': submitAddPatientResponse.iPatientId,
                            'request': enReq,
                            'isactive': '0',
                          };

                          int result = await WorkorderRequestTable.update(
                              updatedData,
                              "patientNumber= ? AND isactive=?",
                              [patientNo, 1]);

                          print("Updated record, rows affected: $result");
                        }
                      }
                    } else {
                      print(
                          'Sync failed for Patient ID $patientNo - Invalid response code');
                    }
                  } else {
                    print(
                        'Request failed for Patient ID $patientNo - ${response
                            ?.statusCode}, ${response?.data}');
                  }
                } catch (e) {
                  print(
                      'ERROR during online request for Patient ID $patientNo: $e');
                } finally {// Dismiss loading indicator
                }
              } else {

              }
            } catch (e) {
              print('ERROR parsing request data for Patient ID $patientNo: $e');
            }
          }
        }


      }
      catch (e) {}
      finally {
        try {
          List<Map<String, dynamic>> resultsSyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
         /* setState(() {
            syncAddedPatient = resultsSyncAP.length;
          });*/
        } catch (e) {

        }
        try {
          List<Map<String, dynamic>> resultsUnsyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
         /* setState(() {
            unsyncAddedPatient = resultsUnsyncAP.length;
          });*/
        } catch (e) {
          print("Error fetching Unsync Add Patient: $e");
        }
      }
    }else {

    }
  }


  //'Work order'
  List<TestDetailsOfflineDataWo> offlineDataListWo = [];
  Future<void> saveOfflineDataWO() async {
    if (await Utils.isConnected()) {
      try {

        final box = GetStorage();

        String authToken = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');


        List<Map<String, dynamic>> results =
        await WorkorderRequestTable.fetchRecordsByOrder(
            'user_id = ?',
            [userId], 'isactive Desc'
        );


        for (var row in results) {
          try {
            print('Raw details content: ${row['details']}');

            var detailsJson = jsonDecode(row['details']);

            print('Decoded detailsJson type: ${detailsJson.runtimeType}');

            if (detailsJson is Map<String, dynamic> &&
                detailsJson['patient'] is String) {
              detailsJson['patient'] = jsonDecode(detailsJson['patient']);
            }

            // Now create Details from the modified detailsJson
            Details details = Details.fromJson(detailsJson);

            offlineDataListWo.add(
              TestDetailsOfflineDataWo(
                WorkorderRequest_id: row['WorkorderRequest_id'].toString(),
                iPatientID: row['iPatientID'],
                patientNumber: row['patientNumber'],
                request: row['request'],
                details: details,
                isactive: row['isactive'],
              ),
            );
          } catch (e) {
            print('Error decoding details: $e');
          }
          finally{
            for (var offlineData in offlineDataListWo) {
              try {
                Map<String, dynamic> requests = jsonDecode(offlineData.request);


                String iPatientID = (offlineData.iPatientID).toString();

                String patientNumber = (offlineData.patientNumber).toString();

                String patientNo = patientNumber;

                if (await Utils.isConnected()) {

                  bool issubmited = false;


                  if (iPatientID == null || iPatientID == '' || iPatientID == 'null') {
                    List<Map<String,
                        dynamic>> results = await AddPatientOfflineDetailsTable
                        .fetchRecords(
                      'patient_no= ? AND isactive = ?',
                      [patientNumber, '1'],
                    );

                    for (var row in results) {
                      var requestData = row['request'];

                      Map<String, dynamic> jsonRequestBody = jsonDecode(
                          requestData);


                      final AddPatientController addPatientController = AddPatientController();


                      // Check for internet connection before each upload attempt
                      if (await Utils.isConnected()) {
                        // _onLoading(); // Show loading indicator for sync process

                        String authToken = box.read('token') ?? '';

                        // Attempt to send data to the API
                        final response = await addPatientController
                            .addPatientResponse(
                            authToken, jsonRequestBody);

                        // Check for successful response
                        if (response != null && response.statusCode == 200) {
                          final jsonResponse = response.data;

                          AddPatient submitAddPatientResponse = AddPatient.fromJson(
                              jsonResponse);

                          iPatientID =
                              submitAddPatientResponse.iPatientId.toString() ?? '';
                          patientNumber = submitAddPatientResponse.sPatientNo ?? '';

                          requests['iPatientID'] = iPatientID;

                          // Verify successful API response code
                          if (submitAddPatientResponse.sCode == 200) {
                            // Check if the record exists in the local DB and mark as synced
                            bool recordExists = await AddPatientOfflineDetailsTable
                                .checkExistence(
                              "patient_no = ? AND isactive = ?",
                              [patientNo, '1'],
                            );
                            if (recordExists) {
                              Map<String, dynamic> updatedData = {
                                'patient_no': submitAddPatientResponse.sPatientNo,
                                'patient_id': submitAddPatientResponse.iPatientId,
                                'isactive': '1'
                              };
                              int result = await AddPatientOfflineDetailsTable
                                  .update(
                                updatedData,
                                "patient_no = ? AND isactive = ?",
                                [patientNo, '1'],
                              );
                              print(
                                  "Record for Patient ID $patientNo marked as synced, rows affected: $result");
                            }

                            bool isrecordExists = await WorkorderRequestTable
                                .checkExistence(
                                "iPatientID= ? AND patientNumber= ?  AND isactive=?",
                                ['', patientNo, 1]);

                            print('recordExists $recordExists');

                            String enReq = jsonEncode(requests);

                            if (isrecordExists) {
                              Map<String, dynamic> updatedData = {
                                'patientNumber': submitAddPatientResponse.sPatientNo,
                                'iPatientID': submitAddPatientResponse.iPatientId,
                                'request': enReq
                              };

                              int result = await WorkorderRequestTable.update(
                                  updatedData,
                                  "iPatientID= ? AND patientNumber= ? AND isactive=?",
                                  ['', patientNo, 1]);

                              print("Updated record, rows affected: $result");
                            }
                          }
                        }


                        try {
                          final url = 'https://api.medixcel.in/api/v6/app/addWorkorder';


                          String jsonRequestBody = jsonEncode(requests);

                          final response = await http.post(
                            Uri.parse(url),
                            headers: {
                              'Content-Type': 'application/json',
                              'Authorization': 'Bearer $authToken',
                              // Replace with your token
                            },
                            body: jsonRequestBody,
                          );


                          if (response != null && response.statusCode == 200) {
                            issubmited = true;
                            final jsonResponse = jsonDecode(response.body);
                          }

                          if (issubmited) {
                            bool recordExists = await WorkorderRequestTable
                                .checkExistence(
                                "patientNumber= ?  AND isactive=?",
                                [patientNo, 1]);

                            print('recordExists $recordExists');

                            if (recordExists) {
                              Map<String, dynamic> updatedData = {
                                'patientNumber': patientNumber,
                                'isactive': '0',
                              };

                              int result = await WorkorderRequestTable.update(updatedData,
                                  "patientNumber= ?  AND isactive=?",
                                  [patientNo, 1]);

                              print("Updated record, rows affected: $result");
                            }

                            bool isExists = await AddPatientOfflineDetailsTable
                                .checkExistence(
                              "patient_no = ? AND isactive = ?",
                              [patientNumber, '1'],
                            );

                            if (isExists) {
                              Map<String, dynamic> updatedData = {
                                'isactive': '0'
                              };

                              int result = await AddPatientOfflineDetailsTable.update(
                                updatedData,
                                "patient_no = ? AND isactive = ?",
                                [patientNumber, '1'],
                              );
                            }
                          }

                        } catch (e) {
                        } finally {
                          //Navigator.pop(context);
                        }
                      }
                    }
                  }
                  else {

                    try {
                      final url = 'https://api.medixcel.in/api/v6/app/addWorkorder';


                      String jsonRequestBody = jsonEncode(requests);

                      final response = await http.post(
                        Uri.parse(url),
                        headers: {
                          'Content-Type': 'application/json',
                          'Authorization': 'Bearer $authToken',
                          // Replace with your token
                        },
                        body: jsonRequestBody,
                      );


                      if (response != null && response.statusCode == 200) {
                        issubmited = true;
                        final jsonResponse = jsonDecode(response.body);
                      }

                      if (issubmited) {
                        bool recordExists = await WorkorderRequestTable
                            .checkExistence(
                            "patientNumber= ?  AND isactive=?",
                            [patientNo, 1]);

                        print('recordExists $recordExists');

                        if (recordExists) {
                          Map<String, dynamic> updatedData = {
                            'patientNumber': patientNumber,
                            'isactive': '0',
                          };

                          int result = await WorkorderRequestTable.update(updatedData,
                              "patientNumber= ?  AND isactive=?",
                              [patientNo, 1]);

                          print("Updated record, rows affected: $result");
                        }

                        bool isExists = await AddPatientOfflineDetailsTable
                            .checkExistence(
                          "patient_no = ? AND isactive = ?",
                          [patientNumber, '1'],
                        );

                        if (isExists) {
                          Map<String, dynamic> updatedData = {
                            'isactive': '0'
                          };

                          int result = await AddPatientOfflineDetailsTable.update(
                            updatedData,
                            "patient_no = ? AND isactive = ?",
                            [patientNumber, '1'],
                          );
                        }
                      }

                    } catch (e) {
                    } finally {
                      //Navigator.pop(context);
                    }
                  }

                } else {

                }
              } catch (e) {
                print('ERROR TTT $e');
              }
            }


          }
        }


      }
      catch (e) {}
      finally {

        try{
          List<Map<String, dynamic>> resultsSyncWO =
          await WorkorderRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );

        } catch(e){

        }
        try{
          List<Map<String, dynamic>> resultsUnsyncWO =
          await WorkorderRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );

        } catch(e){

        }

        try {
          List<Map<String, dynamic>> resultsSyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );

        } catch (e) {

        }
        try {
          List<Map<String, dynamic>> resultsUnsyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );

        } catch (e) {
          print("Error fetching Unsync Add Patient: $e");
        }


      }
    }else {

    }
  }

  //'Sample Collection'
  List<TestDetailsOfflineData> offlineDataListSampleCollection = [];
  Future<void> saveOfflineDataSampleCollection() async {
    if (await Utils.isConnected()) {
      try{
        final box = GetStorage();
        String token = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');
        List<Map<String, dynamic>> results =
        await TestDetailsRequestTable.fetchRecordsByOrder(
            'user_id = ?',
            [userId],
            'isactive Desc'
        );


        for (var row in results) {

          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);

          offlineDataListSampleCollection.add(
            TestDetailsOfflineData(
              id: row['TestDetailsRequest_id'].toString(),
              user_id: row['user_id'].toString(),
              schedule_id: row['schedule_id'].toString(),
              request: row['request'],
              details: data,
              isactive: row['isactive'],
            ),
          );
        }

        for (var offlineData in offlineDataListSampleCollection) {
          try {
            List<dynamic> requests = jsonDecode(offlineData.request);

            String schedule_id = offlineData.schedule_id;

            if (await Utils.isConnected()) {
             // _onLoading();
              bool issubmited = false;
              sampleCollectionController searchPatientController = sampleCollectionController();

              try {
                final response = await searchPatientController
                    .insertSampleCollectionBulk(requests, token);

                if (response != null && response.statusCode == 200) {
                  if (response.data['success'] == true) {
                    issubmited = true;

                  } else {
                    String errorMessage = response.data['message'] ?? '';

                  }
                } else {
                  String errorMessage = response?.data['message'] ?? '';

                }

                if (issubmited) {
                  bool recordExists = await TestDetailsRequestTable.checkExistence(
                      "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                  print('recordExists $recordExists');

                  if (recordExists) {
                    Map<String, dynamic> updatedData = {
                      'isactive': '0',
                    };

                    int result = await TestDetailsRequestTable.update(updatedData,
                        "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                    print("Updated record, rows affected: $result");
                  }

                  /*
              setState(() {
                _fetchData();
              });

               */
                }
              } catch (e) {

              } finally {
               // Navigator.pop(context);
              }
            } else {

            }
          } catch (e) {
            print('ERROR TTT $e');
          }
        }
      }
      catch(e){}
      finally{
        try{
          List<Map<String, dynamic>> resultsSync =
          await TestDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          /*setState(() {
            syncPhlebotomist = resultsSync.length;
          });*/
        } catch(e){

        }
        try{
          List<Map<String, dynamic>> resultsUnsync =
          await TestDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
         /* setState(() {
            unsyncPhlebotomist = resultsUnsync.length;
          });*/
        } catch(e){

        }
      }
    }else {

    }
  }

  //'Sample Accession'
  List<SampleCollectionDetailsOfflineData> offlineSampleDataList = [];
  Future<void> _saveOfflineSampleDetail() async {
    if (await Utils.isConnected()) {
      try{
        final box = GetStorage();
        final LabTechnicianHomeController labTechnicianHomeController = LabTechnicianHomeController();
        String userId = box.read('iUserTypeId') ?? '';

        List<Map<String, dynamic>> results =
        await SampleAccessionViewdetailsTable.fetchRecordsByOrder(
            'user_id = ?AND isactive = ?',
            [userId,'1'],
            'isactive Desc'
        );
        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataAvailableSamples data = DataAvailableSamples.fromJson(decodeDetails);

          offlineSampleDataList.add(
            SampleCollectionDetailsOfflineData(
                id: row['SampleAccessionViewdetailsTable_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive:row['isactive']
            ),
          );
        }
        for (var row in offlineSampleDataList) {
          String schedule_id = row.schedule_id;

          try {
            Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

            if (await Utils.isConnected()) {
              //_onLoading();
              try {
                String authToken = box.read('token') ?? '';

                final response = await labTechnicianHomeController.assignSample(
                    jsonRequestBody, authToken);

                if (response != null && response.statusCode == 200) {
                  final jsonResponse = response.data;
                  SubmitTestVerification submitTestVerificationResponse =
                  SubmitTestVerification.fromJson(jsonResponse);

                  if (submitTestVerificationResponse.success == true) {
                    bool recordExists = await SampleAccessionViewdetailsTable
                        .checkExistence(
                      "schedule_id = ? AND isactive = ?",
                      [schedule_id, '1'],
                    );

                    if (recordExists) {
                      Map<String, dynamic> updatedData = {'isactive': '0'};

                      int result = await SampleAccessionViewdetailsTable.update(
                        updatedData,
                        "schedule_id= ?  AND isactive=?",
                        [schedule_id, '1'],
                      );

                      print("Updated record, rows affected offline: $result");
                    }
                  }

                  print('Request successful: ${response.data}');
                } else {
                  print(
                      'Request failed: ${response?.statusCode}, ${response?.data}');
                }
              } catch (e) {
                print('ERROR during online request: $e');
              } finally {
               // Navigator.pop(context);
              }
            } else {

            }
          } catch (e) {
            print('ERROR parsing request data: $e');
          }
        }
      }
      catch(e){}
      finally{
        try {
          List<Map<String, dynamic>> resultsUnsyncSA =
          await SampleAccessionViewdetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
         /* setState(() {
            unsyncSampleAccession = resultsUnsyncSA.length;
          });*/
        } catch(e){
          print("Error fetching Unsync Sample Accession: $e");

        }
        try{
          List<Map<String, dynamic>> resultsSyncSA =
          await SampleAccessionViewdetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
         /* setState(() {
            syncSampleAccession = resultsSyncSA.length;
          });*/
        } catch(e){

        }
      }}
    else {

    }

  }


  //'Test Level 1'
  List<TestDetailsOfflineData> offlineDataList = [];
  Future<void> saveOfflineData() async {
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String authToken = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');


        List<Map<String, dynamic>> results =
        await LevelOneSaveRequestTable.fetchRecordsByOrder(
            'user_id = ?',
            [userId],
            'isactive Desc'
        );
        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);

          offlineDataList.add(
            TestDetailsOfflineData(
                id: row['TestDetailsRequest_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive: row['isactive']
            ),
          );
        }

        for (var offlineData in offlineDataList) {
          try {
            Map<String, dynamic> requests = jsonDecode(offlineData.request);
            String jsonRequestBody = jsonEncode(requests);

            String schedule_id = offlineData.schedule_id;

            if (await Utils.isConnected()) {
             // _onLoading();

              bool issubmited = false;


              try {
                final url = 'https://api.medixcel.in/api/v6/app/test-verification';

                final response = await http.post(
                  Uri.parse(url),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $authToken',
                    // Replace with your token
                  },
                  body: jsonRequestBody,
                );

                if (response != null && response.statusCode == 200) {
                  final jsonResponse = jsonDecode(response.body);
                  SubmitTestVerification Response =
                  SubmitTestVerification.fromJson(jsonResponse);


                  if (Response.success == true) {
                    issubmited = true;
                  } else {
                    String errorMessage = Response.message ?? '';

                  }
                }

                if (issubmited) {
                  bool recordExists = await LevelOneSaveRequestTable
                      .checkExistence(
                      "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                  print('recordExists $recordExists');

                  if (recordExists) {
                    Map<String, dynamic> updatedData = {
                      'isactive': '0',
                    };

                    int result = await LevelOneSaveRequestTable.update(
                        updatedData,
                        "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                    print("Updated record, rows affected: $result");
                  }
                }
              } catch (e) {

              } finally {
               // Navigator.pop(context);
              }
            } else {

            }
          } catch (e) {
            print('ERROR TTT $e');
          }
        }
      }
      catch (e) {}
      finally {
        try {
          List<Map<String, dynamic>> resultSyncLO =
          await LevelOneSaveRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
         /* setState(() {
            unsyncTestLevelOne = resultSyncLO.length;
          });*/
        } catch (e) {

        }
        try {
          List<Map<String, dynamic>> resultsUnsyncLO =
          await LevelOneSaveRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
       /*   setState(() {
            syncTestLevelOne = resultsUnsyncLO.length;
          });*/
        } catch (e) {}
      }
    }else {

    }


  }

  //'Test Level 2'
  List<PathalogistDetailsOfflineData> offlinePathologistDataList = [];
  Future<void> saveOfflinePathologistDetail() async {
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String userId = (box.read('iUserTypeId') ?? '');
        List<Map<String, dynamic>> results =
        await PathologistReviewDetailsRequestTable.fetchRecordsByOrder(
            'user_id = ?',
            [userId],
            'isactive DESC'
        );
        for (var row in results) {
          // Assuming each row contains 'request' and 'details' as sub-data
          // These would be extracted from the row as needed.
          // List<Map<String, dynamic>> decodeRequest=jsonDecode(row['request']);

          // var decodeRequest=jsonDecode(row['request']);
          var decodeDetails = jsonDecode(row['data']);
          DataVerificationTwo data = DataVerificationTwo.fromJson(
              decodeDetails);

          offlinePathologistDataList.add(
            PathalogistDetailsOfflineData(
                id: row['PathologistReviewDetailsRequestTable_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive: row['isactive']
            ),
          );
        }
        for (var row in offlinePathologistDataList) {
          String schedule_id = row.schedule_id;

          try {
            // Parse the request data as a Map, not a List
            Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

            if (await Utils.isConnected()) {
             // _onLoading();
              try {
                final url = 'https://api.medixcel.in/api/v6/app/test-verification';

                String authToken = (box.read('token') ?? '');

                final response = await http.post(
                  Uri.parse(url),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $authToken',
                  },
                  body: jsonEncode(
                      jsonRequestBody), // Encode Map to JSON string
                );

                // Handle the response
                if (response.statusCode == 200) {
                  final jsonResponse = jsonDecode(response.body);
                  SubmitTestVerification Response =
                  SubmitTestVerification.fromJson(jsonResponse);


                  if (Response.success == true) {
                    bool recordExists = await PathologistReviewDetailsRequestTable
                        .checkExistence(
                        "schedule_id = ? AND isactive = ?", [
                      schedule_id,
                      '1'
                    ]); // Ensure '1' is a string if stored that way
                    print(
                        'Checking existence for schedule_id: $schedule_id with isactive: 1');


                    print('recordExists offline $recordExists');

                    if (recordExists) {
                      Map<String, dynamic> updatedData = {
                        'isactive': '0',
                      };

                      int result = await PathologistReviewDetailsRequestTable
                          .update(updatedData,
                          "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                      print(
                          "Updated record, rows affected updated ofline: $result");
                    }
                  }

                  print('Request successful: ${response.body}');
                } else {
                  print('Request failed: ${response.statusCode}, ${response
                      .body}');
                }
              } catch (e) {
                print('ERROR during online request: $e');
              } finally {
               // Navigator.pop(context);
              }
            } else {

            }
          } catch (e) {
            print('ERROR parsing request data: $e');
          }
        }
      }
      catch (e) {}
      finally {
        try {
          List<Map<String, dynamic>> resultsUnsyncPD =
          await PathologistReviewDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
         /* setState(() {
            syncTestLevelTwo = resultsUnsyncPD.length;
          });*/
        } catch (e) {

        }
        try {
          List<Map<String, dynamic>> resultsSyncPD =
          await PathologistReviewDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
         /* setState(() {
            unsyncTestLevelTwo = resultsSyncPD.length;
          });*/
        } catch (e) {

        }
      }
    }else {

    }

  }
}

class TestDetailsOfflineData {
  final String id;
  final String user_id;
  final String schedule_id;
  final String request;
  final DataVrificationTwo details;
  final String isactive;
  TestDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.schedule_id,
    required this.request,
    required this.details,
    required this.isactive
  });
}