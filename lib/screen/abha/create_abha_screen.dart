import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/model/abha/VerifyOtpAadhaarFirstTimeResponse.dart';
import 'package:medixcel_test_pro360/model/abha/abha_response.dart';
import 'package:medixcel_test_pro360/model/abha/create_abha_aadhaar_response.dart';
import 'package:medixcel_test_pro360/model/abha/create_abha_mobile_response.dart';
import 'package:medixcel_test_pro360/model/abha/link/abha_profile.dart';
import 'package:medixcel_test_pro360/model/abha/mobile_abha_suggestion.dart';
import 'package:medixcel_test_pro360/screen/abha/abha_user_add.dart';

//import 'package:get/get_connect/http/src/response/response.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/abha_controller.dart';
import 'package:dio/dio.dart';

import '../../controller/profile_details_controller.dart';
import '../../model/abha/aadhar_patient_profile.dart';
import '../../model/abha/abha_error_response.dart';
import '../../model/abha/abha_mobile_generate_OTP.dart';
import '../../model/abha/create_abha_aadhaar_error_response.dart';
import '../../model/abha/create_abha_resposne.dart';
import '../../model/abha/create_new_abha_error.dart';
import '../../model/abha/error_response.dart';
import '../../model/abha/get_abha_card_response.dart';
import '../../model/abha/get_otp_aadhar_resposne.dart';
import '../../model/abha/profile_verify_mobile_response.dart';
import '../../model/abha/verify_otp_aadhaar_resposne.dart';
import '../../model/abha/verify_otp_abha.dart';
import '../../model/profile_details/ProfileDetails.dart';
import '../patient/add_patient_screen.dart';

class CreateAbhaScreen extends StatefulWidget {
  CreateAbhaScreen();

  @override
  _CreateAbhaScreenState createState() => _CreateAbhaScreenState();
}

class _CreateAbhaScreenState extends State<CreateAbhaScreen> {
  String _otpCode = "";
  bool _isOtpVerified = false;

  // Initial Selected Value
  String dropdownvalue = 'Mobile';
  var checkedValue = false,
      termCondFlag = true,
      verifyOtpFlag = false,
      otpVertified = false;

  //var checkedIAgreeValue = false;
  var checkedIAgreeValue_1 = false;
  var checkedIAgreeValue_2 = false;
  var checkedIAgreeValue_3 = false;
  var checkedIAgreeValue_4 = false;
  var checkedIAgreeValue_5 = false;
  var checkedIAgreeValue_6 = false;

  var creatabhaDialogOpen = false;

  // List of items in our dropdown menu
  var items = [
    'Mobile',
    'Aadhaar',
  ];
  final ABHAController _abhaController = new ABHAController();
  TextEditingController enterValueController = TextEditingController();
  TextEditingController enterMobileAADHARController = TextEditingController();
  List<ABHAID> listABHAID = [];
  bool newabhacreateFlag = false;

  var token_UAT = '', tokenMobile;

  var _selectedAbhaIDValue;

  var userName = '',
      aadhaarTokenForCard = '',
      mobileTokenFromVerify = '',
      mobileTokenForCard = '';

  var igree1 =
      'I intend to create Ayushman Bharat Health Account Number (“ABHA number”) and Ayushman Bharat Health Account address (“ABHA Address”) using a document other than Aadhaar. (Click here to proceed further)';
  var igree2 =
      'I consent to the usage of my ABHA address and ABHA number for linking my legacy (past) government health records and those which will be generated during this encounter.';
  var igree3 =
      'I authorize the sharing of all my health records with healthcare provider(s) for the purpose of providing healthcare services to me during this encounter.';
  var igree4 =
      'I consent to the anonymization and subsequent use of my government health records for public health purposes.';
  var igree5 =
      'I, confirm that I have duly informed and explained the beneficiary of the contents of consent for the aforementioned purposes.';
  var igree6 =
      'I have been explained about the consent as stated above and hereby provide my consent for the aforementioned purposes.';

  void refresh() {
    setState(() {
      _selectedAbhaIDValue = '';
      listABHAID = [];
      enterValueController.text = '';
      checkedValue = false;
      termCondFlag = true;
      verifyOtpFlag = false;
      creatabhaDialogOpen = false;

      checkedIAgreeValue_1 = false;
      checkedIAgreeValue_2 = false;
      checkedIAgreeValue_3 = false;
      checkedIAgreeValue_4 = false;
      checkedIAgreeValue_5 = false;
      checkedIAgreeValue_6 = false;
      _otpCode = "";
      _isOtpVerified = false;
      aadhaarTokenForCard = '';
      otpVertified = false;

      firstNameController.text = '';
      firstMiddleController.text = '';
      lastNameController.text = '';
      mobileController.text = '';
      patientEmailController.text = '';
      dobController.text = '';
      patientStateController.text = '';
      patientDistrictController.text = '';
      patientPinCodeController.text = '';
      patientAddressController.text = '';
      txtABHAIDMobileController.text = '';

      String? gender_dropdownvalue;
    });
  }

  bool _isPermissionRequested = false;
  List<String> listMobileAbhaSuggestion = [];
  int _valueSelectedSuggestId = -1;

  Future<void> _requestMediaPermissions() async {
    try {
      var statuses = await [
        Permission.storage, // For older Android versions
        Permission.photos, // For media storage access
        Permission.videos,
      ].request();

      if (statuses.values.any((status) => status.isDenied)) {
        throw "Media permission is required to save the file.";
      }

      print("Permissions granted.");
    } catch (e) {
      print("Permission error: $e");
    }
  }

  @override
  void initState() {
    /*listABHAID.add(ABHAID('rohit@inde', true));
    listABHAID.add(ABHAID('aagg@www', true));
    listABHAID.add(ABHAID('qqq@ooo', false));
    listABHAID.add(ABHAID('vvv@popo', false));*/
    //token =  Utils.generateAbhaToken();
    token = Utils.generateAbhaToken();
    /*tokenMobile = token;
    */
    //token_UAT = Utils.generateAbhaTokenUAT();
    //_createAbhaAddress();

    _fetchProfileDetails();
/*
    listMobileAbhaSuggestion = [];
    var data = {"txnId":"30ae0359-74e5-4a7e-9105-8e8b7115fcbd","abhaAddressList":["rohitchavan181991","rohitchavan011991","rohit_chavan181801","rohit_chavan180118","rohit_1991181991","rohit_19910118","rohit_01199118","rohit_01181991","rohit_011801","rohit_010118"],"status_code":200,"request-id":"22bc6b09-52c4-4455-8330-cd30b29df929"};

    MobileAbhaSuggestion abhaResponse = MobileAbhaSuggestion.fromJson(data);

    for (var _element in abhaResponse.abhaAddressList ?? []) {
      listMobileAbhaSuggestion.add(_element);
    }
    setState(() {
      listMobileAbhaSuggestion;
    });*/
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                //_viewImage('','');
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
                    Icons.person_add_alt_1,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Create ABHA',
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
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NotificationScreen()),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.only(right: 5),
                      child: Stack(
                        children: <Widget>[
                          new Icon(
                            Icons.notifications_outlined,
                            color: Colors.blue,
                            size: 28.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                  /* IconButton(
                    icon: Icon(
                      Icons.notifications,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {},
                  ),*/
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
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 10,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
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
                          mobileTokenForCard = '';
                          //token;
                          dropdownvalue = newValue!;
                        });
                      },
                    ),
                  ),
                ),

                SizedBox(
                  height: 20,
                ),
                Text(
                  '$dropdownvalue${' No.'}',
                  style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 5,
                ),
                Container(
                  //width: 240.w,
                  height: 50.h,
                  //padding: EdgeInsets.all(6.w),
                  /* decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: Colors.blue, width: 1.w),
                  ),*/
                  child: TextFormField(
                    controller: enterValueController,
                    style: TextStyle(fontSize: 11),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      fillColor: Colors.lightBlue[50],
                      filled: true,
                      hintText: 'Enter $dropdownvalue${' No.'}',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: Colors.blue)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue)),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
                        horizontal: 16.sp,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter $dropdownvalue';
                      }
                      return null;
                    },
                  ),
                ),
                /*  SizedBox(height: 20,),*/

                Visibility(
                  visible: otpVisible(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.w),
                    child: InkWell(
                      onTap: () {
                        _generateOTP();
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
                // SizedBox(height: 20,),

                Visibility(
                  visible: (verifyOtpFlag && (dropdownvalue != 'Mobile')),
                  child: Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Container(
                      //width: 240.w,
                      height: 50.h,
                      //padding: EdgeInsets.all(6.w),
                      /* decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: Colors.blue, width: 1.w),
                      ),*/
                      child: TextFormField(
                        controller: enterMobileAADHARController,
                        style: TextStyle(fontSize: 11),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          fillColor: Colors.lightBlue[50],
                          filled: true,
                          hintText: 'Enter Mobile No.',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.blue)),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 14.sp,
                            horizontal: 16.sp,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter $dropdownvalue';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ),

                Visibility(
                  visible: updateMobile,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.w),
                    child: InkWell(
                      onTap: () {
                        _generateOTPUpdate();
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
                            'Update Mobile No',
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

                Visibility(
                  visible: verifyOtpFlag,
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 25.w, vertical: 20.w),
                    child: PinCodeTextField(
                      appContext: context,
                      length: 6,
                      onChanged: (value) {
                        _otpCode = value;
                      },
                      onCompleted: (value) {
                        // _validateOTP();
                      },
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(5),
                        fieldHeight: 50.h,
                        fieldWidth: 40.w,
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

                _isOtpVerified
                    ? Container(
                        alignment: Alignment.center,
                        child: Text(
                          'OTP verified',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Container(),

                // SizedBox(height: 20,),

                Visibility(
                  visible: (verifyOtpFlag && !otpVertified),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (dropdownvalue == 'Aadhaar') {
                              if (enterMobileAADHARController.text.isNotEmpty &&
                                  (enterMobileAADHARController.text.length > 0)) {
                                _validateOTP();
                              } else {
                                Utils.showToastMessage('Enter Mobile No.');
                              }
                            } else {
                              _validateOTP();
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
                                'Verify OTP',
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
                      SizedBox(
                        width: 20,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _resendOTP();
                          },
                          child: Container(
                            //width: 240.w,
                            height: 50.h,
                            //padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(color: Colors.blue, width: 1.w),
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(
                                'Resend OTP',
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
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),

                /*Visibility(
                  visible: newabhacreateFlag,
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                width: 100.w,
                                height: 50.h,
                                child: TextFormField(
                                  controller: txtABHAIDController,
                                  style: TextStyle(fontSize: 11),
                                  // keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: 'ABHA ID',
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10.0),
                                        borderSide: BorderSide(color: Colors.blue)),
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Colors.blue)),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.blue),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14.sp,
                                      horizontal: 16.sp,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter AHBAID';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            Container(
                              width: 80.w,
                              height: 50.h,
                              child: TextFormField(
                                readOnly: true,
                                // controller: usernameController,
                                style: TextStyle(fontSize: 11),
                                keyboardType: TextInputType.number,
                                initialValue: '@abdm',
                                decoration: InputDecoration(
                                  hintText: '@abdm',
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                      borderSide: BorderSide(color: Colors.blue)),
                                  focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.blue)),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.blue),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 14.sp,
                                    horizontal: 16.sp,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter OTP';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        SizedBox(
                          width: 150.w,
                          height: 40.h,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                if (txtABHAIDController.text == '') {
                                  Utils.showToastMessage('Enter ABHA ID');
                                } else {
                                  sdsd

                                }
                              },
                              child: Text(
                                'Create ABHA ID',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              )),
                        )
                      ],
                    ),
                  ),
                ),*/
                Visibility(
                  visible: termCondFlag,
                  child: Column(
                    children: [
                      Container(
                        //width: 240.w,
                        height: 50.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(color: Colors.blue, width: 1.w),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '    I hereby declare that:',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            //const SizedBox(width: 10),
                            Checkbox(
                              // tristate: true, // Example with tristate
                              value: checkedValue,
                              onChanged: (bool? newValue) {
                                setState(() {
                                  checkedValue = newValue!;
                                  checkedIAgreeValue_1 = newValue;
                                  checkedIAgreeValue_2 = newValue;
                                  checkedIAgreeValue_3 = newValue;
                                  checkedIAgreeValue_4 = newValue;
                                  checkedIAgreeValue_5 = newValue;
                                  checkedIAgreeValue_6 = newValue;
                                });
                              },
                            ),
                            // const SizedBox(width: 10),
                            const Text(
                              'Agree All',
                              style: TextStyle(
                                  fontSize: 11.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        //width: 240.w,
                        //height: 50.h,
                        //padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(color: Colors.blue, width: 1.w),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                    child: Text(
                                      igree1,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  //  const SizedBox(width: 10),
                                  Checkbox(
                                    // tristate: true, // Example with tristate
                                    value: checkedIAgreeValue_2,
                                    onChanged: (bool? newValue) {
                                      setState(() {
                                        checkedIAgreeValue_2 = newValue!;
                                      });
                                    },
                                  ),
                                  // const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      igree2,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  //  const SizedBox(width: 10),
                                  Checkbox(
                                    // tristate: true, // Example with tristate
                                    value: checkedIAgreeValue_3,
                                    onChanged: (bool? newValue) {
                                      setState(() {
                                        checkedIAgreeValue_3 = newValue!;
                                      });
                                    },
                                  ),
                                  // const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      igree3,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  //  const SizedBox(width: 10),
                                  Checkbox(
                                    // tristate: true, // Example with tristate
                                    value: checkedIAgreeValue_4,
                                    onChanged: (bool? newValue) {
                                      setState(() {
                                        checkedIAgreeValue_4 = newValue!;
                                      });
                                    },
                                  ),
                                  // const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      igree4,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  //  const SizedBox(width: 10),
                                  Checkbox(
                                    // tristate: true, // Example with tristate
                                    value: checkedIAgreeValue_5,
                                    onChanged: (bool? newValue) {
                                      setState(() {
                                        checkedIAgreeValue_5 = newValue!;
                                      });
                                    },
                                  ),
                                  // const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      igree5,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  //  const SizedBox(width: 10),
                                  Checkbox(
                                    // tristate: true, // Example with tristate
                                    value: checkedIAgreeValue_6,
                                    onChanged: (bool? newValue) {
                                      setState(() {
                                        checkedIAgreeValue_6 = newValue!;
                                      });
                                    },
                                  ),
                                  // const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      igree6,
                                      style: TextStyle(fontSize: 11.0),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  children: [
                    Visibility(
                      visible: (listABHAID.length > 0),
                      child: ListView.builder(
                          primary: false,
                          shrinkWrap: true,
                          itemCount: listABHAID.length ?? 0,
                          itemBuilder: (BuildContext context, int index) {
                            return RadioListTile(
                              dense: true,
                              title: Text(listABHAID[index].abhaId ?? '',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                              // Display the title for option 1
                              // subtitle: Text('Subtitle for Option 1'), // Display a subtitle for option 1
                              value: listABHAID[index].abhaId ?? '',
                              // Assign a value of 1 to this option
                              groupValue: _selectedAbhaIDValue,
                              // Use _selectedValue to track the selected option
                              onChanged: (value) {
                                setState(() {
                                  _selectedAbhaIDValue =
                                  value!; // Update _selectedValue when option 1 is selected
                                });
                              },
                            );
                          }),
                    ),
                    if (otpVertified)
                    Column(children: [SizedBox(
                      height: 10,
                    ),
                      Container(
                        child: Row(
                          children: [
                            if((listABHAID.length > 0))
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  creatabhaDialogOpen = false;
                                  if (_selectedAbhaIDValue == '') {
                                    Utils.showToastMessage('Select ABHA Id');
                                  } else {
                                    if (dropdownvalue == 'Aadhaar') {
                                      _getABHACard(aadhaarTokenForCard);
                                    } else {
                                      if (mobileTokenForCard.isNotEmpty) {
                                        _getABHACard(mobileTokenForCard);
                                      } else {
                                        _checkAbhaAddressMobile(
                                            _selectedAbhaIDValue);
                                      }
                                    }
                                  }
                                },
                                child: Container(
                                  //width: 240.w,
                                  height: 50.h,
                                  //padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(10.0),
                                    border: Border.all(
                                        color: Colors.orange, width: 1.w),
                                  ),
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Continue With Selected',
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
                            if (listABHAID.length > 0)
                            SizedBox(
                              width: 20,
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  creatabhaDialogOpen = false;
                                  listMobileAbhaSuggestion = [];
                                  firstNameController.text = '';
                                  firstMiddleController.text = '';
                                  lastNameController.text = '';
                                  mobileController.text = '';
                                  patientEmailController.text = '';
                                  dobController.text = '';
                                  patientStateController.text = '';
                                  patientDistrictController.text = '';
                                  patientPinCodeController.text = '';
                                  patientAddressController.text = '';
                                  txtABHAIDMobileController.text = '';

                                  showUserDialog();
                                },
                                child: Container(
                                  //width: 240.w,
                                  height: 50.h,
                                  //padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(10.0),
                                    border: Border.all(
                                        color: Colors.green, width: 1.w),
                                  ),
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Create New ABHA',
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
                          ],
                        ),
                      ),],)
                  ],
                )

              ],
            ),
          ),
        ),
      ),
    );
  }

  var sessionId = '', token = '', txnId = '';
  VerifyOtpAbha abhaResponse = new VerifyOtpAbha();

  bool updateMobile = false;

  Future<void> _generateOTP() async {
    /*if (dropdownvalue == 'Aadhaar') {
      token = token_UAT;
    }
    else {
      token = tokenMobile;
    }*/

    if (enterValueController.text.isNotEmpty &&
        (enterValueController.text.length > 0)) {
      if (await Utils.isConnected()) {
        _onLoading();

        Response? response;
        try {
          if (dropdownvalue == 'Aadhaar') {
            Map<String, dynamic> jsonData = {
              "aadhaar": enterValueController.text ?? '',
              "entity_type": "patient",
              "entity_id": "0"
            };

            print("Input Data: $jsonData");
            response = await _abhaController.generateOTPAadhar(jsonData, token);
          } else {
            Map<String, dynamic> jsonData = {
              "mobile": enterValueController.text ?? '',
              "entity_type": "patient",
              "entity_id": "0",
            };
            print("Input Data: $jsonData");
            response = await _abhaController.generateOTP(jsonData, token);
          }

          if (response != null && response.data != null) {
            if (dropdownvalue == 'Aadhaar') {
              GetOtpAadharResposne getOtpAadharResposne =
                  GetOtpAadharResposne.fromJson(response.data);

              if (getOtpAadharResposne.statusCode == 200) {
                txnId = getOtpAadharResposne.txnId ?? '';
                Utils.showToastMessage("OTP Send Successfully!");
                setState(() {
                  _otpCode = '';
                  termCondFlag = false;
                  verifyOtpFlag = true;
                });
              } else {
                Utils.showToastMessage(getOtpAadharResposne.message??Constant.tryAgainMsg);
              }
            } else {
              AbhaMobileGenerateOtp abhaResponse =
                  AbhaMobileGenerateOtp.fromJson(response.data);
              txnId = abhaResponse.txnId ?? '';
              print("Response: ${abhaResponse.statusCode}");
              if (abhaResponse.statusCode == 200) {
                Utils.showToastMessage("OTP Send Successfully!");
                setState(() {
                  _otpCode = '';
                  termCondFlag = false;
                  verifyOtpFlag = true;
                });
              } else {
                Utils.showToastMessage(abhaResponse.message??Constant.tryAgainMsg);
              }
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
    } else {
      Utils.showToastMessage('Enter $dropdownvalue${' No.'}');
    }
  }

  Future<void> _generateOTPUpdate() async {
    if (enterMobileAADHARController.text.isNotEmpty &&
        (enterMobileAADHARController.text.length > 0)) {
      if (await Utils.isConnected()) {
        _onLoading();

        try {
          Response? response;
          Map<String, dynamic> jsonData = {
            "txnId": txnId,
            "mobile": enterMobileAADHARController.text
          };

          response = await _abhaController.udateMobileAadhar(jsonData, token);

          if (response != null && response.data != null) {
            GetOtpAadharResposne getOtpAadharResposne =
                GetOtpAadharResposne.fromJson(response.data);

            if (getOtpAadharResposne.statusCode == 200) {
              //txnId = getOtpAadharResposne.txnId ?? '';
              Utils.showToastMessage("OTP Send Successfully!");
              setState(() {
                termCondFlag = false;
                verifyOtpFlag = true;
              });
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
    } else {
      Utils.showToastMessage('Enter $dropdownvalue${' No.'}');
    }
  }

  Future<void> _resendOTP() async {
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      _onLoading();
      Map<String, dynamic> jsonData = {"sessionId": sessionId};

      print("Input Data: $jsonData");

      //var token =  Utils.generateAbhaToken();

      try {
        Response? response = await _abhaController.resendOTP(jsonData, token);

        if (response != null && response.data != null) {
          AbhaResponse abhaResponse = AbhaResponse.fromJson(response.data);

          if (abhaResponse.statusCode == 200) {
            Utils.showToastMessage("OTP Send Successfully!");
          }
          else {
            Utils.showToastMessage(Constant.tryAgainMsg);
          }
          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage(Constant.tryAgainMsg);
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  VerifyOtpAadhaarResposne verifyOtpAadhaarResposne =
      new VerifyOtpAadhaarResposne();

  Future<void> _validateOTP() async {
    mobileTokenForCard = '';
    otpVertified = false;
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      _onLoading();

      //  var token =  Utils.generateAbhaToken();

      try {
        Response? response;
        if (dropdownvalue == 'Aadhaar') {
          if (updateMobile) {
            Map<String, dynamic> jsonData = {"txnId": txnId, "otp": _otpCode};
            print("Input Data: $jsonData");

            response =
                await _abhaController.verifyUdatedMobileAadhar(jsonData, token);
          } else {
            Map<String, dynamic> jsonData = {
              "txnId": txnId,
              "otp": _otpCode,
              "mobile": enterMobileAADHARController.text ?? ''
            };
            print("Input Data: $jsonData");
            response = await _abhaController.verifyOTPAadhar(jsonData, token);
          }
        } else {
          Map<String, dynamic> jsonData = {
            "txnId": txnId,
            "otp": _otpCode,
          };
          print("Input Data: $jsonData");
          response = await _abhaController.validateOTP(jsonData, token);
        }

        if (response != null && response.data != null) {
          listABHAID = [];
          if (dropdownvalue == 'Aadhaar') {
            verifyOtpAadhaarResposne =
                VerifyOtpAadhaarResposne.fromJson(response.data);

            if (verifyOtpAadhaarResposne.statusCode == 200) {
              if (verifyOtpAadhaarResposne.isNew!) {
                VerifyOtpAadhaarFirstTimeResponse
                    verifyOtpAadhaarFirstTimeResponse =
                    VerifyOtpAadhaarFirstTimeResponse.fromJson(response.data);
                if (verifyOtpAadhaarFirstTimeResponse.original?.aBHAProfile?.phrAddress != null && (verifyOtpAadhaarFirstTimeResponse.original?.aBHAProfile?.phrAddress??[]).length>0) {
                  var _element = verifyOtpAadhaarFirstTimeResponse
                          .original?.aBHAProfile?.phrAddress?[0] ??
                      '';
                  if (_element != '') {
                    listABHAID.add(ABHAID(_element, false));
                  }
                }

                /* for (var _element in verifyOtpAadhaarFirstTimeResponse.original?.aBHAProfile?.phrAddress ?? []) {
                  listABHAID.add(ABHAID(_element, false));
                }*/
                aadhaarTokenForCard =
                    verifyOtpAadhaarFirstTimeResponse.original?.tokens?.token ??
                        '';
              } else {
                aadhaarTokenForCard = verifyOtpAadhaarResposne.tokens?.token ?? '';
                if (verifyOtpAadhaarResposne.aBHAProfile?.phrAddress != null &&(verifyOtpAadhaarResposne.aBHAProfile?.phrAddress??[]).length>0) {
                  var _element = verifyOtpAadhaarResposne.aBHAProfile?.phrAddress?[0] ?? '';
                  if (_element != '') {
                    listABHAID.add(ABHAID(_element, false));
                  }
                }
                /*for (var _element in verifyOtpAadhaarResposne.aBHAProfile?.phrAddress ?? []) {
                listABHAID.add(ABHAID(_element, false));
              }*/
              }

              Utils.showToastMessage("OTP Verified Successfully!");
              otpVertified = true;
              if (updateMobile) {
                //_getABHACard(aadhaarTokenForCard);
                setState(() {
                  newabhacreateFlag = true;
                });
              } else {
                if (verifyOtpAadhaarResposne.aBHAProfile?.mobile == null ||
                    verifyOtpAadhaarResposne.aBHAProfile?.mobile !=
                        enterMobileAADHARController.text) {
                  setState(() {
                    verifyOtpFlag = false;
                  //  updateMobile = true;
                    newabhacreateFlag = false;
                  });
                } else {
                  setState(() {
                    verifyOtpFlag = false;
                   // updateMobile = false;
                    newabhacreateFlag = false;
                  });
                }
              }
            }
            else {
              Utils.showToastMessage('Invalid OTP');
            }
          } else {
            abhaResponse = VerifyOtpAbha.fromJson(response.data);

            if (abhaResponse.statusCode == 200 && abhaResponse.authResult != 'failed') {
              otpVertified = true;
              txnId = abhaResponse.txnId ?? '';
              mobileTokenFromVerify = abhaResponse.tokens?.token ?? '';
              Utils.showToastMessage("OTP Verified Successfully!");
              for (var _element in abhaResponse.users ?? []) {
                listABHAID.add(ABHAID(_element.abhaAddress, false));
              }
            }
            else {
              Utils.showToastMessage(abhaResponse.message??Constant.tryAgainMsg);
            }
          }

          setState(() {
            listABHAID;
            checkedIAgreeValue_1 = false;
          });

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
// }
  }

  void suggestion(StateSetter setStateDialog) {
    if (listMobileAbhaSuggestion.isEmpty) {
      if (dropdownvalue == 'Aadhaar') {
        createAbhaAadhaarSuggestion(setStateDialog);
      } else {
        if (firstNameController.text.isNotEmpty &&
            lastNameController.text.isNotEmpty &&
            dobController.text.isNotEmpty) {
          createAbhaMobileSuggestion(setStateDialog);
        }
      }
    }
  }

  Future<void> createAbhaMobileSuggestion(StateSetter setStateDialog) async {
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      //_onLoading();
      var dayOfBirth = '', monthOfBirth = '', yearOfBirth = '';

      if (dobController.text.isNotEmpty) {
        String date = dobController.text;
        List<String> dateParts = date.split("/");
        dayOfBirth = dateParts[0];
        monthOfBirth = dateParts[1];
        yearOfBirth = dateParts[2];
      }

      Map<String, dynamic> jsonData = {
        "txnId": txnId,
        "firstName": firstNameController.text.trim() ?? '',
        "lastName": lastNameController.text.trim() ?? '',
        "dayOfBirth": dayOfBirth,
        "monthOfBirth": monthOfBirth,
        "yearOfBirth": yearOfBirth,
        "email": ""
      };

      print("Input Data: $jsonData");

      try {
        Response? response =
            await _abhaController.createAbhaMobileSuggestion(jsonData, token);

        listMobileAbhaSuggestion = [];
        _valueSelectedSuggestId = -1;

        if (response != null && response.data != null) {
          if (response.statusCode == 200) {
            MobileAbhaSuggestion abhaResponse =
                MobileAbhaSuggestion.fromJson(response.data);

            for (var _element in abhaResponse.abhaAddressList ?? []) {
              listMobileAbhaSuggestion.add(_element);
            }
            setStateDialog(() {
              listMobileAbhaSuggestion;
            });
          } else {
            CreateNewAbhaError abhaErrorResponse =
                CreateNewAbhaError.fromJson(response.data);
            Utils.showToastMessage(abhaErrorResponse.details?[0].message ?? '');
          }

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          /*Utils.showToastMessage(
              "Server error: Unable to process the request.");*/
        } else {
          //Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        /*Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");*/
      } finally {
        // Navigator.pop(context);
      }
    } else {
      //Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> createAbhaAadhaarSuggestion(StateSetter setStateDialog) async {
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      Map<String, dynamic> jsonData = {
        "txnId": txnId,
      };

      print("Input Data: $jsonData");

      try {
        Response? response =
            await _abhaController.getAbhaAadhaarSuggestion(jsonData, token);

        listMobileAbhaSuggestion = [];
        _valueSelectedSuggestId = -1;

        if (response != null && response.data != null) {
          if (response.statusCode == 200) {
            MobileAbhaSuggestion abhaResponse =
                MobileAbhaSuggestion.fromJson(response.data);

            for (var _element in abhaResponse.abhaAddressList ?? []) {
              listMobileAbhaSuggestion.add(_element);
            }
            setStateDialog(() {
              listMobileAbhaSuggestion;
            });
          } else {
            CreateNewAbhaError abhaErrorResponse =
                CreateNewAbhaError.fromJson(response.data);
            Utils.showToastMessage(abhaErrorResponse.details?[0].message ?? '');
          }

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          /*Utils.showToastMessage(
              "Server error: Unable to process the request.");*/
        } else {
          //Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        /*Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");*/
      } finally {
        // Navigator.pop(context);
      }
    } else {
      //Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> _checkAbhaAddressMobile(String selectedAbha) async {
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      _onLoading();
      Map<String, dynamic> jsonData = {
        "X-Token": "Bearer $mobileTokenFromVerify",
        //token that came in the above API.
        "abhaAddress": selectedAbha,
        "txnId": txnId
      };

      print("Input Data: $jsonData");

      try {
        Response? response =
            await _abhaController.verifyUserMobile(jsonData, token);

        if (response != null && response.data != null) {
          if (response.statusCode == 200) {
            ProfileVerifyMobileResponse abhaResponse =
                ProfileVerifyMobileResponse.fromJson(response.data);

            if (abhaResponse.token != null && abhaResponse.token!.isNotEmpty) {
              mobileTokenForCard = abhaResponse.token ?? '';
              _getABHACard(abhaResponse.token!);
            }
          } else {
            CreateNewAbhaError abhaErrorResponse =
                CreateNewAbhaError.fromJson(response.data);

            if (abhaErrorResponse.statusCode == 400) {
              Utils.showToastMessage(
                  abhaErrorResponse.details?[0].message ?? '');
            } else {
              Utils.showToastMessage(
                  abhaErrorResponse.errorDetails?.message ?? '');
            }
          }

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> _createAbhaAddress(
      String alreadyPHR, phrAddress, password) async {
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      _onLoading();
      Map<String, dynamic> jsonData = {
        "alreadyExistedPHR": alreadyPHR,
        //"alreadyExistedPHR": "false",
        "password": password,
        "phrAddress": phrAddress,
        "sessionId": sessionId
      };

      print("Input Data: $jsonData");

      try {
        Response? response =
            await _abhaController.verifyUserMobile(jsonData, token);

        if (response != null && response.data != null) {
          if (response.statusCode == 200) {
            CreateAbhaResposne abhaResponse =
                CreateAbhaResposne.fromJson(response.data);

            if (abhaResponse.token != null && abhaResponse.token!.isNotEmpty) {
              Navigator.pop(context);
              Navigator.pop(context);
              _getABHACard(abhaResponse.token!);
            }
          } else {
            CreateNewAbhaError abhaErrorResponse =
                CreateNewAbhaError.fromJson(response.data);
            Utils.showToastMessage(abhaErrorResponse.details?[0].message ?? '');
          }

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> _getABHACard(String tokenValue) async {
    if (creatabhaDialogOpen) {
      Navigator.pop(context);
    }
    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      _onLoading();

      //var token =  Utils.generateAbhaToken();

      try {
        Response? response;
        if (dropdownvalue == 'Aadhaar') {
          Map<String, dynamic> jsonData = {"X-Token": "Bearer $tokenValue"};
          print("Input Data: $jsonData");
          response = await _abhaController.getABHACardAadhaar(jsonData, token);
        } else {
          Map<String, dynamic> jsonData = {"X-Token": "Bearer $tokenValue"};
          print("Input Data: $jsonData");
          response = await _abhaController.getABHACardMobile(jsonData, token);
        }

        if (response != null && response.data != null) {
          GetAbhaCardResponse abhaResponse =
              GetAbhaCardResponse.fromJson(response.data);
          Navigator.pop(context);
          _viewImage(abhaResponse.content!, tokenValue);
          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Navigator.pop(context);
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      } finally {
        // Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  void _viewImage(String _base64, String _token) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      refresh();
                    },
                    child: Padding(
                        padding: EdgeInsets.all(10), child: Icon(Icons.close))),
              ),
              Container(
                height: 250,
                width: 250 /*MediaQuery.of(context).size.width * 0.8*/,
                // Set dialog width
                child: ClipRect(
                  child: Image.memory(
                    base64Decode(_base64),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      // width: 125.w,
                      height: 40.h,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            try {
                              await _requestMediaPermissions(); // Ensure permission is granted.

                              String timestamp = DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString();
                              await Utils.saveImageToDownloads(
                                  _base64, 'ABHACard_$timestamp.png');
                            } catch (e) {
                              print('Error: $e');
                            }
                          },
                          child: Text(
                            'Download',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          )),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                      flex: 1,
                      child: SizedBox(
                        // width: 125.w,
                        height: 40.h,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              _abhaProfile(_token);
                            },
                            child: Text(
                              'Add New Patient',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            )),
                      ))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abhaProfile(var tokenValue) async {
    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData;

        if (dropdownvalue == 'Aadhaar') {
          jsonData = {"X-Token": "Bearer $tokenValue"};
          response =
              await _abhaController.abhaAadhaarPatientProfile(jsonData, '');
        } else {
          jsonData = {"X-Token": "Bearer $tokenValue"};
          response =
              await _abhaController.abhaMobilePatientProfile(jsonData, '');
        }

        Navigator.pop(context);
        if (response != null && response.statusCode == 200) {
          if (dropdownvalue == 'Aadhaar') {
            AadharPatientProfile aadharPatientProfile =
                AadharPatientProfile.fromJson(response.data);
            AbhaProfile abhaProfile = new AbhaProfile();
            if (aadharPatientProfile != null) {
              abhaProfile.firstName = aadharPatientProfile.firstName ?? '';
              abhaProfile.lastName = aadharPatientProfile.lastName ?? '';
              abhaProfile.dateOfBirth =
                  '${aadharPatientProfile.dayOfBirth} - ${aadharPatientProfile.monthOfBirth} - ${aadharPatientProfile.yearOfBirth}' ??
                      '';
              abhaProfile.mobile = aadharPatientProfile.mobile ?? '';
              abhaProfile.emailVerified = '';
              abhaProfile.address = aadharPatientProfile.address ?? '';
              abhaProfile.districtName =
                  aadharPatientProfile.districtName ?? '';
              abhaProfile.pinCode = aadharPatientProfile.pincode ?? '';
              abhaProfile.requestid = aadharPatientProfile.requestid ?? '';
              abhaProfile.abhaAddress =
                  aadharPatientProfile.preferredAbhaAddress ?? '';
              abhaProfile.gender = aadharPatientProfile.gender ?? '';
              /*sHealthIdAccessToken = widget.accessToken;*/
              var emailId = patientEmailController.text ?? '';
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => AddPatientScreen(
                        abhaflag: true,
                        abhaProfile: abhaProfile,
                        accessToken: tokenValue,
                        emailId: emailId,
                      )));
              refresh();
            }
          } else {
            AbhaProfile mobileProfile = AbhaProfile.fromJson(response.data);
            var emailId = patientEmailController.text ?? '';
            Navigator.pop(context);
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => AddPatientScreen(
                      abhaflag: true,
                      abhaProfile: mobileProfile,
                      accessToken: tokenValue,
                      emailId: emailId,
                    )));
            refresh();
          }
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        Navigator.pop(context);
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
      } finally {
        //Navigator.pop(context);
      }
    } else {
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

  bool otpVisible() {
    bool visible = false;
    if (checkedIAgreeValue_1 == true &&
        checkedIAgreeValue_2 == true &&
        checkedIAgreeValue_3 == true &&
        checkedIAgreeValue_4 == true &&
        checkedIAgreeValue_5 == true &&
        checkedIAgreeValue_6 == true &&
        verifyOtpFlag == false) {
      visible = true;
    }

    return visible;
  }

  TextEditingController txtABHAIDController = TextEditingController();
  TextEditingController txtPaswordController = TextEditingController();
  TextEditingController txtConfirmPasswordController = TextEditingController();

// Form
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  void _viewEnterABHAID() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        child: Form(
          key: _form,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text("Create ABHA",
                        style: TextStyle(color: Colors.black, fontSize: 18)),
                    Spacer(),
                    InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Icon(Icons.close))
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        width: 100.w,
                        height: 50.h,
                        child: TextFormField(
                          controller: txtABHAIDController,
                          style: TextStyle(fontSize: 11),
                          // keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'ABHA ID',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide(color: Colors.blue)),
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blue)),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 14.sp,
                              horizontal: 16.sp,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter AHBAID';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    Container(
                      width: 80.w,
                      height: 50.h,
                      child: TextFormField(
                        readOnly: true,
                        // controller: usernameController,
                        style: TextStyle(fontSize: 11),
                        keyboardType: TextInputType.number,
                        initialValue: '@abdm',
                        decoration: InputDecoration(
                          hintText: '@abdm',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.blue)),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 14.sp,
                            horizontal: 16.sp,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter OTP';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                TextFormField(
                  obscureText: true,
                  controller: txtPaswordController,
                  style: TextStyle(fontSize: 11),
                  // keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: BorderSide(color: Colors.blue)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14.sp,
                      horizontal: 16.sp,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                TextFormField(
                  obscureText: true,
                  controller: txtConfirmPasswordController,
                  style: TextStyle(fontSize: 11),
                  // keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Confirm Password',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: BorderSide(color: Colors.blue)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14.sp,
                      horizontal: 16.sp,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Confirm Password';
                    } else if (value != txtPaswordController.text) {
                      return 'Confirm Password Not Match';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: 150.w,
                  height: 40.h,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        if (_form.currentState!.validate()) {
                          if (txtABHAIDController.text == '') {
                            Utils.showToastMessage('Enter ABHA ID');
                          } else {
                            _createAbhaAddress(
                                "false",
                                txtABHAIDController.text,
                                txtPaswordController.text);
                          }
                        }
                      },
                      child: Text(
                        'Create ABHA ID',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      )),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextEditingController firstNameController = TextEditingController();
  TextEditingController firstMiddleController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController patientEmailController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController patientStateController = TextEditingController();
  TextEditingController patientDistrictController = TextEditingController();
  TextEditingController patientPinCodeController = TextEditingController();
  TextEditingController patientAddressController = TextEditingController();
  TextEditingController txtABHAIDMobileController = TextEditingController();

  String? gender_dropdownvalue;

  var genderItems = [
    'Male',
    'Female',
    'Transgender',
  ];

  void showUserDialog() {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.white /*.withOpacity(0.6)*/,
      // Background color
      barrierDismissible: false,
      barrierLabel: 'Dialog',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, se, ___) {
        return StatefulBuilder(// You need this, notice the parameters below:
            builder: (BuildContext context, StateSetter setState) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Text("Create ABHA",
                              style:
                                  TextStyle(color: Colors.black, fontSize: 18)),
                          Spacer(),
                          InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(Icons.close))
                        ],
                      ),
                    ),
                    _buildTableOne(setState),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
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
                              _validateTableOne();
                            },
                            child: Text(
                              'Submit',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Widget _buildTableOne(StateSetter setState) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          if (dropdownvalue == 'Mobile')
            Table(
              border: TableBorder.all(color: Colors.grey, width: 1),
              children: [
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('First Name*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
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
                      child: Text('Middle Name',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: firstMiddleController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter Middle Name',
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
                      child: Text('Last Name*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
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
                      child: Text(
                        'Gender',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 8),
                      height: 40.h,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 15.0),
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
                          Text(
                            'Date of Birth*',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11.sp),
                          ),
                          SizedBox(width: 30.sp),
                          GestureDetector(
                            onTap: () {
                              _selectDate(setState);
                            },
                            child: Icon(Icons.calendar_today, size: 20.sp),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        _selectDate(setState);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          dobController.text.isEmpty
                              ? 'dd/mm/yyyy'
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
                      child: Text('State*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientStateController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter State',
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
                      child: Text('District*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientDistrictController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter District',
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
                      child: Text('Email ID*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientEmailController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter Email ID',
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
                      child: Text('Mobile Number*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: mobileController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter Mobile Number',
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
                      child: Text('Pin Code*',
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
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Address*',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11.sp)),
                    ),
                    TextFormField(
                      controller: patientAddressController,
                      style: TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Address',
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: Container(
                  width: 100.w,
                  height: 50.h,
                  child: TextFormField(
                    onTap: () {
                      suggestion(setState);
                      //createAbhaMobileSuggestion();
                    },
                    controller: txtABHAIDMobileController,
                    style: TextStyle(fontSize: 11),
                    // keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'ABHA ID',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: Colors.blue)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue)),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
                        horizontal: 16.sp,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter AHBAID';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              Container(
                width: 80.w,
                height: 50.h,
                child: TextFormField(
                  readOnly: true,
                  // controller: usernameController,
                  style: TextStyle(fontSize: 11),
                  keyboardType: TextInputType.number,
                  initialValue: '@abdm',
                  decoration: InputDecoration(
                    hintText: '@abdm',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: BorderSide(color: Colors.blue)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14.sp,
                      horizontal: 16.sp,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter OTP';
                    }
                    return null;
                  },
                ),
              ),
              /*ElevatedButton(
                  onPressed: () {
                    */ /*if (dropdownvalue == 'Aadhaar') {
                      createAbhaAadhaarSuggestion(setState);
                    } else {*/ /*
                      suggestion(setState);
                   // }
                  },
                  child: Text('suggestion'))*/
            ],
          ),
          if (listMobileAbhaSuggestion != null &&
              listMobileAbhaSuggestion.length != 0)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 5, top: 10),
                child: Text(
                  'Suggested ABHA Address :',
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (listMobileAbhaSuggestion != null &&
              listMobileAbhaSuggestion.length != 0)
            Wrap(
              children: List<Widget>.generate(
                listMobileAbhaSuggestion.length,
                (int idx) {
                  return Padding(
                    padding: EdgeInsets.only(right: 3, left: 2),
                    child: ChoiceChip(
                        disabledColor: Colors.grey,
                        selectedColor: Colors.blue[100],
                        backgroundColor: Colors.white,
                        shadowColor: Colors.grey,
                        pressElevation: 5.0,
                        elevation: 1.0,
                        label: Text(
                          listMobileAbhaSuggestion[idx],
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: _valueSelectedSuggestId == idx,
                        onSelected: (bool selected) {
                          setState(() {
                            _valueSelectedSuggestId = (selected ? idx : null)!;
                            txtABHAIDMobileController.text =
                                listMobileAbhaSuggestion[idx];
                          });
                        }),
                  );
                },
              ).toList(),
            ),
        ],
      ),
    );
  }

  Future<void> _selectDate(StateSetter setStatea) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setStatea(() {
        dobController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
      suggestion(setStatea);
    }
  }

  bool _validateTableOne() {
    if (dropdownvalue == 'Aadhaar') {
      if (txtABHAIDMobileController.text.isEmpty) {
        Utils.showToastMessage('Please enter a ABHA address');
        return false;
      } else {
        _userDetailsAadhar();
      }
    } else {
      if (firstNameController.text.isEmpty) {
        Utils.showToastMessage('Please enter First name');
        return false;
      } else if (lastNameController.text.isEmpty) {
        Utils.showToastMessage('Please enter Last name');
        return false;
      } else if (dobController.text.isEmpty) {
        Utils.showToastMessage('Please DOB');
        return false;
      } else if (patientStateController.text.isEmpty) {
        Utils.showToastMessage('Please enter a State');
        return false;
      } else if (patientDistrictController.text.isEmpty) {
        Utils.showToastMessage('Please enter a District');
        return false;
      } else if (patientEmailController.text.isEmpty) {
        Utils.showToastMessage('Please enter a  Email ID');
        return false;
      } else if (mobileController.text.isEmpty ||
          mobileController.text.length != 10) {
        Utils.showToastMessage('Please enter a valid mobile number');
        return false;
      } else if (patientPinCodeController.text.isEmpty) {
        Utils.showToastMessage('Please enter a pincode');
        return false;
      } else if (patientAddressController.text.isEmpty) {
        Utils.showToastMessage('Please enter a Address');
        return false;
      } else if (txtABHAIDMobileController.text.isEmpty) {
        Utils.showToastMessage('Please enter a ABHA address');
        return false;
      } else {
        _userDetails();
      }
    }

    return true;
  }

  Future<void> _userDetails() async {
    if (gender_dropdownvalue == null) {
      gender_dropdownvalue = '';
    }
    var gender = '';
    if (gender_dropdownvalue == 'Male') {
      gender = 'M';
    } else if (gender_dropdownvalue == 'Female') {
      gender = 'F';
    } else if (gender_dropdownvalue == 'Transgender') {
      gender = 'T';
    }
    // if (_formKey.currentState!.validate()) {
    String date = dobController.text;
    List<String> dateParts = date.split("/");
    if (await Utils.isConnected()) {
      Response? response;
      if (dropdownvalue == 'Aadhaar') {
        Map<String, dynamic> jsonData = {
          "sessionId": sessionId,
          "name": {
            "first": firstNameController.text.trim() ?? '',
            "middle": firstMiddleController.text.trim() ?? '',
            "last": lastNameController.text.trim() ?? ''
          },
          "dateOfBirth": {
            "date": dateParts[0],
            "month": dateParts[1],
            "year": dateParts[2]
          },
          "gender": gender,
          "stateCode": "",
          "districtCode": "",
          "email": patientEmailController.text ?? '',
          "mobile": mobileController.text ?? '',
          "countryCode": "+91 ",
          "pinCode": patientPinCodeController.text ?? '',
          "address": patientAddressController.text ?? ''
        };
        response = await _abhaController.userDetails(jsonData, token);
      } else {
        Map<String, dynamic> jsonData = {
          "txnId": txnId,
          "phrDetails": {
            "firstName": firstNameController.text.trim() ?? '',
            "middleName": firstMiddleController.text.trim() ?? '',
            "lastName": lastNameController.text.trim() ?? '',
            "dayOfBirth": dateParts[0],
            "monthOfBirth": dateParts[1],
            "yearOfBirth": dateParts[2],
            "gender": gender,
            "email": patientEmailController.text ?? '',
            "mobile": mobileController.text ?? '',
            "address": patientAddressController.text ?? '',
            "stateName": patientStateController.text ?? '',
            "stateCode": "27",
            "districtName": patientDistrictController.text ?? '',
            "districtCode": "123",
            "pinCode": patientPinCodeController.text ?? '',
            "abhaAddress": '${txtABHAIDMobileController.text ?? ''}@abdm',
            "password": ""
          }
        };
        response = await _abhaController.createAbhaMobile(jsonData, token);
      }

      try {
        if (response != null && response.data != null) {
          creatabhaDialogOpen = true;
          if (dropdownvalue == 'Aadhaar') {
            AbhaResponse abhaResponse = AbhaResponse.fromJson(response.data);

            if (abhaResponse.statusCode == 200) {
              Utils.showToastMessage("Details Save Successfully!");
              txtABHAIDController.text = '';
              _viewEnterABHAID();
            }
            //_createAbhaAddress("false", phrAddress)

            print("Response: ${abhaResponse.statusCode}");
          } else {
            var a = response.data;
            CreateAbhaMobileResponse abhaResponse =
                CreateAbhaMobileResponse.fromJson(response.data);

            if (abhaResponse.statusCode == 400) {
              if (abhaResponse.message != null && abhaResponse.message != '') {
                Utils.showToastMessage(
                    abhaResponse.message ?? Constant.tryAgainMsg);
              } else {
                final errorResponse = ErrorResponse.fromJson(response.data);
                bool showflag = true;
                errorResponse.errorMap.forEach((key, error) {
                  print(
                      '  Key: $key, Code: ${error.code}, Message: ${error.message}');
                  if (showflag) {
                    Utils.showToastMessage(error.message);
                    showflag = false;
                  }
                });
              }
            } else {
              Utils.showToastMessage(
                  abhaResponse.message ?? Constant.tryAgainMsg);

              _getABHACard(abhaResponse.tokens?.token ?? '');
            }
          }
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> _userDetailsAadhar() async {
    if (await Utils.isConnected()) {
      Response? response;
      Map<String, dynamic> jsonData = {
        "abhaAddress": txtABHAIDMobileController.text ??
            '' /*'${txtABHAIDMobileController.text ?? ''}@abdm'*/,
        "preferred": 1,
        "txnId": txnId
      };
      response = await _abhaController.createAbhaAadhar(jsonData, token);

      try {
        if (response != null && response.data != null) {
          CreateAbhaAadhaarResponse abhaResponse =
              CreateAbhaAadhaarResponse.fromJson(response.data);

          if (abhaResponse.status == 200) {
            Utils.showToastMessage("Abha Created Successfully!");
            Navigator.pop(context);
            _getABHACard(aadhaarTokenForCard);
          } else {
            CreateAbhaAadhaarErrorResponse createAbhaAadhaarErrorResponse =
                CreateAbhaAadhaarErrorResponse.fromJson(response.data);
            Utils.showToastMessage(
                createAbhaAadhaarErrorResponse.error?.message ??
                    Constant.tryAgainMsg);
          }
          //_createAbhaAddress("false", phrAddress)

          //print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else {
          Utils.showToastMessage("Error: ${e.message}");
        }
        print("DioError: ${e.message}");
      } catch (e) {
        Utils.showToastMessage("Error: An unexpected error occurred.");
        print("Exception: $e");
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
    // }
  }

  Future<void> _fetchProfileDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    ProfileDetailsController profileDetailsController =
        ProfileDetailsController();
    try {
      final response = await profileDetailsController.getProfileDetails(token);
      if (response != null && response.statusCode == 200) {
        setState(() {
          ProfileDetails profileDetails =
              ProfileDetails.fromJson(response.data);

          igree5 =
              'I, ${profileDetails.sUserName ?? ''}, confirm that I have duly informed and explained the beneficiary of the contents of consent for the aforementioned purposes.';
        });
      } else {
        // Handle unsuccessful HTTP response
      }
    } catch (e) {
      // Handle error
    }
  }
}

class ABHAID {
  String? abhaId;
  bool selectedAbha = false;

  ABHAID(this.abhaId, this.selectedAbha);
}
