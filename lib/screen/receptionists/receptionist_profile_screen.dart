import 'dart:convert';
import 'dart:io';
import 'package:material_dialogs/material_dialogs.dart';
import 'package:material_dialogs/widgets/buttons/icon_button.dart';
import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/VerificationLevelTwoController.dart';
import 'package:medixcel_test_pro360/home_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pdf_viewer_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Database/AllUser/VerificationDataSaveDB.dart';
import '../../Database/AllUser/VerificationListDB.dart';
import '../../Database/AllUser/WorkflowStagesDB.dart';
import '../../Database/LabTechnician/LevelOneRequestSaveData.dart';
import '../../Database/LabTechnician/WorkflowStagesDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/cancel_profile_test_controller.dart';
import '../../controller/daily_report_controller.dart';
import '../../controller/ready_for_verification_controller.dart';
import '../../controller/workflow_stages_controller.dart';
import '../../model/allUserHomeScreenDashboard/CancelProfileTestResponse.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/dailyReport/WorkflowStages.dart';
import '../../model/labTechnician/ready_for_verification_class.dart';
import '../../model/labTechnician/submit_test_verification.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../../widget/DepartmentTabWidget.dart';
import '../../widget/PerformVerificationWidget.dart';
import '../../widget/offline_popup.dart';
import '../notification/notification_screen.dart';

// import 'package:flutter_full_pdf_viewer/flutter_full_pdf_viewer.dart'; // Uncomment if you're using a PDF viewer package

class TestParameter {
  final String name;
  final String result;
  final String referenceRange;
  final String unit;

  TestParameter({
    required this.name,
    required this.result,
    required this.referenceRange,
    required this.unit,
  });
}

class TestStage {
  final String stage;
  final String date;
  final String time;
  final String status;
  final String note;

  TestStage({
    required this.stage,
    required this.date,
    required this.time,
    required this.status,
    required this.note,
  });
}

class WorkflowOptions {
  final String key;
  final String value;

  WorkflowOptions({
    required this.key,
    required this.value,
  });
}

class ReceptionistProfileScreen extends StatefulWidget {
  final VerificationData dataVrificationTwo;
  final List<VerificationData> lstDataVrificationTwo;
  final String bypass_verification;
  final String no_of_levels;

  ReceptionistProfileScreen(
      {required this.dataVrificationTwo,
        required this.lstDataVrificationTwo,
        required this.bypass_verification,
        required this.no_of_levels});

  @override
  _ReceptionistProfileScreenState createState() =>
      _ReceptionistProfileScreenState();
}

class _ReceptionistProfileScreenState extends State<ReceptionistProfileScreen> {
  List<VerificationData>? dataverificationlist = [];
  List<AServiceAttachedParameters>? lstServiceAttachedParameters;
  String? workflowStatus; // To hold the selected workflow status
  List<Datum> workflowStages = [];
  String buttonVisibility = "0";
  final TextEditingController hbController = TextEditingController();

  @override
  void initState() {
    super.initState();
    dataverificationlist = widget.lstDataVrificationTwo;
    if (widget.lstDataVrificationTwo.isNotEmpty) {
      lstServiceAttachedParameters =
          widget.lstDataVrificationTwo.first.aServiceAttachedParameters;
    } else {
      lstServiceAttachedParameters = [];
    }
    fetchWorkflowStages();
  }

  Future<void> fetchWorkflowStages() async {
    final DailyReportController _reportController = DailyReportController();
    bool isLoading = false;

    setState(() {
      isLoading = true;
    });

    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        var response = await _reportController.getWorkflowStages(token);
        if (response != null) {
          WorkflowStages workflowStagesData =
          workflowStagesFromJson(jsonEncode(response.data));
          try {
            await WorkflowstagesTable.initializeDatabase();
            String response = jsonEncode(workflowStagesData);
            Map<String, dynamic> data = {
              'user_id': userId,
              'response': response,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };
            bool recordExists = await WorkflowstagesTable.checkExistence(
                "user_id = ? AND isactive = ?", [userId, 1]);
            print('recordExists $recordExists');
            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };
              int result = await WorkflowstagesTable.update(
                  updatedData, "user_id = ? AND isactive = ?", [userId, 1]);
              int resultInsert = await WorkflowstagesTable.insert(data);
              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              int result = await WorkflowstagesTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }
            List<Map<String, dynamic>> allData =
            await WorkflowstagesTable.selectAll();
            for (var record in allData) {
              print("Full record  WorkflowstagesTable:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
          } catch (e) {
            print(e);
          }
          setState(() {
            workflowStages = workflowStagesData.data ?? [];
          });
          print("workflowStages:$response");
        } else {
          print("Failed to load BillingReport details.");
        }
      } catch (error) {
        print("Error fetching BillingReport details: $error");
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      try {
        showOfflinePopup(context);
        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await WorkflowstagesTable.checkExistence(
            "user_id = ? AND isactive = ?", [userId, '1']);
        print('Record exists: $recordExists');
        if (recordExists) {
          String whereClause = "user_id = ? AND isactive = ?";
          List<dynamic> whereArgs = [userId, '1'];
          Map<String, dynamic>? record =
          await WorkflowstagesTable.getRecord(whereClause, whereArgs);
          if (record != null) {
            print("Record found workflowStages:");
            record.forEach((key, value) {
              print('$key: $value');
            });

            String jsonString = record['response'];

            var decodedJson = jsonDecode(jsonString);

            Response response = Response(
              requestOptions: RequestOptions(path: 'https://example.com'),
              data: decodedJson,
            );
            WorkflowStages verificationLeveltwoDetails =
            WorkflowStages.fromJson(decodedJson);

            setState(() {
              workflowStages = verificationLeveltwoDetails.data!;
            });

            print('Data found .');
          } else {
            print("No matching active record found.");
          }
        } else {
          print("No data found with the specified criteria.");
        }
      } catch (e) {
        print(e);
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Patient Information',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          content: Padding(
            padding: const EdgeInsets.all(8.0),
            // Padding around the dialog content
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                // Make the dialog wrap its content
                crossAxisAlignment: CrossAxisAlignment.start,
                // Align text to the start
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Patient Number :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.sPatientNo ?? 'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Profile Name :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.sProfileName ?? 'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Sample No :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.oSampleData?.first
                                  .iSampleNo ??
                                  'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Sample Accession Date :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.oSampleData?.first
                                  .dCollectionDatetime !=
                                  null
                                  ? Utils.format_yyyymmdd_ddmmyyyy(widget
                                  .dataVrificationTwo
                                  .oSampleData!
                                  .first
                                  .dCollectionDatetime!)
                                  : 'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            // Close button in the dialog
            TextButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  bool isResultInRange(String result, String referenceRange) {
    List<String> range = referenceRange.split('-');
    if (range.length == 2) {
      double lowerLimit = _parseValue(range[0]);
      double upperLimit = _parseValue(range[1]);

      double resultValue = _parseValue(result);
      return resultValue >= lowerLimit && resultValue <= upperLimit;
    }
    return true; // If the reference range is invalid, consider it in range
  }

  double _parseValue(String value) {
    final sanitizedValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(sanitizedValue) ?? double.nan;
  }

  void _showAddNoteDialog(BuildContext context) {
    TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Note'),
          content: Container(
            width: double.maxFinite,
            child: TextField(
              controller: noteController,
              maxLines: 5,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter your note here',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            Container(
              height: 40.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8), // Rounded corners
              ),
              child: TextButton(
                onPressed: () {
                  // You can handle the note saving action here
                  print(noteController.text); // Example action
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('OK',
                    style: TextStyle(color: Colors.white)), // Set text color
              ),
            ),
          ],
        );
      },
    );
  }

/*
  void _viewPdf() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PDFViewerScreen(filePath: 'assets/files/lab_reports.pdf'), // Update with your PDF path
      ),
    );
  }

 */

  @override
  Widget build(BuildContext context) {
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
                  margin: EdgeInsets.only(right: 8.w),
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
                width: 200.w,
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
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(9),
            child: Column(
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
                    child: Padding(
                      padding: EdgeInsets.only(left: 8.w, right: 8.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 120.w,
                                child: Text(
                                  widget.dataVrificationTwo.sPatientName ??
                                      'N/A',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                              Container(
                                width: 70.w,
                                child: Text(
                                  widget.dataVrificationTwo.sPatientNo ?? '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Container(
                                width: 80.w,
                                child: Text(
                                  //'Sample info',
                                  'Patient info',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              //Icon(Icons.info_outlined, color: Colors.lightBlue, size: 22.sp),
                              IconButton(
                                icon: Icon(Icons.info_outlined,
                                    color: Colors.lightBlue,
                                    size: 22.sp), // Info icon
                                onPressed: () => _showInfoDialog(
                                    context), // Show dialog on click
                              ),
                            ],
                          ),
                          SizedBox(height: 0.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 100.w,
                                child: Text(
                                  widget.dataVrificationTwo.sTestNo ?? '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Container(
                                  width: 30.w,
                                  child: Icon(Icons.linear_scale_sharp,
                                      color: Colors.lightBlue, size: 22.sp)),
                              Container(
                                width: 75.w,
                                child: Text(
                                  (widget.dataVrificationTwo.scheduleDate !=
                                      null &&
                                      widget.dataVrificationTwo
                                          .scheduleDate!.isNotEmpty)
                                      ? DateFormat('dd-MM-yyyy').format(
                                      DateTime.parse(widget
                                          .dataVrificationTwo
                                          .scheduleDate!))
                                      : '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 10.0),
                                child: Icon(Icons.calendar_today_outlined,
                                    color: Colors.blue, size: 22.sp),
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(Icons.play_arrow, size: 24.sp, color: Colors.blue),
                    // Play icon
                    Expanded(
                      child: Container(
                        width: 370.w, // Set the desired width here
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            // Custom track using a Container
                            Container(
                              height: 20.h, // Height for track size
                              width: 350.w,
                              decoration: BoxDecoration(
                                color: Colors.lightBlue[50],
                                // Inactive track color
                                borderRadius:
                                BorderRadius.circular(3), // Rounded edges
                              ),
                            ),
                            // Active track overlay
                            Positioned(
                              left: 0,
                              child: Container(
                                height: 6,
                                width: (1 / 6) * 350.w,
                                // Width based on slider value
                                decoration: BoxDecoration(
                                  color: Colors.blue, // Active track color
                                  borderRadius:
                                  BorderRadius.circular(3), // Rounded edges
                                ),
                              ),
                            ),
                            // Custom thumb
                            Positioned(
                              left: (1 / 6) * 350.w - 16,
                              // Adjust to center the thumb
                              child: Container(
                                width: 20.w, // Width of the thumb
                                height: 20.h, // Height of the thumb
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  // Background color
                                  border:
                                  Border.all(color: Colors.red, width: 1.w),
                                  // Red border
                                  borderRadius: BorderRadius.circular(
                                      16), // Make it circular
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    'assets/images/icons_microscope.svg',
                                    // Path to your SVG image
                                    color: Colors.red, // SVG color
                                    width: 13.w, // Size of the SVG image
                                    height: 13.h,
                                  ),
                                ),
                              ),
                            ),
                            // Vertical bars on the segments before and after the thumb
                            Positioned.fill(
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: List.generate(7, (index) {
                                  // Show bars only for segments before and after the current value
                                  if (index < 1 || index > 1) {
                                    return Container(
                                      width: 3.w, // Width of the vertical bar
                                      height:
                                      15.h, // Height of the vertical bar
                                      color: Colors
                                          .blue, // Color for unselected segments
                                    );
                                  }
                                  return SizedBox
                                      .shrink(); // Empty space for the selected segment
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  //width: 380.w,
                  child: Table(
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
                      0: FixedColumnWidth(30.0.w),
                      1: FixedColumnWidth(120.0.w),
                      2: FixedColumnWidth(120.0.w),
                      3: FixedColumnWidth(90.0.w),
                    },
                    children: [
                      // Header Row
                      TableRow(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.h, horizontal: 8.w),
                            child: Text(
                              '#',
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.h, horizontal: 12.w),
                            child: Text(
                              'Test',
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.h, horizontal: 12.w),
                            child: Text(
                              'Status',
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.h, horizontal: 12.w),
                            child: Text(
                              'Action',
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),
                      // Add more rows here
                      // ...testStages.asMap().entries.map((entry) {
                      ...widget.dataVrificationTwo.aTestDetais!
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        var testStage = entry.value;
          
                        return TableRow(
                          decoration: BoxDecoration(
                            color: entry.value.iStatusID == "12"
                                ? Colors.red.shade100
                                : (widget.dataVrificationTwo.aTestDetais!
                                .indexOf(testStage) %
                                2 ==
                                0
                                ? Colors.white
                                : Colors.blue.shade50),
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                '${index + 1}', // Dynamic index
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                // entry.value.iVerificationLevelLabel ?? 'N/A',
                                entry.value.sTestName ?? 'N/A',
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                // entry.value.sActionText ?? 'N/A',
                                entry.value.sStatus ?? 'N/A',
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 15.h, horizontal: 10.h),
                              child: Row(
                                children: [
                                  if (entry.value.iStatusID != "12")
                                    GestureDetector(
                                      onTap: () {
                                        showPopupViewTest(entry.value!);
                                      },
                                      child: Icon(
                                        Icons.visibility, // Eye icon
                                        size: 20.sp,
                                        color: Colors.blue, // Pink color
                                      ),
                                    ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  // if (entry.value.iStatusID != "12")
                                  //   GestureDetector(
                                  //     onTap: () {
                                  //       _showCancelDialog(context, entry.value);
                                  //     },
                                  //     child: Icon(
                                  //       Icons.cancel_outlined, // Eye icon
                                  //       size: 20.sp,
                                  //       color: Colors.red, // Pink color
                                  //     ),
                                  //   ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // Align(
                //   alignment: Alignment.topLeft,
                //   child: Text(
                //     'Test Under Review',
                //     style: TextStyle(color: Colors.black, fontSize: 14.sp),
                //   ),
                // ),
                // SizedBox(height: 10),
                // Container(
                //   height: double.maxFinite,
                //   decoration: BoxDecoration(
                //     color: Colors.white,
                //     borderRadius: BorderRadius.circular(10),
                //     border: Border.all(
                //       color: Colors.grey,
                //       width: 2,
                //     ),
                //     boxShadow: [
                //       BoxShadow(
                //         color: Colors.grey.shade300,
                //         blurRadius: 5,
                //         spreadRadius: 2,
                //       ),
                //     ],
                //   ),
                //   child: DepartmentTabWidget(
                //     dataVrificationTwo: widget.dataVrificationTwo!,
                //     lstDataVrificationTwo: widget.lstDataVrificationTwo,
                //     bypass_verification: widget.bypass_verification,
                //     no_of_levels: widget.no_of_levels,
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showPopupViewTest(ATestDetais data) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Duplicate Test",
      pageBuilder: (context, animation, secondaryAnimation) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            data.sTestName!,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.black),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side:
                        new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      //width: 380.w,
                      child: Table(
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
                          0: FixedColumnWidth(20.0.w),
                          1: FixedColumnWidth(90.0.w),
                          2: FixedColumnWidth(90.0.w),
                          3: FixedColumnWidth(90.0.w),
                          4: FixedColumnWidth(80.0.w),
                        },
                        children: [
                          // Header Row
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius:
                              BorderRadius.vertical(top: Radius.circular(12)),
                            ),
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 8.w),
                                child: Text(
                                  '#',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Test\nStages',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 5.w),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Date',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.left,
                                        ),
                
                                        SizedBox(width: 20.w),
                                        // Space between icon and text
                                        Icon(
                                          Icons.calendar_today, // Calendar icon
                                          size: 16.sp,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          'Time',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.left,
                                        ),
                                        SizedBox(width: 20.w),
                                        // Space between icon and text
                
                                        Icon(
                                          Icons.access_time, // Clock icon
                                          size: 16.sp,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Updated By',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Notes',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                          // Add more rows here
                          // ...testStages.asMap().entries.map((entry) {
                          ...data.aResultApprovalActionHistory!
                              .asMap()
                              .entries
                              .map((entry) {
                            int index = entry.key;
                            var testStage = entry.value;
                
                            return TableRow(
                              decoration: BoxDecoration(
                                color: data.aResultApprovalActionHistory!
                                    .indexOf(testStage) %
                                    2 ==
                                    0
                                    ? Colors.white
                                    : Colors.blue.shade50,
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    '${index + 1}', // Dynamic index
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    // entry.value.iVerificationLevelLabel ?? 'N/A',
                                    entry.value.sStageName ?? 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    // Align text to the left
                                    children: [
                                      Text(
                                        /* (entry.value.tActionOn != null && entry.value.tActionOn!.isNotEmpty)
                                            ? DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.parse(entry.value.tActionOn!))
                                            */
                                        (entry.value.dDate != null &&
                                            entry.value.dDate!.isNotEmpty)
                                            ? (entry.value.dDate).toString()
                                            : 'N/A',
                                        style: TextStyle(fontSize: 10.sp),
                                        textAlign: TextAlign.left,
                                      ),
                                      Text(
                                        (entry.value.tTime != null &&
                                            entry.value.tTime!.isNotEmpty)
                                            ? (entry.value.tTime!).toString()
                                            : 'N/A',
                                        style: TextStyle(fontSize: 10.sp),
                                        textAlign: TextAlign.left,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    //entry.value.sName ?? 'N/A',
                                    entry.value.sUser ?? 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    // entry.value.sActionText ?? 'N/A',
                                    (entry.value.sNote != null &&
                                        entry.value.sNote!.isNotEmpty)
                                        ? entry.value.sNote!
                                        : 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  bool _isLoading = false;
  String _errorMessage = '';
  CancelProfileTestResponse? _cancelProfileTestResponse;

  Future<bool> cancelProfileTest(ATestDetais data, String updatedPrice) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';

      var requestData = {
        "aCancledService": [data.iTestID ?? ''],
        "iScheduleID": widget.dataVrificationTwo.scheduleId,
        "iProfileID": widget.dataVrificationTwo.iProfileID,
        "iCancleTest": 1,
        "iUpdatedPrice": updatedPrice,
        "iProfilePrice": data.fTestPrice,
      };

      String jsonRequestBody = jsonEncode(requestData);
      print('API request  data: $requestData');

      CancelProfileTestController controller = CancelProfileTestController();
      final response = await controller.cancelProfileTest(requestData, token);

      print('API Response data: ${response?.data}');

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        setState(() {
          _cancelProfileTestResponse =
              CancelProfileTestResponse.fromJson(response.data);
          _errorMessage = '';
        });
        if (_cancelProfileTestResponse?.success == true &&
            _cancelProfileTestResponse?.message != null) {
          Utils.showToastMessage(_cancelProfileTestResponse!.message!);
          return true;
        } else {
          setState(() {
            _errorMessage = 'Failed to Cancel Test';
          });
          Utils.showToastMessage(_errorMessage);
          return false;
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to Cancel Test. Please try again.';
        });
        Utils.showToastMessage(_errorMessage);
        return false;
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error Cancel Test: $e';
      });
      Utils.showToastMessage(_errorMessage);
      return false;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showCancelDialog(BuildContext context, ATestDetais data) {
    final TextEditingController updatedPriceController =
    TextEditingController();
    bool showPriceUpdateStep = false;
    bool updatePriceChoiceShown = false;
    bool updatePrice = false;
    bool isLoadingNo = false;
    bool isLoadingYes = false;
    bool isLoadingCancel = false;
    bool isLoadingSave = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 80),
                        Text(
                          'Cancel Test',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      !showPriceUpdateStep
                          ? 'Do you want to Cancel the "${data.sTestName}" Test?'
                          : 'Do you want to update the price before cancelling?',
                    ),
                    const SizedBox(height: 20),

                    // Step 1: Ask to Cancel
                    if (!showPriceUpdateStep) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconsButton(
                            onPressed: () async {
                              setState(() {
                                isLoadingNo = true;
                              });
                              await Future.delayed(
                                  const Duration(milliseconds: 500));
                              Navigator.of(dialogContext).pop();
                              setState(() {
                                isLoadingNo = false;
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.grey),
                            ),
                            text: 'No',
                            textStyle:
                            const TextStyle(color: Colors.black),
                            iconColor: Colors.grey,
                          ),
                          IconsButton(
                            onPressed: () {
                              setState(() {
                                isLoadingYes = true;
                              });
                              Future.delayed(
                                  const Duration(milliseconds: 500), () {
                                setState(() {
                                  showPriceUpdateStep = true;
                                  isLoadingYes = false;
                                });
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.blue),
                            ),
                            text: 'Yes',
                            color: Colors.blue,
                            textStyle:
                            const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      ),
                    ],
                    if (showPriceUpdateStep)
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Service Price: ${data.fTestPrice}")),
                    // Step 2: Ask to update price
                    if (showPriceUpdateStep && !updatePriceChoiceShown) ...[
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          isLoadingYes
                              ? const CircularProgressIndicator()
                              : IconsButton(
                            onPressed: () {
                              setState(() {
                                isLoadingYes = true;
                              });
                              Future.delayed(
                                  const Duration(milliseconds: 500), () {
                                setState(() {
                                  updatePrice = true;
                                  updatePriceChoiceShown = true;
                                  isLoadingYes = false;
                                });
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.blue),
                            ),
                            text: 'Yes',
                            color: Colors.blue,
                            textStyle:
                            const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                          isLoadingNo
                              ? const CircularProgressIndicator()
                              : IconsButton(
                            onPressed: () {
                              setState(() {
                                isLoadingNo = true;
                              });
                              Future.delayed(
                                  const Duration(milliseconds: 500), () {
                                setState(() {
                                  updatePrice = false;
                                  updatePriceChoiceShown = true;
                                  isLoadingNo = false;
                                });
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.grey),
                            ),
                            text: 'No',
                            textStyle:
                            const TextStyle(color: Colors.black),
                            iconColor: Colors.grey,
                          ),
                        ],
                      ),
                    ],

                    // Step 3: Show price fields if updatePrice is true
                    if (updatePriceChoiceShown && updatePrice) ...[
                      const SizedBox(height: 20),
                      TextField(
                        readOnly: true,
                        controller: TextEditingController(
                          text:
                          '${widget.dataVrificationTwo.oBill?.iNetAmount ?? 'N/A'}',
                        ),
                        decoration: InputDecoration(
                          labelText: 'Current Price',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: updatedPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Updated Price',
                          border: OutlineInputBorder(),
                          hintText: 'Enter new updated price',
                        ),
                      ),
                    ],

                    // Step 4: Show Save/Cancel buttons after price choice
                    if (updatePriceChoiceShown) ...[
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          isLoadingCancel
                              ? const CircularProgressIndicator()
                              : IconsButton(
                            onPressed: () async {
                              setState(() {
                                isLoadingCancel = true;
                              });
                              await Future.delayed(
                                  const Duration(milliseconds: 500));
                              Navigator.of(dialogContext).pop();
                              setState(() {
                                isLoadingCancel = false;
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.grey),
                            ),
                            text: 'Cancel',
                            textStyle:
                            const TextStyle(color: Colors.black),
                            iconColor: Colors.grey,
                          ),
                          isLoadingSave
                              ? const CircularProgressIndicator()
                              : IconsButton(
                            onPressed: () async {
                              setState(() {
                                isLoadingSave = true;
                              });
                              if (updatePrice) {
                                final newPrice = double.tryParse(
                                    updatedPriceController.text);
                                final currentPrice = widget
                                    .dataVrificationTwo
                                    .oBill
                                    ?.iNetAmount ??
                                    0;

                                if (newPrice == null) {
                                  Utils.showToastMessage(
                                      'Please enter a valid price');
                                } else if (newPrice > currentPrice) {
                                  Utils.showToastMessage(
                                      'Updated price cannot be more than current price');
                                } else {
                                  // Call API with the updated price
                                  bool success = await cancelProfileTest(
                                      data, newPrice.toString());
                                  if (success) {
                                    setState(() {
                                      widget
                                          .dataVrificationTwo.aTestDetais
                                          ?.remove(data);
                                    });
                                    Navigator.of(dialogContext).pop();
                                  }
                                }
                              } else {
                                final currentPrice = widget
                                    .dataVrificationTwo
                                    .oBill
                                    ?.iNetAmount
                                    ?.toString() ??
                                    '0';
                                bool success = await cancelProfileTest(
                                    data, currentPrice);
                                if (success) {
                                  setState(() {
                                    widget.dataVrificationTwo.aTestDetais
                                        ?.remove(data);
                                  });
                                  Navigator.of(dialogContext).pop();
                                }
                              }
                              setState(() {
                                isLoadingSave = false;
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: const BorderSide(color: Colors.blue),
                            ),
                            text: 'Save',
                            color: Colors.blue,
                            textStyle:
                            const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildExpansionTile(String title) {
    return ExpansionTile(
      title: Text(title),
      // Remove border/lines when collapsed
      collapsedShape: RoundedRectangleBorder(
        side: BorderSide.none,
      ),
      // Remove border/lines when expanded
      shape: RoundedRectangleBorder(
        side: BorderSide.none,
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: TextField(
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter notes or interpretation...',
              border: OutlineInputBorder(),
            ),
          ),
        )
      ],
    );
  }
}
