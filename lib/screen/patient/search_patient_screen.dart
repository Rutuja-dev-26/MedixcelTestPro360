import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/AddPatient/add_patient_offline_details_table.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/patient/view_offline_added_patient.dart';
import 'package:medixcel_test_pro360/screen/patient/view_patient_history_screen.dart';

import '../../common/constant.dart';
import '../../controller/login_user_controller.dart';
import '../../controller/search_patient_controller.dart';
import '../../model/LoginScreen/login_user.dart';
import '../../model/abha/link/abha_profile.dart';
import '../../model/search_patient/search_patient.dart';
import '../workorder/OfflineWorkOrderData.dart';
import '../workorder/WorkorderScreen.dart';
import '../workorder_with_test_profile/workorder_with_test_profile.dart';
import 'add_patient_screen.dart';

class SearchPatientScreen extends StatefulWidget {
  @override
  _SearchPatientScreenState createState() => _SearchPatientScreenState();
}

class _SearchPatientScreenState extends State<SearchPatientScreen> {
  // Sample data for patients
  /*final List<Map<String, dynamic>> patients = [
    {'id': 'A23451', 'name': 'John Smith', 'mobile': '8129464511', 'email': 'john@gmail.com'},
    {'id': 'A23481', 'name': 'John Sam', 'mobile': '3136565727', 'email': 'john12@gmail.com'},
    {'id': 'A23491', 'name': 'John Talyor', 'mobile': '204541983', 'email': 'jtalyor@gmail.com'},
  ];*/

  // Create a TextEditingController
  final TextEditingController searchController = TextEditingController();

  // This will hold the filtered patient list
  //List<Map<String, dynamic>> filteredPatients = [];
  bool isLoading = false; // Loading state
  List<PatientData> patientList = [];

  int current_page = 1;
  int last_page = 1;
  bool loadmoreFlag = false;
  AbhaProfile abhaProfile = new AbhaProfile();
  @override
  void initState() {
    super.initState();
    _userLogin();
    // Initially display all patients
    //  filteredPatients = patients;
  }

  // Method to filter patients based on search query
  /*void filterPatients(String query) {
    setState(() {
      isLoading = true; // Start loading
    });

    // Simulate a delay for the loader
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        if (query.isEmpty) {
          filteredPatients = patients; // Show all patients if query is empty
        } else {
          filteredPatients = patients.where((patient) {
            return patient['id'].toLowerCase().contains(query.toLowerCase()) ||
                patient['name'].toLowerCase().contains(query.toLowerCase());
          }).toList();
        }
        isLoading = false; // End loading
      });
    });
  }*/

  @override
  Widget build(BuildContext context) {
    // Initialize ScreenUtil
    ScreenUtil.init(
      context,
      designSize: Size(375, 812), // Design size based on your design
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: Padding(
          padding: EdgeInsets.all(8.0), // Adjust padding as needed
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                /*
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ViewAddPatientDetailsScreen()));
                    // Add your onPressed logic here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Patient Offline Data',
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
      
                SizedBox(height: 20.h),
      
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => OfflineWorkOrderData()));
                    // Add your onPressed logic here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Workorder Offline Data',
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
      
      
                 */
                SizedBox(height: 20.h),
                SizedBox(
                  height: 60.h,
                  child: Row(
                    children: [
                      SizedBox(width: 5.w),
                      Expanded(
                        child: Card(
                          elevation: 2,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          shadowColor: Color(0xFFD3D3D3),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: new BorderSide(
                              color: Colors.white,
                              width: 0.5,
                            ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Container(
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: TextField(
                              controller: searchController,
                              decoration: InputDecoration(
                                hintText: 'Patient id Or Name',
                                hintStyle: TextStyle(
                                    color: Colors.blue, fontSize: 12.sp),
                                border: InputBorder.none,
                                filled: true,
                                //fillColor: Colors.lightBlue[50], // Maintain the transparent effect
                                fillColor: Colors
                                    .white, // Maintain the transparent effect
                              ),
                              cursorColor: Colors.blue,
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.normal,
                              ),
                              onChanged: (value) {
                                // Handle text change here if needed
                              },
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      GestureDetector(
                        // onTap: () {
                        //   current_page = 1;
                        //   _searchPatient(searchController.text, false, current_page);
                        // },
                        onTap: () async {
                          if (searchController.text.isNotEmpty) {
                            current_page = 1;
      
                            // Check if the user is offline
                            bool isConnected = await Utils.isConnected();
      
                            if (isConnected) {
                              // If connected, perform the search
                              _searchPatient(
                                  searchController.text, false, current_page);
                            } else {
                              await _loadSavedDetails();
                              Utils.showToastMessage('Please check your network');
                            }
                          } else {
                            Utils.showToastMessage('Enter Patient id Or Name');
                          }
                        },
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
                          child: Container(
                            width: 50.0,
                            height: 42.0,
                            color: Colors.blue,
                            child: Center(
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                    Colors.white, BlendMode.srcIn),
                                child: Image.asset(
                                  'assets/images/SearchPatient.png',
                                  width: 29.0,
                                  height: 26.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                    ],
                  ),
                ),
      
                SizedBox(height: 20.h),
                /*IconButton(
                  icon: Icon(Icons.rotate_right, size: 30.w), // Change icon and size as needed
                  color: Colors.blue,
                  onPressed: () {
                    // Handle icon press
                    print('Refresh Icon Pressed!');
                  },
                ),
      
                 */
                if (isLoading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                            width: 8
                                .w), // Spacing between the icon and the loading indicator
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.blue), // Set color to blue
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox.shrink(),
                // Placeholder when not loading
      
                // SizedBox(height: 20.h),
      
                if (patientList.isEmpty)
                  Column(
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: Text(
                            'No record found',
                            style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.blue,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      SizedBox(height: 150.h), // Add space below the message
                      GestureDetector(
                        onTap: () {
                          // Replace 'NewPatientPage()' with the actual page you want to navigate to
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => AddPatientScreen(
                                  abhaflag: false,
                                  abhaProfile: abhaProfile,
                                  accessToken: '',
                                  emailId: '')));
                        },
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
                          child: Container(
                            height: 50.h,
                            width: 250.w,
                            /*decoration: BoxDecoration(
                            color: Colors.lightBlue[50], // Light blue background
                            border: Border.all(color: Colors.blue), // Blue border
                            borderRadius: BorderRadius.circular(12.0), // Rounded corners
                          ),*/
                            padding: EdgeInsets.all(
                                8.w), // Padding inside the container
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/Add_Patient.svg', // Update the path to your SVG file
                                  width: 25.0.w, // Adjust size as needed
                                  height: 25.0.h,
                                  color: Colors.blue, // Set the color of the SVG
                                ),
                                SizedBox(
                                    width:
                                        10.w), // Spacing between image and text
                                Text(
                                  'Add New Patient',
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Padding(
                    padding:
                        EdgeInsets.all(1.w), // Add padding to the left and right
                    child: SizedBox(
                      //height: 360.h, // Adjust height as needed for header and data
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
                            0: FixedColumnWidth(71.0.w),
                            1: FixedColumnWidth(65.0.w),
                            2: FixedColumnWidth(70.0.w),
                            3: FixedColumnWidth(70.0.w),
                            4: FixedColumnWidth(80.0.w),
                          },
                          children: [
                            // Header Row
                            TableRow(
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(12)),
                              ),
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                                  height: 60.h,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Patient\nID',
                                    style: TextStyle(
                                        color: Colors.blue.shade900,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Name',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Mobile',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Email',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Action',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Data Rows
                            for (var patient in patientList)
                              TableRow(
                                decoration: BoxDecoration(
                                  color: patientList.indexOf(patient) % 2 == 0
                                      ? Colors.white
                                      : Colors.blue.shade50,
                                ),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 40.h,
                                        bottom: 20.h,
                                        left: 0.w,
                                        right:
                                            0.w), // Add padding around each cell
                                    child: Center(
                                        child: Text((patient.sPatientNo ?? ''),
                                            style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 30.h,
                                        bottom: 20.h,
                                        left: 10.w,
                                        right:
                                            5.w), // Add padding around each cell
                                    child: Center(
                                        child: Text(
                                            '${patient.sPatientName ?? ''}',
                                            style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 30.h,
                                        bottom: 20.h,
                                        left: 10.w,
                                        right:
                                            10.w), // Add padding around each cell
                                    child: Center(
                                        child: Text(patient.sMobile ?? '',
                                            style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 20.h,
                                        bottom: 20.h,
                                        left: 10.w,
                                        right:
                                            10.w), // Add padding around each cell
                                    child: Center(
                                        child: Text(patient.sEmail ?? '',
                                            style: TextStyle(fontSize: 10.sp))),
                                  ),
                                  /*
                                Padding(
                                  padding: EdgeInsets.only(top: 30.h, bottom: 20.h,right: 0.w,left: 10.w), // Add padding around each cell
                                  child: Center(
                                    child: Container(
                                      width: 110.w, // Set the width to 100 pixels
                                      alignment: Alignment.center, // Center the Row within the container
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center, // Center the buttons within the Row
                                        children: [
                                          // GestureDetector(
                                          //   onTap: () {
                                          //     Navigator.of(context).push(MaterialPageRoute(
                                          //         builder: (context) => WorkorderScreen(patientNumber: patient.sPatientNo??'', iPatientID: patient.iPatientID??'',)));
                                          //     // Handle action for the edit profile image
                                          //   },
                                          //   child: ColorFiltered(
                                          //     colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcIn),
                                          //     child: Image.asset(
                                          //       'assets/images/edit-profile.png', // Make sure the path is correct
                                          //       width: 20.0.w, // Adjust size as needed
                                          //       height: 20.0.h,
                                          //     ),
                                          //   ),
                                          // ),
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(MaterialPageRoute(
                                                  builder: (context) => WorkorderScreen(patientNumber: patient.sPatientNo??'', iPatientID: patient.iPatientID??'',)));
                                              // Handle action for the edit profile image
                                            },
                                            child: ColorFiltered(
                                              colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcIn),
                                              child: Image.asset(
                                                'assets/images/patient-list.png', // Make sure the path is correct
                                                width: 20.0.w, // Adjust size as needed
                                                height: 20.0.h,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
      
                                 */
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 20.h,
                                        bottom: 20.h,
                                        right: 0.w,
                                        left:
                                            5.w), // Add padding around each cell
                                    child: Center(
                                      child: Container(
                                        width:
                                            110.w, // Set the width to 100 pixels
                                        alignment: Alignment
                                            .centerLeft, // Center the Column within the container
                                        child: Column(
                                          // Use Column instead of Row
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment
                                              .start, // Center the buttons within the Column
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                /* Navigator.of(context).push(MaterialPageRoute(
                                                    builder: (context) => WorkorderScreen(patientNumber: patient.sPatientNo ?? '', iPatientID: patient.iPatientID ?? '',patient: patient,sHealthID: '',accessToken: '',abhaflag:false)));
                                                // Handle action for the edit profile image
                                           */
      
                                                Navigator.of(context).push(MaterialPageRoute(
                                                    builder: (context) =>
                                                        AddWorkorderWithTestProfileScreen(
                                                            patientNumber: patient
                                                                    .sPatientNo ??
                                                                '',
                                                            iPatientID: patient
                                                                    .iPatientID ??
                                                                '',
                                                            patient: patient,
                                                            sHealthID: '',
                                                            accessToken: '',
                                                            abhaflag: false)));
                                                // Handle action for the edit profile image
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                    top: 5, bottom: 5),
                                                child: ColorFiltered(
                                                  colorFilter: ColorFilter.mode(
                                                      Colors.green,
                                                      BlendMode.srcIn),
                                                  child: Text('+ Add Workorder',
                                                      style: TextStyle(
                                                          fontSize: 7.sp,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                                height: 15
                                                    .h), // Add spacing between the buttons
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            PatientHistoryScreen(
                                                                iPatientID: patient
                                                                        .iPatientID ??
                                                                    '')));
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                    top: 5, bottom: 5),
                                                child: ColorFiltered(
                                                  colorFilter: ColorFilter.mode(
                                                      Colors.blue,
                                                      BlendMode.srcIn),
                                                  child: Text('  View History',
                                                      style: TextStyle(
                                                          fontSize: 7.sp,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
      
                                  /*
      
                                Padding(
                                  padding: EdgeInsets.only(top: 30.h, bottom: 20.h, right: 0.w, left: 8.w), // Add padding around each cell
                                  child: Center(
                                    child: Container(
                                      alignment: Alignment.centerLeft, // Center the Column within the container
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.start, // Center the buttons within the Column
                                        crossAxisAlignment: CrossAxisAlignment.start, // Align buttons to the start
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.of(context).push(MaterialPageRoute(
                                                  builder: (context) => WorkorderScreen(patientNumber: patient.sPatientNo??'', iPatientID: patient.iPatientID??'',)));
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue, // Button color
                                              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 8.h), // Adjust padding for better touch area
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min, // Size to fit the content
                                              children: [
                                                Text(
                                                  '+ Add Workorder',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 6.sp, // Increased font size slightly
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 10.h), // Space between buttons
                                          ElevatedButton(
                                            onPressed: () {
                                              // Add your onPressed code here
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue, // Button color
                                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h), // Consistent padding
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min, // Size to fit the content
                                              children: [
                                                Text(
                                                  'View History',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 6.sp, // Increased font size slightly
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
      
                                 */
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
      
                loadmoreFlag
                    ? Container(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        width: MediaQuery.of(context).size.width,
                        height: 60,
      
                        // elevated button created and given style
                        // and decoration properties
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.blue),
                          onPressed: () {
                            current_page = current_page + 1;
                            _searchPatient(
                                searchController.text, true, current_page);
                          },
                          child: isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
      
                                  // as elevated button gets clicked we will see text"Loading..."
                                  // on the screen with circular progress indicator white in color.
                                  //as loading gets stopped "Submit" will be displayed
                                  children: const [
                                    Text(
                                      'Loading...',
                                      style: TextStyle(fontSize: 20),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  ],
                                )
                              : const Text('Load More'),
                        ))
                    : Container(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _searchPatient(
      String searchText, bool addMoreData, int pageNumber) async {
    if (await Utils.isConnected()) {
      setState(() {
        isLoading = true; // Start loading
      });

      //  if (_formKey.currentState?.validate() ?? false) {
      /*String username = usernameController.text;
      String password = passwordController.text;*/

      Map<String, dynamic> data = {
        "sKeyword": searchText,
        "page": pageNumber,
        "token": "QOZYCbpzFf"
      };
      print("$data");
      final box = GetStorage();
      String token = (box.read('token') ?? '');

      SearchPatientController searchPatientController =
          SearchPatientController();
      try {
        final response =
            await searchPatientController.getSearchPatient(data, token);
        if (response != null && response.statusCode == 200) {
          SearchPatient searchPatientData =
              SearchPatient.fromJson(response.data);
          //
          if (searchPatientData.lastPage == pageNumber) {
            loadmoreFlag = false;
          } else {
            loadmoreFlag = true;
          }

          if (addMoreData) {
            List<PatientData> list = searchPatientData.data ?? [];
            patientList.addAll(list);
          } else {
            patientList = [];
            patientList = searchPatientData.data ?? [];
          }

          setState(() {
            patientList;
            loadmoreFlag;
          });
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Invalid username or password';
          Utils.showToastMessage(errorMessage);
        }

        setState(() {
          isLoading = false;
          // Start loading
        });
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          isLoading = false;
          loadmoreFlag = false;
        });
      }
      // }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  List<AddPatientDetailsOfflineData> offlinePatientDataList = [];
  Future<void> _loadSavedDetails() async {
    // Fetch data from the offline table
    List<Map<String, dynamic>> results =
        await AddPatientOfflineDetailsTable.fetchRecords(
      'isactive = ?',
      ['1'],
    );

    print("Fetched results: $results"); // Debugging line

    // Clear the list to avoid duplication
    offlinePatientDataList.clear();

    // Process the fetched rows
    for (var row in results) {
      var decodeDetails =
          jsonDecode(row['data']); // Decode the stored JSON data

      // Create AddPatientDetailsOfflineData instance with real data
      offlinePatientDataList.add(
        AddPatientDetailsOfflineData(
          id: row['AddPatientOfflineDetailsTable_id'].toString(),
          userId: row['user_id'].toString(),
          patientId: row['patient_id'].toString(),
          sPatientNo: row['patient_no'].toString(),
          request: row['request'],
        ),
      );
    }

    // Convert offlinePatientDataList to List<PatientData> using the mapToPatientData function
    List<PatientData> patientList = offlinePatientDataList.map((offlineData) {
      return mapToPatientData(
          offlineData); // Map each offline data to a PatientData object
    }).toList();

    setState(() {
      // Update your state with the converted list
      this.patientList = patientList;
    });
  }

  PatientData mapToPatientData(AddPatientDetailsOfflineData offlineData) {
    Map<String, dynamic> requestData = jsonDecode(offlineData.request);
    return PatientData(
      iPatientID: offlineData.patientId,
      sPatientName:
          (requestData['sFirstName'] ?? '').toString(), // Ensure it's a String
      sMobile:
          (requestData['sMobile'] ?? '').toString(), // Ensure it's a String
      sEmail: (requestData['sEmail'] ?? '').toString(),
      sPatientNo: offlineData.sPatientNo, // Set sPatientNo to patientId
      // Ensure it's a String
    );
  }

  void _userLogin() async {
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
  }
}

class AddPatientDetailsOfflineData {
  final String id;
  final String userId;
  final String patientId;
  final String sPatientNo;
  final String request;

  AddPatientDetailsOfflineData({
    required this.id,
    required this.userId,
    required this.patientId,
    required this.sPatientNo,
    required this.request,
  });

  factory AddPatientDetailsOfflineData.fromJson(Map<String, dynamic> json) {
    return AddPatientDetailsOfflineData(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      patientId: json['patient_id'] ?? '',
      sPatientNo: json['patient_no'] ?? '',
      request: json['request'] ?? '',
    );
  }
}
