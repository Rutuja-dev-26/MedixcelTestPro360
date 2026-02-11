import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_viewdetails_table.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/model/labTechnician/available_samples.dart';
import 'package:medixcel_test_pro360/model/labTechnician/submit_test_verification.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';

import '../../model/lab_manager/verification_leveltwo_details.dart';

class SampleCollectionDetailsOfflineData {
  final String id;
  final String user_id;
  final String schedule_id;
  final String request;
  final DataAvailableSamples details;
  final String isactive;

  SampleCollectionDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.schedule_id,
    required this.request,
    required this.details,
    required this.isactive,

  });
}

class ViewSaveSampleDetailsScreen extends StatefulWidget {
  const ViewSaveSampleDetailsScreen({Key? key}) : super(key: key);

  @override
  State<ViewSaveSampleDetailsScreen> createState() =>
      _ViewSaveSampleDetailsScreenState();
}

class _ViewSaveSampleDetailsScreenState
    extends State<ViewSaveSampleDetailsScreen> {
  List<Map<String, dynamic>> _savedDetails = [];
  bool _isLoading = true;
  List<SampleCollectionDetailsOfflineData> offlineSampleDataList = [];

  @override
  void initState() {
    super.initState();

    _loadSavedDetails();
  }



  Future<void> _saveOfflineSampleDetail() async {
    final box = GetStorage();
    final LabTechnicianHomeController labTechnicianHomeController = LabTechnicianHomeController();
    String userId = box.read('iUserTypeId') ?? '';

    for (var row in offlineSampleDataList) {
      String schedule_id = row.schedule_id;

      try {
        Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

        if (await Utils.isConnected()) {
          _onLoading();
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
            Navigator.pop(context);
          }
        } else {
          Utils.showToastMessage('Data saved offline');
        }
      } catch (e) {
        print('ERROR parsing request data: $e');
      }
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
  Future<void> _loadSavedDetails() async {
    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');


    List<Map<String, dynamic>> results =
    await SampleAccessionViewdetailsTable.fetchRecordsByOrder(
        'user_id = ?',
        [userId],
        'isactive Desc'
    );
    for (var row in results) {
      // Assuming each row contains 'request' and 'details' as sub-data
      // These would be extracted from the row as needed.
      // List<Map<String, dynamic>> decodeRequest=jsonDecode(row['request']);

      // var decodeRequest=jsonDecode(row['request']);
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
    setState(() {
      offlineSampleDataList;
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
                    'Sample Accession',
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
                    _saveOfflineSampleDetail();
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
                 */
                // Check if offlineData is empty and show a message
                if (offlineSampleDataList.isEmpty)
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
                            0: FixedColumnWidth(70.0.w),
                            // Set width for the Name column
                            1: FixedColumnWidth(70.0.w),
                            // Set width for the Test Name column
                            2: FixedColumnWidth(70.0.w),
                            // Set width for the Status column
                            3: FixedColumnWidth(70.0.w),
                            4: FixedColumnWidth(70.0.w),
        
                            // Set width for the Sample Collected column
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
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 8.h),
                                    child: Text(
                                      'Patient\nID',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 8.h),
                                    child: Text(
                                      'Test\nName',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 8.h),
                                    child: Text(
                                      'Sample\nType',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 8.h),
                                    child: Text(
                                      'Action',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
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
                            ...offlineSampleDataList!.map<TableRow>((record) {
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: offlineSampleDataList!
                                      .indexOf(
                                      record) %
                                      2 ==
                                      0
                                      ? Colors.white
                                      : Colors.blue.shade50,
                                ),
                                children: [
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        /*
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record.details,
                                                  ),
                                                ),
                                              );
        
                                               */
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 4.h),
                                        child: Text(
                                          record.details.sPatientNo ?? '',
                                          // record.details.sPatientNo ?? '',
                                          style: TextStyle(
                                              color: Colors.black, fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: GestureDetector(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.w, vertical: 12.h),
                                        child: Text(
                                          record.details.sTestName ?? 'N/A',
                                          style: TextStyle(
                                              color: Colors.black, fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.w, vertical: 12.h),
                                        child: SvgPicture.asset(
                                          imageSetSampleType(
                                              record.details.sTestName ?? ''),
                                          height: 20,
                                          width: 20,
                                        )),
                                  ),
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                      ),
                                      child: IconButton(
                                        icon: Icon(Icons.play_circle,
                                            size: 20.sp, color: Colors.blue),
                                        onPressed: () {
                                          // var a =record.aResultApprovalActionHistory ?? [];
                                          // openDashboard( context, record);
                                        },
                                      ),
                                    ),
                                  ),
                                  Center(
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
  // String imageSet(List<OSampleData> otTestValue) {
  //   String imageName = 'assets/images/icons_check.svg';
  //   for (var value in otTestValue) {
  //     if (value.iStatusID == '1') {
  //       imageName = 'assets/images/icons_play.svg';
  //       break;
  //     }
  //   }
  //   return imageName;
  // }

  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' ||
        sSampleType == 'Blood' ||
        sSampleType == 'Red blood cell (RBC)') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' ||
        sSampleType == 'urine' ||
        sSampleType == 'Lipid profile') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' ||
        sSampleType == 'Serum' ||
        sSampleType == 'Serum Lipase' ||
        sSampleType == 'Hemoglobin') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }
}
