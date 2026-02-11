/*import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/controller/profile_details_controller.dart';
import 'package:medixcel_test_pro360/model/ProfileDetails/ProfileDetails.dart';


class ProfileScreen extends StatefulWidget {

  ProfileScreen();

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileDetails profileDetails = ProfileDetails();

  @override
  void initState() {
    super.initState();
    _fetchProfileDetails();
  }

  Future<void> _fetchProfileDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    ProfileDetailsController profileDetailsController = ProfileDetailsController();
    try {
      final response = await profileDetailsController.getProfileDetails(token);
      if (response != null && response.statusCode == 200) {
        setState(() {
          profileDetails = ProfileDetails.fromJson(response.data);
        });
      } else {
        // Handle unsuccessful HTTP response
      }
    } catch (e) {
      // Handle error
    }
  }

/*
   final List<ProfileDataTableEntry> entries = [
     ProfileDataTableEntry('Phlebotomist', Icons.camera_alt_outlined, ),
     ProfileDataTableEntry('LabSo', Icons.camera_alt_outlined, ),
     ProfileDataTableEntry('Nov 23, 2024', Icons.calendar_month_outlined, ),
     ProfileDataTableEntry('+919798456734', Icons.phone_iphone_rounded, ),
     ProfileDataTableEntry('Rahul@labsoco', Icons.email_outlined, ),
     ProfileDataTableEntry('South Street apartment, Pune - P411040', Icons.map_outlined, ),
  ];


 */

  final List<ProfileDataTableEntry> entries = [
    ProfileDataTableEntry('Phlebotomist', Icons.camera_alt_outlined, ),
    ProfileDataTableEntry('LabSo', Icons.camera_alt_outlined, ),
    ProfileDataTableEntry('Nov 23, 2024', Icons.calendar_month_outlined, ),
    ProfileDataTableEntry('+919798456734', Icons.phone_iphone_rounded, ),
    ProfileDataTableEntry('Rahul@labsoco', Icons.email_outlined, ),
    ProfileDataTableEntry('South Street apartment, Pune - P411040', Icons.map_outlined, ),
  ];
   // Initial Selected Value
   String dropdownvalue = 'Male';

   // List of items in our dropdown menu
   var items = [
     'Male',
     'Female',
     'Transgender',
   ];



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
    /*  appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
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
                    Icons.person,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'My Profile',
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

                  Padding(
                    padding: EdgeInsets.only(right: 5),
                    child: Stack(
                      children: <Widget>[
                        new Icon(
                          Icons.notifications_outlined, color: Colors.blue,
                          size: 28.sp, ),
                        new Positioned(
                          right: 0,
                          child: new Container(
                            padding: EdgeInsets.all(1),
                            decoration: new BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            constraints: BoxConstraints(
                              minWidth: 12,
                              minHeight: 12,
                            ),
                            child: new Text(
                              '9',
                              style: new TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  *//* IconButton(
                    icon: Icon(
                      Icons.notifications,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {},
                  ),*//*
                  IconButton(
                    icon: Icon(
                      Icons.home,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            Spacer(),
          ],
        ),
        automaticallyImplyLeading: false,
      ),*/
      body: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(children: [Row(
              children: [
                Expanded(flex: 2,
                  child: SizedBox(height: 200,
                      child: Image.network('https://picsum.photos/250?image=9')),),
                Expanded(flex: 3,
                    child:
                    Table(
                      border: TableBorder(
                        horizontalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        verticalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        left: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        right: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        bottom: BorderSide(color: Color(0xffececec), width: 1.5.w),
                      ),
                      columnWidths: {
                        0: FixedColumnWidth(40.0.w), // Set width for the Name column
                        1: FixedColumnWidth(100.0.w), // Set width for the Name column
                        // Set width for the Name column

                        // You can set widths for other columns if needed
                      },
                      children: [
                        // Header Row
                        TableRow(
                          decoration: BoxDecoration(color: Colors.lightBlue[50]),
                          children: [
                            Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 15.w),
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child: Icon(Icons.camera, color: Colors.blue,),
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child: Text(
                                 //'Rahul Bajaj',
                                  profileDetails.sUserName ?? 'N/A',
                                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),

                        TableRow(
                          decoration: BoxDecoration(color: Colors.white),
                          children: [
                            Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 15.w),
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child: Icon(Icons.medical_information_outlined, color: Colors.blue,),
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child: Text(
                                  'P-123',
                                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TableRow(
                          decoration: BoxDecoration(color: Colors.white),
                          children: [
                            Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 15.w),
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child: Icon(Icons.camera_alt_outlined, color: Colors.blue,),
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h, // Increase height
                                alignment: Alignment.center,
                                child:
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 15.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.0),
                                    border: Border.all(
                                        color: Colors.blue, style: BorderStyle.solid, width: 0.50),
                                  ),
                                  child: DropdownButton(
                                    //isExpanded: true,
                                    isDense: true,
                                    // Initial Value
                                    value: dropdownvalue,

                                    // Down Arrow Icon
                                    icon: const Icon(Icons.keyboard_arrow_down),

                                    // Array list of items
                                    items: items.map((String items) {
                                      return DropdownMenuItem(
                                        value: items,
                                        child: Text(items,
                                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        ),
                                      );
                                    }).toList(),
                                    // After selecting the desired option,it will
                                    // change button value to selected value
                                    onChanged: (String? newValue) {
                                      setState(() {
                                        dropdownvalue = newValue!;
                                      });
                                    },
                                  ),
                                ),
                                /*Text(
                                  'Sample Type',
                                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                  textAlign: TextAlign.center,
                                )*/
                              ),
                            ),
                          ],
                        ),
                      ],
                    ))
              ],
            ),
              SizedBox(
               // height: 360.h, // Adjust height as needed for header and data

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
                   /* 0: FixedColumnWidth(150.0.w), // Set width for the Name column
                    1: FixedColumnWidth(150.0.w), */// Set width for the Name column
                    // Set width for the Name column

                    // You can set widths for other columns if needed
                  },
                  children: [
                    // Header Row

                    // Data Rows
                    ...entries.map<TableRow>((entry) {
                      return TableRow(children: [
                        Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 15.w),
                            height: 50.h, // Increase height
                            alignment: Alignment.center,
                            child: Icon(entry.iconData, color: Colors.blue,),
                          ),
                        ),
                       /* Center(
                          child: Container(
                            height: 50.h, // Adjust cell height as needed
                            alignment: Alignment.center,
                            child: Icon(entry.iconData, color: Colors.blue, size: 17.sp),
                          ),
                        ),
*/
                        Center(
                        child: Container(
                          padding: EdgeInsets.only(left: 10),
                        height: 50.h, // Increase height
                        alignment: Alignment.centerLeft,
                        child: Text(
                        entry.titletext,
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                        textAlign: TextAlign.left,
                        ),
                        ),),



                      ]);
                    }).toList(),
                  ],
                ),

              ),
              SizedBox(height: 25,),
              SizedBox(
                width: 125.w,
                height: 40.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: (){},
                  child: Text(
                    'Update',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],)

          ),
        ),
      ),
    );
  }
}
class ProfileDataTableEntry {
  final String titletext;
  final IconData iconData;

  ProfileDataTableEntry(this.titletext, this.iconData,);
}

 */
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/Profile/ProfileDB.dart';
import 'package:medixcel_test_pro360/controller/profile_details_controller.dart';
import 'package:medixcel_test_pro360/model/profile_details/ProfileDetails.dart';

import '../../common/utils.dart';
import '../notification/notification_screen.dart';
import 'ChangePassword.dart';




class ProfileScreen extends StatefulWidget {

  final bool isBottombarClick;
  ProfileScreen({required this.isBottombarClick});


  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileDetails profileDetails = ProfileDetails();

  @override
  void initState() {
    super.initState();
    _fetchProfileDetails();
  }

  Future<void> _fetchProfileDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      ProfileDetailsController profileDetailsController = ProfileDetailsController();
      try {
        final response = await profileDetailsController.getProfileDetails(
            token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            profileDetails = ProfileDetails.fromJson(response.data);
          });
        } else {
          // Handle unsuccessful HTTP response
        }
      } catch (e) {
        // Handle error
      }
    }
    else {

      try {
        List<Map<String, dynamic>> results =
        await ProfileTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('response')) {
            var response = jsonDecode(result['response']);

            setState(() {
              profileDetails = ProfileDetails.fromJson(response);
            });


          }
        }

      } catch (e) {
        print('Catch error $e');
      }
    }
  }

/*
   final List<ProfileDataTableEntry> entries = [
     ProfileDataTableEntry('Phlebotomist', Icons.camera_alt_outlined, ),
     ProfileDataTableEntry('LabSo', Icons.camera_alt_outlined, ),
     ProfileDataTableEntry('Nov 23, 2024', Icons.calendar_month_outlined, ),
     ProfileDataTableEntry('+919798456734', Icons.phone_iphone_rounded, ),
     ProfileDataTableEntry('Rahul@labsoco', Icons.email_outlined, ),
     ProfileDataTableEntry('South Street apartment, Pune - P411040', Icons.map_outlined, ),
  ];


 */


  // Initial Selected Value
  String dropdownvalue = 'Select Gender';

  // List of items in our dropdown menu
  var items = [
    'Select Gender',
    'Male',
    'Female',
    'Transgender',
  ];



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
      appBar: widget.isBottombarClick ?
      AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: (){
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
                    Icons.person,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'My Profile',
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
                    onTap: (){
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
      )
          :null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            color: Colors.white,
            child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(children: [Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2,
        
                      child: Card(
                        elevation: 2,
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        shadowColor: Color(0xFFD3D3D3),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: SizedBox(
                          height: 150.h,
                          // child: Image.('https://picsum.photos/250?image=9')
                          child:  Image.asset(
        
                            "assets/images/AvtarProfile.png",
                            height: 50.h,
                            width: 50.w,
        
                          ),
        
                        ),
                      ),),
        
                    Expanded(flex: 3,
                        child:
                        Container(
                          child: Card(
                            elevation: 2,
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            shadowColor: Color(0xFFD3D3D3),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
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
                                0: FixedColumnWidth(40.0.w), // Set width for the Name column
                                1: FixedColumnWidth(100.0.w), // Set width for the Name column
                                // Set width for the Name column
        
                                // You can set widths for other columns if needed
                              },
                              children: [
                                // Header Row
                                TableRow(
                                  decoration: BoxDecoration(color: Colors.lightBlue[50]),
                                  children: [
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Icon(Icons.camera, color: Colors.blue,),
                                      ),
                                    ),
                                    Center(
                                      child: Container(
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Text(
                                          //'Rahul Bajaj',
                                          profileDetails.sUserName ?? 'N/A',
                                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
        
                                TableRow(
                                  decoration: BoxDecoration(color: Colors.white),
                                  children: [
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Icon(Icons.medical_information_outlined, color: Colors.blue,),
                                      ),
                                    ),
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.only(left: 3, right: 3),
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Text(
                                          //'P-123',
                                          profileDetails.sUserType ?? 'N/A',
                                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                TableRow(
                                  decoration: BoxDecoration(color: Colors.white),
                                  children: [
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Icon(Icons.email_outlined, color: Colors.blue,),
                                      ),
                                    ),
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.only(left: 3, right: 3),
                                        height: 50.h, // Increase height
                                        alignment: Alignment.center,
                                        child: Text(
                                          //'P-123',
                                          profileDetails.sLoginUserName ?? 'N/A',
                                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
        
                              ],
                            ),
                          ),
                        ))
                  ],
                ),
                 /* Card(
                    elevation: 2,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    shadowColor: Color(0xFFD3D3D3),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    // height: 360.h, // Adjust height as needed for header and data
        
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
                        *//* 0: FixedColumnWidth(150.0.w), // Set width for the Name column
                      1: FixedColumnWidth(150.0.w), *//*// Set width for the Name column
                        // Set width for the Name column
        
                        // You can set widths for other columns if needed
                      },
                      children: [
                        // Header Row
        
                        // Data Rows
        
                        TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon(Icons.camera_alt_outlined, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                profileDetails.sUserType ?? 'N/A',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),
                        *//*TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon(Icons.camera_alt_outlined, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'N/A',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),
                        TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon(Icons.calendar_month_outlined, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'N/A',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),
        
                         *//*
                        *//*TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon( Icons.phone_iphone_rounded, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'N/A',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),*//*
                        TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon(Icons.email_outlined, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                //'N/A',
                                profileDetails.sLoginUserName ?? 'N/A',
        
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),
                        *//*TableRow(children: [
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              height: 50.h, // Increase height
                              alignment: Alignment.center,
                              child: Icon( Icons.map_outlined, color: Colors.blue,),
                            ),
                          ),
        
                          Center(
                            child: Container(
                              padding: EdgeInsets.only(left: 10),
                              height: 50.h, // Increase height
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'N/A',
                                style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 11.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),),
        
        
        
                        ]),
                        *//*
                      ],
                    ),
        
                  ),*/
                  SizedBox(height: 25,),
                  /*
                  SizedBox(
                    width: 125.w,
                    height: 40.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: (){},
                      child: Text(
                        'Update',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
        
                  */
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ChangePasswordScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue, // Set the button color to blue
                      ),
                      child: Text('Change Password',style: TextStyle(color: Colors.white,fontSize: 12.sp,fontWeight: FontWeight.bold),),
                    ),
                  ),
                ],)
        
            ),
          ),
        ),
      ),
    );
  }
}
class ProfileDataTableEntry {
  final String titletext;
  final IconData iconData;

  ProfileDataTableEntry(this.titletext, this.iconData,);
}