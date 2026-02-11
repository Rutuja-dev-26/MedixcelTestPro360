/*
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class FaqScreen extends StatefulWidget {
  FaqScreen({Key? key}) : super(key: key);

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _queryController = TextEditingController();
  bool _isQueryBoxVisible = false;
  String? _submissionMessage;

  // Method to handle query submission
  void _submitQuery() {
    setState(() {
      _submissionMessage = 'Query submitted successfully';
      _isQueryBoxVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Colors.white,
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
                    Icons.contact_phone_rounded,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Helpdesk',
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
                    onPressed: () {},
                  ),
                  InkWell(
                    onTap: (){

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

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // The FAQ table
              Table(
                border: TableBorder.all(color: Colors.grey),
                columnWidths: const {
                  0: FlexColumnWidth(),
                },
                children: [
                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('1.  What is the Workorder Creation page used for?', style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Text(
                              'The Workorder Creation page allows the Receptionist to create workorders for patients, '
                                  'streamlining the process of registering patients, selecting tests, collecting samples, '
                                  'and processing payments. It is divided into four key sections: Patient Information, '
                                  'Test Selection, Sample Collection, and Payment Information.', style: TextStyle(fontSize: 11.sp)
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('2. How can I register a patient using their ABHA (Ayushman Bharat Health Account) ID?', style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('There are three methods to register a patient via ABHA:',  style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• Registration via Mobile:', style: TextStyle(fontSize: 11.sp)),
                                Text('  1. Select "Create via Mobile" on the registration page.', style: TextStyle(fontSize: 11.sp)),
                                Text('  2. Enter the patient’s mobile number and agree to the terms and conditions.', style: TextStyle(fontSize: 11.sp)),
                                Text('  3. Click on Send OTP, then verify the OTP received on the mobile.', style: TextStyle(fontSize: 11.sp)),
                                Text('  4. If the patient has an existing ABHA ID, select it; otherwise, create a new one.', style: TextStyle(fontSize: 11.sp)),
                                Text('  5. Generate and download/print the Health Card.', style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• Registration via Aadhaar:', style: TextStyle(fontSize: 11.sp)),
                                Text('  1. Enter the patient’s Aadhaar number and verify it using an OTP sent to the linked mobile number.', style: TextStyle(fontSize: 11.sp)),
                                Text('  2. After verification, create a new ABHA ID if necessary and generate the Health Card.', style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• Registration via Existing ABHA ID:', style: TextStyle(fontSize: 11.sp)),
                                Text('  1. If the patient already has an ABHA ID, you can fetch their details using that ID.', style: TextStyle(fontSize: 11.sp)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('3. What if the patient does not have an ABHA ID?', style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('If the patient does not have an ABHA ID, you can register them manually using the following methods:', style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• New Patient Registration: Create a new profile for a patient who is not yet in the system.', style: TextStyle(fontSize: 11.sp)),
                                Text('• Existing Patient Registration: Search for the patient’s profile if they are already registered in the system.', style: TextStyle(fontSize: 11.sp)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('4. Can I assign a referring doctor to the workorder?', style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Text('Yes, the Receptionist can select a referring doctor from the list of available doctors. '
                                'If the referring doctor is not already in the system, you can create a new entry and assign that doctor to the workorder.', style: TextStyle(fontSize: 11.sp)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('5. How do I select tests for a patient in the workorder?' , style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('In the Test Selection section, you can select one or multiple tests based on the patient\'s needs:', style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• Single or Multiple Test Selection: Add one or more tests for the patient.', style: TextStyle(fontSize: 11.sp)),
                                Text('• Notes Section: Enter any specific notes related to the workorder or the selected tests.', style: TextStyle(fontSize: 11.sp)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),


                  TableRow(
                    children: [
                      ExpansionTile(
                        title: Text('6. What is the process for collecting samples in the workorder?', style: TextStyle(fontSize: 11.sp)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Once the tests are selected, proceed to the Sample Collection section:', style: TextStyle(fontSize: 11.sp)),
                                SizedBox(height: 8),
                                Text('• Add Samples: Assign appropriate samples for each test by clicking the Add Samples button.', style: TextStyle(fontSize: 11.sp)),
                                Text('• Collection Details:', style: TextStyle(fontSize: 11.sp)),
                                Text('  1. Enter the Sample Collection Date.', style: TextStyle(fontSize: 11.sp)),
                                Text('  2. Add Collection Notes for specific instructions.', style: TextStyle(fontSize: 11.sp)),
                                Text('  3. Select the Collection Location (Lab or Home).', style: TextStyle(fontSize: 11.sp)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),


                ],
              ),

              SizedBox(height: 16.h),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isQueryBoxVisible = !_isQueryBoxVisible;
                      _submissionMessage = null;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                    textStyle: TextStyle(fontSize: 14.sp),
                    side: BorderSide(color: Colors.blue, width: 2.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9.0),
                    ),
                  ),
                  child: Text(
                    "Can't find your answer",
                    style: TextStyle(
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
              if (_isQueryBoxVisible)
                Center(
                  child: TextButton(
                    onPressed: () {
                    },
                    child: Text(
                      "Contact Us",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
              if (_isQueryBoxVisible) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 8.0),
                  child: TextField(
                    controller: _queryController,
                    maxLines: 5,
                    style:TextStyle(fontSize:11),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter your query here...',
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Center(
                  child: ElevatedButton(
                    onPressed: _submitQuery,
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                      textStyle: TextStyle(fontSize: 14.sp),
                      side: BorderSide(color: Colors.blue, width: 2.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9.0),
                      ),
                    ),
                    child: Text(
                      "Submit",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],

              if (_submissionMessage != null) ...[
                SizedBox(height: 16.h),
                Center(
                  child: Text(
                    _submissionMessage!,
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

 */
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import 'package:http/http.dart' as http;

import '../../model/faq/faq_response.dart';
import '../notification/notification_screen.dart';


class FaqScreen extends StatefulWidget {
  FaqScreen({Key? key}) : super(key: key);

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _queryController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();

  bool _isQueryBoxVisible = false;
  //String? _submissionMessage;

  int? _selectedInquiryType;

  // Inquiry types
  final Map<int, String> inquiryTypes = {
    1: 'Inquiry',
    2: 'Complaint',
  };
  void _makePhoneCall(String phoneNumber) async {
    final Uri url = Uri.parse(phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      print("Could not launch $phoneNumber");
    }
  }
  // Method to handle query submission
  void _submitQuery() {
    setState(() {
      _saveQueryDetails();
      //_submissionMessage = 'Query submitted successfully';
      _isQueryBoxVisible = false;
      // _subjectController.clear();
      // _queryController.clear();
      // _selectedInquiryType = null; // Reset selection
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Colors.white,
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
                    Icons.contact_phone_rounded,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Helpdesk',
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  child: Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // The FAQ table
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
                  child: Table(
                    // border: TableBorder.all(color: Colors.grey),
                    columnWidths: const {
                      0: FlexColumnWidth(),
                    },
                    children: [
                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('1.  What is the Workorder Creation page used for?', style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Text(
                                    'The Workorder Creation page allows the Receptionist to create workorders for patients, '
                                        'streamlining the process of registering patients, selecting tests, collecting samples, '
                                        'and processing payments. It is divided into four key sections: Patient Information, '
                                        'Test Selection, Sample Collection, and Payment Information.', style: TextStyle(fontSize: 11.sp)
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('2. How can I register a patient using their ABHA (Ayushman Bharat Health Account) ID?', style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('There are three methods to register a patient via ABHA:',  style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• Registration via Mobile:', style: TextStyle(fontSize: 11.sp)),
                                    Text('  1. Select "Create via Mobile" on the registration page.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  2. Enter the patient’s mobile number and agree to the terms and conditions.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  3. Click on Send OTP, then verify the OTP received on the mobile.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  4. If the patient has an existing ABHA ID, select it; otherwise, create a new one.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  5. Generate and download/print the Health Card.', style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• Registration via Aadhaar:', style: TextStyle(fontSize: 11.sp)),
                                    Text('  1. Enter the patient’s Aadhaar number and verify it using an OTP sent to the linked mobile number.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  2. After verification, create a new ABHA ID if necessary and generate the Health Card.', style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• Registration via Existing ABHA ID:', style: TextStyle(fontSize: 11.sp)),
                                    Text('  1. If the patient already has an ABHA ID, you can fetch their details using that ID.', style: TextStyle(fontSize: 11.sp)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('3. What if the patient does not have an ABHA ID?', style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('If the patient does not have an ABHA ID, you can register them manually using the following methods:', style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• New Patient Registration: Create a new profile for a patient who is not yet in the system.', style: TextStyle(fontSize: 11.sp)),
                                    Text('• Existing Patient Registration: Search for the patient’s profile if they are already registered in the system.', style: TextStyle(fontSize: 11.sp)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('4. Can I assign a referring doctor to the workorder?', style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Text('Yes, the Receptionist can select a referring doctor from the list of available doctors. '
                                    'If the referring doctor is not already in the system, you can create a new entry and assign that doctor to the workorder.', style: TextStyle(fontSize: 11.sp)),
                              ),
                            ],
                          ),
                        ],
                      ),

                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('5. How do I select tests for a patient in the workorder?' , style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('In the Test Selection section, you can select one or multiple tests based on the patient\'s needs:', style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• Single or Multiple Test Selection: Add one or more tests for the patient.', style: TextStyle(fontSize: 11.sp)),
                                    Text('• Notes Section: Enter any specific notes related to the workorder or the selected tests.', style: TextStyle(fontSize: 11.sp)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),


                      TableRow(
                        children: [
                          ExpansionTile(
                            title: Text('6. What is the process for collecting samples in the workorder?', style: TextStyle(fontSize: 11.sp)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Once the tests are selected, proceed to the Sample Collection section:', style: TextStyle(fontSize: 11.sp)),
                                    SizedBox(height: 8),
                                    Text('• Add Samples: Assign appropriate samples for each test by clicking the Add Samples button.', style: TextStyle(fontSize: 11.sp)),
                                    Text('• Collection Details:', style: TextStyle(fontSize: 11.sp)),
                                    Text('  1. Enter the Sample Collection Date.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  2. Add Collection Notes for specific instructions.', style: TextStyle(fontSize: 11.sp)),
                                    Text('  3. Select the Collection Location (Lab or Home).', style: TextStyle(fontSize: 11.sp)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),


                    ],
                  ),
                ),

                SizedBox(height: 16.h),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isQueryBoxVisible = !_isQueryBoxVisible;
                        //_submissionMessage = null;
                        _subjectController.clear();
                        _queryController.clear();
                        _selectedInquiryType = null; // Reset selection
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                      textStyle: TextStyle(fontSize: 14.sp),
                      side: BorderSide(color: Colors.blue, width: 2.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9.0),
                      ),
                    ),
                    child: Text(
                      "Can't find your answer",
                      style: TextStyle(
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
                if (_isQueryBoxVisible)


                  Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.only(top: 0),
                          child: TextButton(
                            onPressed: () {
                            },
                            child: Text(
                              "Contact Us",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                        Spacer(),
                        IconButton(
                         // iconSize: 25,
                          icon: Icon(Icons.phone, color: Colors.blue),
                          onPressed: () => _makePhoneCall('tel:8484805853'),
                        ),
                      ],
                    ),
                  ),
                if (_isQueryBoxVisible) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 8.0),
                    child: DropdownButtonFormField<int>(
                      value: _selectedInquiryType,
                      style: TextStyle(fontSize: 11.sp),
                      hint: Text('Select Inquiry Type'),
                      items: inquiryTypes.entries.map((entry) {
                        return DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(entry.value,style: TextStyle(fontSize: 11.sp,color: Colors.black),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedInquiryType = value; // This is now an int?
                        });
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      ),
                    ),
                  ),
                  //SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 8.0),
                    child: TextField(
                      controller: _subjectController,
                      maxLines: 1,
                      style:TextStyle(fontSize:11.sp),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Enter your subject here...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),

                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 8.0),
                    child: TextField(
                      controller: _queryController,
                      maxLines: 5,
                      style:TextStyle(fontSize:11.sp),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Enter your query here...',
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Center(
                    child: ElevatedButton(
                      onPressed: _submitQuery,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                        textStyle: TextStyle(fontSize: 14.sp),
                        side: BorderSide(color: Colors.blue, width: 2.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9.0),
                        ),
                      ),
                      child: Text(
                        "Submit",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
                /*
                if (_submissionMessage != null) ...[
                  SizedBox(height: 16.h),
                  Center(
                    child: Text(
                      _submissionMessage!,
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              */

              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _saveQueryDetails() async {
    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url = 'https://api.medixcel.in/api/v6/app/addHelpdeskQuery';

        final box = GetStorage();
        String authToken = (box.read('token') ?? '');
        // Create the request body
        Map<String, dynamic> requestBody = {
          "typeID":_selectedInquiryType??'0',
          "subject": _subjectController.text??'',
          "description": _queryController.text??'',

        };

        // Convert the Map to a JSON string
        String jsonRequestBody = jsonEncode(requestBody);

        // Make the POST request
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken', // Replace with your token
          },
          body: jsonRequestBody,
        );

        // Handle the response
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          FaqResponse faqResponse = FaqResponse.fromJson(jsonResponse);
          Utils.showToastMessage(faqResponse.message??'');

          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      }
      catch(e){

      }
      finally{
        Navigator.pop(context);
      }
    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }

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
                SizedBox(width: 10,),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }
}

