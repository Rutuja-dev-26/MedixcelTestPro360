import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dart:io' as io;
import 'dart:convert';

import '../../controller/workorder_controller.dart';
import '../../model/workorder/GroupReportResponse.dart';
import '../../model/workorder/group_report_error.dart';
import '../../model/workorder/workorder_list.dart';
import '../../widget/offline_popup.dart';
import '../pathologist/pdf_viewer_screen.dart';

class WorkOrderDetailScreen extends StatefulWidget {
  /* final String name;
  final int id;*/
  final Data_Sample data;

  WorkOrderDetailScreen({required this.data /*, required this.id*/});

  @override
  _WorkOrderDetailScreenState createState() => _WorkOrderDetailScreenState();
}

class _WorkOrderDetailScreenState extends State<WorkOrderDetailScreen> {
  List<Map<String, dynamic>> uploadedDetailsList = [];
  List<TestDetailsEntry> entries = [];

  List<XFile?> uploadedImages = [];
  int imgIndex = 0; // Maintain the index of the selected image
  String? selectedSampleType;
  List<String> sampleTypes = [/*'Select Sample Type', 'Blood Draw', 'Urine'*/];
  bool updateConfirmed = false; // Track if the update button has been pressed
  String report = "";
  bool _isLoading = false;

  void _onLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: new Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                new CircularProgressIndicator(),
                SizedBox(
                  width: 10,
                ),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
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
        final List<dynamic> tests = profile.aTests ?? [];
        return SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.only(top: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tests',
                  //'Tests in ${profile.profileName}',
                  style:
                  TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10.h),
                Table(
                  columnWidths: {
                    0: FixedColumnWidth(120.0.w),
                    1: FixedColumnWidth(120.0.w),
                    2: FixedColumnWidth(120.0.w),
                    // 3: FixedColumnWidth(65.0.w),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.lightBlue[50]),
                      children: [
                        Center(
                          child: Container(
                            height: 50.h,
                            alignment: Alignment.center,
                            child: Text(
                              "Sample Type",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Center(
                          child: Container(
                            height: 50.h,
                            alignment: Alignment.center,
                            child: Text(
                              "Test Name",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Center(
                          child: Container(
                            height: 50.h,
                            alignment: Alignment.center,
                            child: Text(
                              "Sample Status",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        // Center(
                        //   child: Container(
                        //     height: 50.h,
                        //     alignment: Alignment.center,
                        //     child: Text(
                        //       "View report",
                        //       style: TextStyle(
                        //         color: Colors.black,
                        //         fontWeight: FontWeight.bold,
                        //         fontSize: 10.sp,
                        //       ),
                        //       textAlign: TextAlign.center,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                    ...tests.map((test) {
                      final sample = test.oSampleData;
                      //final isCollected = sample?.bIsCollected == '1';
                      final sampleType = sample?.sSampleType ?? '';
                      final testName = test.sTestName ?? '';
                      // final reportUrl = test.oReport?.sUrl ?? '';

                      return TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Container(
                              height: 50.h,
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                imageSetSampleType(sampleType),
                                height: 24,
                                width: 24,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Container(
                              height: 50.h,
                              alignment: Alignment.center,
                              child: Text(
                                testName,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 10.sp,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                //if (isCollected)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 8.h),
                                  decoration: BoxDecoration(
                                    color: sample?.bIsCollected == '1'
                                        ? Colors.lightGreen[50]
                                        : (test.iStatusID.toString() == "17"
                                        ? const Color(0xffececec)
                                        : Colors.red.shade50),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    sample?.bIsCollected == '1'
                                        ? 'Collected'
                                        : test.sStatus.toString(),
                                    style: TextStyle(
                                      color: sample?.bIsCollected == '1'
                                          ? Colors.green[900]
                                          : (test.iStatusID.toString() == "17"
                                          ? Colors.black
                                          : Colors.red),
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(vertical: 8.0),
                          //   child: Container(
                          //     height: 50.h,
                          //     alignment: Alignment.center,
                          //     child: IconButton(
                          //       onPressed: () {
                          //         // if (reportUrl.isNotEmpty) {
                          //         //   _viewPdf(reportUrl);
                          //         // }
                          //       },
                          //       icon: SvgPicture.asset(
                          //         'assets/images/icons_play.svg',
                          //         height: 24,
                          //         width: 24,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      );
                    }).toList(),
                  ],
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewImage(XFile image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          children: [
            Container(
              width:
              MediaQuery.of(context).size.width * 0.8, // Set dialog width
              child: ClipRect(
                child: Image.file(
                  File(image.path),
                  fit: BoxFit.cover,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void updateList(int val) {
    Navigator.of(context).pop(val);
  }

  void _toggleSwitch(int index, var value) {
    setState(() {
      entries[index].isCollected = !entries[index].isCollected;
    });
  }

  bool _anySwitchOn() {
    return entries.any((entry) => entry.isCollected);
    //return entries.every((entry) => entry.isCollected);
  }

  bool _alreadyCompeted() {
    return entries.every((entry) => entry.isAlreadyCollected);
  }

  var address = '', scheduleDate = '', iSampleNo = '';

  @override
  void initState() {
    print("=== DEBUG REPORT URL ===");
    print("schedule_id: ${widget.data.scheduleId}");
    print("Patient: ${widget.data.oPatient?.sPatientName}");

    if (widget.data.oTestData != null && widget.data.oTestData!.isNotEmpty) {
      for (var test in widget.data.oTestData!) {
        print("Test: ${test.sTestName}");
        print("Status: ${test.sStatus} (ID: ${test.iStatusID})");
        print("Raw sUrl from JSON: '${test.oReport?.sUrl}'");
        print("sUrl length: ${test.oReport?.sUrl?.length}");
        print("sUrl isEmpty: ${test.oReport?.sUrl?.isEmpty}");
        print("sUrl == null: ${test.oReport?.sUrl == null}");
      }
    } else {
      print("oTestData is null or empty");
    }
    print("========================");
    /*
    address =
    '${widget.data.oPatient?.sAddress ?? ''}, ${widget.data.oPatient?.sCity ?? ''}, ${widget.data.oPatient?.sState ?? ''}, , ${widget.data.oPatient?.sCountry ?? ''}';


     */
    address = '${widget.data.oPatient?.sAddress ?? ''}'
        '${(widget.data.oPatient?.sAddress?.isNotEmpty ?? false) && (widget.data.oPatient?.sCity?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCity ?? ''}'
        '${(widget.data.oPatient?.sCity?.isNotEmpty ?? false) && (widget.data.oPatient?.sState?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sState ?? ''}'
        '${(widget.data.oPatient?.sState?.isNotEmpty ?? false) && (widget.data.oPatient?.sCountry?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCountry ?? ''}';

    if (widget.data.oTestData != null &&
        widget.data.oTestData!.isNotEmpty &&
        widget.data.oTestData![0].oSampleData != null) {
      String str = '';
      List<String> sampleNumbers = [];
      for (int i = 0; i < widget.data.oTestData!.length; i++) {
        for (var _element in widget.data.oTestData![i].oSampleData!) {
          str = _element.iSampleNo ?? '';
          if (str.isNotEmpty) {
            sampleNumbers.add(str);
          }

          sampleTypes.add(_element.sTestName ?? '');
          var samplecollected = _element.bIsCollected == '1' ? true : false;
          entries.add(TestDetailsEntry(
              Icons.water_drop_outlined,
              _element.sTestName ?? '',
              Icons.science_rounded,
              1,
              samplecollected,
              _element.sSampleType ?? '',
              samplecollected,
              _element,
              widget.data.oTestData![i].oReport!));

          iSampleNo = sampleNumbers.join(', ');
        }
      }
    }

    if (widget.data.scheduleDate != null) {
      DateTime tempDate =
      new DateFormat("yyyy-MM-dd").parse(widget.data.scheduleDate!);
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      scheduleDate = formatter.format(tempDate);
    }

    for (var sampledate in (entries)) {
      if (sampledate.isAlreadyCollected == true) {
        updateConfirmed = false;
        break;
      }
    }

    setState(() {
      entries;
      scheduleDate;
      updateConfirmed;
      iSampleNo;
      print('iSampleNo: ${iSampleNo.isNotEmpty ? iSampleNo : 'N/A'}');
    });
    _printReceivedData();
  }

  Future<void> getGroupReport(bool clickDownload) async {
    if (await Utils.isConnected()) {
      _onLoading();

      /* setState(() {
        _isLoading = true;
      });

      */

      final box = GetStorage();
      String token = (box.read('token') ?? '');

      WorkorderController controller = WorkorderController();

      String iScheduleID = (widget!.data!.scheduleId ?? 0).toString();

      try {
        final response = await controller.getGroupReport(iScheduleID, token);

        print(response);
        Navigator.pop(context);
        if (response != null && response.statusCode == 200) {
          // Check if the data exists
          GroupReportResponse reportResponseData =
          GroupReportResponse.fromJson(response.data!);

          if (reportResponseData.success == true) {
            setState(() {
              report = reportResponseData.groupReportFile ?? "";
            });

            if (clickDownload) {
              String reportUrl = report ?? '';
              if (reportUrl.isNotEmpty) {
                Utils.downloadFile(reportUrl, 'downloaded_report.pdf');
              } else {
                Fluttertoast.showToast(msg: 'Report not found');
              }
            } else {
              _viewPdf(reportResponseData.groupReportFile ?? "");
            }

            print(report);
          } else {
            GroupReportError groupReportError =
            GroupReportError.fromJson(response?.data!);
            Utils.showToastMessage(groupReportError.message ?? '');
            setState(() {
              report = "";
            });
          }
        } else {
          GroupReportError groupReportError =
          GroupReportError.fromJson(response?.data!);
          Utils.showToastMessage(groupReportError.message ?? '');
          setState(() {
            report = "";
          });
        }
      } catch (e) {
        Navigator.pop(context);
        print('Error occurred: ${e.toString()}');
        setState(() {
          report = "";
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      showOfflinePopup(context);
    }
  }

  void _printReceivedData() {
    String jsonData = jsonEncode(widget.data);
    print('Patient Data: $jsonData');
  }

  void _pickImage() async {
    final picker = ImagePicker();

    String? currentSampleType;
    TextEditingController barcodeController = TextEditingController();

    final XFile? image = await showDialog<XFile?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Image'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera),
              title: Text('Camera'),
              onTap: () async {
                Navigator.of(context)
                    .pop(await picker.pickImage(source: ImageSource.camera));
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Gallery'),
              onTap: () async {
                Navigator.of(context)
                    .pop(await picker.pickImage(source: ImageSource.gallery));
              },
            ),
          ],
        ),
      ),
    );

    if (image != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          content: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StatefulBuilder(
              builder: (context, setStateSb) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.file(
                      File(image.path),
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.science_rounded,
                            color: Colors.red, size: 22),
                        SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: currentSampleType,
                            hint: Text(
                              'Select Sample Type',
                              style: TextStyle(
                                  fontSize:
                                  15.sp), // Set your desired font size here
                            ),
                            onChanged: (value) {
                              print("Selected sample type: $value");
                              setStateSb(() {
                                currentSampleType =
                                    value; // Update current sample type
                              });
                            },
                            items: sampleTypes.map((String type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Text(
                                  type,
                                  style: TextStyle(
                                      fontSize: 15
                                          .sp), // Set your desired font size here
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.stacked_bar_chart,
                            color: Colors.lightBlue, size: 22),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: barcodeController,
                            decoration: InputDecoration(
                              hintText: 'Enter Barcode',
                              hintStyle: TextStyle(
                                  fontSize:
                                  15.sp), // Set your desired font size here

                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: Colors.blue),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          child: Text(
                            'OK',
                            style: TextStyle(color: Colors.blue),
                          ),
                          style: ElevatedButton.styleFrom(
                            side: BorderSide(
                                color: Colors.blue,
                                width: 1.w), // Set the border color and width
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () {
                            // Validation: Check if fields are filled
                            if (currentSampleType == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                    Text('Please select sample type.')),
                              );
                            } else if (barcodeController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Please enter barcode.')),
                              );
                            } else {
                              // Both fields are filled
                              print("barcode: ${barcodeController.text}");

                              // Create a JSON object
                              // Create a map for the uploaded details
                              final Map<String, dynamic> uploadedDetails = {
                                'image_path': image.path,
                                'sample_type': currentSampleType,
                                'barcode': barcodeController.text,
                              };
                              uploadedDetailsList.add(
                                  uploadedDetails); // Add to the JSON array
                              uploadedImages.add(image);
                              // Add the details to the list
                              setState(() {
                                uploadedDetailsList;
                                uploadedImages;
                                currentSampleType =
                                null; // Clear the selected type
                                barcodeController.clear(); // Clear the barcode
                              });
                              // Optionally convert to JSON string if needed
                              String jsonDetails =
                              jsonEncode(uploadedDetailsList);
                              print(
                                  "JsonResult"); // Log the JSON or save it as needed

                              print(
                                  jsonDetails); // Log the JSON or save it as needed

                              Navigator.of(context).pop(); // Close dialog
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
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
                    'Work Order Details',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14.sp,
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
          child: Container(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  // Patient details container
                  Card(
                    elevation: 2,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    shadowColor: Color(0xFFD3D3D3),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 130.w,
                                child: Text(
                                  widget.data.oPatient?.sPatientName ?? 'N/A',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ),
                              Text(
                                widget.data.oPatient?.sPatientNo ?? 'N/A',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                ),
                              ),
                              Icon(Icons.badge_outlined,
                                  color: Colors.lightBlue, size: 22.sp),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 130.w,
                                child: Text(
                                  '${widget.data.oPatient?.sGender ?? ''}, ${widget.data.oPatient?.iAge ?? ''} years old',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Text(
                                widget.data.oPatient?.sMobile ?? 'N/A',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 11.sp,
                                ),
                              ),
                              InkWell(
                                  onTap: () {
                                    var number =
                                        widget.data.oPatient?.sMobile ?? 'N/A';
                                    if (number != 'N/A') {
                                      Utils.launchCaller(
                                          widget.data.oPatient!.sMobile!);
                                    } else {
                                      Utils.showToastMessage(
                                          'Invalid mobile number');
                                    }
                                  },
                                  child: Icon(Icons.call,
                                      color: Colors.blue, size: 22.sp)),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 130.w,
                                child: Text(
                                  address,
                                  maxLines: 4,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Utils.launchMap(address);
                                },
                                child: Text(
                                  'Open Map',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 11.sp,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              Icon(Icons.map_outlined,
                                  color: Colors.blue, size: 22.sp),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          // if (entries.length > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Container(
                                width: 130.w,
                                child: Text(
                                  'View Report',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Container(
                                height: 30.h,
                                alignment: Alignment.center,
                                child: IconButton(
                                    onPressed: () {
                                      getGroupReport(false);
                                    },
                                    icon: const Icon(
                                      Icons.file_copy,
                                      color: Colors.blue,
                                    )),
                              ),
                              Container(
                                height: 30.h,
                                alignment: Alignment.center,
                                child: IconButton(
                                  onPressed: () async {
                                    getGroupReport(true);
                                  },
                                  icon: const Icon(
                                    Icons.download,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          //SizedBox(height: 5.h),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Additional information container
                  Card(
                    elevation: 2,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    shadowColor: Color(0xFFD3D3D3),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(Icons.calendar_month_outlined,
                                  color: Colors.lightBlue, size: 22.sp),

                              // Schedule Date Text
                              Text(
                                scheduleDate ?? 'N/A',
                                style: TextStyle(
                                    color: Colors.black, fontSize: 11.sp),
                              ),

                              SizedBox(width: 80.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: iSampleNo
                                      .split(', ')
                                      .map((number) => Text(
                                    number,
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp),
                                  ))
                                      .toList(),
                                ),
                              ),

                              Icon(Icons.stacked_bar_chart,
                                  color: Colors.lightBlue, size: 22.sp),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Icon(Icons.alarm,
                                  color: Colors.lightBlue, size: 22.sp),
                              SizedBox(width: 8.sp),
                              Text(
                                  (widget.data.scheduleTime != null &&
                                      widget.data.scheduleTime!.isNotEmpty)
                                      ? (widget.data.scheduleTime!
                                      .substring(0, 5))
                                      : 'N/A',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 11.sp)),
                              SizedBox(width: 110.sp),
                              Text('Test Info',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 11.sp)),
                              Spacer(),
                              InkWell(
                                  onTap: () {
                                    alert(context);
                                  },
                                  child: Icon(Icons.info_outlined,
                                      color: Colors.lightBlue, size: 22.sp)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (entries.isNotEmpty)
                    Column(
                      children: [
                        SizedBox(height: 16.h),
                        Container(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Test Details',
                            textAlign: TextAlign.left,
                            style:
                            TextStyle(color: Colors.black, fontSize: 18.sp),
                          ),
                        ),
                        SizedBox(height: 8.h),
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
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 0.w),
                            child: Column(
                              children: <Widget>[
                                SizedBox(
                                  //height: 150.h,
                                  child: Table(
                                    border: TableBorder(
                                      horizontalInside: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      left: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      right: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      top: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      bottom: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                    ),
                                    columnWidths: {
                                      0: FixedColumnWidth(60.0.w),
                                      1: FixedColumnWidth(85.0.w),
                                      2: FixedColumnWidth(120.0.w),
                                      3: FixedColumnWidth(60.0.w),
                                    },
                                    children: [
                                      // Header Row
                                      TableRow(
                                        decoration: BoxDecoration(
                                            color: Colors.lightBlue[50]),
                                        children: [
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Sample Type',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Test Name',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Sample Status',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'View report',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      // Data Rows
                                      ...List.generate(entries.length, (index) {
                                        final entry = entries[index];
                                        return TableRow(children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 8.0, bottom: 8.0),
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: SvgPicture.asset(
                                                imageSetSampleType(
                                                    entry.sampleType),
                                                height: 24,
                                                width: 24,
                                              ) /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 8.0, bottom: 8.0),
                                            child: Container(
                                              // height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                entry.sampleName,
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 22.0, bottom: 8.0),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                              children: [
                                                // Status icon before the switch
                                                if (entry.isCollected)
                                                  Icon(
                                                    entry.sampleStatusIcon,
                                                    color: Colors.black,
                                                    size: 15.sp,
                                                  ),
                                                SizedBox(width: 4.w),
                                                /* // Toggle Switch
                                          Transform.scale(
                                            scale: 0.8, // Adjust size here
                                            child: Switch(
                                              value: entry.isCollected,
                                              onChanged: (value) => {
                                                if (!entry.isAlreadyCollected)
                                                  {_toggleSwitch(index, value)}
                                              },
                                              activeColor: Colors.white,
                                              activeTrackColor: Colors.lightGreen,
                                              inactiveThumbColor: Colors.white,
                                              inactiveTrackColor: Colors.grey,
                                            ),
                                          ),
                                          SizedBox(width: 4.w),
                                          // Status text with BoxDecoration

                                          */
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 8.w,
                                                      vertical: 4.h),
                                                  decoration: BoxDecoration(
                                                    color: entry.isCollected
                                                        ? Colors.lightGreen[50]
                                                        : Color(0xffececec),
                                                    borderRadius:
                                                    BorderRadius.circular(12),
                                                  ),
                                                  child: Text(
                                                    entry.isCollected
                                                        ? 'Collected'
                                                        : 'Not Yet',
                                                    style: TextStyle(
                                                      color: entry.isCollected
                                                          ? Colors.green[900]
                                                          : Colors.black,
                                                      fontSize: 10.sp,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 8.0, bottom: 8.0),
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: IconButton(
                                                  onPressed: () {
                                                    _viewPdf(
                                                        entry._oReport.sUrl ??
                                                            '');
                                                  },
                                                  icon: const Icon(
                                                    Icons.file_copy,
                                                    color: Colors.blue,
                                                  )),
                                            ),
                                          ),
                                        ]);
                                      }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (widget.data.oProfileData != null &&
                      widget.data.oProfileData!.isNotEmpty)
                    Column(
                      children: [
                        SizedBox(height: 16.h),
                        Container(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Profile Details',
                            textAlign: TextAlign.left,
                            style:
                            TextStyle(color: Colors.black, fontSize: 18.sp),
                          ),
                        ),
                        SizedBox(height: 8.h),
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
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 0.w),
                            child: Column(
                              children: <Widget>[
                                SizedBox(
                                  //height: 150.h,
                                  child: Table(
                                    border: TableBorder(
                                      horizontalInside: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      left: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      right: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      top: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                      bottom: BorderSide(
                                          color: Color(0xffececec), width: 1.5.w),
                                    ),
                                    columnWidths: {
                                      0: FixedColumnWidth(60.0.w),
                                      1: FixedColumnWidth(85.0.w),
                                      2: FixedColumnWidth(120.0.w),
                                      3: FixedColumnWidth(60.0.w),
                                    },
                                    children: [
                                      // Header Row
                                      TableRow(
                                        decoration: BoxDecoration(
                                            color: Colors.lightBlue[50]),
                                        children: [
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Profile ID',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Profile Name',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Report',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              height: 50.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'View Test',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      // Data Rows
                                      ...List.generate(
                                          widget.data.oProfileData?.length ?? 0,
                                              (index) {
                                            final profile =
                                            widget.data.oProfileData![index];
                                            final testNames = profile.aTests
                                                ?.map((test) => test.sTestName)
                                                .join(", ") ??
                                                '';
                                            return TableRow(children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 8.0),
                                                child: Container(
                                                  height: 50.h,
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    profile.profileId?.toString() ??
                                                        '',
                                                    style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 10.sp),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 8.0),
                                                child: Container(
                                                  //  height: 50.h,
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    profile.profileName ?? '',
                                                    style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 10.sp),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 8.0),
                                                child: Container(
                                                  height: 50.h,
                                                  alignment: Alignment.center,
                                                  child: IconButton(
                                                    onPressed: () {
                                                      final url = profile
                                                          .aProfileReport?.sUrl ??
                                                          '';
                                                      // if (url.isNotEmpty) {
                                                      _viewPdf(url);
                                                      //  }
                                                    },
                                                    icon: Icon(Icons.file_copy,
                                                        color: Colors.blue),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 8.0),
                                                child: Container(
                                                  height: 50.h,
                                                  alignment: Alignment.center,
                                                  child: IconButton(
                                                    onPressed: () {
                                                      _showProfileTestDetails(
                                                          context, profile);
                                                    },
                                                    icon: SvgPicture.asset(
                                                      'assets/images/icons_play.svg',
                                                      height: 24,
                                                      width: 24,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ]);
                                          }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                  SizedBox(height: 16.h),
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Bill Details (₹)',
                      textAlign: TextAlign.left,
                      style: TextStyle(color: Colors.black, fontSize: 18.sp),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Card(
                    elevation: 2,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    shadowColor: Color(0xFFD3D3D3),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: SizedBox(
                      //height: 150.h,
                      child: Table(
                        border: TableBorder(
                          horizontalInside:
                          BorderSide(color: Color(0xffececec), width: 1.5.w),
                          left:
                          BorderSide(color: Color(0xffececec), width: 1.5.w),
                          right:
                          BorderSide(color: Color(0xffececec), width: 1.5.w),
                          top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                          bottom:
                          BorderSide(color: Color(0xffececec), width: 1.5.w),
                        ),
                        columnWidths: {
                          0: FixedColumnWidth(65.0.w),
                          1: FixedColumnWidth(65.0.w),
                          2: FixedColumnWidth(65.0.w),
                          3: FixedColumnWidth(65.0.w),
                          4: FixedColumnWidth(65.0.w),
                        },
                        children: [
                          // Header Row
                          TableRow(
                            decoration:
                            BoxDecoration(color: Colors.lightBlue[50]),
                            children: [
                              Center(
                                child: Container(
                                  height: 50.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Total',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 50.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Discount',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 50.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Net',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 50.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Paid',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  height: 50.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Pending',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Data Rows
                          TableRow(children: [
                            Center(
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.data.oBill?.iGrandAmount.toString() ??
                                      '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ) /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/,
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.data.oBill?.iDiscount.toString() ?? '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ) /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/,
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.data.oBill?.iNetAmount.toString() ?? '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ) /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/,
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.data.oBill?.iTotalPaidAmount
                                      .toString() ??
                                      '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.data.oBill?.iPendingAmount.toString() ??
                                      '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  dynamic alert(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Row(
            children: [
              Spacer(),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.close),
              )
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Test List
                  if (widget.data.oTestData != null &&
                      widget.data.oTestData!.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Test List",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListView.builder(
                      itemCount: widget.data.oTestData?.length ?? 0,
                      shrinkWrap: true,
                      physics:
                      NeverScrollableScrollPhysics(), // Prevent inner scrolling
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          leading: Text(
                            '${index + 1}.',
                            style: TextStyle(color: Colors.black, fontSize: 15),
                          ),
                          title: Text(
                            widget.data.oTestData?[index].sTestName ?? '',
                            style: TextStyle(color: Colors.green, fontSize: 15),
                          ),
                        );
                      },
                    ),
                  ],

                  // Profile Test List
                  if (widget.data.oProfileData != null &&
                      widget.data.oProfileData!.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Profile Test List",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListView.builder(
                      itemCount: widget.data.oProfileData?.length ?? 0,
                      shrinkWrap: true,
                      physics:
                      NeverScrollableScrollPhysics(), // Prevent inner scrolling
                      itemBuilder: (BuildContext context, int index) {
                        final profile = widget.data.oProfileData?[index];
                        return ListTile(
                          leading: Text(
                            '${index + 1}.',
                            style: TextStyle(color: Colors.black, fontSize: 15),
                          ),
                          title: Text(
                            profile?.profileName ?? '',
                            style: TextStyle(color: Colors.green, fontSize: 15),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void alert_1() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: new Text('Test List'),
            content: Container(
              //   width: double.maxFinite,
              child: Column(
                // mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ListView.builder(
                        itemCount: widget.data.oTestData?.length ?? 0,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTile(
                              leading: const Icon(Icons.list),
                              /*trailing:  Text(
                          widget.data.oTestData?[index].sTestName??'',
                          style: TextStyle(color: Colors.green, fontSize: 15),
                        ),*/
                              title: Text(
                                  widget.data.oTestData?[index].sTestName ?? '',
                                  style: TextStyle(
                                      color: Colors.green, fontSize: 15)));
                        }),
                  ]),
            ),
          );
        });
  }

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

  _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _viewPdf(String url) {
    if (url != '') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PDFViewerScreen(filePath: url), // Update with your PDF path
        ),
      );
    } else {
      Utils.showToastMessage('Report not found');
    }
  }
}

class TestDetailsEntry {
  final IconData sampleTypeIcon;
  final String sampleType;
  final String sampleName;
  final IconData sampleStatusIcon;
  final int id;
  bool isCollected;
  bool isAlreadyCollected;
  OSampleData _sampleData;
  OReport _oReport;

  TestDetailsEntry(
      this.sampleTypeIcon,
      this.sampleName,
      this.sampleStatusIcon,
      this.id,
      this.isCollected,
      this.sampleType,
      this.isAlreadyCollected,
      this._sampleData,
      this._oReport);
}
