import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:http/http.dart' as http;
import '../../Database/LabTechnician/LevelOneRequestSaveData.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/sample_collection_controller.dart';
import '../../model/labTechnician/submit_test_verification.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';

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

class LevelOneTestData extends StatefulWidget {
  @override
  _LevelOneTestDataState createState() => _LevelOneTestDataState();
}

class _LevelOneTestDataState extends State<LevelOneTestData> {
  List<TestDetailsOfflineData> offlineDataList = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() async {
    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');


    List<Map<String, dynamic>> results =
    await LevelOneSaveRequestTable.fetchRecordsByOrder(
        'user_id = ?',
        [userId],
        'isactive Desc'
    );
    /*
    List<Map<String, dynamic>> results =
        await LevelOneSaveRequestTable.fetchRecords(
      'isactive = ?',
      ['1'],
    );


     */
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

    setState(() {
      offlineDataList;
    });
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

        Map<String, dynamic> requests = jsonDecode(offlineData.request);
        String jsonRequestBody = jsonEncode(requests);

        String schedule_id = offlineData.schedule_id;

        if (await Utils.isConnected()) {

          _onLoading();

          bool issubmited = false;


          try {
            final url = 'https://api.medixcel.in/api/v6/app/test-verification';

            final response = await http.post(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $authToken', // Replace with your token
              },
              body: jsonRequestBody,
            );

            if (response != null && response.statusCode == 200) {

              final jsonResponse = jsonDecode(response.body);
              SubmitTestVerification Response =
              SubmitTestVerification.fromJson(jsonResponse);
              //Utils.showToastMessage(Response.message ?? '');

              if (Response.success == true) {
                issubmited = true;
              } else {
                String errorMessage = Response.message ?? '';
                Utils.showToastMessage(errorMessage);
              }
            }

            if (issubmited) {
              bool recordExists = await LevelOneSaveRequestTable.checkExistence(
                  "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

              print('recordExists $recordExists');

              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };

                int result = await LevelOneSaveRequestTable.update(updatedData,
                    "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                print("Updated record, rows affected: $result");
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
                    'Test Level 1',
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
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      saveOfflineData();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Sync',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.sync,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
        
                 */
        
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
                            0: FixedColumnWidth(
                                80.0.w), // Set width for the Name column
                            1: FixedColumnWidth(
                                80.0.w), // Set width for the Test Name column
                            2: FixedColumnWidth(
                                70.0.w), // Set width for the Status column
                            3: FixedColumnWidth(
                                60.0.w),
                            4: FixedColumnWidth(
                                60.0.w), //// Set width for the Sample Collected column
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
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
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
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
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
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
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
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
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
                            ...offlineDataList!.map<TableRow>((record) {
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: offlineDataList!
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
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 4.h),
                                        child: Text(
                                          record.details.sPatientNo ?? '',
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
                                        padding:
                                        EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 12.h),
                                        child: Text(
                                          record.details.sTestName ??
                                              'N/A',
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 10.sp),
                                          textAlign:
                                          TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                        padding:
                                        EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 12.h),
                                        child: SvgPicture.asset(
                                          imageSetSampleType(
                                              record.details.sTestName ??
                                                  ''),
                                          height: 20,
                                          width: 20,
                                        )),
                                  ),
                                  Center(
                                    child: Container(
                                      padding:
                                      EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                      ),
                                      child: IconButton(
                                        icon: Icon(
                                            Icons.play_circle,
                                            size: 20.sp,
                                            color: Colors.blue),
                                        onPressed: () {
                                          var a = record.details
                                              .aResultApprovalActionHistory ??
                                              [];
        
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




  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' ||
        sSampleType == 'Blood' ||
        sSampleType == 'Red blood cell (RBC)') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' || sSampleType == 'urine') {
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
