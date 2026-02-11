import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import '../../Database/AddPatient/add_patient_offline_details_table.dart';
import '../../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/add_patient_controller.dart';
import '../../controller/sample_collection_controller.dart';
import '../../model/addPatient/add_patient.dart';
import '../../model/search_patient/search_patient.dart';
import 'ViewOfflineWorkorderDetails.dart';
// Make sure you have the correct import for fetching data

class TestDetailsOfflineData {
  final String WorkorderRequest_id;
  final String iPatientID;
  final String patientNumber;
  final dynamic request;
  final Details details;
  final String isactive;
  final List<dynamic> selectedTests;

  TestDetailsOfflineData({
    required this.WorkorderRequest_id,
    required this.iPatientID,
    required this.patientNumber,
    required this.request,
    required this.details,
    required this.isactive,
    required this.selectedTests,
  });
}


class Details {
  final String iPatientID;
  final String sReferralName;
  final String date;
  final String phlebotomist;
  final String Sample_Collection;
  final String amount;
  final String paymentModes;
  final String totalAmount;
  final PatientData patient;

  Details({
    required this.iPatientID,
    required this.sReferralName,
    required this.date,
    required this.phlebotomist,
    required this.Sample_Collection,
    required this.amount,
    required this.paymentModes,
    required this.totalAmount,
    required this.patient,
  });

  factory Details.fromJson(Map<String, dynamic> json) {
    return Details(
      iPatientID: json['iPatientID']?.toString() ?? '',
      sReferralName: json['sReferralName']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      phlebotomist: json['phlebotomist']?.toString() ?? '',
      Sample_Collection: json['Sample_Collection']?.toString() ?? '',
      amount: json['amount']?.toString() ?? '',
      paymentModes: json['paymentModes']?.toString() ?? '',
      totalAmount: json['totalAmount']?.toString() ?? '',
      patient: PatientData.fromJson(json['patient'] ?? {}),
    );
  }

}

class OfflineWorkOrderData extends StatefulWidget {
  @override
  _OfflineWorkOrderDataState createState() =>
      _OfflineWorkOrderDataState();
}

class _OfflineWorkOrderDataState
    extends State<OfflineWorkOrderData> {

  List<TestDetailsOfflineData> offlineDataList = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }



  void _fetchData() async {
    try {
      final box = GetStorage();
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

          if (detailsJson is Map<String, dynamic> && detailsJson['patient'] is String) {
            detailsJson['patient'] = jsonDecode(detailsJson['patient']);
          }
          try {
            print('Raw selectedTests content: ${row['selectedTests']}');

            List<dynamic> selectedTestsJson = jsonDecode(row['selectedTests']);

            for (var item in selectedTestsJson) {
              print('Decoded selectedTest item: $item');
            }
          } catch (e) {
            print('Error decoding selectedTests: $e');
          }
          List<dynamic> selectedTestsJson = [];
            print('Raw selectedTests content: ${row['selectedTests']}');
            selectedTestsJson = jsonDecode(row['selectedTests']);

          Details details = Details.fromJson(detailsJson);

          offlineDataList.add(
            TestDetailsOfflineData(
              WorkorderRequest_id: row['WorkorderRequest_id'].toString(),
              iPatientID: row['iPatientID'],
              patientNumber: row['patientNumber'],
              request: row['request'],
              details: details,
              selectedTests: selectedTestsJson,
              isactive: row['isactive'],
            ),
          );
        } catch (e) {
          print('Error decoding details: $e');
        }
      }
      setState(() {
        offlineDataList=offlineDataList;
      });
    } catch (e) {
      print('fetch data error: $e');
    }
  }

  void _onLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: new Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                new CircularProgressIndicator(),
                SizedBox(
                  width: 10,
                ),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> saveOfflineData() async {
    final box = GetStorage();

    String authToken = (box.read('token') ?? '');


    for (var offlineData in offlineDataList) {
      try {
        Map<String,dynamic> requests = jsonDecode(offlineData.request);


        String iPatientID = (offlineData.iPatientID).toString();

        String patientNumber =(offlineData.patientNumber).toString();

        String patientNo = patientNumber;

        if (await Utils.isConnected()) {
          _onLoading();
          bool issubmited = false;



          if(iPatientID==null || iPatientID=='' || iPatientID==""){

            List<Map<String, dynamic>> results = await AddPatientOfflineDetailsTable.fetchRecords(
              'patient_no= ? AND isactive = ?',
              [patientNumber,'1'],
            );

            for (var row in results) {
              var requestData = row['request'];

              Map<String, dynamic> jsonRequestBody = jsonDecode(requestData);


              final AddPatientController addPatientController = AddPatientController();


              // Check for internet connection before each upload attempt
              if (await Utils.isConnected()) {
                _onLoading(); // Show loading indicator for sync process

                String authToken = box.read('token') ?? '';

                // Attempt to send data to the API
                final response = await addPatientController.addPatientResponse(
                    authToken, jsonRequestBody);

                // Check for successful response
                if (response != null && response.statusCode == 200) {
                  final jsonResponse = response.data;

                  AddPatient submitAddPatientResponse = AddPatient.fromJson(
                      jsonResponse);

                  iPatientID =
                      submitAddPatientResponse.iPatientId.toString() ?? '';
                  patientNumber = submitAddPatientResponse.sPatientNo ?? '';

                  requests['iPatientID']=iPatientID;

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
                      int result = await AddPatientOfflineDetailsTable.update(
                        updatedData,
                        "patient_no = ? AND isactive = ?",
                        [patientNo, '1'],
                      );
                      print(
                          "Record for Patient ID $patientNo marked as synced, rows affected: $result");
                    }

                    bool isrecordExists = await WorkorderRequestTable.checkExistence(
                        "iPatientID= ? AND patientNumber= ?  AND isactive=?",
                        ['', patientNo, 1]);

                    print('recordExists $recordExists');

                    String enReq=jsonEncode(requests);

                    if (isrecordExists) {
                      Map<String, dynamic> updatedData = {
                        'patientNumber':patientNumber,
                        'iPatientID':iPatientID,
                        'request':enReq
                      };

                      int result = await WorkorderRequestTable.update(updatedData,
                          "iPatientID= ? AND patientNumber= ? AND isactive=?",
                          ['', patientNo, 1]);

                      print("Updated record, rows affected: $result");
                    }

                  }
                }
              }
            }
          }
          try {final url = 'https://api.medixcel.in/api/v6/app/addWorkorder';
            String jsonRequestBody = jsonEncode(requests);
            final response = await http.post(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $authToken', // Replace with your token
              },
              body: jsonRequestBody,
            );
            if (response != null && response.statusCode == 200) {
              issubmited = true;
            }
            if (issubmited) {
              bool recordExists = await WorkorderRequestTable.checkExistence(
                  "patientNumber= ?  AND isactive=?",
                  [patientNumber, 1]);
              print('recordExists $recordExists');

              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };
                int result = await WorkorderRequestTable.update(updatedData,
                    "patientNumber= ?  AND isactive=?",
                    [patientNumber, 1]);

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
            Utils.showToastMessage('Please try again');
          } finally {
            Navigator.pop(context);
          }
        } else {
          Utils.showToastMessage(Constant.internetConMsg);
        }
      } catch (e) {
        print('ERROR TTT $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop(1);
              },
              child: Container(
                margin: EdgeInsets.only(right: 10.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_left,
                    color: Colors.blue,
                    size: 28.sp,
                  ),
                ),
              ),
            ),
            Spacer(),
            Container(
              width: 180.w,
              height: 45.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: Colors.blue, width: 1.w),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sync,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Work order',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Container(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NotificationScreen()),
                      );
                    },
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: IconButton(
                      icon: Icon(
                        Icons.home,
                        color: Colors.blue,
                        size: 28.sp,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                if (offlineDataList.isEmpty)
                  Container(
                    child: Center(
                      child: Text(
                        'No data available.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
        
                    padding: EdgeInsets.all( 1.w), // Add padding to the left and right
                    child: Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: new BorderSide(
                            color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      //height: 360.h, // Adjust height as needed for header and data
                      child: Table(
                        border: TableBorder(
                          left: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                          right: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                          top: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        columnWidths: {
                          0: FixedColumnWidth(71.0.w),
                          1: FixedColumnWidth(50.0.w),
                          2: FixedColumnWidth(50.0.w),
                          3: FixedColumnWidth(60.0.w),
                          4: FixedColumnWidth(50.0.w),
                          5: FixedColumnWidth(80.0.w),
                        },
                        children: [
                          // Header Row
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius:
                              BorderRadius.vertical(
                                  top:
                                  Radius.circular(
                                      12)),
                            ),
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                height: 60.h,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Patient\nID',
                                  style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 60.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Name',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 60.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Mobile',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 60.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Email',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 60.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Sync\nStatus',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 60.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Action',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Data Rows
                          for (var patient in offlineDataList)
                            TableRow(
                              decoration: BoxDecoration(
                                color: offlineDataList!
                                    .indexOf(
                                    patient) %
                                    2 ==
                                    0
                                    ? Colors.white
                                    : Colors.blue.shade50,
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 40.h,bottom: 20.h, left: 0.w, right: 0.w), // Add padding around each cell
                                  child: Center(child: Text((patient.patientNumber??''), style: TextStyle(fontSize: 10.sp))),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 30.h, bottom: 20.h, left: 10.w, right: 5.w), // Add padding around each cell
                                  child: Center(child: Text('${patient.details.patient.sPatientName??''}', style: TextStyle(fontSize: 10.sp))),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 30.h, bottom: 20.h, left: 10.w, right: 10.w), // Add padding around each cell
                                  child: Center(child: Text(patient.details.patient.sMobile??'', style: TextStyle(fontSize: 10.sp))),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h, bottom: 20.h, left: 10.w, right: 10.w), // Add padding around each cell
                                  child: Center(child: Text(patient.details.patient.sEmail??'', style: TextStyle(fontSize: 10.sp))),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      top: 20.h,
                                      bottom: 20.h,
                                      right: 0.w,
                                      left: 5.w
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 110.w,
                                      alignment: Alignment.center,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(top: 5),
                                            child: Icon(
                                              int.parse(patient.isactive) == 1 ? Icons.sync_disabled : Icons.check_circle,
                                              color: int.parse(patient.isactive) == 1 ? Colors.red : Colors.green,
                                              size: 20.sp, // Adjust size as needed
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
        
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h, bottom: 20.h, right: 0.w, left: 5.w), // Add padding around each cell
                                  child: Center(
                                    child: Container(
                                      width: 110.w, // Set the width to 100 pixels
                                      alignment: Alignment.center, // Center the Column within the container
                                      child: Column( // Use Column instead of Row
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center, // Center the buttons within the Column
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(MaterialPageRoute(
                                                  builder: (context) => ViewOfflineWorkorderDetails(patientNumber: patient.patientNumber,details: patient.details,
                                                    request: patient.request, test: patient.selectedTests)));
        
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.only(top: 5, bottom: 5),
                                              child: ColorFiltered(
                                                colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcIn),
                                                child: Text('View Details', style: TextStyle(fontSize: 7.sp, fontWeight: FontWeight.bold)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
        
        
              ],
            ),
          ),
        ),
      ),
    );
  }


}
