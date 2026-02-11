import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import '../../model/search_patient/search_patient.dart';
import '../notification/notification_screen.dart';
import 'OfflineWorkOrderData.dart';

class ViewOfflineWorkorderDetails extends StatelessWidget {
  final String patientNumber;
  final Details details;
  final String request;
  final List<dynamic> test;
  ViewOfflineWorkorderDetails({required this.patientNumber,required this.details, required this.request,required this.test});
  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' || sSampleType == 'Blood') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' || sSampleType == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' || sSampleType == 'Serum') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }

  void _showProfileTestDetails(BuildContext context, dynamic profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        final List<dynamic> tests = profile['profile_tests'] ?? [];

        return SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.only(top: 16.h, bottom: 32.h, left: 16.w, right: 16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tests in Profile',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Table(
                  columnWidths: {
                    0: FixedColumnWidth(120.0.w),
                    1: FixedColumnWidth(180.0.w),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.lightBlue[50]),
                      children: [
                        Container(
                          height: 40.h,
                          alignment: Alignment.center,
                          child: Text(
                            "Test Name",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Container(
                          height: 40.h,
                          alignment: Alignment.center,
                          child: Text(
                            "Price",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    ...tests.map((test) {
                      final testName = test['sTestName'] ?? 'N/A';
                      final testPrice = test['price']?.toString() ?? '0.0';

                      return TableRow(
                        children: [
                          Container(
                            height: 40.h,
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Text(testName, style: TextStyle(fontSize: 10.sp)),
                          ),
                          Container(
                            height: 40.h,
                            alignment: Alignment.center,
                            child: Text(testPrice, style: TextStyle(fontSize: 10.sp)),
                          ),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print('Test data passed to screen: $test');
    Map<String, dynamic> requestData;
    try {
      requestData = jsonDecode(request);
      print(requestData);
    } catch (e) {
      requestData = {};
      print('Error decoding request: $e');
    }
    List<dynamic> aserivicesData = requestData['aServices'] ?? [];
    Map<String, dynamic>? profileData;

    if (test.isNotEmpty && test[0]['testSelected']?['isprofile'] == true) {
      profileData = test[0]['testSelected']['profile_data'];
    }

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
                    Icons.blind,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Workorder Details',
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
                  IconButton(
                    icon: Icon(
                      Icons.home,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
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
          padding: EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display basic patient details
                Text(
                  'Patient ID: ${patientNumber}',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Name: ${details.patient.sPatientName}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Mobile: ${details.patient.sMobile}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Email: ${details.patient.sEmail}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Date: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(details.date))}',  // Format the date
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Sample Collection: ${details.Sample_Collection}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Phlebotomists: ${details.phlebotomist}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Referral Name: Dr.${details.sReferralName}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 20.h),
              if (aserivicesData.isNotEmpty) ...[
                Text(
                  'Test Data:',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Container(
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      verticalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      left: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      right: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      bottom: BorderSide(color: Color(0xffececec), width: 1.5.w),
                    ),
                    columnWidths: {
                      0: FixedColumnWidth(125.0.w),
                      1: FixedColumnWidth(100.0.w),
                      2: FixedColumnWidth(100.0.w),
        
                    },
        
                    children: [
        
                      // Header row
                      TableRow(
                        decoration: BoxDecoration(color: Colors.blue[50]),
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 60.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Test Name',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 60.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Test Type',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 60.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Test Amount',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                        ],
                      ),
                      // Data rows
                      for (var service in aserivicesData)
                        TableRow(
        
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(service['sServiceName'] ?? 'N/A',style: TextStyle(fontSize: 11.sp),),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(service['sServiceType'] ?? 'N/A',style: TextStyle(fontSize: 11.sp),),
                            ),
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(service['iRate'].toString() ?? 'N/A',style: TextStyle(fontSize: 11.sp),),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        
                SizedBox(height: 20.h),
              ],
          if (profileData != null) ...[
                Text(
                  'Profile Data:',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Container(
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      verticalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      left: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      right: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      bottom: BorderSide(color: Color(0xffececec), width: 1.5.w),
                    ),
                    columnWidths: {
                      0: FixedColumnWidth(80.0.w),
                      1: FixedColumnWidth(160.0.w),
                      2: FixedColumnWidth(80.0.w),
        
                    },
        
                    children: [
        
                      // Header row
                      TableRow(
                        decoration: BoxDecoration(color: Colors.blue[50]),
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 40.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Profile ID',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 40.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Profile Name',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            height: 40.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'View Test',
                              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue, fontSize: 11.sp),
                            ),
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(profileData?['profile_id']?.toString() ?? '', style: TextStyle(fontSize: 11.sp)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(profileData?['profile_name'] ?? 'N/A', style: TextStyle(fontSize: 11.sp)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: IconButton(
                              onPressed: () {
                                _showProfileTestDetails(context, profileData);
                              },
                              icon: SvgPicture.asset(
                                'assets/images/icons_play.svg',
                                height: 24,
                                width: 24,
                              ),
                            ),                        ),
                        ],
                      ),
        
                    ],
                  ),
                ),
          ],
                // Additional Payment Information
                Text(
                  'Payment Details:',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Payment Modes: ${details.paymentModes}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Amount: ${details.amount}',
                  style: TextStyle(fontSize: 12.sp),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Total Amount: ${details.totalAmount}',
                  style: TextStyle(fontSize: 12.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
