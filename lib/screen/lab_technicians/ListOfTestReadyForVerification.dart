import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/ready_for_verification_controller.dart';
import 'package:medixcel_test_pro360/model/labTechnician/ready_for_verification_class.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/ready_for_verification_screen.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/review_screen.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/sample_accession_screen.dart';

import '../../Database/LabTechnician/Level1ReviewDB.dart';
import '../../Database/LabTechnician/SaveRFVData.dart';
import '../../Database/LabTechnician/TestForVerificationDB.dart';
import '../../Database/LabTechnician/WorkflowStagesDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/VerificationLevelTwoController.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../controller/workflow_stages_controller.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../../widget/offline_popup.dart';
import '../notification/notification_screen.dart';
import 'LevelOneOfflineData.dart';
//import 'package:medixcel_test_pro360/screen/LabTechnician/review_screen.dart';

class Listoftestreadyforverification extends StatefulWidget {
  @override
  _ListoftestreadyforverificationState createState() =>
      _ListoftestreadyforverificationState();
}

class _ListoftestreadyforverificationState
    extends State<Listoftestreadyforverification> {
  final List<TestList> entries = [];

  //date
  final ApiService apiService = ApiService();
  DateTime fromDate = DateTime.now();
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  var showDataFlag = false;

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];

  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;
  final ValueNotifier<List<DateTime>> collectionDates =
      ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);

  final VerificationLevelTwoController controller =
      VerificationLevelTwoController();
  List<VerificationData>? dataverificationlist;
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    sampleDataFuture = fetchVerificationDetails();

    selectedDateText =
        DateFormat('MMM d, yyyy').format(fromDate); // Format date
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 1)),
    );

    if (pickedDate != null) {
      fromDate = pickedDate;
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
      });
    }
  }

  Future<Response?>? fetchVerificationDetails() async {
    if (await Utils.isConnected()) {
      showDataFlag = true;
      final verificationLevel = 3;
      String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
      Map<String, dynamic> data = {
        'from_date': formattedFromDate,
        'to_date': formattedFromDate,
      };

      print('req_Param:$data');

      final box = GetStorage();
      String token = (box.read('token') ?? '');
      String userId = (box.read('iUserTypeId') ?? '');

      try {
        VerificationLevelTwoController controller =
            VerificationLevelTwoController();

        final response = await controller.getVerificationLevelDetails(
            data, token, verificationLevel);
        if (response != null && response.statusCode == 200) {
          /*  VerificationLeveltwoDetails verificationLeveltwoDetails =
          VerificationLeveltwoDetails.fromJson(response.data!);*/

          Verificationlistresponse verificationLeveltwoDetails =
              Verificationlistresponse.fromJson(response.data!);
          String? scheduleId =
              verificationLeveltwoDetails.data!.first.scheduleId;
          String? serviceId = verificationLeveltwoDetails.data!.first.iTestID;
          print('Extracted Schedule ID: $scheduleId');
          if (verificationLeveltwoDetails.data != null &&
              verificationLeveltwoDetails.data!.length > 0) {
            try {
              await TestforverificationTable.initializeDatabase();

              String response = jsonEncode(verificationLeveltwoDetails);

              Map<String, dynamic> data = {
                'user_id': userId,
                'from_date': formattedFromDate,
                'to_date': formattedFromDate,
                'response': response,
                'isactive': '1',
                'created_by': userId,
                'created_dt': DateTime.now().toIso8601String(),
              };

              bool recordExists = await TestforverificationTable.checkExistence(
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              print('recordExists $recordExists');

              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };

                int result = await TestforverificationTable.update(
                    updatedData,
                    "user_id = ? AND from_date = ? AND to_date = ?",
                    [data['user_id'], data['from_date'], data['to_date']]);

                int resultInsert = await TestforverificationTable.insert(data);

                print("Updated record, rows affected: $result");
                print("Insert record, rows affected: $resultInsert");
              } else {
                int result = await TestforverificationTable.insert(data);
                print("Inserted new record, rows affected: $result");
              }

              List<Map<String, dynamic>> allData =
                  await TestforverificationTable.selectAll();

              for (var record in allData) {
                print("Full record :");
                record.forEach((key, value) {
                  print('$key: $value');
                });

                print('ttt\n');
              }
            } catch (e) {
              print(e);
            }

            setState(() {
              showDataFlag = true;
            });
          } else {
            setState(() {
              showDataFlag = false;
            });
          }

          return response;
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Invalid username or password';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        // Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          /*isLoading = false;
          loadmoreFlag = false;*/
        });
      }
      // }
    } else {
      try {
        showOfflinePopup(context);
        // Format the date for the query
        String formattedFromDate =
            '${fromDate.toIso8601String().split('T')[0]}';

        // Retrieve stored user ID
        final box = GetStorage();
        String userId = (box.read('iUserTypeId') ?? '');

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await TestforverificationTable.checkExistence(
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
            [userId, formattedFromDate, formattedFromDate, '1']);

        print('Record exists: $recordExists');

        if (recordExists) {
          String whereClause =
              "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
          List<dynamic> whereArgs = [
            userId,
            formattedFromDate,
            formattedFromDate,
            '1'
          ];

          Map<String, dynamic>? record =
              await TestforverificationTable.getRecord(whereClause, whereArgs);

          if (record != null) {
            print("Record found:");
            record.forEach((key, value) {
              print('$key: $value');
            });

            String jsonString = record['response'];

            var decodedJson = jsonDecode(jsonString);

            Response response = Response(
              requestOptions: RequestOptions(path: 'https://example.com'),
              data: decodedJson,
            );

            VerificationLeveltwoDetails verificationLeveltwoDetails =
                VerificationLeveltwoDetails.fromJson(decodedJson);

            if (verificationLeveltwoDetails.data != null &&
                verificationLeveltwoDetails.data!.length > 0) {
              setState(() {
                showDataFlag = true;
              });
            } else {
              setState(() {
                showDataFlag = false;
              });
            }

            print('Data found .');

            return response;
          } else {
            print("No matching active record found.");
            Utils.showToastMessage('No Data Found');
          }
        } else {
          print("No data found with the specified criteria.");
          Utils.showToastMessage('No Data Found');
        }

        if (!recordExists) {
          setState(() {
            showDataFlag = false;
          });
          // Utils.showToastMessage(Constant.internetConMsg);
        }
      } catch (e) {
        print(e);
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

  final ReadyForVerificationController _controller =
      ReadyForVerificationController();
  bool _isLoading = false;
  String? _message;
  TextEditingController _noteController = TextEditingController();

  Future<void> verifyTest(
      VerificationData record, String? scheduleId, String? serviceId) async {
    final jsonData = {
      "schedule_id": scheduleId,
      "service_id": serviceId,
      "next_stage_id": 4,
      "note": _noteController.text,
      "iIsCultureTest": "",

    };
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    String requestData = jsonEncode(jsonData);


    _onLoading();

    if (await Utils.isConnected()) {
      try {
        Response? response =
            await _controller.getReadyForVerification(jsonData, token);

        if (response != null && response.statusCode == 200) {
          ReadyForVerificationClass result =
              ReadyForVerificationClass.fromJson(response.data);
          setState(() {
            _message = result.message ?? " ";
          });
        }
      } catch (e) {
        print('Error ::: $e');
      } finally {
        Navigator.pop(context);
        setState(() {
          sampleDataFuture = fetchVerificationDetails();
        });
      }
    } else {
      try {
        await SaverfvdataTable.initializeDatabase();

        String jsonRequestBody = jsonEncode(requestData);
        String details = jsonEncode(record);

        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': scheduleId ?? "",
          'request': jsonRequestBody,
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await SaverfvdataTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [scheduleId ?? '', userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          Map<String, dynamic> updatedData = {
            'request': jsonRequestBody,
          };

          int result = await SaverfvdataTable.update(
              updatedData,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [scheduleId ?? '', userId, 1]);
          print("Updated record, rows affected: $result");
        } else {
          int result = await SaverfvdataTable.insert(data);
          print("Inserted new record, rows affected: $result");
        }

        Utils.showToastMessage('Data Uploaded to offline.');
      } catch (e) {
        print('Error ::: $e');
      } finally {
        Navigator.pop(context);
        setState(() {
          sampleDataFuture = fetchVerificationDetails();
        });
      }
    }
  }

  void _showVerificationDialog(
      VerificationData record, String? scheduleId, String? serviceId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              Align(
                alignment: Alignment.center,
                child: Text(
                  "Are you ready to submit for verification?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                  hintText: "Add a note (optional)",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.black),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                verifyTest(record, scheduleId, serviceId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: Size(375, 812), minTextAdapt: true, splitScreenMode: true);

    List<TestList> filterEntries(String status) {
      return entries.where((entry) => entry.status == status).toList();
    }

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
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
                      Icons.menu,
                      color: Colors.red,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Test For Verification',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 13.sp,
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
          child: SingleChildScrollView(
            child: Container(
              child: Column(
                children: [
                  SizedBox(height: 10.h), // Spacing
                  ValueListenableBuilder<int>(
                    valueListenable: currentIndex,
                    builder: (context, index, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Visibility(
                            visible: backArrowFlag,
                            child: IconButton(
                              icon: Icon(Icons.arrow_back_ios,
                                  color: Colors.blue, size: 17.sp),
                              onPressed: () {
                                //currentIndex.value = 1;
                                if (index > 0) {
                                  currentIndex.value--;
                                } else {
                                  currentIndex.value = collectionType.length - 1;
                                }

                                if (currentIndex.value == 1) {
                                  fromDate = DateTime.now();
                                } else if (currentIndex.value == 2) {
                                  fromDate =
                                      DateTime.now().add(Duration(days: 1));
                                  ;
                                } else if (currentIndex.value == 0) {
                                  fromDate =
                                      DateTime.now().subtract(Duration(days: 1));
                                  //currentIndex.value = 1;
                                }
                                selectedDateText =
                                    DateFormat('MMM d, yyyy').format(fromDate);

                                if (currentIndex.value == 0) {
                                  backArrowFlag = false;
                                  nextArrowFlag = true;
                                } else {
                                  backArrowFlag = true;
                                  nextArrowFlag = true;
                                }

                                setState(() {
                                  backArrowFlag;
                                  nextArrowFlag;
                                  selectedDateText;
                                });
                                sampleDataFuture = null;
                                sampleDataFuture = fetchVerificationDetails();
                                var a = '';
                              },
                            ),
                          ),
                          Text(
                            collectionType[index],
                            style:
                                TextStyle(fontSize: 16.sp, color: Colors.black),
                          ),
                          Visibility(
                            visible: nextArrowFlag,
                            child: IconButton(
                              icon: Icon(Icons.arrow_forward_ios,
                                  color: Colors.blue, size: 17.sp),
                              onPressed: () {
                                if (index < collectionType.length - 1) {
                                  currentIndex.value++;
                                } else {
                                  currentIndex.value = 0; // Go to first item
                                }

                                if (currentIndex.value == 1) {
                                  fromDate = DateTime.now();
                                } else if (currentIndex.value == 2) {
                                  fromDate =
                                      DateTime.now().add(Duration(days: 1));
                                  ;
                                } else if (currentIndex.value == 0) {
                                  fromDate =
                                      DateTime.now().subtract(Duration(days: 1));
                                  // currentIndex.value = 1;
                                }
                                // sampleDataFuture = fetchSampleCollectionData();
                                // _userLogin();
                                //  fromDate = DateTime.now().subtract(Duration(days: 1));
                                if (currentIndex.value == 2) {
                                  nextArrowFlag = false;
                                  backArrowFlag = true;
                                } else {
                                  nextArrowFlag = true;
                                  backArrowFlag = true;
                                }
                                selectedDateText =
                                    DateFormat('MMM d, yyyy').format(fromDate);
                                setState(() {
                                  nextArrowFlag;
                                  backArrowFlag;
                                  selectedDateText;
                                });
                                sampleDataFuture = null;
                                sampleDataFuture = fetchVerificationDetails();
                                var a = '';
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  GestureDetector(
                    onTap: () {
                      _selectDate(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today,
                            color: Colors.blue, size: 20.sp),
                        SizedBox(width: 5.w),
                        Text(
                          selectedDateText,
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: showDataFlag
                        ? Column(
                            children: [
                              // You need to ensure the parent widget is constrained
                              Container(
                                //  height: MediaQuery.of(context).size.height, // Set the height to screen height
                                child: FutureBuilder<Response?>(
                                  future: sampleDataFuture,
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Center(
                                          child: CircularProgressIndicator());
                                    } else if (snapshot.hasError) {
                                      return Center(
                                          child:
                                              Text('Error: ${snapshot.error}'));
                                    } else if (!snapshot.hasData ||
                                        snapshot.data!.data == null) {
                                      return Center(
                                          child: Padding(
                                              padding: EdgeInsets.only(top: 200),
                                              child: Text('No data available.')));
                                    } else {
                                      Verificationlistresponse
                                          verificationLeveltwoDetails =
                                          Verificationlistresponse.fromJson(
                                              snapshot.data!.data);
                                      return Card(
                                        elevation: 2,
                                        clipBehavior: Clip.antiAliasWithSaveLayer,
                                        shadowColor: Color(0xFFD3D3D3),
                                        color: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          side: new BorderSide(
                                              color: Color(0xFFD3D3D3),
                                              width: 0.5),
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                        ),
                                        child: verificationLeveltwoDetails != null
                                            ? Table(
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
                                                  0: FixedColumnWidth(100.0.w),
                                                  1: FixedColumnWidth(110.0.w),
                                                  2: FixedColumnWidth(75.0.w),
                                                  3: FixedColumnWidth(75.0.w),
                                                },
                                                children: [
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
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Patient',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Test Name',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Sample Type',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Action',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  ...verificationLeveltwoDetails
                                                      .data!
                                                      .map<TableRow>((record) {
                                                    return TableRow(
                                                      decoration: BoxDecoration(
                                                        color: verificationLeveltwoDetails
                                                                        .data!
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
                                                            child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          8.h),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    record?.sPatientName ??
                                                                        'N/A',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .black,
                                                                        fontSize:
                                                                            10.sp),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  ),
                                                                  Text(
                                                                    '(${record?.sPatientNo})' /*record.sPatientNo */ ??
                                                                        'N/A',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .black,
                                                                        fontSize:
                                                                            8.sp),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  )
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: GestureDetector(
                                                            child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          12.h),
                                                              child: Text(
                                                                record.sTestName ??
                                                                    record
                                                                        .sProfileName!,
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        10.sp),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          12.h),
                                                              child: SvgPicture
                                                                  .asset(
                                                                imageSetSampleType(
                                                                    record.sTestName ??
                                                                        ''),
                                                                height: 20,
                                                                width: 20,
                                                              )),
                                                        ),
                                                        Center(
                                                          child: Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                              horizontal: 12.w,
                                                            ),
                                                            child: IconButton(
                                                              icon: Icon(
                                                                  Icons
                                                                      .play_circle,
                                                                  size: 20.sp,
                                                                  color: Colors
                                                                      .blue),
                                                                onPressed:
                                                                    () {
                                                                  record.iTestID != "0";
                                                                    openTestDashboard(
                                                                        context,
                                                                        record);

                                                                }
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  }).toList(),
                                                ],
                                              )
                                            : Align(
                                                alignment: Alignment.center,
                                                child: Text('No record found')),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          )
                        : Padding(
                            padding: EdgeInsets.only(top: 200),
                            child: Align(
                              alignment: Alignment.center,
                              child: Text('No record found'),
                            ),
                          ),
                  ),
                ],
              ),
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


  void openTestDashboard(BuildContext context, VerificationData record) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => ReadyForVerificationScreen(
          dataVrificationTwo: record,
          lstDataVrificationTwo: dataverificationlist ?? [],
        ),
      ),
    );
    print("Returned from ReadyForVerificationScreen: $result");
    if (result == true) {
      setState(() {
        sampleDataFuture = fetchVerificationDetails();
      });
    }

  }

}

class TestList {
  final String patientID;
  final String name;
  final String testName;
  final String sampleTypeIcon;
  final String status;
  final int id;
  final double sliderValue;

  TestList(this.patientID, this.name, this.testName, this.sampleTypeIcon,
      this.status, this.id, this.sliderValue);
}
