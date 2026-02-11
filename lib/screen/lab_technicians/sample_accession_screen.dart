import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_viewdetails_table.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pdf_viewer_screen.dart';

import '../../common/constant.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../model/labTechnician/assigned_sample_response.dart';
import '../../model/labTechnician/available_samples.dart';
import '../notification/notification_screen.dart';

class Sample {
  final String sampleNo;
  final String typeImage;
  //final String statusImage;
  final String assignedDoctorId;

  Sample({
    required this.sampleNo,
    required this.typeImage,
    //required this.statusImage,
    required this.assignedDoctorId,
  });
}

class Doctor {
  final String id;
  final String name;

  Doctor({required this.id, required this.name});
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

class SampleAccessionScreen extends StatefulWidget {
  DataAvailableSamples dataAvailableSamples;

  SampleAccessionScreen({required this.dataAvailableSamples});

  @override
  _SampleAccessionScreenScreenState createState() =>
      _SampleAccessionScreenScreenState();
}

class _SampleAccessionScreenScreenState extends State<SampleAccessionScreen> {
  bool _isButtonClicked = false;
  bool switchIsCollected = false;
  bool _isSwitchDisabled = false;

  AssignedsampleResponse? _assignedsampleResponse;
  Doctor? selectedDoctor;
  String? verificationStatus; // To hold the selected verification status
  TextEditingController verificationNoteController = TextEditingController();
  String? workflowStatus; // To hold the selected workflow status

  // Dynamic lists for verification and workflow statuses
  final List<Map<String, String>> verificationOptions = [
    {'key': '1', 'value': 'Accepted'},
    {'key': '0', 'value': 'Rejected'},
  ];

  final List<Map<String, String>> workflowOptions = [
    {'key': '4', 'value': 'Test Completed in Machine'},
    {'key': '12', 'value': 'Test Cancelled'},
    {'key': '13', 'value': 'Test Rejected'},
    {'key': '14', 'value': 'Test Code Updated'},
  ];

  final List<TestStage> testStages = [
    TestStage(
        stage: "Workorder Registration",
        date: "13/05/2024",
        time: "04:36 PM",
        status: "Dr.Prabal Majumder",
        note:
        'Verify the integration with external APIs. Ensure all endpoints respond correctly within the expected time'),
    TestStage(
        stage: "Sample Verified",
        date: "13/05/2024",
        time: "05:00 PM",
        status: "Dr.Amit Shukla",
        note:
        'Review the results from the previous tests. Pay special attention to any discrepancies in the data'),

    // Add more stages as needed
  ];

  final List<Doctor> doctors = [
    Doctor(id: '1', name: 'Dr.Alice Smith'),
    Doctor(id: '2', name: 'Dr.Bob Johnson'),
    Doctor(id: '3', name: 'Dr.Carol Williams'),
    Doctor(id: '4', name: 'Dr.David Brown'),
    Doctor(id: '5', name: 'Dr.Emily Davis'),
  ];

  final List<Sample> samples = [
    Sample(
      sampleNo: '214567890',
      typeImage:
      'assets/images/icons_drop_blood.svg', // Replace with actual image paths
      //statusImage: 'assets/images/icons_check.svg', // Replace with actual image paths
      assignedDoctorId: '1',
    ),
    Sample(
      sampleNo: '214567890',
      typeImage:
      'assets/images/icons_measuring_cup.svg', // Replace with actual image paths
      //statusImage: 'assets/images/icons_check.svg', // Replace with actual image paths
      assignedDoctorId: '2',
    ),
  ];

  // List to hold the checkbox states
  late List<bool> checkboxStates; // Declare as late

  @override
  void initState() {
    super.initState();
    // Initialize checkbox states with false (unchecked)
    checkboxStates = List<bool>.generate(samples.length, (index) => false);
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
  void _saveDetails() {
    if (switchIsCollected) {
      _saveSample();
    } else {
      Utils.showToastMessage('Please accession the sample first.');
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
                              widget.dataAvailableSamples.sPatientNo ?? 'N/A',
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
                            'Test Name :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataAvailableSamples.sTestName ?? 'N/A',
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
                              widget.dataAvailableSamples.iSampleNo ??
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
                          child: Text(widget.dataAvailableSamples.dCollectionDatetime!=null?
                          Utils.format_yyyymmdd_ddmmyyyy(widget.dataAvailableSamples.dCollectionDatetime!)
                              :'N/A',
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
                    'Sample Verified',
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
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.all(8.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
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
                  // height: 90.sp,
                /*  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue, width: 1.5.w),
                    borderRadius: BorderRadius.circular(4.0),
                    color: Colors.white,
                  ),*/
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 80.w,
                              child: Text(
                                widget.dataAvailableSamples.sPatientName ?? '',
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
                                widget.dataAvailableSamples.sPatientNo ?? '',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ),
                            Container(
                              width: 80.w,
                              child: Text(
                                'Sample info',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ),
                    IconButton(
                      icon: Icon(Icons.info_outlined,
                          color: Colors.lightBlue,
                          size: 22.sp), // Info icon
                      onPressed: () => _showInfoDialog(
                          context), // Show dialog on click
                    ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 70.w,
                              child: Text(
                                widget.dataAvailableSamples.sTestNo ?? '',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ),
                            Container(
                                width: 50.w,
                                child: Icon(Icons.linear_scale_sharp,
                                    color: Colors.lightBlue, size: 22.sp)),
                            Text(
                              widget.dataAvailableSamples.dCollectionDatetime != null
                                  ? DateFormat('dd-MM-yyyy\nhh:mm a').format(DateTime.parse(widget.dataAvailableSamples.dCollectionDatetime!))
                                  : '',
                              // '${widget.dataAvailableSamples.scheduleDate != null && widget.dataAvailableSamples.scheduleDate!.isNotEmpty ? widget.dataAvailableSamples.scheduleDate/*DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.dataAvailableSamples.scheduleDate!))*/ : ''}\n'
                              //     '${widget.dataAvailableSamples.scheduleTime != null && widget.dataAvailableSamples.scheduleTime!.isNotEmpty ? widget.dataAvailableSamples.scheduleTime/*DateFormat('hh:mm a').format(DateTime.parse(widget.dataAvailableSamples.scheduleTime!))*/ : ''}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 11.sp,
                              ),
                            ),
                            Icon(Icons.calendar_today_outlined,
                                color: Colors.blue, size: 22.sp),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        
                SizedBox(height: 10.h), // Space before the new row
        
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(Icons.play_arrow,
                        size: 24.sp, color: Colors.blue), // Play icon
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
                                color:
                                Colors.lightBlue[50], // Inactive track color
                                borderRadius:
                                BorderRadius.circular(3), // Rounded edges
                              ),
                            ),
                            // Active track overlay
                            Positioned(
                              left: 0,
                              child: Container(
                                height: 6,
                                width: (0 / 6) *
                                    350.w, // Width based on slider value
                                decoration: BoxDecoration(
                                  color: Colors.blue, // Active track color
                                  borderRadius:
                                  BorderRadius.circular(3), // Rounded edges
                                ),
                              ),
                            ),
                            // Custom thumb
                            Positioned(
                              left: (0 / 6) * 350.w -
                                  16, // Adjust to center the thumb
                              child: Container(
                                width: 20.w, // Width of the thumb
                                height: 20.h, // Height of the thumb
                                decoration: BoxDecoration(
                                  color: Colors.white, // Background color
                                  border: Border.all(
                                      color: Colors.red,
                                      width: 1.w), // Red border
                                  borderRadius: BorderRadius.circular(
                                      16), // Make it circular
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    'assets/images/icons_microscope.svg', // Path to your SVG image
                                    color: Colors.blue, // SVG color
                                    width: 13.w, // Size of the SVG image
                                    height: 13.h,
                                  ),
                                ),
                              ),
                            ),
                            // Vertical bars on the segments before and after the thumb
                            Positioned.fill(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: List.generate(7, (index) {
                                  // Show bars only for segments before and after the current value
                                  if (index < 0 || index > 0) {
                                    return Container(
                                      width: 3.w, // Width of the vertical bar
                                      height: 15.h, // Height of the vertical bar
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
        
                SizedBox(height: 10.h), // Space before the new row
        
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
                  //width: 380.w,
                  child: Container(
                    width: 380.w,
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
                        1: FixedColumnWidth(90.0.w),
                        2: FixedColumnWidth(100.0.w),
                        3: FixedColumnWidth(80.0.w),
                        4: FixedColumnWidth(60.0.w),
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
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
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
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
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
                                      SizedBox(width: 30.w),
                                      Icon(Icons.calendar_today,
                                          size: 16.sp, color: Colors.blue),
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
                                      SizedBox(width: 30.w),
                                      Icon(Icons.access_time,
                                          size: 16.sp, color: Colors.blue),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                'Status\nupdated',
                                style: TextStyle(
                                    color: Colors.blue.shade900,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: SvgPicture.asset(
                                'assets/images/addNote.svg',
                                width: 20.w,
                                height: 20.h,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        // Add more rows here
                        TableRow(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                '${/*index +*/ 1}', // Dynamic index
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                widget.dataAvailableSamples.sStatus ?? '',
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.dataAvailableSamples.dCollectionDatetime != null
                                        ?DateFormat('dd-MM-yyyy\nhh:mm a').format(DateTime.parse(widget.dataAvailableSamples.dCollectionDatetime!))
                                        : '',
                                    // Text(
                                    //   (widget.dataAvailableSamples
                                    //       .dCollectionDatetime !=
                                    //       null &&
                                    //       widget.dataAvailableSamples
                                    //           .dCollectionDatetime!.isNotEmpty)
                                    //       ? DateFormat('dd-MM-yyyy hh:mm a').format(
                                    //       DateTime.parse(widget
                                    //           .dataAvailableSamples
                                    //           .dCollectionDatetime!))
                                    //       : 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                  /* Text(
                          testStage.time,
                          style: TextStyle(fontSize: 10.sp),
                          textAlign: TextAlign.left,
                        ),*/
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                widget.dataAvailableSamples.sStatus?? 'N/A',
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 15.h),
                              child: GestureDetector(
                                onTap: () {
                                  // Show the note in a popup
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Note'),
                                        content: Text(
                                          (widget.dataAvailableSamples.sCollectionNote!=null&&widget.dataAvailableSamples.sCollectionNote!.isNotEmpty)?
                                          widget.dataAvailableSamples.sCollectionNote! : 'N/A',
                                        ), // Assuming `note` is a field in your testStage
                                        actions: [
                                          TextButton(
                                            child: Text('Close'),
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: Icon(
                                  Icons.visibility, // Eye icon
                                  size: 20.sp,
                                  color: Colors.pink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        
                SizedBox(height: 20.h), // Space before the new row
        
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Sample Assigned & Verified',
                        style: TextStyle(color: Colors.black, fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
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
                    width: 380.w,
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
                        0: FixedColumnWidth(85.0.w),
                        1: FixedColumnWidth(65.0.w),
                        2: FixedColumnWidth(65.0.w),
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
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 12.w),
                              child: Text(
                                'Sample\nNo',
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
                                'Sample Type',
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
                                'Sample Status',
                                style: TextStyle(
                                    color: Colors.blue.shade900,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold),
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),
                        // Sample Rows
        
                        TableRow(
                          decoration: BoxDecoration(
                            color: /*index % 2 == 0 ?*/ Colors
                                .white /*: Colors.pink[50]*/, // Alternating colors
                          ),
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 10.w),
                              child: Text(
                                widget.dataAvailableSamples.iSampleNo ?? '',
                                style: TextStyle(fontSize: 10.sp),
                                textAlign: TextAlign.left,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 8.w),
                              child: SvgPicture.asset(
                                imageSetSampleType(
                                    widget.dataAvailableSamples.sSampleLabel),
                                width: 20.w,
                                height: 20.h,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 5.h, horizontal: 8.w),
                              child: Column(
                                mainAxisSize: MainAxisSize
                                    .min, // Adjusts height based on content
                                children: [
                                  Transform.scale(
                                    scale: 0.8, // Adjust size here
                                    child: Switch(
                                      value: switchIsCollected,
                                      onChanged: _isSwitchDisabled
                                          ? null
                                          : (value) {
                                        setState(() {
                                          switchIsCollected = value;
                                        });
                                      },
                                      activeColor: Colors.white,
                                      activeTrackColor: Colors.lightGreen,
                                      inactiveThumbColor: Colors.white,
                                      inactiveTrackColor: Colors.grey,
                                    ),
                                  ),
                                  if (switchIsCollected && !_isSwitchDisabled)
                                    Text(
                                      'Accessioned',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                if (!_isButtonClicked)
                  Container(
                    width: 60.w, // Set your desired width
                    height: 30.h, // Set your desired height
                    decoration: BoxDecoration(
                      color: Colors.green, // Background color
                      borderRadius: BorderRadius.circular(20), // Rounded corners
                    ),
                    child: Material(
                      color: Colors
                          .transparent, // Make the container material transparent
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                            20), // Ensure the ripple effect is also rounded
                        onTap: _saveDetails, // Action when tapped
                        child: Center(
                          child: Text(
                            'Save',
                            style:
                            TextStyle(color: Colors.white, fontSize: 10.sp),
                          ),
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: 30.h),
                if (_isButtonClicked)
                  Column(
                    children: [
                      SvgPicture.asset(
                        'assets/images/check.svg', // Replace with your SVG asset path
                        width: 30.w, // Adjust the width as needed
                        height: 30.h, // Adjust the height as needed
                        color: Colors.green, // Optional: change color
                      ),
                      SizedBox(height: 8.h), // Space between the image and text
                      Text(
                        'Sample Assigned & Verified',
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10.h),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop(1);
                        },
                        child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.blue, // Solid blue background
                            borderRadius:
                            BorderRadius.circular(100), // Circular shape
                            border: Border.all(
                                color: Colors.blue, width: 2), // Blue outline
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back,
                                  color: Colors.white), // Icon in white
                              SizedBox(width: 8),
                              Text(
                                "Go Back",
                                style: TextStyle(
                                  color: Colors.white, // Text in white
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(width: 10.h)
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveSample() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');
    if (await Utils.isConnected()) {
      LabTechnicianHomeController _controller = LabTechnicianHomeController();

      try {
        _onLoading();
        //String currentDate = _getCurrentDate();
        var jsonData = {
          "iSampleInstanceID": widget.dataAvailableSamples.iSampleInstanceID
        };

        var response = await _controller.assignSample(jsonData, token);
        if (response != null) {
          print('Response Status Code: ${response.statusCode}');

          if (response.statusCode == 200) {
            AssignedsampleResponse _assignedsampleResponse =
            AssignedsampleResponse.fromJson(response.data);

            if (_assignedsampleResponse.success!) {
              setState(() {
                _isButtonClicked = true; // Update state to show the Column
              });
            }
            setState(() {
              _isButtonClicked = true;
              _isSwitchDisabled = true;
            });
            Utils.showToastMessage(_assignedsampleResponse.message ?? '');
          } else {
            setState(() {
              //_errorMessage = 'Failed to fetch data';
            });
          }
        } else {
          setState(() {
            //_errorMessage = 'Response is null';
          });
        }
      } catch (e) {
        setState(() {
          //_errorMessage = 'An error occurred: $e';
        });
      } finally {
        Navigator.pop(context);
        setState(() {
          // _isLoading = false;
        });
      }
    } else {
      _onLoading();
      try {
        final box = GetStorage();
        Map<String, dynamic> requestBody = {
          "iSampleInstanceID": widget.dataAvailableSamples.iSampleInstanceID
        };
        print('requestBody:$requestBody');
        String jsonRequestBody = jsonEncode(requestBody);

        // Handle the response

        // final jsonResponse = jsonDecode(response.body);
        // SubmitTestVerification Response = SubmitTestVerification.fromJson(jsonResponse);
        await SampleAccessionViewdetailsTable.initializeDatabase();
        String responseCount = jsonEncode(_assignedsampleResponse);

        // Use only the response data in the `data` map
        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': widget.dataAvailableSamples.scheduleId ?? '',
          'request': jsonRequestBody,
          'data': jsonEncode(widget.dataAvailableSamples),
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };
        bool recordExists =
        await SampleAccessionViewdetailsTable.checkExistence(
            "user_id = ? AND schedule_id = ?  AND isactive = ?",
            [userId, widget.dataAvailableSamples.scheduleId ?? '', 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          /* // Update existing record to set `isactive` to 0
          Map<String, dynamic> updatedData = {
            'isactive': '0',
          };

          */

          int result = await SampleAccessionViewdetailsTable.update(
              data,
              "user_id = ? AND schedule_id = ?  AND isactive = ?",
              [userId, widget.dataAvailableSamples.scheduleId ?? '', 1]);

          //int resultInsert = await SampleAccessionViewdetailsTable.insert(data);
          if (result> 0) {
            setState(() {
              _isButtonClicked = true;
            });
          }
          print("Updated record, rows affected: $result");
          //print("Insert record, rows affected: $resultInsert");
        } else {
          // Insert the new record
          int result = await SampleAccessionViewdetailsTable.insert(data);
          if (result > 0) {
            setState(() {
              _isButtonClicked = true;
            });
          }
          print("Inserted new record, rows affected: $result");
        }

        // Fetch all records to see the updated data
        List<Map<String, dynamic>> allData =
        await SampleAccessionViewdetailsTable.selectAll();

        for (var record in allData) {
          print("Full record save details patho:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          print('ddd\n');
        }

        Utils.showToastMessage('Data save to offline');
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    }
  }

  String imageSetSampleType(sampleData) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sampleData == 'Whole Blood' || sampleData == 'Blood') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sampleData == 'Urine' || sampleData == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sampleData == 'serum' || sampleData == 'Serum') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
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
}
