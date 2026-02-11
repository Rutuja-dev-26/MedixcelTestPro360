import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/sample_collection_controller.dart';
import 'package:medixcel_test_pro360/screen/workorder/WorkOrderDetailScreen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../PatientDetailScreen.dart';
import '../../controller/workorder_controller.dart';
import '../../model/workorder/workorder_list.dart';
import '../notification/notification_screen.dart';



class WorkOrderList extends StatefulWidget {
  @override
  _WorkOrderListState createState() => _WorkOrderListState();
}

class _WorkOrderListState extends State<WorkOrderList> {
  DateTime fromDate = DateTime.now();
  //DateTime toDate = DateTime.now().add(Duration(days: 7));
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  var showDataFlag = false;

  //bool testflag = false;;

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);

  //DateTime date = DateTime.now(); // Get the date from the array
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;

  @override
  void initState() {
    super.initState();
    selectedDateText =
        DateFormat('MMM d, yyyy').format(fromDate); // Format date
    sampleDataFuture = fetchSampleCollectionData();
  }
  bool _isLoading = false;
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await fetchSampleCollectionData();
  }
  Future<Response?>? fetchSampleCollectionData() async {
    if (await Utils.isConnected()) {
      showDataFlag = true;
      String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
      // String formattedToDate = '${toDate.toIso8601String().split('T')[0]}';

      Map<String, dynamic> data = {
        "fromdate": formattedFromDate,
        "token": "QOZYCbpzFf"
      };

      final box = GetStorage();
      String token = (box.read('token') ?? '');
      String userId = (box.read('iUserTypeId') ?? '');

      WorkorderController searchPatientController = WorkorderController();

      try {
        _onLoading();
        final response =
        await searchPatientController.getWorkOrdersData(data, token);
        print("Raw Responsee: ${response?.data}");

        if (response != null && response.statusCode == 200) {
          // Check if the data exists
          WorkorderList sampleCollectionData = WorkorderList.fromJson(response.data!);

          if (sampleCollectionData.data != null &&
              sampleCollectionData.data!.isNotEmpty) {

            setState(() {
              showDataFlag = true;
            });
          } else {
            setState(() {
              showDataFlag = false;
            });
          }

          return response; // Return the response in case the data is fetched successfully
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Invalid response from server';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        //Utils.showToastMessage('Error occurred: ${e.toString()}');
      } finally {
        setState(() {
          Navigator.of(context).pop();
          // You can manage loading flags or other UI updates here, if necessary
        });
      }
    } else {

      showOfflinePopup(context);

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 10),
                Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    /* ScreenUtil.init(
      context,
      //designSize: Size(375, 812), // Adjust this to your design size
      minTextAdapt: true,
      splitScreenMode: true,
    );*/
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
                      Icons.blind,
                      color: Colors.red,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Workorder History',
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
                      onTap: () {},
                      child: IconButton(
                        icon: Icon(
                          Icons.home,
                          color: Colors.blue,
                          size: 28.sp,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop(1);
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
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              //color: Colors.white,
              child: Column(
                children: [
          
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
                                  fromDate = DateTime.now().add(Duration(days: 1));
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
                                sampleDataFuture = fetchSampleCollectionData();
                                var a = '';
                              },
                            ),
                          ),
                          Text(
                            collectionType[index],
                            style: TextStyle(fontSize: 16.sp, color: Colors.black),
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
                                  fromDate = DateTime.now().add(Duration(days: 1));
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
                                sampleDataFuture = fetchSampleCollectionData();
                                var a = '';
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  // Scrollable Text Value with Navigation Icons
                  GestureDetector(
                    onTap: () {
                      _selectDate(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today,
                            color: Colors.blue, size: 20.sp), // Calendar icon
                        SizedBox(width: 5.w), // Space between icon and date text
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
          
                  /*
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0.w),
                    child: showDataFlag
                        ? Expanded(
                      child: FutureBuilder<Response?>(
                        future: sampleDataFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.data == null) {
                            return Center(child: Text('No data available.'));
                          } else {
                            WorkorderList sampleCollectionData =
                            WorkorderList.fromJson(
                                snapshot.data!.data);
                            return Container(
                              //physics: NeverScrollableScrollPhysics(),
                              child: sampleCollectionData != null
                                  ? Table(
                                border: TableBorder(
                                  horizontalInside: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                  verticalInside: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                  left: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                  right: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                  top: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                  bottom: BorderSide(
                                      color: Color(0xffececec),
                                      width: 1.5.w),
                                ),
                                columnWidths: {
                                  0: FixedColumnWidth(150.0
                                      .w), // Set width for the Name column
                                  1: FixedColumnWidth(70.0
                                      .w), // Set width for the Test Name column
                                  2: FixedColumnWidth(70.0
                                      .w), // Set width for the Status column
                                  3: FixedColumnWidth(70.0
                                      .w), // Set width for the Sample Collected column
                                },
                                children: [
                                  // Header Row
                                  TableRow(
                                    decoration: BoxDecoration(
                                        color: Colors.lightBlue[50]),
                                    children: [
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 4.w,
                                              vertical: 4.h),
                                          child: Text(
                                          'Patient\nID',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight:
                                                FontWeight.bold,
                                                fontSize: 12.sp),
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 4.w,
                                              vertical: 4.h),
                                          child: Text(
                                            'Name',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight:
                                                FontWeight.bold,
                                                fontSize: 12.sp),
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 4.w,
                                              vertical: 4.h),
                                          child: Text(
                                            'Sample Type',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight:
                                                FontWeight.bold,
                                                fontSize: 12.sp),
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 4.w,
                                              vertical: 4.h),
                                          child: Text(
                                            ' Status',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight:
                                                FontWeight.bold,
                                                fontSize: 12.sp),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Data Rows
                                  ...sampleCollectionData.data!
                                      .map<TableRow>((record) {
                                    return TableRow(
                                      children: [
                                        Center(
                                          child: GestureDetector(
                                            onTap: () {
                                              openLogin(context, record);
                                              /* final result = Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record,
                                                  ),
                                                ),
                                              );
          
                                              if(result=='true'){
                                                sampleDataFuture = null;
                                                sampleDataFuture = fetchSampleCollectionData();
                                              }*/
                                            },
                                            child: Padding(
                                              padding:
                                              EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 4.h),
                                              child: Text(
                                                record.oPatient
                                                    ?.sPatientNo ??
                                                    '',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 12.sp),
                                                textAlign:
                                                TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Center(
                                          child: GestureDetector(
                                            onTap: () {
                                              openLogin(context, record);
                                              /* final result = Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record,
                                                  ),
                                                ),
                                              );
          
                                              if(result=='true'){
                                                sampleDataFuture = null;
                                                sampleDataFuture = fetchSampleCollectionData();
                                              }*/
                                            },
                                            child: Padding(
                                              padding:
                                              EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 4.h),
                                              child: Text(
                                                record.oPatient
                                                    ?.sPatientName ??
                                                    '',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 12.sp),
                                                textAlign:
                                                TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Center(
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 8.w,
                                                vertical: 4.h),
                                            child: GridView(
                                              physics:
                                              const NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                // mainAxisExtent: 170,
                                              ),
                                              children: [
                                                for (var data in record
                                                    .oTestData![0].oSampleData!)
                                                  SvgPicture.asset(
                                                    imageSetSampleType(
                                                        data),
                                                    height: 21,
                                                    width: 21,
                                                  ),
                                              ],
                                            ),
          
                                            /*record.oSampleData != null && record.oSampleData!.isNotEmpty
                                                ? (record.oSampleData!.first.sSampleType == 'Serum'
                                                ? SvgPicture.asset(
                                              'assets/images/icons_drop_blood.svg',
                                              height: 24,
                                              width: 24,
                                            )
                                                : SvgPicture.asset(
                                              'assets/images/icons_measuring_cup.svg',
                                              height: 24,
                                              width: 24,
                                            )
                                            )
                                                : Text(
                                              'No Sample Type',
                                              style: TextStyle(color: Colors.black, fontSize: 13.sp),
                                            ),*/
                                          ),
                                        ),
                                        Center(
                                          child: GestureDetector(
                                            onTap: () {
                                              openLogin(context, record);
                                              /* var result = Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record,
                                                  ),
                                                ),
                                              );
          
          
                                              if(result=='true'){
                                                sampleDataFuture = null;
                                                sampleDataFuture = fetchSampleCollectionData();
                                              }*/
                                            },
                                            child: Padding(
                                                padding:
                                                EdgeInsets.symmetric(
                                                    horizontal: 8.w,
                                                    vertical: 4.h),
                                                child: Align(
                                                  alignment:
                                                  Alignment.center,
                                                  child: SvgPicture.asset(
                                                      imageSet(record
                                                          .oTestData!),
                                                      width: 24,
                                                      height: 24),
                                                )),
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
                          }
                        },
                      ),
                    )
                        : Center(
                      child: Text('No record found'),
                    ),
                  ),
          
                   */
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0.w),
                    child: showDataFlag
                        ? Column(
                      children: [
                        // You need to ensure the parent widget is constrained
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
                          child: Container(
                            // height: MediaQuery.of(context).size.height, // Set the height to screen height
                            child: FutureBuilder<Response?>(
                              future: sampleDataFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return Center(child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(child: Text('Error: ${snapshot.error}'));
                                } else if (!snapshot.hasData || snapshot.data!.data == null) {
                                  return Center(child: Text('No data available.'));
                                }  else {
                                  WorkorderList sampleCollectionData =
                                  WorkorderList.fromJson(
                                      snapshot.data!.data);
                                  return Container(
                                    //physics: NeverScrollableScrollPhysics(),
                                    child: sampleCollectionData != null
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
                                        0: FixedColumnWidth(150.0
                                            .w), // Set width for the Name column
                                        1: FixedColumnWidth(80.0
                                            .w), // Set width for the Test Name column
                                        2: FixedColumnWidth(110.0
                                            .w), // Set width for the Status column
                                        /*3: FixedColumnWidth(75.0
                                            .w),*/ // Set width for the Sample Collected column
                                      },
                                      children: [
                                        // Header Row
                                        TableRow(
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,),
                                          children: [
                                            Center(
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 15.w,vertical: 10.h),
                                                child: Text(
                                                  'Patient',
                                                  style: TextStyle(
                                                      color: Colors.blue.shade900,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      fontSize: 10.sp),
                                                ),
                                              ),
                                            ),
                                           /* Center(
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 15.w,vertical: 10.h),
                                                child: Text(
                                                  'Name',
                                                  style: TextStyle(
                                                      color: Colors.blue.shade900,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      fontSize: 10.sp),
                                                ),
                                              ),
                                            ),*/
                                            Center(
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 15.w,vertical: 10.h),
                                                child: Text(
                                                  'Sample Type',
                                                  style: TextStyle(
                                                      color: Colors.blue.shade900,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      fontSize: 10.sp),
                                                ),
                                              ),
                                            ),
                                            Center(
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 15.w,vertical: 10.h),
                                                child: Text(
                                                  ' Status',
                                                  style: TextStyle(
                                                      color: Colors.blue.shade900,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      fontSize: 10.sp),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Data Rows
                                        ...sampleCollectionData.data!
                                            .map<TableRow>((record) {
                                          return TableRow(
                                            decoration: BoxDecoration(
                                              color: sampleCollectionData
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
                                                  onTap: () {
                                                    openLogin(context, record);
                                                    /* final result = Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => PatientDetailScreen(
                                                      data: record,
                                                    ),
                                                  ),
                                                );
          
                                                if(result=='true'){
                                                  sampleDataFuture = null;
                                                  sampleDataFuture = fetchSampleCollectionData();
                                                }*/
                                                  },
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 15.w,vertical: 10.h),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          record.oPatient?.sPatientName??
                                                              'N/A',
                                                          style: TextStyle(
                                                              color:
                                                              Colors.black,
                                                              fontSize: 10.sp),
                                                          textAlign:
                                                          TextAlign.center,
                                                        ),
                                                        Text('(${record.oPatient?.sPatientNo})'
                                                            /*record.sPatientNo */??
                                                            'N/A',
                                                          style: TextStyle(
                                                              color:
                                                              Colors.black,
                                                              fontSize: 8.sp),
                                                          textAlign:
                                                          TextAlign.center,
                                                        )
                                                      ],),
                                                  ),
                                                ),
                                              ),
                                             /* Center(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    openLogin(context, record);
                                                    *//* final result = Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => PatientDetailScreen(
                                                      data: record,
                                                    ),
                                                  ),
                                                );
          
                                                if(result=='true'){
                                                  sampleDataFuture = null;
                                                  sampleDataFuture = fetchSampleCollectionData();
                                                }*//*
                                                  },
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 15.w,vertical: 10.h),
                                                    child: Text(
                                                      record.oPatient
                                                          ?.sPatientName ??
                                                          '',
                                                      style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 10.sp),
                                                      textAlign:
                                                      TextAlign.center,
                                                    ),
                                                  ),
                                                ),
                                              ),*/
                                              Center(
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 15.w,vertical: 10.h),
                                                  child: GridView(
                                                    physics:
                                                    const NeverScrollableScrollPhysics(),
                                                    shrinkWrap: true,
                                                    gridDelegate:
                                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: 2,
                                                      crossAxisSpacing: 10,
                                                      // mainAxisExtent: 170,
                                                    ),
                                                    children: [
          
                                                      if(record.oTestData!.isNotEmpty)
                                                        for (int i = 0; i <
                                                            record.oTestData!
                                                                .length; i++)
                                                          for (var _element in (record.oTestData?[i].oSampleData ?? []))
                                                            SvgPicture.asset(
                                                              imageSetSampleType(
                                                                  _element),
                                                              height: 21,
                                                              width: 21,
                                                            ),
          
                                                        for (var profile in record.oProfileData ?? [])
                                                        for (var test in profile.aTests ?? [])
                                                          if (test.oSampleData != null)
                                                            SvgPicture.asset(
                                                              imageSetSampleType(test.oSampleData!),
                                                              height: 21,
                                                              width: 21,
                                                            ),
          
          
                                          /* for (var data in record
                                                          .oTestData![0].oSampleData!)
                                                        SvgPicture.asset(
                                                          imageSetSampleType(
                                                              data),
                                                          height: 21,
                                                          width: 21,
                                                        ),*/
                                                    ],
                                                  ),
          
                                                  /*record.oSampleData != null && record.oSampleData!.isNotEmpty
                                                  ? (record.oSampleData!.first.sSampleType == 'Serum'
                                                  ? SvgPicture.asset(
                                                'assets/images/icons_drop_blood.svg',
                                                height: 24,
                                                width: 24,
                                              )
                                                  : SvgPicture.asset(
                                                'assets/images/icons_measuring_cup.svg',
                                                height: 24,
                                                width: 24,
                                              )
                                              )
                                                  : Text(
                                                'No Sample Type',
                                                style: TextStyle(color: Colors.black, fontSize: 13.sp),
                                              ),*/
                                                ),
                                              ),
                                              Center(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    openLogin(context, record);
                                                    /* var result = Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => PatientDetailScreen(
                                                      data: record,
                                                    ),
                                                  ),
                                                );
          
          
                                                if(result=='true'){
                                                  sampleDataFuture = null;
                                                  sampleDataFuture = fetchSampleCollectionData();
                                                }*/
                                                  },
                                                  child: Padding(
                                                      padding: EdgeInsets.symmetric(
                                                          horizontal: 15.w,vertical: 10.h),
                                                      child: Align(
                                                        alignment:
                                                        Alignment.center,
                                                        child: SvgPicture.asset(
                                                            imageSet(record
                                                                .oTestData!),
                                                            width: 24,
                                                            height: 24),
                                                      )),
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                                      ],
                                    )
                                        : Center(child: Padding(
                                      padding: const EdgeInsets.only(top: 250.0),
                                      child: Text('No record found'),
                                    )),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    )
                        : Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 250.0),
                        child: Text('No record found'),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String imageSet(List<OTestData> otTestValue) {
    String imageName = 'assets/images/icons_check.svg';
    for (var value in otTestValue) {
      if (value.iStatusID == '1') {
        imageName = 'assets/images/icons_play.svg';
        break;
      }
    }
    return imageName;
  }

  String imageSetSampleType(OSampleData sampleData) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sampleData.sSampleType == 'Whole Blood' ||
        sampleData.sSampleType == 'Blood') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sampleData.sSampleType == 'Urine' ||
        sampleData.sSampleType == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sampleData.sSampleType == 'serum' ||
        sampleData.sSampleType == 'Serum') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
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
      sampleDataFuture = fetchSampleCollectionData();
      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
      });
    }
  }

  void openLogin(BuildContext context, Data_Sample dataAll) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
        builder: (context) => WorkOrderDetailScreen(
          data: dataAll,
        )));
  }
}
