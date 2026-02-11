import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/labManager/LabManagerDashboardCount.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/sample_accession_list.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/test_list.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/ReceptionlistTestController.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/labTechnician/lab_technitian_class.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../allUser/WorkorderList.dart';
import '../notification/notification_screen.dart';
import 'ListOfTestReadyForVerification.dart';
import 'lab_technician_profile.dart';
import 'lab_technician_workorder_list.dart';

class LabTechnicianHomeScreen extends StatefulWidget {
  final bool isHomeScreen;
  LabTechnicianHomeScreen({required this.isHomeScreen});

  @override
  _LabTechnicianHomeScreenState createState() =>
      _LabTechnicianHomeScreenState();
}

class _LabTechnicianHomeScreenState extends State<LabTechnicianHomeScreen> {
  int _level1TestCount = 0;
  int _sampleAssignCount = 0;
  int _testForVerificationCount = 0;
  int _TotalProfileCount = 0;
  int _workOrderCount = 0;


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
  DateTime fromDate = DateTime.now();
  bool isLoading = false;
  var showDataFlag = false;
  List<DataVrificationTwo>? dataverificationlist = [];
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
      isLoading = true; // Start loading
    });

    try {
      final Response? response =
      await ReceptionlistTestController().searchProfile(jsonData, token);

      if (response != null && response.statusCode == 200) {
        Verificationlistresponse verificationLeveltwoDetails =
        Verificationlistresponse.fromJson(response.data!);
        if (iStatus == 104) {
          setState(() {
            // _TotalProfileCount = dataverificationlist?.length?.toInt() ?? 0;
          });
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
            // Initialize database
            await LabManagerDashboardCountlistTable.initializeDatabase();
            String responseCount = jsonEncode(_labTechnicianDetails);

            // Use only the response data in the `data` map
            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': currentDate,
              'to_date': currentDate,
              'response':
              responseCount, // Only store response.data, not the entire response
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists =
            await LabManagerDashboardCountlistTable.checkExistence(
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            print('recordExists $recordExists');

            if (recordExists) {
              // Update existing record to set `isactive` to 0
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
              // Insert the new record
              int result = await LabManagerDashboardCountlistTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }
            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData =
            await LabManagerDashboardCountlistTable.selectAll();

            for (var record in allData) {
              print("Full record:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
            // Extract 'iTestForLevel1' from the response
            int iTestForLevel1 =
            (_labTechnicianDetails?.tests?.iTestForLevel1 ?? 0).toInt();
            int sampleAssiign =
            (_labTechnicianDetails?.samples?.iAvailableToAssign ?? 0)
                .toInt();
            int iTestForReadyForVerification =
            (_labTechnicianDetails?.tests?.iTestForReadyForVerification ??
                0)
                .toInt();
            int profileCount = int.parse(_labTechnicianDetails?.profiles?.newpr ?? "0");
            int workOrderCount = int.parse((_labTechnicianDetails?.workorder?.neww ?? "0").toString(),);
            setState(() {
              _workOrderCount =workOrderCount;
              _TotalProfileCount = profileCount;
              _labTechnicianDetails;
              _errorMessage = '';
              _level1TestCount = iTestForLevel1;
              _sampleAssignCount = sampleAssiign;
              _testForVerificationCount = iTestForReadyForVerification;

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
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists =
      await LabManagerDashboardCountlistTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, currentDate, currentDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        // Define the WHERE clause and arguments for active records
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [userId, currentDate, currentDate, '1'];

        // Fetch the record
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
          // Extract 'iTestForLevel1' from the response
          int iTestForLevel1 =
          (_labTechnicianDetails?.tests?.iTestForLevel1 ?? 0).toInt();
          int sampleAssiign =
          (_labTechnicianDetails?.samples?.iAvailableToAssign ?? 0).toInt();
          int iTestForReadyForVerification =
          (_labTechnicianDetails?.tests?.iTestForReadyForVerification ?? 0)
              .toInt();
          int profileCount =
          int.parse(_labTechnicianDetails?.profiles?.newpr ?? "0");
          int workOrderCount = int.parse((_labTechnicianDetails?.workorder?.neww ?? "0").toString(),);

          setState(() {
            _workOrderCount =workOrderCount;
            _TotalProfileCount = profileCount;
            _labTechnicianDetails;
            _errorMessage = '';
            _level1TestCount = iTestForLevel1;
            _sampleAssignCount = sampleAssiign;
            _testForVerificationCount = iTestForReadyForVerification;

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
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                        16.0), // Adjust the horizontal padding as needed
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /*_buildCountContainer(
                          title: 'Sample Accession',
                          count: _sampleAssignCount,
                          icon: 'assets/images/icons_play.svg',
                          iconColor: Colors.blue,
                          countColor: Colors.red[900]!,
                          onTap: () async {

                            final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
                                builder: (context) => SampleAccessionListScreen(title: 'Sample Accession', flag: true)));
                            if (result4 == 1) {
                              _fetchLabTechnicianDetails();
                            }

                          *//*  Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => SampleAccessionListScreen(
                                    title: 'Sample Accession', flag: true),
                              ),
                            );*//*
                          },
                        ),*/
                        _buildCountContainer(
                          title: 'Level -1 Review',
                          count: _level1TestCount,
                          icon: 'assets/images/icons_microscope.svg',
                          iconColor: Colors.red,
                          countColor: Colors.red,
                          onTap: () async {

                            final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
                                builder: (context) => TestListScreen()));
                            if (result4 == 1) {
                              _fetchLabTechnicianDetails();
                            }

                          },
                        ),
                        _buildCountContainer(
                          title: 'Ready for verification',
                          count: _testForVerificationCount,
                          icon: 'assets/images/check.svg',
                          iconColor: Colors.green,
                          countColor: Colors.green,
                          onTap: () async {
                            final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
                                builder: (context) => Listoftestreadyforverification()));
                            if (result4 == 1) {
                              _fetchLabTechnicianDetails();
                            }

                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                        16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCountContainer(
                          title: 'Profile',
                          count: _TotalProfileCount,
                          icon: 'assets/images/icons_play.svg',
                          iconColor: Colors.blue,
                          countColor: Colors.red[900]!,
                          onTap: () async {
                            _fetchSearchProfileData(104);
                            final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
                                builder: (context) => LabTechnicianProfile()));
                            if (result4 == 1) {
                              _fetchSearchProfileData(104);
                            }
                          },
                        ),
                        _buildCountContainer(
                          title: 'Workorder',
                          count: _workOrderCount,
                          icon: 'assets/images/icons_play.svg',
                          iconColor: Colors.blue,
                          countColor: Colors.red[900]!,
                          onTap: () async {
                            _fetchSearchProfileData(104);
                            final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
                                builder: (context) => WorkOrderList()));
                            if (result4 == 1) {
                              _fetchSearchProfileData(104);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              )),
        ),
      ),
    );
  }

  // Method to build individual count containers
  Widget _buildCountContainer({
    required String title,
    required int count,
    required String icon,
    required Color iconColor,
    required Color countColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap, // Add onTap to the GestureDetector
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shadowColor: Color(0xFFD3D3D3),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
          width: 160.w,
          height: 100.h,
          /* decoration: BoxDecoration(
            color: Colors.lightBlue[50],
            borderRadius: BorderRadius.circular(2.0),
            border: Border.all(color: Colors.blue, width: 1.5.w),
          ),*/
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: countColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Container(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      icon,
                      width: 30.w,
                      height: 30.h,
                      color: iconColor,
                    ),
                  ),
                  SizedBox(width: 40.w),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openDashboard(BuildContext context) async {
    final result = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (context) => TestListScreen()));
    print('MyHomePage openLogin result: $result');
    if (result == 1) {
      _labTechnicianDetails = null;
      _fetchLabTechnicianDetails();

    }
  }
}
