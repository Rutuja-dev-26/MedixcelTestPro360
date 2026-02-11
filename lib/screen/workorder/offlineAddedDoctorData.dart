import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/AddPatient/add_patient_offline_details_table.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_viewdetails_table.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/add_patient_controller.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/controller/search_patient_controller.dart';
import 'package:medixcel_test_pro360/model/addPatient/add_patient.dart';
import 'package:medixcel_test_pro360/model/labTechnician/available_samples.dart';
import 'package:medixcel_test_pro360/model/labTechnician/submit_test_verification.dart';
import 'package:medixcel_test_pro360/model/search_patient/search_patient.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';

import '../../Database/AddDoctor/add_doctor_offline_details _table.dart';
import '../../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../../model/lab_manager/verification_leveltwo_details.dart';
import '../workorder/WorkorderScreen.dart';

class AddDoctorDetailsOfflineData {
  final String id;
  final String user_id;
  final String doctor_no;
  final String doctor_id;
  final String request;
  final String isactive;

  // final PatientData details;


  AddDoctorDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.doctor_no,
    required this.doctor_id,
    required this.request,
    required this.isactive,

  });
}

class ViewAddDoctorDetailsScreen extends StatefulWidget {
  const ViewAddDoctorDetailsScreen({Key? key}) : super(key: key);

  @override
  State<ViewAddDoctorDetailsScreen> createState() =>
      _ViewAddDoctorDetailsScreenState();
}

class _ViewAddDoctorDetailsScreenState
    extends State<ViewAddDoctorDetailsScreen> {
  List<Map<String, dynamic>> _savedDetails = [];
  bool _isLoading = true;
  List<AddDoctorDetailsOfflineData> offlineDoctorDataList = [];

  @override
  void initState() {
    super.initState();
    _loadSavedDetails();
  }


  // Future<void> _saveOfflinePatientDetail() async {
  //   final box = GetStorage();
  //   final AddPatientController addPatientController = AddPatientController();
  //   String userId = box.read('iUserTypeId') ?? '';
  //
  //   // Loop through each offline patient record in the offline data list
  //   for (var row in offlinePatientDataList) {
  //     String patientNo = row.patient_no;
  //
  //     String id=row.patient_id;
  //     if(id==null || id=='') {
  //       try {
  //         // Decode stored JSON request data for the patient
  //         Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);
  //
  //         // Check for internet connection before each upload attempt
  //         if (await Utils.isConnected()) {
  //           _onLoading(); // Show loading indicator for sync process
  //           try {
  //             String authToken = box.read('token') ?? '';
  //
  //             // Attempt to send data to the API
  //             final response = await addPatientController.addPatientResponse(
  //                 authToken, jsonRequestBody);
  //
  //             // Check for successful response
  //             if (response != null && response.statusCode == 200) {
  //               final jsonResponse = response.data;
  //               AddPatient submitAddPatientResponse = AddPatient.fromJson(
  //                   jsonResponse);
  //               // Verify successful API response code
  //               if (submitAddPatientResponse.sCode == 200) {
  //                 // Check if the record exists in the local DB and mark as synced
  //                 bool recordExists = await AddPatientOfflineDetailsTable
  //                     .checkExistence(
  //                   "patient_no = ? AND isactive = ?",
  //                   [patientNo, '1'],
  //                 );
  //
  //                 if (recordExists) {
  //                   // Update the record to mark it as inactive (synced)
  //                   Map<String, dynamic> updatedData = {
  //                     'patient_no': submitAddPatientResponse.sPatientNo,
  //                     'patient_id': submitAddPatientResponse.iPatientId,
  //                     'isactive': '1'
  //                   };
  //                   int result = await AddPatientOfflineDetailsTable.update(
  //                     updatedData,
  //                     "patient_no = ? AND isactive = ?",
  //                     [patientNo, '1'],
  //                   );
  //                   print(
  //                       "Record for Patient ID $patientNo marked as synced, rows affected: $result");
  //                 }
  //
  //
  //                 List<Map<String,
  //                     dynamic>> resultss = await WorkorderRequestTable
  //                     .fetchRecords(
  //                     "patientNumber= ?  AND isactive=?",
  //                     [ patientNo, 1]);
  //
  //                 for (var row in resultss) {
  //                   Map<String, dynamic> reque = jsonDecode(row['request']);
  //
  //
  //                   reque['iPatientID'] = submitAddPatientResponse.iPatientId;
  //
  //                   bool isrecordExists = await WorkorderRequestTable
  //                       .checkExistence(
  //                       "patientNumber= ?  AND isactive=?",
  //                       [ patientNo, 1]);
  //
  //                   print('recordExists $recordExists');
  //
  //                   String enReq=jsonEncode(reque);
  //                   if (isrecordExists) {
  //                     Map<String, dynamic> updatedData = {
  //                       'patientNumber': submitAddPatientResponse.sPatientNo,
  //                       'iPatientID': submitAddPatientResponse.iPatientId,
  //                       'request':enReq ,
  //                       'isactive': '1',
  //                     };
  //
  //                     int result = await WorkorderRequestTable.update(
  //                         updatedData,
  //                         "patientNumber= ? AND isactive=?",
  //                         [ patientNo, 1]);
  //
  //                     print("Updated record, rows affected: $result");
  //                   }
  //                 }
  //               } else {
  //                 print(
  //                     'Sync failed for Patient ID $patientNo - Invalid response code');
  //               }
  //             } else {
  //               print('Request failed for Patient ID $patientNo - ${response
  //                   ?.statusCode}, ${response?.data}');
  //             }
  //           } catch (e) {
  //             print(
  //                 'ERROR during online request for Patient ID $patientNo: $e');
  //           } finally {
  //             Navigator.pop(context); // Dismiss loading indicator
  //           }
  //         } else {
  //           Utils.showToastMessage(
  //               'Data saved offline due to no internet connection.');
  //         }
  //       } catch (e) {
  //         print('ERROR parsing request data for Patient ID $patientNo: $e');
  //       }
  //     }
  //   }
  //
  //   Utils.showToastMessage('Offline data sync attempt complete.');
  // }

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

  Future<void> _loadSavedDetails() async {

    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');


    List<Map<String, dynamic>> results =
    await AddDoctorOfflineDetailsTable.fetchRecordsByOrder(
        'user_id = ?',
        [userId], 'isactive Desc'
    );



    for (var row in results) {

      var decodeDetails = jsonDecode(row['data']);
      // AddPatientDetailsOfflineData data = AddPatientDetailsOfflineData.fromJson(decodeDetails);

      offlineDoctorDataList.add(
        AddDoctorDetailsOfflineData(
            id: row['AddDoctorOfflineDetailsTable_id'].toString(),
            user_id: row['user_id'].toString(),
            doctor_id: row['doctor_id'].toString(),
            doctor_no: row['doctor_no'].toString(),
            request: row['request'],
            isactive:  row['isactive'].toString()
        ),
      );
    }
    setState(() {
      offlineDoctorDataList;
    });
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
                    'Doctor',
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
        
                /*
                ElevatedButton(
                  onPressed: () {
                    _saveOfflinePatientDetail();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Sync',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(width: 4.w), // Space between text and icon
                      Icon(
                        Icons.sync, // Arrow icon
                        color: Colors.white,
                        size: 16.sp, // Adjust icon size as needed
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                // Check if offlineData is empty and show a message
        
        
                 */
                if (offlineDoctorDataList.isEmpty)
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
                  Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: new BorderSide(
                            color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child:Table(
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
                            1: FixedColumnWidth(65.0.w),
                            2: FixedColumnWidth(70.0.w),
                            3: FixedColumnWidth(70.0.w),
                            4: FixedColumnWidth(80.0.w),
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
                                    'Doctor\nID',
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
                                      'Degree',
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
                              ],
                            ),
                            // Data Rows
                            ...offlineDoctorDataList.map<TableRow>((record) {
                              // Decode the JSON data in `record.request`
                              Map<String, dynamic> requestData = jsonDecode(record.request);
        
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: offlineDoctorDataList!
                                      .indexOf(
                                      record) %
                                      2 ==
                                      0
                                      ? Colors.white
                                      : Colors.blue.shade50,
                                ),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 40.h, bottom: 20.h, left: 0.w, right: 0.w),
                                    child: Center(child: Text('${record.doctor_no ?? ''}', style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 30.h, bottom: 20.h, left: 10.w, right: 5.w),
                                    child: Center(
                                      child: Text(
        
                                        '${requestData['sFname'] ?? ''} ${requestData['sLname'] ?? ''}',
                                        style: TextStyle(fontSize: 10.sp),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 30.h, bottom: 20.h, left: 10.w, right: 10.w),
                                    child: Center(child: Text('${requestData['sMobile'] ?? ''}', style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 20.h, bottom: 20.h, left: 10.w, right: 10.w),
                                    child: Center(child: Text('${requestData['sDegree'] ?? ''}', style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  /*
                                  Padding(
                                    padding: EdgeInsets.only(top: 20.h, bottom: 20.h, right: 0.w, left: 5.w),
                                    child: Center(
                                      child: Container(s
                                        width: 110.w,
                                        alignment: Alignment.centerLeft,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                String dataString = (record.request).toString();
        
                                                Map<String,dynamic> decodeDetails = jsonDecode(dataString);
                                                PatientData data=new PatientData();
                                                if (decodeDetails != null) {
                                                  data = PatientData(
                                                    iPatientID:record.patient_id ?? '',
                                                    sPatientNo:record.patient_no ?? '',
                                                    sPatientName:decodeDetails['sFirstName'] +' '+decodeDetails['sLastName']?? '',
                                                    sPatientFirstName:decodeDetails['sFirstName']?? '',
                                                    sPatientMiddleName:'',
                                                    sPatientLastName:decodeDetails['sLastName']?? '',
                                                    sGender:decodeDetails['sGender']?? '',
                                                    dDOB:decodeDetails['dDOB']?? '',
                                                    iAge:decodeDetails['iAge']?? '',
                                                    sEmail:decodeDetails['sEmail']?? '',
                                                    sMobile:decodeDetails['sMobile']?? '',
                                                  );
        
                                                }
                                                Navigator.of(context).push(MaterialPageRoute(
                                                    builder: (context) => WorkorderScreen(patientNumber:record.patient_no ?? '', iPatientID: record.patient_id ?? '',patient:data,)));
        
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.only(top: 5, bottom: 5),
                                                child: ColorFiltered(
                                                  colorFilter: ColorFilter.mode(Colors.green, BlendMode.srcIn),
                                                  child: Text('+ Add Workorder', style: TextStyle(fontSize: 7.sp, fontWeight: FontWeight.bold)),
                                                ),
                                              ),
                                            ),
                                            /*
                                            SizedBox(height: 15.h),
                                            GestureDetector(
                                              onTap: () {},
                                              child: Padding(
                                                padding: EdgeInsets.only(top: 5, bottom: 5),
                                                child: ColorFiltered(
                                                  colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcIn),
                                                  child: Text('  View History', style: TextStyle(fontSize: 7.sp, fontWeight: FontWeight.bold)),
                                                ),
                                              ),
                                            ),
        
                                             */
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
        
                                   */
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
                                                int.parse(record.isactive) == 1 ? Icons.sync_disabled : Icons.check_circle,
                                                color: int.parse(record.isactive) == 1 ? Colors.red : Colors.green,
                                                size: 20.sp, // Adjust size as needed
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
        
                                ],
                              );
                            }).toList(),
        
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
