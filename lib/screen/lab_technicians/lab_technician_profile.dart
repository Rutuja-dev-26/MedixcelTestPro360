import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/ReceptionlistTestController.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/review_screen.dart';

import '../../Database/labManager/Pathologist_offline_details.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/VerificationLevelTwoController.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../widget/offline_popup.dart';
import '../notification/notification_screen.dart';
import 'lab_profile_verification_screen.dart';


class LabTechnicianProfile extends StatefulWidget {
  const LabTechnicianProfile({super.key});

  @override
  State<LabTechnicianProfile> createState() => _LabTechnicianProfileState();
}

class _LabTechnicianProfileState extends State<LabTechnicianProfile> {
  final box = GetStorage();
  int _TestCompleteCount = 0;
  int _totalTestCount = 0;
  int totalRecordCount = 0;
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
  List<DataVrificationTwo>? dataverificationlist = [];
  DateTime date = DateTime.now();
  DateTime fromDate = DateTime.now();
  bool isLoading = false;
  int _TotalProfileCount = 0;
  late Future<Response?>? sampleDataFuture;
  VerificationLeveltwoDetails? _verificationLeveltwoDetails;
  bool _isLoading = false;
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchSearchProfileData(104);
  }
  Future<Response?>? _fetchSearchProfileData(var iStatus) async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    final jsonData = {
      "dFromDate": formattedFromDate,
      "dToDate": formattedFromDate,
      "iStatus": iStatus
    };
    print("request _fetchReceptionistData $jsonData");
    setState(() {
      isLoading = true;
    });

    try {
      final Response? response =
          await ReceptionlistTestController().searchProfile(jsonData, token);

      if (response != null && response.statusCode == 200) {
        Verificationlistresponse verificationLeveltwoDetails =
            Verificationlistresponse.fromJson(response.data!);
        if (iStatus == 104) {
          setState(() {
            _totalTestCount = dataverificationlist?.length?.toInt() ?? 0;
            _TotalProfileCount = dataverificationlist?.length?.toInt() ?? 0;
          });
        }

        if (iStatus == 106) {
          _TestCompleteCount = dataverificationlist?.length?.toInt() ?? 0;
        }

        if (verificationLeveltwoDetails?.data != null &&
            (verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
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
        print("Failed to fetch data: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Exception occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<Response?>? fetchVerificationDetails() async {
    totalRecordCount = 0;
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    if (await Utils.isConnected()) {
      showDataFlag = true;
      final verificationLevel = 2;

      Map<String, dynamic> data = {
        'from_date': formattedFromDate,
        'to_date': formattedFromDate,
      };
      print('req_Param:$data');
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');
      VerificationLevelTwoController controller =
          VerificationLevelTwoController();
      try {
        final response = await controller.getVerificationLevelDetails(
            data, token, verificationLevel);
        if (response != null && response.statusCode == 200) {
          _verificationLeveltwoDetails =
              VerificationLeveltwoDetails.fromJson(response.data!);
          // Initialize database
          await PathologistDetailsTable.initializeDatabase();
          String responseCount = jsonEncode(_verificationLeveltwoDetails);

          // Use only the response data in the `data` map
          Map<String, dynamic> data = {
            'user_id': userId,
            'from_date': formattedFromDate,
            'to_date': formattedFromDate,
            'response': responseCount,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };
          bool recordExists = await PathologistDetailsTable.checkExistence(
              "user_id = ? AND from_date = ? AND to_date = ?",
              [data['user_id'], data['from_date'], data['to_date']]);

          print('recordExists $recordExists');

          if (recordExists) {
            // Update existing record to set `isactive` to 0
            Map<String, dynamic> updatedData = {
              'isactive': '0',
            };

            int result = await PathologistDetailsTable.update(
                updatedData,
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            int resultInsert = await PathologistDetailsTable.insert(data);
            print("Updated record, rows affected: $result");
            print("Insert record, rows affected: $resultInsert");
          } else {
            // Insert the new record
            int result = await PathologistDetailsTable.insert(data);
            print("Inserted new record, rows affected: $result");
          }

          // Fetch all records to see the updated data
          List<Map<String, dynamic>> allData =
              await PathologistDetailsTable.selectAll();

          for (var record in allData) {
            print("Full record:");
            record.forEach((key, value) {
              print('$key: $value');
            });
            print('ttt\n');
          }
          dataverificationlist = _verificationLeveltwoDetails?.data;
          totalRecordCount = dataverificationlist?.length?.toInt() ?? 0;

          if (_verificationLeveltwoDetails?.data != null &&
              (_verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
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
        Utils.showToastMessage('Please try again');
      } finally {}
    } else {
      showOfflinePopup(context);
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists = await PathologistDetailsTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, formattedFromDate, formattedFromDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        // Define the WHERE clause and arguments for active records
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [
          userId,
          formattedFromDate,
          formattedFromDate,
          '1'
        ];

        // Fetch the record
        Map<String, dynamic>? record =
            await PathologistDetailsTable.getRecord(whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          String jsonString = record['response'];

          var decodedJson = jsonDecode(jsonString);
          Response response = Response(
            requestOptions: RequestOptions(
                path:
                    'https://example.com'), // Provide requestOptions (you can use a dummy URL if needed)
            data:
                decodedJson, // JSON data (this will be the body of the response)
          );

          _verificationLeveltwoDetails =
              VerificationLeveltwoDetails.fromJson(decodedJson);
          dataverificationlist = _verificationLeveltwoDetails?.data;
          totalRecordCount = dataverificationlist?.length?.toInt() ?? 0;
          if (_verificationLeveltwoDetails?.data != null &&
              (_verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
            setState(() {
              showDataFlag = true;
            });
          } else {
            setState(() {
              showDataFlag = false;
            });
          }

          setState(() {
            _verificationLeveltwoDetails;
          });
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
        Utils.showToastMessage(Constant.internetConMsg);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSearchProfileData(104);
    selectedDateText = DateFormat('MMM d, yyyy').format(fromDate);
    sampleDataFuture = _fetchSearchProfileData(104);
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 1)),
    );

    if (pickedDate != null) {
      setState(() {
        fromDate = pickedDate;
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
        isLoading = true;
        sampleDataFuture = _fetchSearchProfileData(104);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: Size(375, 812), minTextAdapt: true, splitScreenMode: true);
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
                        'Profile',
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
          body:  SafeArea(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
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
                                    if (index > 0) {
                                      currentIndex.value--;
                                    } else {
                                      currentIndex.value =
                                          collectionType.length - 1;
                                    }
            
                                    if (currentIndex.value == 1) {
                                      fromDate = DateTime.now();
                                    } else if (currentIndex.value == 2) {
                                      fromDate =
                                          DateTime.now().add(Duration(days: 1));
                                    } else if (currentIndex.value == 0) {
                                      fromDate = DateTime.now()
                                          .subtract(Duration(days: 1));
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
                                      isLoading = true;
            
                                    });
                                    sampleDataFuture = _fetchSearchProfileData(104);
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
                                    } else if (currentIndex.value == 0) {
                                      fromDate = DateTime.now()
                                          .subtract(Duration(days: 1));
                                    }
                                    selectedDateText =
                                        DateFormat('MMM d, yyyy').format(fromDate);
            
                                    if (currentIndex.value == 2) {
                                      nextArrowFlag = false;
                                      backArrowFlag = true;
                                    } else {
                                      nextArrowFlag = true;
                                      backArrowFlag = true;
                                    }
            
                                    setState(() {
                                      nextArrowFlag;
                                      backArrowFlag;
                                      selectedDateText;
                                      isLoading = true;
                                    });
                                    sampleDataFuture = _fetchSearchProfileData(104);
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
                        padding: EdgeInsets.symmetric(horizontal: 0.w),
                        child: isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.blue),
                                ),
                              )
                            : showDataFlag
                                ? Container(
                                    child: FutureBuilder<Response?>(
                                      future: sampleDataFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      Colors.blue),
                                            ),
                                          );
                                        } else if (snapshot.hasError) {
                                          return Center(
                                            child: Text('Error fetching data'),
                                          );
                                        } else if (!snapshot.hasData ||
                                            snapshot.data == null) {
                                          return Center(
                                            child: Text('No record found'),
                                          );
                                        }
            
                                        Verificationlistresponse verificationList =
                                            Verificationlistresponse.fromJson(
                                                snapshot.data!.data);
                                        return Card(
                                          elevation: 2,
                                          clipBehavior: Clip.antiAliasWithSaveLayer,
                                          shadowColor: Color(0xFFD3D3D3),
                                          color: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            side: BorderSide(
                                                color: Color(0xFFD3D3D3),
                                                width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          ),
                                          child: verificationList.data != null &&
                                                  verificationList.data!.isNotEmpty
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
                                                    0: FixedColumnWidth(90.0.w),
                                                    1: FixedColumnWidth(110.0.w),
                                                    2: FixedColumnWidth(75.0.w),
                                                    3: FixedColumnWidth(75.0.w),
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
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        15.w),
                                                            height: 60.h,
                                                            alignment: Alignment
                                                                .centerLeft,
                                                            child: Text(
                                                              'Patient',
                                                              style: TextStyle(
                                                                  color: Colors.blue
                                                                      .shade900,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 10.sp),
                                                              textAlign:
                                                                  TextAlign.center,
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        15.w),
                                                            height: 60.h,
                                                            alignment: Alignment
                                                                .centerLeft,
                                                            child: Text(
                                                              'Profile Name',
                                                              style: TextStyle(
                                                                  color: Colors.blue
                                                                      .shade900,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 10.sp),
                                                              textAlign:
                                                                  TextAlign.center,
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: Container(
                                                            height: 60.h,
                                                            alignment:
                                                                Alignment.center,
                                                            child: Text(
                                                              'Total Tests',
                                                              style: TextStyle(
                                                                  color: Colors.blue
                                                                      .shade900,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 10.sp),
                                                              textAlign:
                                                                  TextAlign.center,
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: Container(
                                                            height: 60.h,
                                                            alignment:
                                                                Alignment.center,
                                                            child: Text(
                                                              'Action',
                                                              style: TextStyle(
                                                                  color: Colors.blue
                                                                      .shade900,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 10.sp),
                                                              textAlign:
                                                                  TextAlign.center,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    // Data Rows
                                                    ...verificationList.data!
                                                        .map<TableRow>((record) {
                                                      return TableRow(
                                                        decoration: BoxDecoration(
                                                          color: verificationList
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
                                                                      record.sPatientName ??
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
                                                                      '(${record.sPatientNo})' ??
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
                                                                            8.h),
                                                                child: Text(
                                                                  record.sProfileName ??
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
                                                              child: Text(
                                                                record.aTestDetais
                                                                        ?.length
                                                                        .toString() ??
                                                                    'N/A',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        10.sp),
                                                                textAlign: TextAlign
                                                                    .center,
                                                              ),
                                                            ),
                                                          ),
                                                          Center(
                                                            child: Container(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w),
                                                              child: IconButton(
                                                                icon: Icon(
                                                                    Icons
                                                                        .play_circle,
                                                                    size: 20.sp,
                                                                    color: record
                                                                                .iStatusID ==
                                                                            '10'
                                                                        ? Colors
                                                                            .green
                                                                        : Colors
                                                                            .blue),
                                                                onPressed: () {
                                                                  var a = record
                                                                          .aResultApprovalActionHistory ??
                                                                      [];
                                                                  if (record
                                                                          .iTestID !=
                                                                      "0") {
                                                                    openDashboard(
                                                                        context,
                                                                        record);
                                                                  } else {
                                                                    openProfileDashboard(
                                                                        context,
                                                                        record);
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    }).toList(),
                                                  ],
                                                )
                                              : Center(
                                                  child: Text('No record found'),
                                                ),
                                        );
                                      },
                                    ),
                                  )
                                : Padding(
                                    padding: EdgeInsets.symmetric(vertical: 200.h),
                                    child: Text('No record found'),
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }

  void openDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ReviewScreen(
        dataVrificationTwo: record,
        lstDataVrificationTwo: dataverificationlist ?? [],
      ),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      // sampleDataFuture = null;
      sampleDataFuture = _fetchSearchProfileData(104);
    }
  }

  void openProfileDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => LabProfileVerificationscreen(
          dataVrificationTwo: record!,
          lstDataVrificationTwo: [],
          bypass_verification: "0",
          no_of_levels: "2"),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      sampleDataFuture = _fetchSearchProfileData(104);
    }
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
