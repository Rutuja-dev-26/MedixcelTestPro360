import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/sample_collection_controller.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';
import 'Database/Phlebotomist/TestSamplelistDB.dart';
import 'PatientDetailScreen.dart';
import 'common/constant.dart';
import 'controller/login_user_controller.dart';
import 'controller/sample-collection_controller_old.dart';
import 'model/LoginScreen/login_user.dart';
import 'screen/offline_phlebotomist_request_data.dart';
import 'model/sample_collection/sample_collection_data.dart';

class PhlebotomistHomeScreen extends StatefulWidget {
  final bool isHomeScreen;

  PhlebotomistHomeScreen({required this.isHomeScreen});

  @override
  _PhlebotomistHomeScreenState createState() => _PhlebotomistHomeScreenState();
}

class _PhlebotomistHomeScreenState extends State<PhlebotomistHomeScreen> {
  final ApiService apiService = ApiService();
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
    _userLogin();
  }

  bool _isLoading = true;

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _userLogin();
  }

  Future<void> _userLogin() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      // String username = (box.read('token') ?? '');

      String username = (box.read('username') ?? '');
      String password = (box.read('password') ?? '');

      Map<String, dynamic> data = {
        "sUserName": username,
        "sPassword": password,
        "sClientKey": "QOZYCbpzFf"
      };

      LoginUserController loginUserController = LoginUserController();
      try {
        final response = await loginUserController.getLoginResponse(data);
        if (response != null && response.statusCode == 200) {
          LoginUser loginUser = LoginUser.fromJson(response.data);

          if (loginUser.sMessage == 'Success') {
            final box = GetStorage();
            //box.write('isRememberMe', _rememberMe);
            box.write('username', username);
            box.write('password', password);
            box.write('token', loginUser.sToken);
            sampleDataFuture = fetchSampleCollectionData();
          }
          /* Utils.showToastMessage('Login Successful: ${loginUser.sMessage}');
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => MainHomeScreen(currentIndex: 0)),
            );
          }*/
          else {
            // Utils.showToastMessage('Login Failed: ${loginUser.sMessage}');
          }
        } else {
          /*String errorMessage =
                response?.data['message'] ?? 'Invalid username or password';
            Utils.showToastMessage(errorMessage);*/
        }
      } catch (e) {
        //  Utils.showToastMessage('Invalid username or password');
      } finally {
        setState(() {
          // progressbar = false;
        });
      }
    } else {
      showOfflinePopup(context);
      sampleDataFuture = fetchSampleCollectionData();
    }
  }

  /* Future<Response?>? fetchSampleCollectionData() async {
    showDataFlag = true;
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    try{
      if (authToken != null) {
        return await apiService.getDetails(fromDate, fromDate, authToken);
      }
    }
    catch(e){
      showDataFlag = true;
    }

    return null;
  }*/
/*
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

      sampleCollectionController searchPatientController = sampleCollectionController();
      try {
        final response = await searchPatientController.getsampleCollectionData(data, token);
        if (response != null && response.statusCode == 200) {
          SampleCollectionData sampleCollectionData = SampleCollectionData.fromJson(response.data!);




          if(sampleCollectionData.data!=null&&sampleCollectionData.data!.length>0){
            //insert

            await TestSamplelistTable.initializeDatabase();


            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': formattedFromDate,
              'to_date':formattedFromDate,
              'response': sampleCollectionData.data,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),

            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists = await TestSamplelistTable.checkExistence(
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]
            );

            if (recordExists) {
              // If record exists, update the isactive field to 0
              Map<String, dynamic> updatedData = {
                'isactive': '0', // Set isactive to 0 for existing records
              };

              int result = await TestSamplelistTable.update(
                  updatedData,
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]
              );
              print("Updated record, rows affected: $result");
            } else {
              // If record doesn't exist, insert the new record
              int result = await TestSamplelistTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }

            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData = await TestSamplelistTable.selectAll();
            print("All records: $allData");





            setState(() {
              showDataFlag = true;
            });
          }
          else {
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

        /*setState(() {
          isLoading = false;
          // Start loading
        });*/
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          /*isLoading = false;
          loadmoreFlag = false;*/

        });
      }
      // }
    }
    else {
      //check current date data available or not



      setState(() {
        showDataFlag = false;
      });
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }


 */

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

      sampleCollectionController searchPatientController =
          sampleCollectionController();

      try {
        final response =
            await searchPatientController.getsampleCollectionData(data, token);

        if (response != null && response.statusCode == 200) {
          // Check if the data exists
          SampleCollectionData sampleCollectionData =
              SampleCollectionData.fromJson(response.data!);

          if (sampleCollectionData.data != null &&
              sampleCollectionData.data!.isNotEmpty) {
            // Initialize database
            await TestSamplelistTable.initializeDatabase();

            String response = jsonEncode(sampleCollectionData);

            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': formattedFromDate,
              'to_date': formattedFromDate,
              'response': response,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists = await TestSamplelistTable.checkExistence(
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            print('recordExists $recordExists');

            if (recordExists) {
              // If record exists, update the isactive field to 0
              Map<String, dynamic> updatedData = {
                'isactive': '0', // Set isactive to 0 for existing records
              };

              int result = await TestSamplelistTable.update(
                  updatedData,
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              int resultInsert = await TestSamplelistTable.insert(data);

              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              // If record doesn't exist, insert the new record
              int result = await TestSamplelistTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }

            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData =
                await TestSamplelistTable.selectAll();

            // Print full data with all fields
            for (var record in allData) {
              print("Full record:");
              record.forEach((key, value) {
                print('$key: $value');
              });

              print('ttt\n'); // For better separation between records
            }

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
          /*String errorMessage =
              response?.data['message'] ?? 'Invalid response from server';
          Utils.showToastMessage(errorMessage);*/
        }
      } catch (e) {
        // Utils.showToastMessage('Error occurred: ${e.toString()}');
      } finally {
        setState(() {
          // You can manage loading flags or other UI updates here, if necessary
        });
      }
    } else {
      showOfflinePopup(context);
      // Format the date for the query
      String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';

      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists = await TestSamplelistTable.checkExistence(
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
            await TestSamplelistTable.getRecord(whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });

          String jsonString = record['response'];

          // Assume the response is a Map
          var decodedJson = jsonDecode(jsonString);

          Response response = Response(
            requestOptions: RequestOptions(path: 'https://example.com'),
            // Provide requestOptions (you can use a dummy URL if needed)
            data:
                decodedJson, // JSON data (this will be the body of the response)
          );

          SampleCollectionData sampleCollectionData =
              SampleCollectionData.fromJson(decodedJson);

          if (sampleCollectionData.data != null &&
              sampleCollectionData.data!.length > 0) {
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
          //Utils.showToastMessage('No Data Found');
        }
      } else {
        print("No data found with the specified criteria.");
        //Utils.showToastMessage('No Data Found');
      }

      // Update UI after data handling
      setState(() {
        showDataFlag = recordExists;
      });

      if (!recordExists) {
        Utils.showToastMessage(Constant.internetConMsg);
      }

      //Utils.showToastMessage('Data Uploaded to offline.');
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812), // Adjust this to your design size
      minTextAdapt: true,
      splitScreenMode: true,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.isHomeScreen
          ? AppBar(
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
                          'Dashboard',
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
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          color:Colors.blue,
          backgroundColor: Colors.white,
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            //color: Colors.white,
            child: Column(
              children: [
                /*ElevatedButton(
                  onPressed: () {
                    // Navigate to the ActiveRequestsPage when button is pressed
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OfflinePhlebotomistRequestTestData(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Offline Data',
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
                SizedBox(height: 10.w),*/
        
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
                          SampleCollectionData sampleCollectionData =
                          SampleCollectionData.fromJson(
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
                                          'Sample Collected',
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
                                                  .oSampleData!)
                                                SvgPicture.asset(
                                                  imageSetSampleType(
                                                      data),
                                                  height: 21,
                                                  width: 21,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8.w,
                                              vertical: 4.h),
                                          child: record
                                              .iSampleToBeCollectedAt ==
                                              '2'
                                              ? SvgPicture.asset(
                                            'assets/images/icons_home.svg',
                                            height: 24,
                                            width: 24,
                                          )
                                              : record.iSampleToBeCollectedAt ==
                                              '1'
                                              ? SvgPicture.asset(
                                            'assets/images/icons_microscope.svg',
                                            height: 24,
                                            width: 24,
                                          )
                                              : record.iSampleToBeCollectedAt ==
                                              '3'
                                              ? SvgPicture
                                              .asset(
                                            'assets/images/icons_centralized_network.svg',
                                            height: 24,
                                            width: 24,
                                          )
                                              : Container(),
                                        ),
                                      ),
                                      Center(
                                        child: GestureDetector(
                                          onTap: () {
                                            openLogin(context, record);
        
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
                  padding: EdgeInsets.only(bottom: 25),
                  child: showDataFlag
                      ? Column(
                          children: [
                            Container(
                              // height: MediaQuery.of(context).size.height,
                              child: FutureBuilder<Response?>(
                                future: sampleDataFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Center(
                                        child: CircularProgressIndicator());
                                  } else if (snapshot.hasError) {
                                    return Center(
                                        child: Text('Error: ${snapshot.error}'));
                                  } else if (!snapshot.hasData ||
                                      snapshot.data!.data == null) {
                                    return Center(
                                        child: Text('No data available.'));
                                  } else {
                                    SampleCollectionData sampleCollectionData =
                                        SampleCollectionData.fromJson(
                                            snapshot.data!.data);
                                    return Card(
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
                                                  0: FixedColumnWidth(150.0.w),
                                                  // Set width for the Name column
                                                  1: FixedColumnWidth(70.0.w),
                                                  // Set width for the Test Name column
                                                  2: FixedColumnWidth(70.0.w),
                                                  // Set width for the Status column
                                                  3: FixedColumnWidth(70.0.w),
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
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal: 4.w,
                                                                  vertical: 4.h),
                                                          child: Text(
                                                            'Patient',
                                                            style: TextStyle(
                                                                color: Colors.blue.shade900,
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
                                                                  horizontal: 4.w,
                                                                  vertical: 4.h),
                                                          child: Text(
                                                            // textAlign: TextAlign.center,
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
                                                                  horizontal: 4.w,
                                                                  vertical: 4.h),
                                                          child: Text(
                                                            'Sample Collected',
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
                                                                  horizontal: 4.w,
                                                                  vertical: 4.h),
                                                          child: Text(
                                                            ' Status',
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
                                                              openLogin(context,
                                                                  record);
                                                            },
                                                            child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          8.w,
                                                                      vertical:
                                                                          4.h),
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
                                                        Center(
                                                          child: Padding(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        8.w,
                                                                    vertical:
                                                                        4.h),
                                                            child: GridView(
                                                              physics:
                                                                  const NeverScrollableScrollPhysics(),
                                                              shrinkWrap: true,
                                                              gridDelegate:
                                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                                crossAxisCount: 2,
                                                                crossAxisSpacing:
                                                                    10,
                                                                // mainAxisExtent: 170,
                                                              ),
                                                              children: [
                                                                for (var data
                                                                    in record
                                                                        .oSampleData!)
                                                                  SvgPicture
                                                                      .asset(
                                                                    imageSetSampleType(
                                                                        data),
                                                                    height: 21,
                                                                    width: 21,
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: Padding(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        8.w,
                                                                    vertical:
                                                                        4.h),
                                                            child: record
                                                                        .iSampleToBeCollectedAt ==
                                                                    '2'
                                                                ? SvgPicture
                                                                    .asset(
                                                                    'assets/images/icons_home.svg',
                                                                    height: 24,
                                                                    width: 24,
                                                                  )
                                                                : record.iSampleToBeCollectedAt ==
                                                                        '1'
                                                                    ? SvgPicture
                                                                        .asset(
                                                                        'assets/images/icons_microscope.svg',
                                                                        height:
                                                                            24,
                                                                        width: 24,
                                                                      )
                                                                    : record.iSampleToBeCollectedAt ==
                                                                            '3'
                                                                        ? SvgPicture
                                                                            .asset(
                                                                            'assets/images/icons_centralized_network.svg',
                                                                            height:
                                                                                24,
                                                                            width:
                                                                                24,
                                                                          )
                                                                        : Container(),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: GestureDetector(
                                                            onTap: () {
                                                              openLogin(context,
                                                                  record);
                                                            },
                                                            child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal:
                                                                            8.w,
                                                                        vertical:
                                                                            4.h),
                                                                child: Align(
                                                                  alignment:
                                                                      Alignment
                                                                          .center,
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
                                                child: Padding(
                                                    padding:
                                                        EdgeInsets.only(top: 100),
                                                    child:
                                                        Text('No record found'))),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Padding(
                              padding: EdgeInsets.only(top: 150),
                              child: Text('No record found')),
                        ),
                )
              ],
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
        builder: (context) => PatientDetailScreen(
              data: dataAll,
            )));
    print('MyHomePage openLogin result: $result');
    if (result == 1) {
      sampleDataFuture = null;
      sampleDataFuture = fetchSampleCollectionData();
    }
  }
}
