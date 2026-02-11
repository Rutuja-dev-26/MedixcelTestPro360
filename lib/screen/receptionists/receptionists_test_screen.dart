import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/common/utils.dart';

import 'package:medixcel_test_pro360/controller/workorder_controller.dart';

import 'package:medixcel_test_pro360/model/workorder/ReferralDoctor.dart';
import 'package:medixcel_test_pro360/model/workorder/TestModel.dart';

import '../../Database/AddDoctor/add_doctor_offline_details _table.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../controller/ReceptionlistTestController.dart';
import '../../controller/add_doctor_controller.dart';
import '../../controller/receptionist_controller.dart';
import '../../model/workorder/AddDoctor.dart';
import '../notification/notification_screen.dart';
import '../workorder/WorkorderScreen.dart';

class ReceptionistsTestsScreen extends StatefulWidget {
  ReceptionistsTestsScreen({Key? key}) : super(key: key);

  @override
  _ReceptionistsTestsScreenState createState() =>
      _ReceptionistsTestsScreenState();
}

class _ReceptionistsTestsScreenState extends State<ReceptionistsTestsScreen> {
  String _hintText = 'Select test';
  //String _hintText = 'Enter Patient No.';
  ReferralDr? selectedDoctor;
  List<ReferralDr> doctors = [];

  List<String> _selectedTests = [];
  // String? _selectedDoctors;
  List<String> _selectedDoctors = [];
  String? _selectedTest;
  bool _isTestSelected = true;
  bool _isDoctorDropdown = false;
  bool _isBarcodeSelected = false;
  bool _isPatientNoSelected = false;
  String barcodeNo = '';
  String patientNo = '';
  List<dynamic> receptionistData = [];
  String? _selectedDoctorId;
  ReferralDoctor referralDoctor = ReferralDoctor();
  String? _selectedServiceID;
  List<String> _selectedServiceIDs = [];
  List<String> _selectedDoctorIds = [];
  bool _isLoading = false;

  TextEditingController textsearchController = new TextEditingController();


  Future<void> _fetchReceptionistData() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String selectedServiceIDs = _selectedServiceIDs.join(',');
    String selectedDoctorIDs = _selectedDoctorIds.join(',');

    final jsonData = {
      "iSampleNo": barcodeNo,
      "iPatientID": patientNo,
      "iServiceID": selectedServiceIDs,
      "iSampleNoFreeSearch": "",
      "iReferralID": selectedDoctorIDs,
    };
    print("request _fetchReceptionistData $jsonData");
    setState(() {
      _isLoading = true; // Start loading
    });

    try {
      final Response? response =
      await ReceptionlistTestController().getReceptionlist(jsonData, token);

      if (response != null && response.statusCode == 200) {
        setState(() {
          receptionistData = response.data['data'];
        });
        print("Data fetched successfully: ${receptionistData.length} records");
      } else {
        print("Failed to fetch data: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Exception occurred: $e");
    } finally {
      setState(() {
        _isLoading = false; // End loading
      });
    }
  }

  //doctor list
  Future<void> _fetchReferralDrDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '',
          'page': '1',
          'limit': '20'
        };

        final response = await workorderController.getReferralDrDetails(jsonData, token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            referralDoctor = ReferralDoctor.fromJson(response.data);
            // Convert API data to ReferralDr list
            doctors = referralDoctor.data?.map((doc) => ReferralDr(
              iReferralID: doc.iReferralID ?? '',
              sReferralTitle: doc.sReferralTitle ?? '',
              sReferralName: doc.sReferralName ?? '',
            )).toList() ?? [];
          });
        } else {
          print('Error: ${response?.statusCode} ${response?.data}');
        }
      } catch (e) {
        print('Error fetching referral doctors: $e');
      }
    } else {
      try {
        List<Map<String, dynamic>> results = await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        List<ReferralDr> offlineDoctors = [];

        for (var result in results) {
          if (result.containsKey('refferal_dr_response')) {
            var response = jsonDecode(result['refferal_dr_response']);

            List<dynamic> dataList = response['data'];
            for (var item in dataList) {
              ReferralDr data = ReferralDr.fromJson(item);
              offlineDoctors.add(data);
            }
          }
        }

        // Append offline doctors to the main list
        setState(() {
          doctors = [...doctors, ...offlineDoctors];
        });

      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  //test list
  List<DataTest> testNames = [];
  Future<void> _fetchTestDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    ReceptionistController workorderController = ReceptionistController();
    setState(() {
      _isLoading = true; // Start loading
    });

    try {
      /*
      final response = await workorderController.getTestDetails(token);
      print('Response Status: ${response?.statusCode}');
      print('Response Data test: ${response?.data}');

       */

      WorkorderController Controller = WorkorderController();

      Map<String, dynamic> jsonData = {
        'sKeywords': '',
        'page': '1',
        'limit': '2',
      };

      final response =
      await Controller.getTestDetails(jsonData, token);

      if (response != null && response.statusCode == 200) {
        TestModel testModel = TestModel.fromJson(response.data);
        setState(() {
          testNames = testModel.data ?? [];
        });
      } else {
        print(
            'Failed to load test details. Status code: ${response?.statusCode}');
      }
    } catch (e) {
      print('Error fetching test details: $e');
    } finally {
      setState(() {
        _isLoading = false; // End loading
      });
    }
  }

  // Sorting function that modifies receptionistData directly
  void sortReceptionistData(bool ascending) {
    // Sort and reassign to the same list
    receptionistData = receptionistData
      ..sort((a, b) {
        if (a is Map && b is Map && a.containsKey('schedule_date') && b.containsKey('schedule_date')) {
          DateTime dateA = DateTime.parse(a['schedule_date']);
          DateTime dateB = DateTime.parse(b['schedule_date']);
          return ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
        }
        return 0;
      });
  }


  @override
  void initState() {
    super.initState();
    _fetchReferralDrDetails();
    _fetchTestDetails();
    setState(() {
      _isTestSelected = false;
      _isDoctorDropdown = false;
      _isBarcodeSelected = false;
      _isPatientNoSelected = true;
      _hintText = 'Enter Patient No.';
      _selectedDoctors.clear();
      _selectedTest = null;
      _selectedTests.clear();
    });
  }
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchTestDetails();
    await _fetchReferralDrDetails();
  }
  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: Size(375, 812), minTextAdapt: true);
    return  WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        onEndDrawerChanged: (isOpened) {
          if (!isOpened) {
            _clearTextFields();
          }
        },
        endDrawer: SafeArea(child: _buildEndDrawer()),
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: <Widget>[Container()],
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
                      'Receptionists Tests',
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
                      onTap: () {},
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
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(12.0.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40.sp,
                          child: _isDoctorDropdown
                              ? GestureDetector(
                            onTap: () {
                              _showReferralDrSelectionPopup(); // Open the popup when tapped
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black,
                                    width: 1), // Border around the container
                                borderRadius: BorderRadius.circular(
                                    8), // Rounded corners
                                color: Colors.white, // Background color
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical:
                                  12), // Padding inside the container
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  // Display selected doctors or placeholder text
                                  Expanded(
                                    child: Text(
                                      'Select Doctors',
                                      style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.black), // Text style
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.arrow_drop_down,
                                      color:
                                      Colors.grey), // Dropdown arrow icon
                                ],
                              ),
                            ),
                          )
                              : _isPatientNoSelected || _isBarcodeSelected
                              ? TextField(
                            controller: textsearchController,
                            style: TextStyle(fontSize: 12.sp),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 4.sp,
                                horizontal: 10.sp,
                              ),
                              hintText: _isPatientNoSelected
                                  ? 'Enter Patient No.'
                                  : 'Enter Barcode/No.',
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (_isPatientNoSelected) {
                                  patientNo = value;
                                } else if (_isBarcodeSelected) {
                                  barcodeNo = value;
                                }
                              });
                            },
                          )
                              : GestureDetector(
                            onTap: () {
                              _showTestSelectionPopup(); // Call the function to show the test selection popup
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black,
                                    width:
                                    1), // Border around the container
                                borderRadius: BorderRadius.circular(
                                    8), // Rounded corners
                                color: Colors.white, // Background color
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical:
                                  12), // Padding inside the container
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Select Test',
                                    style: TextStyle(
                                        fontSize: 12.sp,
                                        color:
                                        Colors.black), // Text style
                                  ),
                                  Icon(Icons.arrow_drop_down,
                                      color: Colors
                                          .grey), // Dropdown arrow icon
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      IconButton(
                        icon: Icon(Icons.search, size: 20.sp),
                        onPressed: () {
                          validation();
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.filter_list, size: 20.sp),
                        onPressed: () {
                          _showFilterMenu(context);
                        },
                      ),
                      /*
                      IconButton(
                        icon: Icon(Icons.more_vert, size: 20.sp),
                        onPressed: () {},
                      ),
          
                       */
                      IconButton(
                        icon: Icon(Icons.more_vert, size: 20.sp),
                        onPressed: () {
                          // Popup menu to show sorting options
                          showMenu(
                            color: Colors.white,
                            context: context,
                            position: RelativeRect.fromLTRB(100, 80, 0, 0),
                            items: [
                              PopupMenuItem(
                                child: Text("Ascending"),
                                value: 'asc',
                              ),
                              PopupMenuItem(
                                child: Text("Descending"),
                                value: 'desc',
                              ),
                            ],
                          ).then((value) {
                            if (value == 'asc') {
                              setState(() {
                                sortReceptionistData(true); // Sort ascending
                                print("\nSorted List (Ascending):");
                                receptionistData.forEach((item) => print(item));
                              });
          
                            } else if (value == 'desc') {
                              setState(() {
                                sortReceptionistData(false); // Sort descending
                              });
                            }
                          });
                        },
                      ),
          
                    ],
                  ),
                  SizedBox(height: 10.sp),
                  if (_selectedDoctors.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        children: _selectedDoctors.map((doctor) {
                          return Chip(
                            backgroundColor: Colors.white,
                            label: Text(doctor, style: TextStyle(
                                fontSize: 12.sp, fontWeight: FontWeight.normal)),
                            onDeleted: () {
                              setState(() {
                                _selectedDoctors.remove(doctor);
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  if (_selectedTests.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected Tests:',
                          style: TextStyle(
                              fontSize: 12.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.sp),
          
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8.0,
                            children: _selectedTests.map((test) {
                              return Chip(
                                backgroundColor: Colors.white,
                                label: Text(test, style: TextStyle(
                                    fontSize: 12.sp, fontWeight: FontWeight.normal)),
                                deleteIcon: Icon(Icons.clear),
                                onDeleted: () {
                                  setState(() {
                                    _selectedTests.remove(test);
                                    _hintText = _selectedTests.isNotEmpty
                                        ? 'Selected: ${_selectedTests.join(', ')}'
                                        : 'Select a test';
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
          
                      ],
                    ),
                  SizedBox(height: 20.sp),
                  Container(
                    /*decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 0.05),
                      borderRadius: BorderRadius.circular(8.0),
                    ),*/
                    child: _isLoading // Check if loading
                        ? Center(child: CircularProgressIndicator()) // Show loader
                        : receptionistData.isNotEmpty
                        ? SizedBox(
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
                          columnWidths: const {
                            0: FixedColumnWidth(80), // Adjusted width for each column
                            1: FixedColumnWidth(80),
                            2: FixedColumnWidth(90),
                            3: FixedColumnWidth(80),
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
                                _buildTableHeader('Patient No.'),
                                _buildTableHeader('Test Name'),
                                _buildTableHeader('Sample No.'),
                                _buildTableHeader('Status'),
                              ],
                            ),
                            // Data Rows
                            ...receptionistData.map((record) {
                              final map = record as Map<String, dynamic>;
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: receptionistData!
                                      .indexOf(
                                      record) %
                                      2 ==
                                      0
                                      ? Colors.white
                                      : Colors.blue.shade50,
                                ),
                                children: [
                                  _buildTableCell(
                                      map['sPatientNo'] ?? 'N/A'),
                                  _buildTableCell(
                                      map['sTestName']?.toString() ?? 'N/A'),
                                  // _buildTableCell(map['sTestNo'] ?? 'N/A'),
                                  _buildTableCell(map['oSampleData']?[0]['iSampleNo'] ?? 'N/A'),
                                  _buildTableCell(map['sStatus'] ?? 'N/A'),
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    )
                        : Center(
                        child: Text('No data found.')), // No data message
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController fnameController = TextEditingController();
  TextEditingController mnameController = TextEditingController();
  TextEditingController lnameController = TextEditingController();
  TextEditingController degreeController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final AddDoctorController _controller = AddDoctorController();
  final _formKey = GlobalKey<FormState>();
  Future<String> _generateNewDoctorId() async {
    // Ensure the database is initialized first
    await AddDoctorOfflineDetailsTable.initializeDatabase();
    // Get the last patient ID from the database
    int lastId = await AddDoctorOfflineDetailsTable.getLastPatientId() ?? 0;
    int nextIdNumber = lastId + 1;
    String newDoctorId = '000${nextIdNumber.toString()}';
    print('Generated new Doctor ID: $newDoctorId');
    return newDoctorId;
  }
  AddDoctor? addDoctor;
  Future<String?> _addDoctorsDetails(BuildContext context) async {
    final box = GetStorage();
    String newDoctorId = await _generateNewDoctorId();
    String userId = box.read('iUserTypeId') ?? '';
    String token = box.read('token') ?? '';

    Map<String, dynamic> doctorData = {
      "sTitle": "Dr",
      "sFname": fnameController.text,
      "sMname": mnameController.text,
      "sLname": lnameController.text,
      "sDegree": degreeController.text,
      "sMobile": mobileController.text,
      "sEmail": emailController.text,
      "sAddress": addressController.text,
    };

    print("🔹 API Request Body: $doctorData");

    if (await Utils.isConnected()) {
      try {
        final response = await _controller.addDoctorDetails(doctorData, token);
        if (response != null && response.statusCode == 200) {
          final addDoctor = AddDoctor.fromJson(response.data);
          print("✅ API Response: ${response.data}");

          // Add newly added doctor directly to the list
          setState(() {
            doctors.add(ReferralDr(
              iReferralID: newDoctorId,
              sReferralTitle: "Dr",
              sReferralName: "${fnameController.text} ${lnameController.text}",
            ));
          });

          _clearTextFields();
          Navigator.of(context).pop();
          _fetchReferralDrDetails(); // Refresh full list

          return addDoctor.message ?? "Doctor added successfully!";
        } else {
          print("⚠️ API response unsuccessful with status: ${response?.statusCode}");
          return "Failed to add doctor online.";
        }
      } catch (e) {
        print("❌ Exception during API call: $e");
        return "Error adding doctor online.";
      }
    } else {
      _onLoading();
      try {
        print('📦 Offline request body: $doctorData');

        String jsonRequestBody = jsonEncode(doctorData);

        Map<String, dynamic> data = {
          "doctor_no": newDoctorId,
          "doctor_id": '',
          'user_id': userId,
          'request': jsonRequestBody,
          'data': jsonRequestBody,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        int result = await AddDoctorOfflineDetailsTable.insert(data);
        print("✅ Inserted new record, rows affected: $result");

        if (result > 0) {
          setState(() {
            doctors.add(ReferralDr(
              iReferralID: newDoctorId,
              sReferralTitle: "Dr",
              sReferralName: "${fnameController.text} ${lnameController.text}",
            ));
          });

          Utils.showToastMessage('Doctor saved offline successfully.');
          Navigator.of(context).pop();
          return "Doctor added offline successfully!";
        } else {
          print("⚠️ Insert operation failed.");
          return "Failed to save doctor offline.";
        }
      } catch (e) {
        print("❌ Exception during offline save: $e");
        return "Error saving doctor offline.";
      }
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

  void _clearTextFields() {
    fnameController.clear();
    mnameController.clear();
    lnameController.clear();
    degreeController.clear();
    mobileController.clear();
    emailController.clear();
    addressController.clear();
  }
  Widget _buildEndDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Blue App Bar Style Header
          Container(
            color: Colors.blue,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 16.0),
            child: Center(
              child: Text(
                "Add Doctor Details",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: fnameController,
                      decoration: InputDecoration(
                        labelText: "First Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the first name";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: mnameController,
                      decoration: InputDecoration(
                        labelText: "Middle Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                    ),
                    TextFormField(
                      controller: lnameController,
                      decoration: InputDecoration(
                        labelText: "Last Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the last name";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: degreeController,
                      decoration: InputDecoration(
                        labelText: "Degree",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the degree";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: mobileController,
                      style: TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: "Mobile Number",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        counterText: "",
                      ),
                      maxLength: 10,
                      keyboardType: TextInputType.phone,
                    ),
                    TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email Id",
                        labelStyle: TextStyle(color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      // validator: (value) {
                      //   if (value == null || value.isEmpty) {
                      //     return "Please enter the email id";
                      //   }
                      //   String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
                      //   RegExp regExp = RegExp(emailPattern);
                      //   if (!regExp.hasMatch(value)) {
                      //     return "Please enter a valid email address";
                      //   }
                      //   return null;
                      // },
                    ),
                    TextFormField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: "Address",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      maxLines: 2,
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.0),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            String? message = await _addDoctorsDetails(context);

                            print("🔔 Final Result Message: $message");

                            if (message != null && message.toLowerCase().contains("successfully")) {
                              Navigator.pop(context);
                            }

                            Utils.showToastMessage(message ?? "An unexpected error occurred.");
                          }
                        },
                        child: Text(
                          '+ Add Doctor',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _showReferralDrSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 140, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300, // Set width for the popup
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 12.sp),
                        labelText: 'Search Referral Doctor',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200,
                        child: doctors.isNotEmpty
                            ?
                        ListView(
                          children: doctors
                              .where((doctor) => doctor.sReferralName
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((doctor) {
                            return ListTile(
                              title: Text(
                                '${doctor.sReferralTitle}. ${doctor.sReferralName}',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              onTap: () {
                                setState(() {
                                  selectedDoctor =
                                      doctor; // Update selected doctor
                                });
                                Navigator.pop(context); // Close the popup
                                // Call setState in the parent widget to update UI
                                this.setState(() {});
                              },
                            );
                          }).toList(),
                        )
                            :Center(
                            child: Text('No record found')

                        )
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Future.delayed(Duration(milliseconds: 100), () {
                                _scaffoldKey.currentState?.openEndDrawer();
                              });
                            },
                            child: Text(
                              '+ Add',
                              style: TextStyle(color: Colors.blue, fontSize: 12.sp),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Close',
                              style: TextStyle(color: Colors.red, fontSize: 12.sp),
                            ),
                          ),
                        ],
                      ),

                    )

                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
    endDrawer: _buildEndDrawer();
  }

  void _showTestSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 190, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    style: TextStyle(fontSize: 11.sp),
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelStyle: TextStyle(fontSize: 12.sp),
                      labelText: 'Search Test',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {}); // Trigger rebuild on search
                    },
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 200, // Set a height for the list
                    width: double.maxFinite,
                    child: ListView(

                      children: testNames
                          .where((test) => test.sServiceName!
                          .toLowerCase()
                          .contains(_searchController.text.toLowerCase()))
                          .map((test) {
                        return ListTile(
                          title: Text(
                            test.sServiceName ?? 'Unknown',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          onTap: () {
                            _addTest(test); // Add selected test
                            Navigator.pop(context); // Close the popup
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the popup
                      },
                      child: Text(
                        'Close',
                        style: TextStyle(color: Colors.blue, fontSize: 12.sp),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

// Function to add a selected test
  void _addTest(DataTest test) {
    setState(() {
      if (_selectedServiceIDs.contains(test.iServiceID)) {
        _selectedServiceIDs
            .remove(test.iServiceID); // Remove if already selected
      } else if (_selectedServiceIDs.length < 3) {
        _selectedServiceIDs.add(test.iServiceID!); // Add if less than 3
      }
      _selectedTests = _selectedServiceIDs.map((id) {
        return testNames
            .firstWhere((test) => test.iServiceID == id)
            .sServiceName ??
            'Unknown';
      }).toList();
      _hintText = _selectedTests.isNotEmpty
          ? 'Selected: ${_selectedTests.join(', ')}'
          : 'Select a test';
    });
  }

  Widget _buildTableHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 15),
      alignment: Alignment.center,
      child: Text(
        title,
        style:  TextStyle(
          color: Colors.blue.shade900,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTableCell(String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 5, vertical: 12), // Cell padding
      child: Center(
        child: Text(
          content.isNotEmpty?content:'N/A',
          style: const TextStyle(fontSize: 10),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  validation(){

    if(_isPatientNoSelected &&patientNo.isEmpty){
      Utils.showToastMessage('Enter Patient No.');
    }
    else if(_isBarcodeSelected && barcodeNo.isEmpty){
      Utils.showToastMessage(' Enter Barcode/No.');
    }
    else if(_isTestSelected && _selectedServiceIDs.isEmpty){
      Utils.showToastMessage('Select a test');
    }
    else if(_isDoctorDropdown && _selectedDoctorIds.isEmpty){
      Utils.showToastMessage('Select a doctor');
    }
    else {
      _fetchReceptionistData();
    }

  }


  void _showFilterMenu(BuildContext context) {
    showMenu(
      color: Colors.white,
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 0, 0),
      items: [
        PopupMenuItem<String>(
          value: 'Patient No.',
          child: Text('Patient No.', style: TextStyle(fontSize: 12.sp)),
          onTap: () {
            setState(() {
              textsearchController.text='';
              barcodeNo = '';
              patientNo= '';
              _isTestSelected = false;
              _isDoctorDropdown = false;
              _isBarcodeSelected = false;
              _isPatientNoSelected = true;
              _hintText = 'Enter Patient No.';
              _selectedDoctors.clear();
              _selectedTest = null;
              _selectedTests.clear();
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'Barcode/No.',
          child: Text('Barcode/No.', style: TextStyle(fontSize: 12.sp)),
          onTap: () {
            setState(() {
              textsearchController.text='';
              barcodeNo = '';
              patientNo= '';
              _isTestSelected = false;
              _isDoctorDropdown = false;
              _isBarcodeSelected = true;
              _isPatientNoSelected = false;
              _hintText = 'Enter Barcode/No.';
              _selectedDoctors.clear();
              _selectedTest = null;
              _selectedTests.clear();
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'Referral Doctor',
          child: Text('Referral Doctor', style: TextStyle(fontSize: 12.sp)),
          onTap: () {
            setState(() {
              _isTestSelected = false;
              _isDoctorDropdown = true;
              _isBarcodeSelected = false;
              _isPatientNoSelected = false;
              _hintText = 'Select a doctor';
              _selectedDoctors.clear();
              _selectedTest = null;
              _selectedTests.clear();
            });
          },
        ),
        PopupMenuItem<String>(
          value: 'Tests',
          child: Text('Tests', style: TextStyle(fontSize: 12.sp)),
          onTap: () {
            setState(() {
              _isTestSelected = true;
              _isDoctorDropdown = false;
              _isBarcodeSelected = false;
              _isPatientNoSelected = false;
              _hintText = 'Select a test';
              _selectedDoctors.clear();
              _selectedTest = null;
              _selectedTests.clear();
            });
          },
        ),
      ],
    );
  }
}
