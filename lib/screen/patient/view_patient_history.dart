/*
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';

class ViewPatientHistoryScreen extends StatefulWidget {
  @override
  _ViewPatientHistoryScreenState createState() =>
      _ViewPatientHistoryScreenState();
}

class _ViewPatientHistoryScreenState extends State<ViewPatientHistoryScreen> {
  List<bool> _isExpanded = [false, false];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                margin: EdgeInsets.only(right: 10.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child: Icon(
                  Icons.arrow_left,
                  color: Colors.blue,
                  size: 28.sp,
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
                    Icons.search,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Patient History',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Row(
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
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 15.h),
              Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'WorkOrder ID-',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '12345678',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11.sp,
                          ),
                        ),
                       */
/* Spacer(),*//*


                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(children: [ Text(
                      'Test Completed Date-',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11.sp,
                      ),
                    ),
                      SizedBox(width: 4.w),
                      Text(
                        '12/12/2024',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 11.sp,
                        ),
                      ),],),
                    SizedBox(height: 10.h),
                    buildBulletPoint(0, 'Test Name', 'Test Status'),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Text(
                          '•',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Next Test',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.black,
                          size: 16.sp,
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBulletPoint(int index, String testName, String testStatus) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              '•',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.black,
              ),
            ),
            SizedBox(width: 4.w),
            Text(
              testName,
              style: TextStyle(
                color: Colors.black,
                fontSize: 11.sp,
              ),
            ),
            SizedBox(width: 4.w),
            Text(
              testStatus,
              style: TextStyle(
                color: Colors.black,
                fontSize: 11.sp,
              ),
            ),
            Spacer(),
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded[index] = !_isExpanded[index];
                });
              },
              child: SvgPicture.asset(
                'assets/images/icons_play.svg',
                color: Colors.black,
                height: 16.h,
                width: 16.w,
              ),
            ),
          ],
        ),
        SizedBox(height: 5.h),

        if (_isExpanded[index])
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(8.0),
            margin: EdgeInsets.only(top: 5.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: Colors.blue, width: 1.w),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: buildDetailRow('Sample Number:', 'SN123456')),
                    SizedBox(width: 10.w),
                    Expanded(child: buildDetailRow('Sample Type:', 'Blood')),
                  ],
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Expanded(
                        child: buildDetailRow(
                            'Collected At:', '12/12/2024 10:30 AM')),
                    SizedBox(width: 10.w),
                    Expanded(
                        child: buildDetailRow('Collected By:', 'Dr. John Doe')),
                  ],
                ),
                SizedBox(height: 10.h),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'External Sample No:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.sp,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 20.h),
                          Text(
                            'EXT-7890',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),

                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Attachments:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.attachment,
                      color: Colors.blue,
                      size: 21.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Report.pdf',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                // Notes Section
                Text(
                  'Notes:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.sp,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'This is a sample note describing the test and additional details.',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11.sp,
            color: Colors.black,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
*/
