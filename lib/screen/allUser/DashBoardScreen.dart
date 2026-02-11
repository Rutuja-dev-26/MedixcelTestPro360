import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pathologist_home_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';
import '../../Database/labManager/LabManagerDashboardCount.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../model/labTechnician/lab_technitian_class.dart';


class Dashboardscreen extends StatefulWidget {
  @override
  _DashboardscreenState createState() => _DashboardscreenState();
}

class _DashboardscreenState extends State<Dashboardscreen> {
  final LabTechnicianHomeController _controller = LabTechnicianHomeController();
  LabTechnicianDetails? _labTechnicianDetails;
  bool _isLoading = false;
  String _errorMessage = '';
  @override
  void initState() {
    super.initState();
    _fetchLabTechnicianDetails();
  }
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchLabTechnicianDetails();
  }
  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
  }

  Future<void> _fetchLabTechnicianDetails() async {

    String currentDate = _getCurrentDate();

    if (await Utils.isConnected()) {
      setState(() {
        _isLoading = true;
      });
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');

      try {
        var jsonData = {
          'fromdate': currentDate,
          'todate': currentDate,
        };

        print(
            'Request Data: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
        print('Token: $token');

        Response? response =
        await _controller.getlabTechnicianDetails(jsonData, token);
        if (response != null) {
          print('Response Status Code: ${response.statusCode}');
          print('Response Data: ${response.data}');

          if (response.statusCode == 200) {
            _labTechnicianDetails =
                LabTechnicianDetails.fromJson(response.data);
            await LabManagerDashboardCountlistTable.initializeDatabase();
            String responseCount = jsonEncode(_labTechnicianDetails);

            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': currentDate,
              'to_date': currentDate,
              'response':
              responseCount,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            bool recordExists =
            await LabManagerDashboardCountlistTable.checkExistence(
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            print('recordExists $recordExists');

            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await LabManagerDashboardCountlistTable.update(
                  updatedData,
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              int resultInsert =
              await LabManagerDashboardCountlistTable.insert(data);
              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");

            } else {

              int result = await LabManagerDashboardCountlistTable.insert(data);
              print("Inserted new record, rows affected: $result");

            }
            List<Map<String, dynamic>> allData =
            await LabManagerDashboardCountlistTable.selectAll();

            for (var record in allData) {
              print("Full record:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }

            setState(() {
              _labTechnicianDetails;
              _errorMessage = '';
            });
          } else {
            setState(() {
              _errorMessage = 'Failed to fetch data';
            });
          }
        } else {
          setState(() {
            _errorMessage = 'Response is null';
          });
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'An error occurred: $e';
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      showOfflinePopup(context);
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      bool recordExists =
      await LabManagerDashboardCountlistTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, currentDate, currentDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [userId, currentDate, currentDate, '1'];

        Map<String, dynamic>? record =
        await LabManagerDashboardCountlistTable.getRecord(
            whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          String jsonString = record['response'];
          var decodedJson = jsonDecode(jsonString);
          _labTechnicianDetails = LabTechnicianDetails.fromJson(decodedJson);
          setState(() {
            _labTechnicianDetails;
          });
          print('Data found .');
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
              onTap: (){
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            child:RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPatientContainer(
                            mainTitle: 'Patients',
                            subTitles: ['New', 'Old'],
                            counts: [
                              (_labTechnicianDetails?.patients?.newp?.toInt() ?? 0),
                              (_labTechnicianDetails?.patients?.old?.toInt() ?? 0)
                            ], // Dynamic counts
                            width: 130.w,
                            height: 120.h,
                            colorCount: [Colors.green, Colors.orange]),
                        _buildPatientContainer(
                            mainTitle: 'Workorder',
                            subTitles: [
                              'New',
                              'Referral',
                              'Updated'
                            ],
                            counts: [
                              (_labTechnicianDetails?.workorder?.neww?.toInt() ??
                                  0),
                              (_labTechnicianDetails?.workorder?.referred
                                  ?.toInt() ??
                                  0),
                              (_labTechnicianDetails?.workorder?.updated?.toInt() ??
                                  0)
                            ],
                            width: 210.w,
                            height: 120.h,
                            colorCount: [
                              Colors.green,
                              Colors.yellow,
                              Colors.deepOrange
                            ]),
                      ],
                    ),
                    SizedBox(height: 5.h), // Spacing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPatientContainer(
                            mainTitle: 'Test',
                            subTitles: ['New', 'Completed'], // Dynamic titles
                            counts: [
                              (_labTechnicianDetails?.tests?.newt?.toInt() ?? 0),
                              (_labTechnicianDetails?.tests?.completed?.toInt() ??
                                  0) // New count
                            ], // Dynamic counts
                            width: 180.w,
                            height: 120.h,
                            colorCount: [Colors.deepOrange, Colors.green]),
                        _buildPatientContainer(
                            mainTitle: 'Users Logged In',
                            subTitles: ['Total', 'Active'], // Dynamic titles
                            counts: [
                              (_labTechnicianDetails?.users?.total?.toInt() ?? 0),
                              (_labTechnicianDetails?.users?.active?.toInt() ?? 0)
                            ], // Dynamic counts
                            width: 160.w,
                            height: 120.h,
                            colorCount: [Colors.pink, Colors.green]),
                      ],
                    ),
                    SizedBox(height: 5.h), // Spacing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPatientContainer(
                            mainTitle: 'Sample',
                            subTitles: [
                              'Collected',
                              'Rejected',
                              'Accession',
                              'In Machine'
                            ],
                            counts: [
                              (_labTechnicianDetails?.samples?.collected?.toInt() ??
                                  0),
                              (_labTechnicianDetails?.samples?.rejected?.toInt() ??
                                  0),
                              (_labTechnicianDetails?.samples?.accession?.toInt() ??
                                  0),
                              (_labTechnicianDetails?.samples?.inMachine?.toInt() ??
                                  0)
                            ],
                            width: 350.w,
                            height: 120.h,
                            colorCount: [
                              Colors.green,
                              Colors.red,
                              Colors.yellow,
                              Colors.indigo
                            ]),
                      ],
                    ),
                    SizedBox(height: 5.h), // Spacing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPatientContainer(
                            mainTitle: 'Machine',
                            subTitles: ['Total', 'Active'],
                            counts: [
                              (_labTechnicianDetails?.machine?.total?.toInt() ?? 0),
                              (_labTechnicianDetails?.machine?.active?.toInt() ?? 0)
                            ], // Dynamic counts
                            width: 150.w,
                            height: 120.h,
                            colorCount: [Colors.purple, Colors.green]),
                        _buildPatientContainer(
                            mainTitle: 'Billed ₹',
                            subTitles: ['Total', 'Paid'],
                            counts: [
                              (_labTechnicianDetails?.billed?.total?.toInt() ?? 0),
                              (_labTechnicianDetails?.billed?.paid?.toInt() ?? 0)
                            ],
                            width: 190.w,
                            height: 120.h,
                            colorCount: [Colors.brown, Colors.green]),
                      ],
                    ),
                    SizedBox(height: 5.h),
        
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Card(
                          elevation: 2,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          shadowColor: Color(0xFFD3D3D3),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Container(
                            width: 190.w,
                            // height: 150.h,
                            /*decoration: BoxDecoration(
                              color: Colors.lightBlue[50],
                              borderRadius: BorderRadius.circular(5.0),
                              border: Border.all(color: Colors.blue, width: 1.5.w),
                            ),*/
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(width: 20.w),
        
                                  Text(
                                    'Most Common Test',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  Container(
                                    height: 2.h,
                                    width: 150.w,
                                    color: Colors.blue,
                                    margin: EdgeInsets.only(
                                        top: 2.h),
                                  ),
                                  SizedBox(height: 10.h), // Adjusted spacing
                                  (_labTechnicianDetails?.commonTests!=null&&_labTechnicianDetails?.commonTests!=[])?
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: _labTechnicianDetails?.commonTests?.map((test) => bulletPoint(test)).toList() ?? [],
                                  ):Container(padding: EdgeInsets.only(bottom: 10),
                                    child: Text('N/A', style: TextStyle(fontSize: 12.sp)),),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                            width:
                            20.w),
                        // ElevatedButton(
                        //   onPressed: () {
                        //     Navigator.of(context).push(
                        //       MaterialPageRoute(
                        //           builder: (context) => PathologistHomeScreen()),
                        //     );
                        //   },
                        //   style: ElevatedButton.styleFrom(
                        //     backgroundColor: Colors.blue, // Button color
                        //     padding: EdgeInsets.symmetric(
                        //         horizontal: 16.w, vertical: 8.h),
                        //   ),
                        //   child: Row(
                        //     mainAxisSize:
                        //     MainAxisSize.min,
                        //     children: [
                        //       Text(
                        //         'Sign Your Test',
                        //         style: TextStyle(
                        //           color: Colors.white,
                        //           fontSize: 12.sp,
                        //         ),
                        //       ),
                        //       SizedBox(width: 4.w),
                        //       Icon(
                        //         Icons.arrow_forward,
                        //         color: Colors.white,
                        //         size: 16.sp,
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget bulletPoint(String text) {
    return Row(
      children: [
        Icon(Icons.brightness_1, size: 8.w, color: Colors.blue),
        SizedBox(width: 4.w),
        Flexible(child: Text(text, style: TextStyle(fontSize: 12.sp))),
      ],
    );
  }

  Widget _buildPatientContainer({
    required String mainTitle,
    required List<String> subTitles,
    required List<int> counts,
    required double width,
    required double height,
    required List<Color> colorCount,
  }) {
    double leftPadding;
    double rightPadding;

    switch (subTitles.length) {
      case 2:
        leftPadding = 4.0;
        rightPadding = 13.0;
        break;
      case 3:
        leftPadding = 4.0;
        rightPadding = 10.0;
        break;
      case 4:
        leftPadding = 4.0;
        rightPadding = 6.0;
        break;
      default:
        leftPadding = 4.0;
        rightPadding = 16.0;
        break;
    }

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: Color(0xFFD3D3D3),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        width: width,
        /* decoration: BoxDecoration(
          color: Colors.lightBlue[50],
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(color: Colors.blue, width: 1.5.w),
        ),*/
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 20.w),
              Text(
                mainTitle,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              Container(
                height: 2.h,
                width: mainTitle.length * 8.sp,
                color: Colors.blue,
                margin: EdgeInsets.only(top: 2.h),
              ),
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(subTitles.length, (index) {
                  return Padding(
                    padding:
                    EdgeInsets.only(left: leftPadding, right: rightPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          subTitles[index],
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.black,
                          ),
                        ),
                        Container(
                          height: 1.h,
                          width: subTitles[index].length * 7.sp,
                          color: Colors.black,
                          margin: EdgeInsets.only(top: 2.h),
                        ),
                        SizedBox(height: 2.h),
                        Center(
                          child: Text(
                            counts[index].toString(),
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: colorCount[index],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openDashboard(BuildContext context) async {
    final result = await Navigator.of(context).push<int>(
        MaterialPageRoute(builder: (context) => PathologistHomeScreen()));
    print('MyHomePage openLogin result: $result');
    if (result == 1) {
      _labTechnicianDetails = null;
      _fetchLabTechnicianDetails();
    }
  }
}
