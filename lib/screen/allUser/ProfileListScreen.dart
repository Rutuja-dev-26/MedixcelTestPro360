import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/labManager/LabManagerDashboardCount.dart';
import 'package:medixcel_test_pro360/controller/VerificationLevelTwoController.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/model/labTechnician/lab_technitian_class.dart';
import 'package:medixcel_test_pro360/model/labTechnician/verification_leveltwo_details.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pathologist_review_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../Database/labManager/Pathologist_offline_details.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/ReceptionlistTestController.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/receptionists/receptionist_data_list.dart';
import '../allUser/ProfileVerificationScreen.dart';
import '../notification/notification_screen.dart';
class Profilelistscreen extends StatefulWidget {
  const Profilelistscreen({super.key});

  @override
  State<Profilelistscreen> createState() => _ProfilelistscreenState();
}

class _ProfilelistscreenState extends State<Profilelistscreen> {
  int totalRecordCount = 0;

  int selectedTab = 0;
  String iPatientID = '';
  bool isLoading = false;
  List<dynamic> verificationData = [];
  String errorMessage = '';
  List<int> patientIDs = [];
  List<dynamic> verificationDetails = [];
  List<DataVrificationTwo>? dataverificationlist = [];
  VerificationLeveltwoDetails? _verificationLeveltwoDetails;
  //date
  final ApiService apiService = ApiService();
  DateTime fromDate = DateTime.now();
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  var showDataFlag = false;
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];

  //DateTime date = DateTime.now(); // Get the date from the array
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;

  /*final List<DateTime> collectionDates = [
    DateTime.now(), // Today's date
    DateTime.now().subtract(Duration(days: 1)), // Yesterday's date
  ];

   */

  final ValueNotifier<List<DateTime>> collectionDates =
  ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);

  final VerificationLevelTwoController controller =
  VerificationLevelTwoController();
  DateTime date = DateTime.now();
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

  @override
  void initState() {
    super.initState();
    sampleDataFuture =  _fetchSearchProfileData(104);
    selectedDateText = DateFormat('MMM d, yyyy').format(fromDate); // Format date
  }

  bool _isLoading = false;
  Future<void> _onRefresh() async {
    setState(() {
      isLoading = true;
      showDataFlag = false;
      dataverificationlist = null;
      sampleDataFuture = _fetchSearchProfileData(104);

    });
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

      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
        sampleDataFuture =  _fetchSearchProfileData(104);
      });
    }
  }

  Future<Response?>? _fetchSearchProfileData(var iStatus) async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String formattedFromDate = DateFormat('yyyy-MM-dd').format(fromDate);
    final jsonData = {
      "dFromDate": formattedFromDate,
      "dToDate": formattedFromDate,
      "iStatus": iStatus,
    };
    print("Request _fetchSearchProfileData: $jsonData");

    setState(() {
      isLoading = true; // Start loading
    });

    try {
      final Response? response =
      await ReceptionlistTestController().searchProfile(jsonData, token);

      if (response != null && response.statusCode == 200) {
        Verificationlistresponse verificationList =
        Verificationlistresponse.fromJson(response.data!);
        print("Response data: ${response.data}");

        setState(() {
          if (verificationList.data != null && verificationList.data!.isNotEmpty) {
            showDataFlag = true;

          } else {
            showDataFlag = false;
          }
        });
        return response;
      } else {
        print("Failed to fetch data: ${response?.statusCode} - ${response?.statusMessage}");
        setState(() {
          showDataFlag = false;
        });
        Utils.showToastMessage("Failed to fetch profiles: ${response?.statusMessage ?? 'Unknown error'}");
      }
    } catch (e) {
      print("Exception in _fetchSearchProfileData: $e");
      setState(() {
        showDataFlag = false;
      });
      Utils.showToastMessage("Error fetching profiles: $e");
    } finally {
      setState(() {
        isLoading = false; // End loading
      });
    }
    return null;
  }

  final LabTechnicianHomeController _controller = LabTechnicianHomeController();
  LabTechnicianDetails? _labTechnicianDetails;
  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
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
                        'Verification Profile',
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

  void openProfileDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ProfileVerificationscreen(
        dataVrificationTwo: record!,
        lstDataVrificationTwo: [],
        bypass_verification: "0",
        no_of_levels: "2",
      ),
    ));
    print('MyHomePage result: $result');
    if (result == 1) {
      setState(() {
        sampleDataFuture = _fetchSearchProfileData(104);
        showDataFlag = false;
        // dataverificationlist = null;
      });
    }
  }

  void openDashboard(BuildContext context, var record) async {
    setState(() {
      selectedTab = 0;
    });
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => PathologistReviewScreen(
        dataVrificationTwo: record,
        lstDataVrificationTwo: dataverificationlist ?? [],
      ),
    ));
    print('MyHomePage openLogin result: $result');
    if (result == 1) {
      setState(() {
        sampleDataFuture = _fetchSearchProfileData(104);
      });
    }
  }
}
