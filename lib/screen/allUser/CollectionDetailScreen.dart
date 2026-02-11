import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:medixcel_test_pro360/screen/receptionists/add_workorder.dart';

import 'dart:io' as io;
import 'dart:convert';

import '../../Database/Phlebotomist/TestDetailsRequestDB.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../controller/sample_collection_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../model/sample_collection/payment_collection_response.dart';
import '../../model/sample_collection/sample_collection_data.dart';
import '../../model/workorder/PaymentModel.dart';

class CollectionDetailScreen extends StatefulWidget {
  /* final String name;
  final int id;*/
  final Data_Sample data;

  CollectionDetailScreen({required this.data /*, required this.id*/});

  @override
  _PatientDetailScreenState createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<CollectionDetailScreen> {
  List<Map<String, dynamic>> uploadedDetailsList = [];
  final List<TestDetailsEntry> entries = [];
  String? barcodeValue;
  List<ASamplesImages> _getSampleImages() {
    return (widget.data.oSampleData
                ?.expand((sample) => sample.aSamplesImages ?? [])
                .toList() ??
            [])
        .cast<ASamplesImages>();
  }

  bool _isLoading = true;

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });

    await _initializeData();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _initializeData() async {
    // Construct the address string
    address = '${widget.data.oPatient?.sAddress ?? ''}'
        '${(widget.data.oPatient?.sAddress?.isNotEmpty ?? false) && (widget.data.oPatient?.sCity?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCity ?? ''}'
        '${(widget.data.oPatient?.sCity?.isNotEmpty ?? false) && (widget.data.oPatient?.sState?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sState ?? ''}'
        '${(widget.data.oPatient?.sState?.isNotEmpty ?? false) && (widget.data.oPatient?.sCountry?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCountry ?? ''}';

    // Reset the entries and other data
    entries.clear();
    sampleTypes.clear();
    iSampleNo = '';
    updateConfirmed = true;

    // Populate entries based on sample data
    if (widget.data.oSampleData != null) {
      String str = '';
      List<String> sampleNumbers = [];

      for (var _element in widget.data.oSampleData!) {
        str = _element.iSampleNo ?? '';
        if (str.isNotEmpty) {
          sampleNumbers.add(str);
        }

        // Add test details to entries
        sampleTypes.add(_element.sTestName ?? '');
        bool sampleCollected = _element.bIsCollected == '1';
        entries.add(TestDetailsEntry(
          Icons.water_drop_outlined,
          _element.sTestName ?? '',
          Icons.science_rounded,
          1,
          sampleCollected,
          _element.sSampleType ?? '',
          sampleCollected,
          _element,
        ));

        iSampleNo = sampleNumbers.join(', ');
      }
    }

    // Format schedule date if available
    if (widget.data.scheduleDate != null) {
      DateTime tempDate =
          DateFormat("yyyy-MM-dd").parse(widget.data.scheduleDate!);
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      scheduleDate = formatter.format(tempDate);
    }

    // Check if any sample is already collected
    for (var sample in entries) {
      if (sample.isAlreadyCollected == true) {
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
    await _fetchPaymentDetails();
  }

  List<XFile?> uploadedImages = [];
  int imgIndex = 0; // Maintain the index of the selected image
  String? selectedSampleType;
  List<String> sampleTypes = [/*'Select Sample Type', 'Blood Draw', 'Urine'*/];
  bool updateConfirmed = false; // Track if the update button has been pressed
  PaymentModel paymentModel = PaymentModel();
  List<PaymentMode> paymentModes = [];
  PaymentMode? selectedPaymentMode;
  final TextEditingController _amountController = TextEditingController();
  TextEditingController verificationNoteController = TextEditingController();
  //TextEditingController barcodeController = TextEditingController();

  // final ImagePicker _picker = ImagePicker();
  /*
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

   */

  void _viewImage(XFile image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.all(28.0),
        // Remove default padding around the dialog
        child: ClipRect(
          child: Image.file(
            File(image.path),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  void updateList(int val) {
    Navigator.of(context).pop(val);
  }

  void _toggleSwitch(int index, bool value) {
    setState(() {
      entries[index].isCollected = value;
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
  @override
  void initState() {
    super.initState();

    // Construct the address string
    address = '${widget.data.oPatient?.sAddress ?? ''}'
        '${(widget.data.oPatient?.sAddress?.isNotEmpty ?? false) && (widget.data.oPatient?.sCity?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCity ?? ''}'
        '${(widget.data.oPatient?.sCity?.isNotEmpty ?? false) && (widget.data.oPatient?.sState?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sState ?? ''}'
        '${(widget.data.oPatient?.sState?.isNotEmpty ?? false) && (widget.data.oPatient?.sCountry?.isNotEmpty ?? false) ? ', ' : ''}'
        '${widget.data.oPatient?.sCountry ?? ''}';

    // Populate entries based on sample data
    if (widget.data.oSampleData != null) {
      String str = '';
      List<String> sampleNumbers = [];

      for (var _element in widget.data.oSampleData!) {
        str = _element.iSampleNo ?? '';
        if (str.isNotEmpty) {
          sampleNumbers.add(str);
        }
        print('Sample type - ${_element.sSampleType}');
        // Add test details to entries
        sampleTypes.add(_element.sTestName ?? '');
        bool sampleCollected = _element.bIsCollected == '1';
        entries.add(TestDetailsEntry(
          Icons.water_drop_outlined,
          _element.sTestName ?? '',
          Icons.science_rounded,
          1,
          sampleCollected,
          _element.sSampleLabel ?? '',
          sampleCollected,
          _element,
        ));

        iSampleNo = sampleNumbers.join(', ');
      }
    }

    sampleTypes = sampleTypes.toSet().toList();

    // Format schedule date if available
    if (widget.data.scheduleDate != null) {
      DateTime tempDate =
          DateFormat("yyyy-MM-dd").parse(widget.data.scheduleDate!);
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      scheduleDate = formatter.format(tempDate);
    }

    // Check if any sample is already collected
    for (var sample in entries) {
      if (sample.isAlreadyCollected == true) {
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
    _fetchPaymentDetails();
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
                              if (currentSampleType != value) {
                                setStateSb(() {
                                  currentSampleType =
                                      value; // Update current sample type
                                });
                              }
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
                              barcodeValue = barcodeController.text;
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
                      'Patient Details',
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
          child: RefreshIndicator(
            color: Colors.blue,
            backgroundColor: Colors.white,
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              child: Container(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Column(
                    children: [
                      // Patient details container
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
                          // height: 160.h,
                          /*decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue, width: 1.w),
                            borderRadius: BorderRadius.circular(4.0),
                            color: Colors.white,
                          ),*/
                          child: Padding(
                            padding:
                                EdgeInsets.only(left: 5.w, right: 5.w, top: 5.w),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 130.w,
                                      child: Text(
                                        widget.data.oPatient?.sPatientName ??
                                            'N/A',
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
                                SizedBox(height: 8.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                    InkWell(
                                      onTap: () {
                                        var number =
                                            widget.data.oPatient?.sMobile ??
                                                'N/A';
                                        if (number != 'N/A') {
                                          Utils.launchCaller(
                                              widget.data.oPatient!.sMobile!);
                                        } else {
                                          Utils.showToastMessage(
                                              'Invalid mobile number');
                                        }
                                      },
                                      child: Text(
                                        widget.data.oPatient?.sMobile ?? 'N/A',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 11.sp,
                                            decoration: TextDecoration.underline),
                                      ),
                                    ),
                                    InkWell(
                                        onTap: () {
                                          var number =
                                              widget.data.oPatient?.sMobile ??
                                                  'N/A';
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
                                SizedBox(height: 0.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                              ],
                            ),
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
                          side: new BorderSide(
                              color: Color(0xFFD3D3D3), width: 0.5),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Container(
                          /*decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue, width: 1.w),
                            borderRadius: BorderRadius.circular(4.0),
                            color: Colors.white,
                          ),*/
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: 5.w, right: 5.w, top: 5.w, bottom: 5.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                                widget.data.scheduleTime!
                                                    .isNotEmpty)
                                            ? (widget.data.scheduleTime!
                                                .substring(0, 5))
                                            : 'N/A',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 11.sp)),
                                    SizedBox(width: 110.sp),
                                    Text('Test Info',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 11.sp)),
                                    Spacer(),
                                    InkWell(
                                        onTap: () {
                                          alert(context);
                                        },
                                        child: Icon(Icons.info_outlined,
                                            color: Colors.lightBlue,
                                            size: 22.sp)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),
                      Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Sample Details',
                          textAlign: TextAlign.left,
                          style: TextStyle(color: Colors.black, fontSize: 18.sp),
                        ),
                      ),
                      SizedBox(height: 8.h),

                      Container(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 0.w),
                          child: Card(
                            elevation: 2,
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            shadowColor: Color(0xFFD3D3D3),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: new BorderSide(
                                  color: Color(0xFFD3D3D3), width: 0.5),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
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
                                      1: FixedColumnWidth(60.0.w),
                                      2: FixedColumnWidth(210.0.w),
                                    },
                                    children: [
                                      // Header Row
                                      TableRow(
                                        decoration:
                                            BoxDecoration(color: Colors.white),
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
                                        ],
                                      ),
                                      // Data Rows
                                      ...List.generate(entries.length, (index) {
                                        final entry = entries[index];
                                        return TableRow(children: [
                                          Center(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  top: 10.0,
                                                  bottom:
                                                      10.0), // Adds padding to top and bottom
                                              child: Container(
                                                // height: 50.h,
                                                alignment: Alignment.center,
                                                child: SvgPicture.asset(
                                                  imageSetSampleType(
                                                      entry.sampleType),
                                                  height: 24,
                                                  width: 24,
                                                ) /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  top: 10.0,
                                                  bottom:
                                                      10.0), // Adds padding to top and bottom
                                              child: Container(
                                                //height: 50.h,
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
                                          ),
                                          Center(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                // Status icon before the switch
                                                if (entry.isCollected)
                                                  Icon(
                                                    entry.sampleStatusIcon,
                                                    color: Colors.black,
                                                    size: 15.sp,
                                                  ),
                                                SizedBox(width: 4.w),
                                                // Toggle Switch
                                                Transform.scale(
                                                  scale: 0.8, // Adjust size here
                                                  child: Switch(
                                                    value: entry.isCollected,
                                                    onChanged: (value) => {
                                                      if (!entry
                                                          .isAlreadyCollected)
                                                        {
                                                          _toggleSwitch(
                                                              index, value)
                                                        }
                                                    },
                                                    activeColor: Colors.white,
                                                    activeTrackColor:
                                                        Colors.lightGreen,
                                                    inactiveThumbColor:
                                                        Colors.white,
                                                    inactiveTrackColor:
                                                        Colors.grey,
                                                  ),
                                                ),
                                                SizedBox(width: 4.w),
                                                // Status text with BoxDecoration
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
                                        ]);
                                      }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Add this below the existing code for Test Details
                      SizedBox(height: 16.h),
          /*
                      Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Bill Details',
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
                                BoxDecoration(color: Colors.white),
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
                                      widget.data.oBill?.iGrandAmount.toString()??'',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    )*/ /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/ /*,
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 50.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      widget.data.oBill?.iDiscount.toString()??'',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    )*/ /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/ /*,
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 50.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      widget.data.oBill?.iNetAmount.toString()??'',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    )*/ /*Icon(entry.sampleTypeIcon, color: Colors.red, size: 15.sp)*/ /*,
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 50.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      widget.data.oBill?.iTotalPaidAmount.toString()??'',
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
                                      widget.data.oBill?.iPendingAmount.toString()??'',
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
                      ),*/
                      if (!_alreadyCompeted() &&
                          ((widget.data.oBill?.iPendingAmount ?? 0) > 0))
                        Container(
                          padding: EdgeInsets.only(top: 20),
                          child: Column(
                            children: [
                              _buildRow(
                                'Payment Mode',
                                DropdownButtonFormField<PaymentMode>(
                                  hint: Text(
                                    'Select Payment Mode',
                                    style: TextStyle(fontSize: 11.sp),
                                  ),
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.grey),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.grey),
                                    ),
                                    // Show the cross icon when a value is selected
                                    suffixIcon: selectedPaymentMode != null
                                        ? IconButton(
                                            icon: Icon(Icons.close, size: 15.sp),
                                            onPressed: () {
                                              setState(() {
                                                selectedPaymentMode =
                                                    null; // Reset the selected payment mode
                                              });
                                            },
                                          )
                                        : null, // Show no icon when no value is selected
                                  ),
                                  items: paymentModes.map((paymentMode) {
                                    return DropdownMenuItem<PaymentMode>(
                                      value: paymentMode,
                                      child: Container(
                                        height: 20.h,
                                        child: Text(
                                          paymentMode.paymentMode,
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: selectedPaymentMode == null
                                      ? (value) {
                                          setState(() {
                                            selectedPaymentMode = value;
                                          });
                                        }
                                      : null, // Disable the dropdown when a value is selected
                                  value: selectedPaymentMode,
                                  isExpanded: true,
                                ),

                                50.h, // Set the height of the row
                              ), // Space between Test Details and new section
                              SizedBox(height: 10.h),

                              _buildRow('Amount', StatefulBuilder(
                                builder: (context, setState) {
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          style: TextStyle(fontSize: 11.sp),
                                          controller:
                                              _amountController, // Use the existing controller
                                          keyboardType: TextInputType
                                              .number, // Show numeric keyboard
                                          onChanged: (value) {},
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Colors.grey, width: 1.0),
                                            ),
                                            contentPadding: EdgeInsets.symmetric(
                                                vertical: 12.0.sp,
                                                horizontal: 16.0),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ), 45.h),
                              SizedBox(height: 10.h),

                              Row(
                                children: [
                                  // SVG Image
                                  SvgPicture.asset(
                                    'assets/images/addNote.svg',
                                    width: 30.w,
                                    height: 30.h,
                                    color: Colors.pink,
                                  ),
                                  SizedBox(width: 10.w),
                                  // Space between image and text field

                                  Container(
                                    width: 160.w,
                                    child: TextField(
                                      keyboardType: TextInputType.multiline,
                                      minLines: 1,
                                      maxLines: 10,
                                      controller: verificationNoteController,
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 10.sp),
                                      decoration: InputDecoration(
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(20.0),
                                          borderSide: BorderSide(
                                              width: 1, color: Colors.pink),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(20.0),
                                          borderSide: BorderSide(
                                              width: 1, color: Colors.pink),
                                        ),
                                        filled: true,
                                        hintStyle: TextStyle(
                                            color: Colors.pink, fontSize: 10.sp),
                                        hintText: "Add payment collection note",
                                        fillColor: Colors.white70,
                                      ),
                                    ),
                                  ),

                                  // SizedBox(width: 20.w),
                                  // Space between text field and button
                                  // Elevated Button for approving result
                                  /*Container(
                                  width: 100.w, // Set your desired width
                                  height: 30.h, // Set your desired height
                                  decoration: BoxDecoration(
                                    color: Colors.green, // Background color
                                    borderRadius:
                                    BorderRadius.circular(20), // Rounded corners
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    // Make the container material transparent
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      // Ensure the ripple effect is also rounded
                                      onTap: _onTapSave,
                                      // Action when tapped
                                      child: Center(
                                        child: Text(
                                          'Save Amount',
                                          style: TextStyle(
                                              color: Colors.white, fontSize: 10.sp),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),*/
                                ],
                              ),
                            ],
                          ),
                        ),

                      if (!_alreadyCompeted())
                        Container(
                          width: 330.w,
                          height: (uploadedImages.length > 0) ? 150.h : 45,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(2.0)),
                          ),
                          child: Column(
                            children: [
                              (uploadedImages.length > 0)
                                  ? Expanded(
                                      child: GridView.builder(
                                        scrollDirection: Axis.horizontal,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 1,
                                          childAspectRatio: 1.0,
                                        ),
                                        itemCount: uploadedImages.length,
                                        itemBuilder: (context, imgIndex) {
                                          final image = uploadedImages[imgIndex];
                                          if (image == null) {
                                            return Container(); // Handle the case when the image is null
                                          }
                                          return Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Stack(
                                              alignment: Alignment.topCenter,
                                              children: [
                                                Container(
                                                  width: 70.w,
                                                  height: 60.h,
                                                  decoration: BoxDecoration(
                                                    color: Colors.lightBlue[50],
                                                    borderRadius:
                                                        BorderRadius.only(
                                                      topLeft:
                                                          Radius.circular(30),
                                                      topRight:
                                                          Radius.circular(30),
                                                      bottomLeft:
                                                          Radius.circular(30),
                                                      bottomRight:
                                                          Radius.circular(30),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 0.h,
                                                  child: Container(
                                                    padding: EdgeInsets.all(4),
                                                    child: Text(
                                                      '${imgIndex + 1}',
                                                      style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.blue),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 30.h,
                                                  child: Container(
                                                    width: 50.w,
                                                    height: 40.h,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              1.sp),
                                                      image: DecorationImage(
                                                        image: FileImage(
                                                            File(image.path)),
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 50.h,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.center,
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(
                                                            Icons.visibility,
                                                            color: Colors.blue,
                                                            size: 20.sp),
                                                        onPressed: () {
                                                          _viewImage(image);
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : Container(),
                              Container(
                                height: 45,
                                width: 330,
                                decoration: BoxDecoration(
                                  color: Colors.pink[100],
                                  borderRadius: BorderRadius.vertical(
                                      bottom: Radius.circular(2.0)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(right: 150),
                                      child: Icon(Icons.image_outlined,
                                          color: Colors.pink[700], size: 30),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(right: 30),
                                      child: ElevatedButton(
                                        onPressed: _pickImage,
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: Size(50, 30),
                                          backgroundColor: Colors.pink[700],
                                        ),
                                        child: Text(
                                          'Take Image',
                                          style: TextStyle(
                                              color: Colors.white, fontSize: 9),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 8.h),
                      //collect Sample Test
                      /*
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 40.w,
                            height: 40.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: Colors.blue, width: 1.w),
                            ),
                            child: Icon(
                              Icons.play_arrow_outlined,
                              color: Colors.blue,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Collect Test Sample',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                  */

                      if (_anySwitchOn() && !_alreadyCompeted())
                        Container(
                          child: ElevatedButton(
                            onPressed: () {
                              if (_amountController.text.isNotEmpty) {
                                int textamount =
                                    int.parse(_amountController.text);
                                num pendingamount =
                                    widget.data.oBill?.iPendingAmount ?? 0;

                                if (_amountController.text.isNotEmpty &&
                                    selectedPaymentMode?.paymentModeID == null) {
                                  Utils.showToastMessage('Select Payment Mode');
                                } else if (pendingamount < textamount) {
                                  Utils.showToastMessage(
                                      'The entered amount is not greater than the pending amount.');
                                } else {
                                  saveSampleCollectionData();
                                }
                              } else {
                                saveSampleCollectionData();
                              }
                              /*setState(() {
                                updateConfirmed = true; // Change state on button press
                              });*/
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.blue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    1.0), // Adjust the radius
                              ),
                            ),
                            child: Text(
                              'Update',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        )
                      else if (updateConfirmed) // Render your custom column when updated
                        Column(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white, // Background color
                                border: Border.all(
                                    color: Colors.green,
                                    width: 2.w), // Green border
                              ),
                              child: Icon(
                                Icons.check,
                                color:
                                    Colors.green, // Change icon color if desired
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Test Sample Collected',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        )
                      else if (!_alreadyCompeted()) // Render the default option
                        Column(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border:
                                    Border.all(color: Colors.blue, width: 1.w),
                              ),
                              child: Icon(
                                Icons.play_arrow_outlined,
                                color: Colors.blue,
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Collect Test Sample',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),

                      SizedBox(height: 10.h),
                      buildImageContainer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, Widget widget, double height) {
    return Row(
      children: [
        Container(
          height: height,
          width: 120.w, // Fixed width for the label
          child: Text(label, style: TextStyle(fontSize: 11.sp)),
        ),
        SizedBox(width: 10.sp),
        Expanded(child: Container(height: height, child: widget)),
      ],
    );
  }

  Widget buildImageContainer() {
    List<ASamplesImages> sampleImages = _getSampleImages();

    if (sampleImages.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        //  border: Border.all(color: Colors.blue, width: 1.w),
        borderRadius: BorderRadius.circular(4.0),
        color: Colors.white,
      ),
      padding: EdgeInsets.all(8.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 1,
        ),
        itemCount: sampleImages.length,
        itemBuilder: (context, index) {
          return buildImageItem(sampleImages[index]);
        },
      ),
    );
  }

  Widget buildImageItem(ASamplesImages image) {
    return InkWell(
      onTap: () {
        _viewImageNetwork(image);
      },
      child: Container(
          /*   width: 10.sp,
        height: 10.sp,
        decoration: BoxDecoration(
          color: Colors.lightBlue[50],
          borderRadius: BorderRadius.circular(50),*/
          // ),
          child: Padding(
        padding: EdgeInsets.all(8),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 70.w,
              height: 60.h,
              decoration: BoxDecoration(
                color: Colors.lightBlue[50],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
            Positioned(
              top: 0.h,
              child: Container(
                padding: EdgeInsets.all(4),
                child: Text(
                  '${imgIndex + 1}',
                  style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue),
                ),
              ),
            ),
            Positioned(
              top: 30.h,
              child: Container(
                width: 50.w,
                height: 40.h,
                child: Image.network(
                  image.url ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.broken_image,
                        size: 50.sp, color: Colors.grey);
                  },
                ),
              ),
            ),
            Positioned(
              top: 50.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon:
                        Icon(Icons.visibility, color: Colors.blue, size: 20.sp),
                    onPressed: () {
                      _viewImageNetwork(image);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      )

          /* Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 70.w,
              height: 60.h,
              child: Image.network(
                image.url ?? '',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.broken_image, size: 50.sp, color: Colors.grey);
                },
              ),
            ),
            Positioned(
              top: 10.h,
              child: Container(
                padding: EdgeInsets.all(4),
                child: Text(
                  '${imgIndex + 1}',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
            ),
            Positioned(
              bottom: 0.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.visibility, color: Colors.blue, size: 20.sp),
                    onPressed: () {
                      _viewImageNetwork(image);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),*/
          ),
    );
  }

  void _viewImageNetwork(ASamplesImages image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          children: [
            Container(
              width:
                  MediaQuery.of(context).size.width * 0.8, // Set dialog width
              child: ClipRect(
                child: Image.network(
                  image.url ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.broken_image,
                        size: 50.sp, color: Colors.grey);
                  },
                ),
              ),
            )
          ],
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
                Text("Test List",
                    style: TextStyle(color: Colors.black, fontSize: 18)),
                Spacer(),
                InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(Icons.close))
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                  itemCount: widget.data.oTestData?.length ?? 0,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                        leading: Text('${index + 1}.',
                            style:
                                TextStyle(color: Colors.black, fontSize: 15)),
                        /*trailing:  Text(
                          widget.data.oTestData?[index].sTestName??'',
                          style: TextStyle(color: Colors.green, fontSize: 15),
                        ),*/
                        title: Text(
                            widget.data.oTestData?[index].sTestName ?? '',
                            style:
                                TextStyle(color: Colors.green, fontSize: 15)));
                  }),
            ),
          );
        });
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

  Future<void> saveSampleCollectionData() async {
    bool issubmited = false;

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    final String formatted = formatter.format(now);
    String formattedTime = DateFormat('HH:mm:ss').format(now);

    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');
    List<Map<String, dynamic>> testsamples = [];

    if (await Utils.isConnected()) {
      _onLoading();
      for (var sampledate in (entries)) {
        if (sampledate.isAlreadyCollected == false &&
            sampledate.isCollected == true) {
          Map<String, dynamic> data = {};
          if (uploadedDetailsList != null) {
            String img64 = '';
            String barcodeValue = '';

            for (var _element in (uploadedDetailsList)) {
              final Map<String, dynamic> uploadedDetails = _element;
              if (_element['sample_type'] == sampledate.sampleName) {
                final bytes = io.File(_element['image_path']).readAsBytesSync();
                img64 = base64Encode(bytes);
                barcodeValue = _element['barcode'];
              }
            }

            if (img64 != '') {
              data = {
                "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                "sample_data": {
                  "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                  "sSampleLabel": sampledate._sampleData.sTestName,
                  "sSampleCollectionDate": formatted,
                  "sSampleCollectionTime": formattedTime,
                  "sExternalAccessionNo": barcodeValue,
                  "sample_image": [
                    {
                      "uploadType": "sample_image",
                      "photo": {"contentType": "image/jpg", "data": img64}
                    }
                  ]
                },
                "oPayment": {
                  "schedule_id": widget.data.scheduleId,
                  "aPaymentDetails": {
                    "iPaymentModeID": selectedPaymentMode?.paymentModeID ?? '',
                    "iPayAmount": _amountController.text,
                    "sPaymentNotes": verificationNoteController.text
                  }
                }
              };
            } else {
              data = {
                "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                "sample_data": {
                  "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                  "sSampleLabel": sampledate._sampleData.sTestName,
                  "sSampleCollectionDate": formatted,
                  "sSampleCollectionTime": formattedTime,
                  "sExternalAccessionNo": barcodeValue,
                  "sample_image": {}
                },
                "oPayment": {
                  "schedule_id": widget.data.scheduleId,
                  "aPaymentDetails": {
                    "iPaymentModeID": selectedPaymentMode?.paymentModeID ?? '',
                    "iPayAmount": _amountController.text,
                    "sPaymentNotes": verificationNoteController.text
                  }
                }
              };
              print("iSampleRequestID$data");
              print('Barcode Value: $barcodeValue');
            }
          } else {
            data = {
              "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
              "sample_data": {
                "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                "sSampleLabel": sampledate._sampleData.sTestName,
                "sSampleCollectionDate": formatted,
                "sSampleCollectionTime": formattedTime,
                "sExternalAccessionNo": barcodeValue,
                "sample_image": {}
              },
              "oPayment": {
                "schedule_id": widget.data.scheduleId,
                "aPaymentDetails": {
                  "iPaymentModeID": selectedPaymentMode?.paymentModeID ?? '',
                  "iPayAmount": _amountController.text,
                  "sPaymentNotes": verificationNoteController.text
                }
              }
            };
          }

          testsamples.add(data);
        } else {
          //Navigator.pop(context);
          // Utils.showToastMessage('Already Collected');
        }
      }

      final box = GetStorage();
      String token = (box.read('token') ?? '');

      sampleCollectionController searchPatientController =
          sampleCollectionController();
      try {
        final response = await searchPatientController
            .insertSampleCollectionBulk(testsamples, token);

        if (response != null && response.statusCode == 200) {
          if (response?.data['success'] != null &&
              response?.data['success'] == true) {
            issubmited = true;
            Utils.showToastMessage('Sample submitted successfully');
          } else {
            String errorMessage = response?.data['message'] ?? '';
            Utils.showToastMessage(errorMessage);
          }

          //Navigator.pop(context);
          setState(() {
            updateConfirmed = true; // Change state on button press
          });
        } else {
          // Navigator.pop(context);
          String errorMessage = response?.data['message'] ?? '';
          Utils.showToastMessage(errorMessage);
        }

        setState(() {
          //isLoading = false;
          // Start loading
        });
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        Navigator.pop(context);
        // Navigator.pop(context);
        setState(() {
          /*isLoading = false;
          loadmoreFlag = false;*/
        });
      }

      if (issubmited) {
        Navigator.of(context).pop(1);
      }

      // }
    } else {
      try {
        _onLoading();

        for (var sampledate in (entries)) {
          if (sampledate.isAlreadyCollected == false &&
              sampledate.isCollected == true) {
            Map<String, dynamic> data = {};
            if (uploadedDetailsList != null) {
              String img64 = '';
              String barcodeValue = '';

              for (var _element in (uploadedDetailsList)) {
                final Map<String, dynamic> uploadedDetails = _element;
                if (_element['sample_type'] == sampledate.sampleName) {
                  final bytes =
                      io.File(_element['image_path']).readAsBytesSync();
                  img64 = base64Encode(bytes);
                  barcodeValue = _element['barcode'];
                }
              }

              if (img64 != '') {
                data = {
                  "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                  "sample_data": {
                    "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                    "sSampleLabel": sampledate._sampleData.sTestName,
                    "sSampleCollectionDate": formatted,
                    "sSampleCollectionTime": formattedTime,
                    "sExternalAccessionNo": barcodeValue,
                    "sample_image": [
                      {
                        "uploadType": "sample_image",
                        "photo": {"contentType": "image/jpg", "data": img64}
                      }
                    ]
                  }
                };
                print("iSampleRequestID$data");
                print('Barcode Value: $barcodeValue');
              } else {
                data = {
                  "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                  "sample_data": {
                    "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                    "sSampleLabel": sampledate._sampleData.sTestName,
                    "sSampleCollectionDate": formatted,
                    "sSampleCollectionTime": formattedTime,
                    "sExternalAccessionNo": barcodeValue,
                    "sample_image": {}
                  },
                  "oPayment": {
                    "schedule_id": widget.data.scheduleId,
                    "aPaymentDetails": {
                      "iPaymentModeID":
                          selectedPaymentMode?.paymentModeID ?? '',
                      "iPayAmount": _amountController.text,
                      "sPaymentNotes": verificationNoteController.text
                    }
                  }
                };
                print("iSampleRequestID$data");
                print('Barcode Value: $barcodeValue');
              }
            } else {
              data = {
                "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                "sample_data": {
                  "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                  "sSampleLabel": sampledate._sampleData.sTestName,
                  "sSampleCollectionDate": formatted,
                  "sSampleCollectionTime": formattedTime,
                  "sExternalAccessionNo": barcodeValue,
                  "sample_image": {}
                },
                "oPayment": {
                  "schedule_id": widget.data.scheduleId,
                  "aPaymentDetails": {
                    "iPaymentModeID": selectedPaymentMode?.paymentModeID ?? '',
                    "iPayAmount": _amountController.text,
                    "sPaymentNotes": verificationNoteController.text
                  }
                }
              };
            }

            testsamples.add(data);
          } else {
            //Navigator.pop(context);
            // Utils.showToastMessage('Already Collected');
          }
        }

        await TestDetailsRequestTable.initializeDatabase();

        //add data in req body
        String request = jsonEncode(testsamples);

        String details = jsonEncode(widget.data);
        print('Request Data: $request');
        print('Widget Data Details: $details');

        Map<String, dynamic> data = {
          'schedule_id': widget.data.scheduleId,
          'user_id': userId,
          'data': details,
          'request': request,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await TestDetailsRequestTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.data.scheduleId, data['user_id'], 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          int result = await TestDetailsRequestTable.update(
              data,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [widget.data.scheduleId, data['user_id'], 1]);

          print("Updated record, rows affected: $result");

          if (result > 0) {
            issubmited = true;
          }
        } else {
          // If record doesn't exist, insert the new record
          int result = await TestDetailsRequestTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            issubmited = true;
          }
          /*

            Map<String, dynamic> updatedData = {
              'isactive': '0', // Set isactive to 0 for existing records
            };

            int resultUpdate = await TestSamplelistTable.update(
                updatedData,
                "user_id = ? AND from_date = ? AND to_date = ?  AND isactive = ?",
                [
                  userId,
                  widget.data.scheduleDate,
                  widget.data.scheduleDate,
                  1
                ]);

            print("Updated record, rows affected: $resultUpdate");
          }

           */

          //Navigator.pop(context);
          setState(() {
            updateConfirmed = true; // Change state on button press
          });
        }

        /*
        // Fetch all records to see the updated data
        List<Map<String, dynamic>> allData =
            await TestDetailsRequestTable.selectAll();

        // Print full data with all fields
        for (var record in allData) {
          print("Full record:");
          record.forEach((key, value) {
            print('$key: $value');
          });

          print('ttt\n'); // For better separation between records
        }

         */

        List<Map<String, dynamic>> results =
            await TestDetailsRequestTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        if (results.isNotEmpty) {
          // Loop through the results and print to the console
          for (var row in results) {
            print('Data TestDetailsRequestTable');
            print('ID: ${row['TestDetailsRequest_id']}, '
                'User: ${row['user_id']}, '
                'Schedule:${row['schedule_id']}, '
                'Request:${row['request']}');
            print('Data: ${row['data']}, '
                'IsActive: ${row['isactive']}, '
                'CreatedBy: ${row['created_by']},'
                'CreatedDt: ${row['created_dt']}');
          }
        } else {
          print('No active requests found.');
        }

        Utils.showToastMessage('Data Uploaded to offline.');

        /*
        // Fetch all records to see the updated data
        List<Map<String, dynamic>> allTestData =
            await TestSamplelistTable.selectAll();

        // Print full data with all fields
        for (var record in allTestData) {
          print("allTestData Full record:");
          record.forEach((key, value) {
            print('$key: $value');
          });

          print('\n'); // For better separation between records
        }

         */

        // Utils.showToastMessage(Constant.internetConMsg);
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        Navigator.pop(context);
      }

      if (issubmited) {
        Navigator.of(context).pop(1);
      }
    }
  }

  /*Future<void> saveSampleCollectionData() async {

    bool issubmited = false;

    if (await Utils.isConnected()) {

      var sampleD = entries;

      final DateTime now = DateTime.now();
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      final String formatted = formatter.format(now);

      for (var sampledate in (entries)) {
        if(sampledate.isAlreadyCollected==false && sampledate.isCollected==true){
          _onLoading();



          Map<String, dynamic> data = {};
          if(uploadedDetailsList!=null){
            String img64 = '';
            for (var _element in (uploadedDetailsList)) {
              final Map<String, dynamic> uploadedDetails = _element;
              if(_element['sample_type'] ==sampledate.sampleName){
                */ /*'image_path': image.path,
                'sample_type': currentSampleType,*/ /*
                final bytes = io.File(_element['image_path']).readAsBytesSync();
                img64 = base64Encode(bytes);
              }
            }

            if(img64 !=''){
              data = {
                "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                "sample_data": {
                  "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                  "sSampleLabel": sampledate.sampleType,
                  "sSampleCollectionDate": formatted,
                  "sSampleCollectionTime":formattedTime,
                  "sample_image": [{
                    "uploadType": "sample_image",
                    "photo": {
                      "contentType": "image/jpg",
                      "data": img64
                    }
                  }]
                }
              };
              // Convert the JSON object to a string
              final jsonString = jsonEncode(data);

            }
            else {
              data = {
                "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
                "sample_data": {
                  "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                  "sSampleLabel": sampledate.sampleType,
                  "sSampleCollectionDate": formatted,
                  "sSampleCollectionTime":formattedTime,
                  "sample_image": {
                  }
                }
              };
              print("iSampleRequestID$data");
            }


          }
          else {

            data = {
              "iSampleRequestID": sampledate._sampleData.iSampleRequestID,
              "sample_data": {
                "iSampleTypeID": sampledate._sampleData.iSampleTypeID,
                "sSampleLabel": sampledate.sampleType,
                "sSampleCollectionDate": formatted,
                "sSampleCollectionTime":formattedTime,
                "sample_image": {
                }
              }
            };

          }

          final box = GetStorage();
          String token = (box.read('token') ?? '');

          sampleCollectionController searchPatientController = sampleCollectionController();
          try {
            final response = await searchPatientController.insertSampleCollection(data, token);
            if (response != null && response.statusCode == 200) {

              if( response?.data['iSampleCollectionInstanceID']!=null&& response?.data['iSampleCollectionInstanceID'] !='')
              {
                issubmited = true;
                Utils.showToastMessage('Sample ${sampledate.sampleName} submited sucessfully');
              }
              else {
                String errorMessage = response?.data['message'] ?? '';
                Utils.showToastMessage(errorMessage);
              }

              //Navigator.pop(context);
              setState(() {
                updateConfirmed = true; // Change state on button press
              });
            } else {
              // Navigator.pop(context);
              String errorMessage =
                  response?.data['message'] ?? '';
              Utils.showToastMessage(errorMessage);
            }

            setState(() {
              //isLoading = false;
              // Start loading
            });
          } catch (e) {
            Utils.showToastMessage('Please try again');
          } finally {
            Navigator.pop(context);
            // Navigator.pop(context);
            setState(() {
              */ /*isLoading = false;
          loadmoreFlag = false;*/ /*

            });
          }

        }
        else {
          //Navigator.pop(context);
          // Utils.showToastMessage('Already Collected');
        }
      }

      if(issubmited){
        Navigator.of(context).pop(1);
      }

      // }
    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    setState(() {
      //  showDataFlag = false;
    });

  }*/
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

/*
  Future<void> _fetchPaymentDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    WorkorderController workorderController = WorkorderController();
    try {
      final response = await workorderController.getPaymentDetails(token);
      if (response != null && response.statusCode == 200) {
        setState(() {
          paymentModel = PaymentModel.fromJson(response.data);

          paymentModes = paymentModel.aPaymentModes
              ?.map((mode) => PaymentMode(
            paymentMode: mode.sPaymentMode ?? '',
            paymentModeID: mode.iPaymentModeID ?? '', // Use a default value or handle null
          ))
              .toList() ?? [];
        });
      }
    } catch (e) {
      // Handle error
      print(e); // For debugging
    }
  }

 */

  Future<void> _fetchPaymentDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        final response = await workorderController.getPaymentDetails(token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            paymentModel = PaymentModel.fromJson(response.data);

            paymentModes = paymentModel.aPaymentModes
                    ?.map((mode) => PaymentMode(
                          paymentMode: mode.sPaymentMode ?? '',
                          paymentModeID: mode.iPaymentModeID ??
                              '', // Use a default value or handle null
                        ))
                    .toList() ??
                [];
          });
        }
      } catch (e) {
        // Handle error
        print(e); // For debugging
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
            await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('payment_response')) {
            var response = jsonDecode(result['payment_response']);

            List<dynamic> dataList = response['aPaymentModes'];

            for (var item in dataList) {
              PaymentMode data = PaymentMode.fromJson(item);
              paymentModes.add(data);
            }
          }
        }
        setState(() {
          paymentModes = paymentModes;
        });
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  void _onTapSave() {
    if (selectedPaymentMode?.paymentModeID == null) {
      Utils.showToastMessage('Select Payment Mode');
    } else if (_amountController.text == null || _amountController.text == '') {
      Utils.showToastMessage('Enter amount');
    }
    /*else if (verificationNoteController.text==null || verificationNoteController.text==''){
      Utils.showToastMessage('Enter Note');
    }*/
    else {
      _savePaymentCollection();
    }
  }

  Future<void> _savePaymentCollection() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    Map<String, dynamic> requestBody = {
      "schedule_id": widget.data.scheduleId,
      "aPaymentDetails": {
        "iPaymentModeID": selectedPaymentMode?.paymentModeID ?? '',
        "iPayAmount": _amountController.text,
        "sPaymentNotes": verificationNoteController.text
      }
    };

    // Convert the Map to a JSON string
    String jsonRequestBody = jsonEncode(requestBody);

    if (await Utils.isConnected()) {
      _onLoading();

      sampleCollectionController sampleCollection =
          sampleCollectionController();
      try {
        final response = await sampleCollection.insertPaymentCollection(
            jsonRequestBody, token);
        if (response != null && response.statusCode == 200) {
          PaymentCollectionResponse paymentCollectionResponse =
              PaymentCollectionResponse.fromJson(response.data);
          if (paymentCollectionResponse.success != null &&
              paymentCollectionResponse.success!) {
            Utils.showToastMessage('Amount saved Successfully');
            setState(() {
              // Update bill data
              widget.data.oBill?.iPendingAmount =
                  paymentCollectionResponse.iPendingAmount;
              widget.data.oBill?.iNetAmount =
                  paymentCollectionResponse.iNetAmount;
              widget.data.oBill?.iTotalPaidAmount =
                  paymentCollectionResponse.iTotalPaidAmount;

              // Clear form inputs
              selectedPaymentMode = null;
              _amountController.clear();
              verificationNoteController.clear();
            });
          } else {
            Utils.showToastMessage(
                paymentCollectionResponse?.message ?? Constant.tryAgainMsg);
          }
        }
      } catch (e) {
        // Handle error
        print(e); // For debugging
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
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
  String barcode; // Add a barcode property

  TestDetailsEntry(
      this.sampleTypeIcon,
      this.sampleName,
      this.sampleStatusIcon,
      this.id,
      this.isCollected,
      this.sampleType,
      this.isAlreadyCollected,
      this._sampleData,
      {this.barcode = ''});
}
