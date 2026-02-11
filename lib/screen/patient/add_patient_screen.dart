import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/add_patient_controller.dart';
import 'package:medixcel_test_pro360/model/addPatient/add_patient.dart';
import 'package:medixcel_test_pro360/model/labTechnician/lab_technitian_class.dart';
import 'package:medixcel_test_pro360/model/search_patient/search_patient.dart';
import 'package:medixcel_test_pro360/Database/AddPatient/add_patient_offline_details_table.dart';
import 'package:medixcel_test_pro360/screen/workorder_with_test_profile/workorder_with_test_profile.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../common/constant.dart';
import '../../controller/abha_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../home_screen.dart';
import '../../model/abha/abha_profile_response.dart';
import '../../model/abha/link/abha_profile.dart';
import '../notification/notification_screen.dart';
import '../workorder/WorkorderScreen.dart';

import '../../model/abha/abha_error_response.dart';
import '../../model/abha/link/CheckAbhaAlreadyLink.dart';
import '../../model/abha/link/abha_patient_auth_res.dart';
import '../../model/abha/link/abha_profile.dart';
import '../../model/abha/link/authconfirm.dart';
import '../../model/abha/link/fetch_modes.dart';
import '../../model/abha/link/getStatus.dart';
import '../../model/abha/link/link_abha_error.dart';
import '../../model/abha/link/verify_otp_response.dart';
import '../notification/notification_screen.dart';
import '../patient/add_patient_screen.dart';

class AddPatientScreen extends StatefulWidget {
  AbhaProfile abhaProfile;
  String accessToken;
  bool abhaflag;
  bool abhaProfileFlag;
  String emailId;
  AbhaProfileListData? abhaProfileRes;

  AddPatientScreen(
      {Key? key,
      required this.abhaProfile,
      required this.abhaflag,
      required this.accessToken,
      required this.emailId,
      this.abhaProfileFlag = false,
      this.abhaProfileRes})
      : super(key: key);

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController patientEmailController = TextEditingController();
  TextEditingController patientAddressoneController = TextEditingController();
  TextEditingController patientAddresstwoController = TextEditingController();
  TextEditingController patientCityController = TextEditingController();
  TextEditingController patientPinCodeController = TextEditingController();
  TextEditingController emergencyNameController = TextEditingController();
  TextEditingController emergencyNumberController = TextEditingController();
  TextEditingController emergencyEmailController = TextEditingController();
  TextEditingController emergencyAddressController = TextEditingController();
  TextEditingController yearController = TextEditingController();
  TextEditingController monthController = TextEditingController();
  TextEditingController dayController = TextEditingController();

  PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isPatientAdded = false;
  String? gender_dropdownvalue;
  num? _patientId;
  String? _patientNumber;
  AddPatient? _addPatient;
  PatientData? patientData;
  var genderItems = ["Male", "Female"," Unknown", "Other"];
  var sRequestID = '', sHealthID = '', sHealthIdAccessToken = '';
  String _otpCode = "";
  bool _isOtpVerified = false;
  String dropdownvalue = 'Select';
  var checkedValue = false;
  var checkedIAgreeValue_1 = false;
  var checkedIAgreeValue_2 = false;
  var items = ['Select'];
  var abhaIdEnd = '@abdm';

  //var abhaIdEnd = '@sbx';
  bool sendOtpFlag = false, verifyOtpFlag = false;
  var txnID = '';
  var request_Id = '';
  TextEditingController abhaIdController = new TextEditingController();

  var scaffoldKey = GlobalKey<ScaffoldState>();
  PatientData? patient;

  void refresh() {
    setState(() {
      sendOtpFlag = false;
      verifyOtpFlag = false;
      items = ['Select'];
      dropdownvalue = 'Select';
      _otpCode = "";
      abhaIdController.text = '';
    });
  }

  Future<void> _savePatientDetails() async {
    if (gender_dropdownvalue == null) {
      gender_dropdownvalue = '';
    }
    final box = GetStorage();
    String newPatientId = await _generateNewPatientId();

    await AddPatientOfflineDetailsTable.initializeDatabase();
    int calculatedAge = 0,
        iPatAgeInTotalDays = 0;
    var selectedDOB = '';
    try {
      if (dobController.text.isNotEmpty) {
        calculatedAge = yearController.text.isNotEmpty
            ? int.tryParse(yearController.text) ?? 0
            : Utils.calculateAge(dobController.text);
        // iPatAgeInTotalDays = Utils.daysBetween(dobController.text);

        DateFormat dateFormat = DateFormat('dd/MM/yyyy');
        DateTime birthDate = dateFormat.parse(dobController.text);
        selectedDOB = DateFormat('dd-MM-yyyy').format(birthDate);
      }
    } catch (e) {}

    String userId = (box.read('iUserTypeId') ?? '');
    String authToken = (box.read('token') ?? '');
    if (await Utils.isConnected()) {
      _onLoading();
      Map<String, dynamic> jsonData = {
        "sTitle": "",
        "sFirstName":
            firstNameController.text.isNotEmpty ? firstNameController.text : "",
        "sMiddleName": "",
        "sLastName":
            lastNameController.text.isNotEmpty ? lastNameController.text : "",
        "dDOB":
            selectedDOB /*dobController.text.isNotEmpty ? dobController.text : ""*/,
        "iAge": yearController.text,
        "iPatAgeInTotalDays": iPatAgeInTotalDays,
        "iPatAgeInDays":dayController.text,

        "iPatAgeInTotalMonths":monthController.text,
        "sGender": gender_dropdownvalue!.isNotEmpty ? gender_dropdownvalue : "",
        "sMobile":
            mobileController.text.isNotEmpty ? (mobileController.text) : "",
        "sEmail": patientEmailController.text.isNotEmpty
            ? patientEmailController.text
            : "",
        "sAddress":
            '${patientAddressoneController.text.trim()} ${patientAddresstwoController.text.trim()}'
                    .trim()
                    .isNotEmpty
                ? '${patientAddressoneController.text.trim()} ${patientAddresstwoController.text.trim()}'
                : "",
        "sState": "",
        "sCity": patientCityController.text.isNotEmpty
            ? patientCityController.text
            : "",
        "sCountry": "",
        "sPincode": patientPinCodeController.text.isNotEmpty
            ? int.parse(patientPinCodeController.text)
            : "",
        "sRequestID": sRequestID,
        "sHealthID": sHealthID,
        "sHealthIdAccessToken": sHealthIdAccessToken
      };

var patient  = jsonEncode(jsonData);
      print('Patient JSON: $patient');

      print("Request add patient: $jsonData");
      final AddPatientController addPatientController = AddPatientController();
      try {
        final response =
            await addPatientController.addPatientResponse(authToken, jsonData);
        print("API Response: ${response?.data}");
        final addPatient = AddPatient.fromJson(response?.data);
        setState(() {
          _isPatientAdded = true;
          _patientId = addPatient.iPatientId;
          _patientNumber = addPatient.sPatientNo;
        });
      } catch (e) {
        print('Error sending data: $e');
        Utils.showToastMessage('Failed to add patient. Please try again.');
      } finally {
        Navigator.pop(context);
      }
    } else {
      _onLoading();

      try {
        final box = GetStorage();
        Map<String, dynamic> requestBody = {
          "sTitle": "",
          "sFirstName": firstNameController.text.isNotEmpty
              ? firstNameController.text
              : "",
          "sMiddleName": "",
          "sLastName":
              lastNameController.text.isNotEmpty ? lastNameController.text : "",
          "dDOB":
              selectedDOB /*dobController.text.isNotEmpty ? dobController.text : ""*/,
          "iAge": calculatedAge,
          "iPatAgeInTotalDays": iPatAgeInTotalDays,
          "sGender":
              gender_dropdownvalue!.isNotEmpty ? gender_dropdownvalue : "",
          "sMobile":
              mobileController.text.isNotEmpty ? (mobileController.text) : "",
          "sEmail": patientEmailController.text.isNotEmpty
              ? patientEmailController.text
              : "",
          "sAddress":
              '${patientAddressoneController.text.trim()} ${patientAddresstwoController.text.trim()}'
                      .trim()
                      .isNotEmpty
                  ? '${patientAddressoneController.text.trim()} ${patientAddresstwoController.text.trim()}'
                  : "",
          "sState": "",
          "sCity": patientCityController.text.isNotEmpty
              ? patientCityController.text
              : "",
          "sCountry": "",
          "sPincode": patientPinCodeController.text.isNotEmpty
              ? int.parse(patientPinCodeController.text)
              : "",
          "sRequestID": sRequestID,
          "sHealthID": sHealthID,
          "sHealthIdAccessToken": sHealthIdAccessToken
        };
        print('requestBody:$requestBody');

        String jsonRequestBody = jsonEncode(requestBody);

        patient = PatientData.fromJson(requestBody);

        print('Patient $patient');

        // Handle the response

        // final jsonResponse = jsonDecode(response.body);
        // SubmitTestVerification Response = SubmitTestVerification.fromJson(jsonResponse);

        String responsePatient = jsonEncode(_addPatient);

        // Use only the response data in the `data` map
        Map<String, dynamic> data = {
          "patient_no": newPatientId,
          "patient_id": '',
          'user_id': userId,
          'request': jsonRequestBody,
          'data': responsePatient,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await AddPatientOfflineDetailsTable.checkExistence(
            "user_id = ? AND patient_no = ?  AND isactive = ?",
            [userId, newPatientId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          /* // Update existing record to set `isactive` to 0
          Map<String, dynamic> updatedData = {
            'isactive': '0',
          };

          */

          int result = await AddPatientOfflineDetailsTable.update(
              data,
              "user_id = ? AND patient_no = ?  AND isactive = ?",
              [userId, newPatientId, 1]);

          /*int resultInsert = await AddPatientOfflineDetailsTable.insert(data);
          print("Updated record, rows affected: $result");
          print("Insert record, rows affected: $resultInsert");
           */
        } else {
          // Insert the new record
          int result = await AddPatientOfflineDetailsTable.insert(data);
          print("Inserted new record, rows affected: $result");
        }

        // Fetch all records to see the updated data
        List<Map<String, dynamic>> allData =
            await AddPatientOfflineDetailsTable.selectAll();

        for (var record in allData) {
          print("Full record save details patho:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          print('ddd\n');
        }

        _workorderDropdown();
        setState(() {
          _patientNumber = newPatientId;
          _isPatientAdded = true;
          print("Offline mode: new patient number set to $_patientNumber");
        });

        Utils.showToastMessage('Data save to offline');
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _workorderDropdown() async {
    String responsePatient = '';

    try {
      List<PatientData> patients = [];

      List<Map<String, dynamic>> results =
          await AddPatientOfflineDetailsTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      for (var row in results) {
        var requestData = row['request'];

        if (requestData != null) {
          try {
            String dataString = requestData.toString();

            Map<String, dynamic> decodeDetails = jsonDecode(dataString);

            if (decodeDetails != null) {
              PatientData data = PatientData(
                iPatientID: row['patient_id'].toString() ?? '',
                sPatientNo: row['patient_no'] ?? '',
                sPatientName: decodeDetails['sFirstName'] +
                        ' ' +
                        decodeDetails['sLastName'] ??
                    '',
                sPatientFirstName: decodeDetails['sFirstName'] ?? '',
                sPatientMiddleName: '',
                sPatientLastName: decodeDetails['sLastName'] ?? '',
                sGender: decodeDetails['sGender'] ?? '',
                dDOB: decodeDetails['dDOB'] ?? '',
                iAge: decodeDetails['iAge'] ?? '',
                sEmail: decodeDetails['sEmail'] ?? '',
                sMobile: decodeDetails['sMobile'] ?? '',
              );

              patients.add(data);
            }
          } catch (e) {
            print('Error in patient list: $e');
          }
        }
      }

      responsePatient = jsonEncode(patients);
    } catch (e) {
      print('Error fetching Patient details: $e');
    }

    if (responsePatient != null || responsePatient.isNotEmpty) {
      try {
        await WorkorderdropdownTable.initializeDatabase();

        Map<String, dynamic> updatedData = {
          'patient_response': responsePatient,
          'isactive': '1',
        };

        int result = await WorkorderdropdownTable.update(
            updatedData, "isactive = ?", [1]);

        print("Updated record, rows affected WorkorderdropdownTable: $result");

        List<Map<String, dynamic>> allData =
            await WorkorderdropdownTable.selectAll();

        print("WorkorderdropdownTable Full record:");

        for (var record in allData) {
          record.forEach((key, value) {
            print('$key: $value');
          });

          print('ttt\n');
        }
      } catch (e) {
        print(e);
      }
    }
  }

  Future<String> _generateNewPatientId() async {
    // Ensure the database is initialized first
    await AddPatientOfflineDetailsTable.initializeDatabase();

    // Get the last patient ID from the database
    int lastId = await AddPatientOfflineDetailsTable.getLastPatientId() ?? 0;

    // Increment the last ID by 1 to generate the new patient ID
    int nextIdNumber = lastId + 1;
    String newPatientId = 'P10000000${nextIdNumber.toString()}';

    // Print the generated patient ID
    print('Generated new patient ID: $newPatientId');

    return newPatientId;
  }

  @override
  void initState() {
    //Constant.tokenAadhar = Utils.generateAbhaToken();
    if (widget.abhaflag) {
      firstNameController.text = widget.abhaProfile.firstName ?? '';
      lastNameController.text = widget.abhaProfile.lastName ?? '';

      mobileController.text = widget.abhaProfile.mobile ?? '';
      patientEmailController.text = widget.emailId ?? '';
      patientAddressoneController.text = widget.abhaProfile.address ?? '';
      patientCityController.text = widget.abhaProfile.districtName ?? '';
      patientPinCodeController.text = widget.abhaProfile.pinCode ?? '';
      sRequestID = widget.abhaProfile.requestid ?? '';
      sHealthID = widget.abhaProfile.abhaAddress ?? '';
      sHealthIdAccessToken = widget.accessToken;

      if (widget.abhaProfile.dateOfBirth != null &&
          widget.abhaProfile.dateOfBirth!.isNotEmpty) {
        try {
          List<String> dateParts = widget.abhaProfile.dateOfBirth!.split("-");

          String day = dateParts[0];
          String month = dateParts[1];
          String year = dateParts[2];
          dobController.text =
              '${day.trim() ?? ''}/${month.trim() ?? ''}/${year.trim() ?? ''}';
          /*DateFormat dateFormat = DateFormat('dd-MM-yyyy');
          // Parse the dateString to DateTime
          DateTime birthDate = dateFormat.parse(widget.abhaProfile.dateOfBirth!);
          dobController.text = DateFormat('dd/MM/yyyy').format(birthDate);*/
        } catch (e) {
          dobController.text = '';
        }
      }

      var abhaId = sHealthID;
      abhaIdController.text = abhaId.replaceAll("@abdm", "");

      if (widget.abhaProfile.gender != null &&
          widget.abhaProfile.gender != '') {
        if (widget.abhaProfile.gender == 'M') {
          gender_dropdownvalue = 'Male';
        } else if (widget.abhaProfile.gender == 'F') {
          gender_dropdownvalue = 'Female';
        }
      }
    } else if (widget.abhaProfileFlag) {
      if (widget.abhaProfileRes?.name != null) {
        try {
          List<String>? nameParts = widget.abhaProfileRes?.name!.split(" ");
          firstNameController.text = nameParts?[0] ?? '';
          lastNameController.text = (nameParts?.length == 3)
              ? (nameParts![2])
              : (nameParts?[1] ?? '');
        } catch (e) {}
      }

      if (widget.abhaProfileRes?.patient?.identifiers != null &&
          widget.abhaProfileRes!.patient!.identifiers!.isNotEmpty) {
        if (widget.abhaProfileRes?.patient?.identifiers![0].type != null) {
          if (widget.abhaProfileRes?.patient?.identifiers![0].type ==
              'MOBILE') {
            mobileController.text =
                widget.abhaProfileRes?.patient?.identifiers![0].value ?? '';
          }
        }
      }

      // patientEmailController.text = widget.emailId??'';
      patientAddressoneController.text =
          widget.abhaProfileRes?.patient?.address?.line ?? '';
      patientAddresstwoController.text =
          widget.abhaProfileRes?.patient?.address?.state ?? '';
      patientCityController.text =
          widget.abhaProfileRes?.patient?.address?.district ?? '';
      patientPinCodeController.text =
          widget.abhaProfileRes?.patient?.address?.pincode ?? '';

      sRequestID = widget.abhaProfileRes?.requestId ?? '';
      sHealthID = widget.abhaProfileRes?.healthId ?? '';
      // sHealthIdAccessToken = widget.accessToken;
      dobController.text =
          '${widget.abhaProfileRes?.patient?.dayOfBirth ?? ''}/${widget.abhaProfileRes?.patient?.monthOfBirth ?? ''}/${widget.abhaProfileRes?.patient?.yearOfBirth ?? ''}';

      if (widget.abhaProfileRes?.patient?.gender != null &&
          widget.abhaProfileRes?.patient?.gender != '') {
        if (widget.abhaProfileRes?.patient?.gender == 'M') {
          gender_dropdownvalue = 'Male';
        } else if (widget.abhaProfileRes?.patient?.gender == 'F') {
          gender_dropdownvalue = 'Female';
        }
      }
    }
    //abhaIdController.text = '91113084360800';
    //abhaIdController.text = 'rohit121881';
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _onTabTapped(int index) {
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (widget.abhaflag) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => MainHomeScreen(
                    currentIndex: 0,
                  )));
        } else {
          Navigator.of(context).pop(1);
        }
        return true;
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Row(
            children: [
              InkWell(
                onTap: () {
                  if (widget.abhaflag) {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => MainHomeScreen(
                              currentIndex: 0,
                            )));
                  } else {
                    Navigator.of(context).pop();
                  }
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
                      Icons.person_add,
                      color: Colors.blue,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Add Patient',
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
                    IconButton(
                      icon: Icon(
                        Icons.home,
                        color: Colors.blue,
                        size: 28.sp,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
              Spacer(),
            ],
          ),
          automaticallyImplyLeading: false,
          actions: <Widget>[Container()],
        ),
        endDrawer: SafeArea(
          child: Drawer(
            child: _drawer(),
          ),
        ),
        body: _isPatientAdded
            ? _buildSuccessMessage()
            : SafeArea(
              child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                alignment: Alignment.center,
                                width: 100.w,
                                height: 30.h,
                                child: TextFormField(
                                  readOnly:
                                      widget.abhaflag == true ? true : false,
                                  controller: abhaIdController,
                                  style: TextStyle(
                                    fontSize: 11,
                                  ),
                                  //keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: 'ABHA ID',
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            bottomLeft: Radius.circular(10)),
                                        borderSide:
                                            BorderSide(color: Colors.blue)),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            bottomLeft: Radius.circular(10)),
                                        borderSide:
                                            BorderSide(color: Colors.blue)),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(10),
                                          bottomLeft: Radius.circular(10)),
                                      borderSide: BorderSide(color: Colors.blue),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      //vertical: 14.sp,
                                      horizontal: 16.sp,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter ABHA ID';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            Container(
                              alignment: Alignment.center,
                              width: 80.w,
                              height: 30.h,
                              child: TextFormField(
                                readOnly: true,
                                // controller: usernameController,
                                style: TextStyle(fontSize: 11),
                                keyboardType: TextInputType.number,
                                initialValue: abhaIdEnd,
                                decoration: InputDecoration(
                                  fillColor: Colors.grey[150],
                                  filled: true,
                                  hintText: abhaIdEnd,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(10),
                                          bottomRight: Radius.circular(10)),
                                      borderSide: BorderSide(color: Colors.grey)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(10),
                                          bottomRight: Radius.circular(10)),
                                      borderSide: BorderSide(color: Colors.grey)),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(10),
                                        bottomRight: Radius.circular(10)),
                                    borderSide: BorderSide(color: Colors.grey),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.sp,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter ABHA ID';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: Wrap(
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: InkWell(
                                      onTap: () {
                                        if (widget.abhaflag == false) {
                                          if (abhaIdController.text.isNotEmpty) {
                                            _getHealthIdPatients();
                                          } else {
                                            Utils.showToastMessage(
                                                'Enter ABHA ID');
                                          }
                                        }
                                      },
                                      child: Container(
                                        //width: 240.w,
                                        height: 30.h,
                                        //padding: EdgeInsets.all(6.w),
                                        decoration: BoxDecoration(
                                          color: widget.abhaflag
                                              ? Colors.grey
                                              : Colors.blue,
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                          border: Border.all(
                                              color: widget.abhaflag
                                                  ? Colors.grey
                                                  : Colors.blue,
                                              width: 1.w),
                                        ),
                                        child: Align(
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Link ABHA',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 50.0, right: 50, top: 20, bottom: 20),
                        child: SizedBox(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _buildTabIcon(0),
                              _buildLine(0),
                              _buildTabIcon(1),
                              // _buildLine(1),
                              // _buildTabIcon(2),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        _getPageTitle(_currentPage),
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      Container(
                        height: 450.sp,
                        child: PageView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: _pageController,
                          onPageChanged: _onPageChanged,
                          children: [
                            _buildTableOne(),
                            _buildTableTwo(),
                            // _buildTableThree(),
                          ],
                        ),
                      ),
                      /*_buildNextButton(),*/
                      SizedBox(height: 20.sp),
                    ],
                  ),
                ),
            ),
      
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Padding(
          padding: EdgeInsets.only(bottom: 0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/icons_tick.svg',
                  width: 150.w,
                  height: 150.h,
                ),
                SizedBox(height: 40.sp),
                Text(
                  'Patient Added Successfully!',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.sp),
                /* Text(
                  'Patient ID generated',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.sp),
                Text(
                  _patientId != null ? _patientId.toString() : 'N/A',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),*/
                SizedBox(height: 15.sp),
                Text(
                  'Patient number generated',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.sp),
                Text(
                  _patientNumber != null ? _patientNumber.toString() : 'N/A',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                    height: 20.w), // Space between the container and the button
                ElevatedButton(
                  onPressed: () {
                    patient = PatientData(
                      iPatientID: _patientId.toString() ?? '',
                      sPatientNo: _patientNumber ?? '',
                      sPatientName: firstNameController.text +
                          ' ' +
                          lastNameController.text,
                      sPatientFirstName: firstNameController.text ?? '',
                      sPatientMiddleName: '',
                      sPatientLastName: lastNameController.text ?? '',
                      sGender: gender_dropdownvalue ?? '',
                      dDOB: dobController.text ?? '',
                      iAge: 23,
                      sEmail: patientEmailController.text ?? '',
                      sMobile: mobileController.text ?? '',
                    );

                    Navigator.pop(context);
                    /*Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => WorkorderScreen(
                          patientNumber: _patientNumber ?? '',
                          iPatientID: _patientId.toString() ?? '',
                          patient: patient!,sHealthID: sHealthID,accessToken: sHealthIdAccessToken,abhaflag: widget.abhaflag,
                        )));*/
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => AddWorkorderWithTestProfileScreen(
                              patientNumber: _patientNumber ?? '',
                              iPatientID: _patientId.toString() ?? '',
                              patient: patient!,
                              sHealthID: sHealthID,
                              accessToken: sHealthIdAccessToken,
                              abhaflag: widget.abhaflag,
                            )));
                    // Add your onPressed logic here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Continue To Add Workorder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(width: 4.w), // Space between text and icon
                      Icon(
                        Icons.arrow_forward, // Arrow icon
                        color: Colors.white,
                        size: 16.sp, // Adjust icon size as needed
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50.sp),
                InkWell(
                  onTap: () {
                    if (widget.abhaflag) {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => MainHomeScreen(
                                currentIndex: 0,
                              )));
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(0),
                    child: Text(
                      'Go Back to home',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.blue,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: SizedBox(
        width: 125.w,
        height: 40.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            if (_currentPage == 0 && _validateTableOne()) {
              _pageController.nextPage(
                duration: Duration(milliseconds: 300),
                curve: Curves.easeIn,
              );
            } else if (_currentPage == 1 && _validateTableTwo()) {
              _savePatientDetails();
              // _pageController.nextPage(
              //   duration: Duration(milliseconds: 300),
              //   curve: Curves.easeIn,
              // );
            }
            // else if (_currentPage == 2 && _validateTableThree()) {
            //   setState(() {
            //     _isPatientAdded = true;
            //   });
            //   _savePatientDetails();
            // }
          },
          child: _currentPage < 1
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                    ),
                  ],
                )
              : Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildTabIcon(int index) {
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: Container(
        width: 20.sp,
        height: 20.sp,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _currentPage >= index ? Colors.blue : Colors.blue[100]!,
        ),
      ),
    );
  }

  String _getPageTitle(int pageIndex) {
    switch (pageIndex) {
      case 0:
        return 'Patient Demographics';
      case 1:
        return 'Patient Address';
      case 2:
        return "Patient's Emergency Contact";
      default:
        return '';
    }
  }

  Widget _buildLine(int leftIndex) {
    return Expanded(
      child: Container(
        height: 4.sp,
        color: _currentPage > leftIndex ? Colors.blue : Colors.blue[100],
      ),
    );
  }

  bool _validateTableOne() {
    if (firstNameController.text.isEmpty) {
      Utils.showToastMessage('Please enter first name');
      return false;
    }
    if (lastNameController.text.isEmpty) {
      Utils.showToastMessage('Please enter Last name');
      return false;
    }
    // if (dobController.text.isEmpty) {
    //   Utils.showToastMessage('Please select date of birth');
    //   return false;
    // }
    if (gender_dropdownvalue == null || gender_dropdownvalue!.isEmpty) {
      Utils.showToastMessage('Please select gender');
      return false;
    }
    // if (mobileController.text.isEmpty || mobileController.text.length != 10) {
    //   Utils.showToastMessage('Please enter a valid mobile number');
    //   return false;
    // }
    // if (patientEmailController.text.isEmpty) {
    //   Utils.showToastMessage('Please enter email address');
    //   return false;
    // }
    return true;
  }

  bool _validateTableTwo() {
    // if (patientAddressoneController.text.isEmpty) {
    //   Utils.showToastMessage('Please enter flat no & building name');
    //   return false;
    // }
    // if (patientAddresstwoController.text.isEmpty) {
    //   Utils.showToastMessage('Please enter area name');
    //   return false;
    // }
    // if (patientCityController.text.isEmpty) {
    //   Utils.showToastMessage('Please enter city');
    //   return false;
    // }
    // if (patientPinCodeController.text.isEmpty || patientPinCodeController.text.length != 6) {
    //   Utils.showToastMessage('Please enter a valid pin code');
    //   return false;
    // }
    return true;
  }

  FocusNode mobile_focus = FocusNode();
  bool isAgeReadOnly = false;

  Widget _buildAgeField(TextEditingController controller, String label, bool readOnly) {
    return Container(
      //width: 75,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(vertical: 8.0),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            style: TextStyle(fontSize: 11.sp),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 10.sp),
          ),
        ],
      ),
    );
  }
  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        dobController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
        isAgeReadOnly = true;

        // Auto-calculate and fill age fields
        final now = DateTime.now();
        int years = now.year - pickedDate.year;
        int months = now.month - pickedDate.month;
        int days = now.day - pickedDate.day;

        if (days < 0) {
          final prevMonth = DateTime(now.year, now.month, 0);
          days += prevMonth.day;
          months -= 1;
        }
        if (months < 0) {
          months += 12;
          years -= 1;
        }

        yearController.text = years.toString();
        monthController.text = months.toString();
        dayController.text = days.toString();

        mobile_focus.requestFocus();
      });
    }
  }

  Widget _buildTableOne() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Table(
            border: TableBorder.all(color: Colors.grey, width: 1),
            children: [
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Text('First Name',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11.sp)),
                        Text('*',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11.sp,
                                color: Colors.red)),
                      ],
                    ),
                  ),
                  TextFormField(
                    textInputAction: TextInputAction.next,
                    controller: firstNameController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter First Name',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Text('Last Name',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11.sp)),
                        Text('*',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11.sp,
                                color: Colors.red)),
                      ],
                    ),
                  ),
                  TextFormField(
                    textInputAction: TextInputAction.next,
                    controller: lastNameController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Last Name',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Text(
                          'Date of Birth',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp),
                        ),
                        // Text('*',
                        //     style: TextStyle(
                        //         fontWeight: FontWeight.bold,
                        //         fontSize: 11.sp,
                        //         color: Colors.red)),
                        SizedBox(width: 30.sp),
                        GestureDetector(
                          onTap: () {
                            _selectDate(context);
                          },
                          child: Icon(Icons.calendar_today, size: 20.sp),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _selectDate(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        dobController.text.isEmpty
                            ? 'dd/MM/yyyy'
                            : dobController.text,
                        style: TextStyle(fontSize: 11.sp),
                      ),
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Age',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start, // aligns children to start horizontally
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildAgeField(yearController, 'Year(s)', isAgeReadOnly),
                        ),
                        SizedBox(width: 3),
                        Expanded(
                          child: _buildAgeField(monthController, 'Month(s)', isAgeReadOnly),
                        ),
                        SizedBox(width: 3),
                        Expanded(
                          child: _buildAgeField(dayController, 'Day(s)', isAgeReadOnly),
                        ),
                       /* _buildAgeField(yearController, 'Year(s)', isAgeReadOnly),
                        SizedBox(width: 3),
                        _buildAgeField(monthController, 'Month(s)', isAgeReadOnly),
                        SizedBox(width: 3),
                        _buildAgeField(dayController, 'Day(s)', isAgeReadOnly),*/
                      ],
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gender',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp,
                          ),
                        ),
                        Text(
                          '*',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(left: 3),
                    // height: 40.h,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      child: DropdownButton(
                        isDense: true,
                        hint: Text(
                          "Select an option",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.normal,
                            fontSize: 10.sp,
                          ),
                        ),
                        value: gender_dropdownvalue,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        underline: Container(),
                        // Removes the default underline
                        items: genderItems.map((String items) {
                          return DropdownMenuItem(
                            value: items,
                            child: Text(
                              items,
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 11.sp,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            gender_dropdownvalue = newValue!;
                            mobile_focus.requestFocus();
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Text('Mobile No',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11.sp)),
                        // Text('*',
                        //     style: TextStyle(
                        //         fontWeight: FontWeight.bold,
                        //         fontSize: 11.sp,
                        //         color: Colors.red)),
                      ],
                    ),
                  ),
                  TextFormField(
                    textInputAction: TextInputAction.next,
                    focusNode: mobile_focus,
                    controller: mobileController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Mobile No',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Email Address',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: patientEmailController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Email Address',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildTableTwo() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Table(
            border: TableBorder.all(color: Colors.grey, width: 1),
            children: [
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Flat no & building name',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: patientAddressoneController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Flat no & building name',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Area name',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: patientAddresstwoController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Area name',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('City',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: patientCityController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter City',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Pin Code',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: patientPinCodeController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Pincode',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                  ),
                ],
              ),
            ],
          ),
          _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildTableThree() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Table(
            border: TableBorder.all(color: Colors.grey, width: 1),
            children: [
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Full Name',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: emergencyNameController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Full Name',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Mobile No',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: emergencyNumberController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Mobile No',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Email',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: emergencyEmailController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Email Address',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Address',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 11.sp)),
                  ),
                  TextFormField(
                    controller: emergencyAddressController,
                    style: TextStyle(fontSize: 11),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter Address',
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _drawer() {
    return Container(
      child: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 20,
                ),
                Visibility(
                  visible: sendOtpFlag,
                  child: Text(
                    'Authentication Method',
                    style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Visibility(
                  visible: sendOtpFlag,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5.0),
                        border: Border.all(
                            color: Colors.blue,
                            style: BorderStyle.solid,
                            width: 0.50),
                      ),
                      child: DropdownButton(
                        isExpanded: true,
                        isDense: true,
                        // Initial Value
                        value: dropdownvalue,
                        underline: SizedBox(),
                        // Down Arrow Icon
                        icon: const Icon(Icons.keyboard_arrow_down),

                        // Array list of items
                        items: items.map((String items) {
                          return DropdownMenuItem(
                            value: items,
                            child: Text(
                              items,
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp),
                            ),
                          );
                        }).toList(),
                        // After selecting the desired option,it will
                        // change button value to selected value
                        onChanged: (String? newValue) {
                          /* if (newValue == 'Aadhaar') {
                          token = Utils.generateAbhaTokenUAT();
                        }
                        else {
                          token = Utils.generateAbhaToken();
                        }*/

                          setState(() {
                            //token;
                            dropdownvalue = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                Visibility(
                  visible: sendOtpFlag,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.w),
                    child: InkWell(
                      onTap: () {
                        if (dropdownvalue != 'Select') {
                          _authGetOTP();
                        } else {
                          Utils.showToastMessage(
                              'Select Authentication Method');
                        }
                      },
                      child: Container(
                        //width: 240.w,
                        height: 50.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(color: Colors.green, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Send OTP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Visibility(
                  visible: verifyOtpFlag,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0.w),
                    child: PinCodeTextField(
                      appContext: context,
                      length: 6,
                      onChanged: (value) {
                        _otpCode = value;
                      },
                      onCompleted: (value) {
                        //_verifyOtp();
                      },
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(5),
                        fieldHeight: 35.h,
                        fieldWidth: 30.w,
                        activeFillColor: Colors.white,
                        inactiveFillColor: Colors.white,
                        selectedFillColor: Colors.white,
                        activeColor: Colors.blue,
                        selectedColor: Colors.blue,
                        inactiveColor: Colors.grey,
                      ),
                      keyboardType: TextInputType.number,
                      cursorColor: Colors.blue,
                    ),
                  ),
                ),
                Visibility(
                  visible: verifyOtpFlag,
                  child: Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: InkWell(
                      onTap: () {
                        if (_otpCode.isNotEmpty) {
                          _authverifyOTP();
                        } else {
                          Utils.showToastMessage('Enter OTP');
                        }
                      },
                      child: Container(
                        //width: 240.w,
                        height: 50.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(color: Colors.green, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Verify & Link',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                /*
              Container(
                //width: 240.w,
                height: 50.h,
                //padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child:  Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '    I hereby declare that',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20,),

              Container(
                //width: 240.w,
                //height: 50.h,
                //padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child:  Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start ,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          //const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedValue,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedValue = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          const Text(
                            'I Agree',
                            style: TextStyle(fontSize: 11.0),
                          ),
                        ],
                      ),
                      SizedBox(height: 10,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //  const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_1,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_1 = newValue!;
                              });
                            },
                          ),
                          // const SizedBox(width: 10),
                          Flexible(
                            child: const Text(
                              'This website is designed, developed, maintained and its content provided by Unique Identification Authority of India (UIDAI). Though all efforts have been made to ensure the accuracy and currency of the content on this website, the same should not be construed as a statement of law or used for any legal purposes. ',
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          //const SizedBox(width: 10),
                          Checkbox(
                            // tristate: true, // Example with tristate
                            value: checkedIAgreeValue_2,
                            onChanged: (bool? newValue) {
                              setState(() {
                                checkedIAgreeValue_2 = newValue!;
                              });
                            },
                          ),
                          //  const SizedBox(width: 10),
                          Flexible(
                            child: const Text(
                              'This website is designed, developed, maintained and its content provided by Unique Identification Authority of India (UIDAI). Though all efforts have been made to ensure the accuracy and currency of the content on this website, the same should not be construed as a statement of law or used for any legal purposes. ',
                              style: TextStyle(fontSize: 11.0),
                            ),
                          ),
                        ],
                      ),
                    ],),
                ),
              ),
*/
              ],
            ),
          ),
        ),
      ),
    );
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

  Future<void> _fetchModes() async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData = {
          "health_id": '${abhaIdController.text}$abhaIdEnd'
        };

        response = await _abhaController.fetchModes(jsonData, '');
        Navigator.pop(context);
        if (response != null && response.statusCode == 200) {
          FetchModes fetchModes = FetchModes.fromJson(response.data);

          if (fetchModes.authMethods != null) {
            items.addAll(fetchModes.authMethods!);
            scaffoldKey.currentState?.openEndDrawer();
          }

          setState(() {
            items;
            sendOtpFlag = true;
          });
        } else {
          LinkAbhaError abhaErrorResponse =
              LinkAbhaError.fromJson(response.data);
          //Utils.showToastMessage(abhaErrorResponse.errorDetails?.message ?? '');
          showAlertDialog(
              context, abhaErrorResponse.errorDetails?.message ?? '');
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          LinkAbhaError abhaErrorResponse = LinkAbhaError.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.errorDetails?.message ?? '');
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Navigator.pop(context);
        LinkAbhaError abhaErrorResponse = LinkAbhaError.fromJson(e);
        Utils.showToastMessage(abhaErrorResponse.errorDetails?.message ?? '');
        print("Exception: $e");
      } finally {}
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getHealthIdPatients() async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();
      final box = GetStorage();
      String token = (box.read('token') ?? '');
      try {
        Map<String, dynamic> jsonData = {
          "health_id": '${abhaIdController.text}$abhaIdEnd'
        };

        final response =
            await _abhaController.getHealthIdPatients(jsonData, token);

        if (response != null && response.statusCode == 200) {
          CheckAbhaAlreadyLink fetchModes =
              CheckAbhaAlreadyLink.fromJson(response.data);
          // Utils.showToastMessage(fetchModes.message??Constant.tryAgainMsg);
          //
          if (fetchModes.bIsLinked!) {
            Navigator.pop(context);
            showAlertDialogData(context,
                fetchModes.message ?? Constant.tryAgainMsg, fetchModes);
          } else {
            Navigator.pop(context);
            // Utils.showToastMessage(fetchModes.message??Constant.tryAgainMsg);
            _fetchModes();
          }
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Navigator.pop(context);
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {}
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  showAlertDialogData(
      BuildContext context, var msg, CheckAbhaAlreadyLink fetchModes) {
    // set up the button
    Widget okButton = TextButton(
      child: Text("OK"),
      onPressed: () {
        Navigator.pop(context);
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      // title: Text("My title"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 10,
          ),
          Text(msg ?? ''),
          SizedBox(
            height: 25,
          ),
          Text('Patient Name: ${fetchModes.oPatient?.sPatientName ?? ''}'),
          SizedBox(
            height: 10,
          ),
          Text('Patient No: ${fetchModes.oPatient?.sPatientNo ?? ''}')
        ],
      ),
      actions: [
        okButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  showAlertDialog(BuildContext context, var msg) {
    // set up the button
    Widget okButton = TextButton(
      child: Text("OK"),
      onPressed: () {
        Navigator.pop(context);
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      // title: Text("My title"),
      content: Text(msg ?? ''),
      actions: [
        okButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  Future<void> _authGetOTP() async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData = {
          "health_id": '${abhaIdController.text}$abhaIdEnd',
          "auth_mode": dropdownvalue
        };

        response = await _abhaController.authGetOTP(jsonData, '');

        if (response != null && response.statusCode == 200) {
          VerifyOtpResponse fetchModes =
              VerifyOtpResponse.fromJson(response.data);

          if (fetchModes.statusCode == 200) {
            sendOtpFlag = false;
            verifyOtpFlag = true;
            Utils.showToastMessage(fetchModes.message ?? '');
            txnID = fetchModes.txnId ?? '';
            setState(() {
              sendOtpFlag;
              verifyOtpFlag;
            });
          } else {
            Utils.showToastMessage(fetchModes.message ?? '');
          }
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _authverifyOTP() async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData = {
          "txnId": txnID,
          "otp": _otpCode,
          "auth_mode": dropdownvalue
        };

        response = await _abhaController.authVerifyOTP(jsonData, '');

        if (response != null && response.statusCode == 200) {
          VerifyOtpResponse verifyOtpResponse =
              VerifyOtpResponse.fromJson(response.data);
          if (verifyOtpResponse.authResult == "success") {
            //refresh();
            _abhaProfile(verifyOtpResponse.tokens?.token ?? '');
          }
          Utils.showToastMessage(
              verifyOtpResponse.message ?? Constant.tryAgainMsg);
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  AbhaProfile abhaProfile = new AbhaProfile();

  Future<void> _abhaProfile(var tokenValue) async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      bool loadFlag = true;
      try {
        var response;
        Map<String, dynamic> jsonData = {"X-Token": "Bearer $tokenValue"};

        response = await _abhaController.abhaProfile(jsonData, '');

        if (response != null && response.statusCode == 200) {
          abhaProfile = AbhaProfile.fromJson(response.data);

          widget.abhaProfile = abhaProfile;
          widget.abhaflag = true;
          setState(() {
            if (widget.abhaflag) {
              firstNameController.text = widget.abhaProfile.firstName ?? '';
              lastNameController.text = widget.abhaProfile.lastName ?? '';
              dobController.text = widget.abhaProfile.dateOfBirth ?? '';
              //gender_dropdownvalue = widget.abhaProfile.gender??'';
              mobileController.text = widget.abhaProfile.mobile ?? '';
              patientEmailController.text = '';
              patientAddressoneController.text =
                  widget.abhaProfile.address ?? '';
              patientCityController.text =
                  widget.abhaProfile.districtName ?? '';
              patientPinCodeController.text = widget.abhaProfile.pinCode ?? '';

              sRequestID = widget.abhaProfile.requestid ?? '';
              sHealthID = widget.abhaProfile.abhaAddress ?? '';
              sHealthIdAccessToken = widget.accessToken;

              if (widget.abhaProfile.gender != null &&
                  widget.abhaProfile.gender != '') {
                if (widget.abhaProfile.gender == 'M') {
                  gender_dropdownvalue = 'Male';
                } else if (widget.abhaProfile.gender == 'F') {
                  gender_dropdownvalue = 'Female';
                }
              }
            }
          });
          loadFlag = false;
          Navigator.pop(context);
          scaffoldKey.currentState?.closeEndDrawer();
          _abhapatientAuth();
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        if (loadFlag) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _abhapatientAuth() async {
    if (await Utils.isConnected()) {
      bool loadFlag = true;
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      var tokenValue = '';
      try {
        var response;
        Map<String, dynamic> jsonData = {
          "health_id": '${abhaIdController.text}$abhaIdEnd',
          "purpose": "KYC_AND_LINK",
          "auth_mode": "DEMOGRAPHICS"
        };

        response = await _abhaController.abhapatientAuth(jsonData, '');

        if (response != null && response.statusCode == 200) {
          AbhaPatientAuthRes authRes =
              AbhaPatientAuthRes.fromJson(response.data);
          request_Id = authRes.requestId ?? '';
          loadFlag = false;
          Navigator.pop(context);
          _abhaAuthStatus();
        } else {
          //Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          /*Utils.showToastMessage(
              "Server error: Unable to process the request.");*/
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          //Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        // Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        if (loadFlag) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _abhaAuthStatus() async {
    if (await Utils.isConnected()) {
      ABHAController _abhaController = new ABHAController();
      bool loadFlag = true;
      var tokenValue = '';
      try {
        var response;
        Map<String, dynamic> jsonData = {"request_id": request_Id};
        //_onLoading();

        response = await _abhaController.abhaAuthStatus(jsonData, '');

        if (response != null && response.statusCode == 200) {
          GetStatus fetchModes = GetStatus.fromJson(response.data);
          loadFlag = false;
          //Navigator.pop(context);
          if (fetchModes.status ==
              'waiting-confirmation' /*||fetchModes.status=='pending'*/) {
            _abhaAuthConfirm();
          } else if (fetchModes.status == 'completed') {
            if (fetchModes.auth != null) {
              var token = fetchModes.auth?.accessToken ?? '';
              Utils.showToastMessage('ABHA Link Successfully');
              refresh();

              widget.accessToken = token;

              // Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: true, abhaProfile: abhaProfile, accessToken: token,)));
            }
          } else {
            _abhaAuthStatus();
          }
        } else {
          // Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          /* Utils.showToastMessage(
              "Server error: Unable to process the request.");*/
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          // Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          // Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        // Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        if (loadFlag) {
          // Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _abhaAuthConfirm() async {
    if (await Utils.isConnected()) {
      bool loadFlag = true;
      //_onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData = {
          "request_id": request_Id,
          "credential": {
            "demographic": {
              "name": abhaProfile.fullName ?? '',
              "gender": abhaProfile.gender ?? '',
              "dateOfBirth": abhaProfile.dateOfBirth ?? '',
              "identifier": {"type": "MOBILE", "value": abhaProfile.mobile}
            }
          }
        };

        response = await _abhaController.abhaAuthConfirm(jsonData, '');

        if (response != null && response.statusCode == 200) {
          Authconfirm authconfirm = Authconfirm.fromJson(response.data);
          if (authconfirm.success!) {
            loadFlag = false;
            // Navigator.pop(context);
            _abhaAuthStatus();
          } else {
            Utils.showToastMessage(Constant.tryAgainMsg);
          }
        } else {
          //Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          /*Utils.showToastMessage(
              "Server error: Unable to process the request.");*/
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse =
              AbhaErrorResponse.fromJson(e.response);
          //Utils.showToastMessage(abhaErrorResponse.details![0].message ?? '');
        } else {
          // Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e);

        //AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson();
        //Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        if (loadFlag) {
          // Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
}
