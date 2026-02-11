import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/abha_controller.dart';
import '../../model/abha/abha_response.dart';

class ABHANewUserScreen extends StatefulWidget {
  ABHANewUserScreen();

  @override
  _ABHANewUserState createState() => _ABHANewUserState();
}

class _ABHANewUserState extends State<ABHANewUserScreen> {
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

  String gender_dropdownvalue = 'Male';
  String dropdownvalue = 'Mobile';

  // List of items in our dropdown menu
  var items = [
    'Mobile',
    'Aadhaar',
  ];
  var genderItems = [
    'Male',
    'Female',
    'Transgender',
  ];
  ABHAController _abhaController = new ABHAController();
  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return
      SafeArea(
        child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                        setState(() {
                          dropdownvalue = newValue!;
                        });
                      },
                    ),
                  ),
                ),
                _buildTableOne(),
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
            ),
      );
  }

  Widget _buildTableOne() {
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
      });
    }
  }

  bool _validateTableOne() {
    if (firstNameController.text.isEmpty) {
      Utils.showToastMessage('Please enter First name');
      return false;
    }
    else if (lastNameController.text.isEmpty) {
      Utils.showToastMessage('Please enter Last name');
      return false;
    }
    else if (dobController.text.isEmpty) {
      Utils.showToastMessage('Please DOB');
      return false;
    }

    else if (patientStateController.text.isEmpty) {
      Utils.showToastMessage('Please enter a State');
      return false;
    }
    else if (patientDistrictController.text.isEmpty) {
      Utils.showToastMessage('Please enter a District');
      return false;
    }

    else if (patientEmailController.text.isEmpty) {
      Utils.showToastMessage('Please enter a  Email ID');
      return false;
    }

    else if (mobileController.text.isEmpty || mobileController.text.length != 10) {
      Utils.showToastMessage('Please enter a valid mobile number');
      return false;
    }

    else if (patientPinCodeController.text.isEmpty ) {
      Utils.showToastMessage('Please enter a pincode');
      return false;
    }

    else if (patientAddressController.text.isEmpty ) {
      Utils.showToastMessage('Please enter a Address');
      return false;
    }
    else {
      //_userDetails();
    }

    return true;
  }

  /*Future<void> _userDetails() async {

    // if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {
      Map<String, dynamic> jsonData = {
        "sessionId": "{{sessionId}}",
        "name": {
          "first": firstNameController.text??'',
          "middle": firstMiddleController.text??'',
          "last": lastNameController.text??''
        },
        "dateOfBirth": {
          "date": "26",
          "month": "07",
          "year": "1993"
        },
        "gender": "M",
        "stateCode": "",
        "districtCode": "",
        "email": patientEmailController.text??'',
        "mobile": mobileController.text??'',
        "countryCode": "+91 ",
        "pinCode": patientPinCodeController.text??'',
        "address": patientAddressController.text??''
      };

      print("Input Data: $jsonData");

     // var token =  Utils.generateAbhaToken();

      try {
        Response? response = await _abhaController.userDetails(jsonData,token);

        if (response != null && response.data != null) {
          AbhaResponse abhaResponse = AbhaResponse.fromJson(response.data);

          print("Response: ${abhaResponse.statusCode}");
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage("Server error: Unable to process the request.");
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
  }*/
}
