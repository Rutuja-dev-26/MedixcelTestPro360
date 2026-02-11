import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/controller/abha_controller.dart';
import 'package:medixcel_test_pro360/model/abha/link/link_error_token.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../model/abha/abha_error_response.dart';
import '../../model/abha/link/CheckAbhaAlreadyLink.dart';
import '../../model/abha/link/abha_patient_auth_res.dart';
import '../../model/abha/link/abha_profile.dart';
import '../../model/abha/link/authconfirm.dart';
import '../../model/abha/link/fetch_modes.dart';
import '../../model/abha/link/getStatus.dart';
import '../../model/abha/link/link_abha_error.dart';
import '../../model/abha/link/link_error_generate_token.dart';
import '../../model/abha/link/link_generate_token.dart';
import '../../model/abha/link/link_generate_token_status.dart';
import '../../model/abha/link/verify_otp_response.dart';
import '../notification/notification_screen.dart';
import '../patient/add_patient_screen.dart';

class LinkAbhaScreen extends StatefulWidget {

  LinkAbhaScreen();

  @override
  _LinkAbhaScreenState createState() => _LinkAbhaScreenState();
}

class _LinkAbhaScreenState extends State<LinkAbhaScreen> {
  String _otpCode = "";
  bool _isOtpVerified = false;
  // Initial Selected Value
  String dropdownvalue = 'Select';
  var checkedValue = false;
  var checkedIAgreeValue_1 = false;
  var checkedIAgreeValue_2 = false;

  // List of items in our dropdown menu
  var items = [
    'Select'
  ];
  var abhaIdEnd = '@abdm';
 // var abhaIdEnd = '@sbx';

  bool sendOtpFlag = false, verifyOtpFlag = false;
  var txnID = '';
  var request_Id = '';

  void refresh(){
    setState(() {
      sendOtpFlag = false;
      verifyOtpFlag = false;
      items = ['Select'];
      dropdownvalue = 'Select';
      _otpCode = "";
      abhaIdController.text='';
    });
  }

  TextEditingController abhaIdController = new TextEditingController();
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
                    Icons.add_link_rounded,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Link ABHA',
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
                SizedBox(height: 10,),
                Row(children: [
                Expanded(child:
        
                Container(
                  width: 100.w,
                  height: 50.h,
        
                  child:  TextFormField(
                     controller: abhaIdController,
                    style:TextStyle(fontSize:11),
                    //keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'ABHA ID',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                          borderSide: BorderSide(color: Colors.blue)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                          borderSide: BorderSide(color: Colors.blue)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                        borderSide:  BorderSide(color: Colors.blue),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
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
                    width: 80.w,
                    height: 50.h,
        
                    child:  TextFormField(
                      readOnly: true,
                      // controller: usernameController,
                      style:TextStyle(fontSize:11),
                      keyboardType: TextInputType.number,
                      initialValue: abhaIdEnd,
                      decoration: InputDecoration(
                        fillColor: Colors.grey[150],
                        filled: true,
                        hintText: abhaIdEnd,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
                            borderSide: BorderSide(color: Colors.grey)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
                            borderSide: BorderSide(color: Colors.grey)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
                          borderSide:  BorderSide(color: Colors.grey),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 14.sp,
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
                  SizedBox(width: 10,),
                Expanded(child:
                Wrap(children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child:
                    InkWell(
                      onTap: (){
                        if(abhaIdController.text.isNotEmpty){
                          _getHealthIdPatients();
                        }
                        else {
                          Utils.showToastMessage('Enter ABHA ID');
                        }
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
                        child:  Align(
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
        
                  )],),),
              ],),
                SizedBox(height: 20,),
                Visibility(
                  visible: sendOtpFlag,
                  child: Text(
                    'Authentication Method',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11.sp),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 5,),
                Visibility(
                  visible: sendOtpFlag,
                  child: Align(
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
                    if(dropdownvalue !='Select' ){
                      _authGetOTP();
                    }
                    else {
                      Utils.showToastMessage('Select Authentication Method');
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
                SizedBox(height: 20,),
                Visibility(
                  visible: verifyOtpFlag,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 25.w),
                    child: PinCodeTextField(
                      appContext: context,
                      length: 6,
                      onChanged: (value) {
                        _otpCode = value;
                      },
                      onCompleted:  (value) {
                        //_verifyOtp();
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
        
                Visibility(
                  visible: verifyOtpFlag,
                  child:
                  Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: InkWell(
                      onTap: () {
                        if(_otpCode.isNotEmpty){
                          _authverifyOTP();
                        }
                        else {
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

  void _verifyOtp() {
    setState(() {
      if (_otpCode == "123456") {
        _isOtpVerified = true;
        //_showToast("OTP Verified Successfully!");
      } else {
        _isOtpVerified = false;
        //_showToast("Please Enter Valid OTP.");
      }
    });
  }

  @override
  void initState() {
    //Constant.tokenAadhar = Utils.generateAbhaToken();
    print('qq');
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

          if (fetchModes.authMethods!=null)
            items.addAll(fetchModes.authMethods!);
          setState(() {
            items;
            sendOtpFlag = true;
          });
        } else {

          LinkAbhaError abhaErrorResponse = LinkAbhaError.fromJson(response.data);
          //Utils.showToastMessage(abhaErrorResponse.errorDetails?.message ?? '');
          showAlertDialog(context, abhaErrorResponse.errorDetails?.message ?? '');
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
      } finally {

      }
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

          final response = await _abhaController.getHealthIdPatients(jsonData, token);

          if (response != null && response.statusCode == 200) {

            CheckAbhaAlreadyLink fetchModes = CheckAbhaAlreadyLink.fromJson(response.data);
           // Utils.showToastMessage(fetchModes.message??Constant.tryAgainMsg);
            //
            if(fetchModes.bIsLinked!){
              Navigator.pop(context);
              showAlertDialogData(context, fetchModes.message??Constant.tryAgainMsg, fetchModes);
            }else{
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
            AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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

        }
      } else {
        Utils.showToastMessage(Constant.internetConMsg);
      }
  }

  showAlertDialogData(BuildContext context, var msg, CheckAbhaAlreadyLink fetchModes) {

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
        SizedBox(height: 10,),
        Text(msg??''),
        SizedBox(height: 25,),
        Text('Patient Name: ${fetchModes.oPatient?.sPatientName??''}'),
        SizedBox(height: 10,),
        Text('Patient No: ${fetchModes.oPatient?.sPatientNo??''}')
      ],),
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
      content: Text(msg??''),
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
          "health_id":  '${abhaIdController.text}$abhaIdEnd',
          "auth_mode": dropdownvalue
        };

        response = await _abhaController.authGetOTP(jsonData, '');

        if (response != null && response.statusCode == 200) {

          VerifyOtpResponse fetchModes = VerifyOtpResponse.fromJson(response.data);

          if(fetchModes.statusCode==200){
            sendOtpFlag = false;
            verifyOtpFlag = true;
            Utils.showToastMessage(fetchModes.message??'');
            txnID =  fetchModes.txnId??'';
            setState(() {
              sendOtpFlag;
              verifyOtpFlag;
            });
          }
          else {
            Utils.showToastMessage(fetchModes.message??'');
          }
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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

  bool linkAbhaLoadingFlag = false;

  Future<void> _authverifyOTP() async {

    if (await Utils.isConnected()) {
      linkAbhaLoadingFlag = false;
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
          VerifyOtpResponse verifyOtpResponse = VerifyOtpResponse.fromJson(response.data);
          if(verifyOtpResponse.authResult=="success"){
            //refresh();
            linkAbhaLoadingFlag = true;
            _abhaProfile(verifyOtpResponse.tokens?.token??'');
          }
          Utils.showToastMessage(verifyOtpResponse.message??Constant.tryAgainMsg);
        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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
        if(!linkAbhaLoadingFlag){
          Navigator.pop(context);
        }

      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
  AbhaProfile abhaProfile = new AbhaProfile();
  Future<void> _abhaProfile(var tokenValue) async {

    if (await Utils.isConnected()) {
      //_onLoading();
      ABHAController _abhaController = new ABHAController();


      try {
        linkAbhaLoadingFlag = false;
        var response;
        Map<String, dynamic> jsonData = {"X-Token": "Bearer $tokenValue"};

        response = await _abhaController.abhaProfile(jsonData, '');

        if (response != null && response.statusCode == 200) {
          linkAbhaLoadingFlag = true;
          abhaProfile = AbhaProfile.fromJson(response.data);
          _abhaLinkGenerate(abhaProfile);

        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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
        if(!linkAbhaLoadingFlag){
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  //Link Abha

  Future<void> _abhaLinkGenerate(AbhaProfile abhaProfile) async {

    if (await Utils.isConnected()) {
      //bool isLoading = true;
      //_onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        linkAbhaLoadingFlag = false;
        var response;
        Map<String, dynamic> jsonData = {
            "abhaAddress": '${abhaIdController.text}$abhaIdEnd',
            "name": abhaProfile.fullName??'',
            "gender": abhaProfile.gender??'',
            "yearOfBirth": abhaProfile.yearOfBirth,
            "added_by": 21
          };

      response = await _abhaController.abhaLinkGenerate(jsonData, '');

        if (response != null && response.statusCode == 200) {

          LinkGenerateToken linkGenerateToken = LinkGenerateToken.fromJson(response.data);
          if(linkGenerateToken.status=='linked'){
            Utils.showToastMessage('ABHA Link Successfully');
            Navigator.pop(context);
            linkAbhaLoadingFlag = true;
            //isLoading = false;
            refresh();
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: true, abhaProfile: abhaProfile, accessToken: linkGenerateToken.accessToken??'',emailId: '')));
          }
          else {
            linkAbhaLoadingFlag = true;
            _abhaLinkStatus(linkGenerateToken.requestId??'');
          }

        } else {
          LinkErrorToken linkGenerateToken = LinkErrorToken.fromJson(response.data);
          if(linkGenerateToken.status=='pending'){
            linkAbhaLoadingFlag = true;
            _abhaLinkStatus(linkGenerateToken.requestId??'');
          }
         // Utils.showToastMessage(linkErrorGenerateToken.errorDetails?.message??''"Server error: Unable to process the request.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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
        if(!linkAbhaLoadingFlag){
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _abhaLinkStatus(var txnId) async {

    if (await Utils.isConnected()) {
      //bool isLoading = true;
      //_onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        linkAbhaLoadingFlag = false;
        var response;
        Map<String, dynamic> jsonData = {
          "txnId": txnId
        };

        response = await _abhaController.abhaLinkStatus(jsonData, '');

        if (response != null && response.statusCode == 200) {

          LinkGenerateTokenStatus linkGenerateTokenStatus = LinkGenerateTokenStatus.fromJson(response.data);
          if(linkGenerateTokenStatus.status=='completed'){
             Utils.showToastMessage('ABHA Link Successfully');
             Navigator.pop(context);
             linkAbhaLoadingFlag = true;
            refresh();
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: true, abhaProfile: abhaProfile, accessToken: linkGenerateTokenStatus.accessToken??'',emailId: '')));
          }
          else {
            linkAbhaLoadingFlag = true;
            _abhaLinkStatus(linkGenerateTokenStatus.requestId??'');
          }

        } else {
          Utils.showToastMessage("Unable to process the request.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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
        if(!linkAbhaLoadingFlag){
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
  //



  Future<void> _abhapatientAuth() async {

    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      var tokenValue = '';
      try {
        var response;
        Map<String, dynamic> jsonData = {
          "health_id":  '${abhaIdController.text}$abhaIdEnd',
          "purpose": "KYC_AND_LINK",
          "auth_mode": "DEMOGRAPHICS"
        };

        response = await _abhaController.abhapatientAuth(jsonData, '');

        if (response != null && response.statusCode == 200) {

          AbhaPatientAuthRes authRes = AbhaPatientAuthRes.fromJson(response.data);
          request_Id = authRes.requestId??'';
          _abhaAuthStatus();

        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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

  Future<void> _abhaAuthStatus() async {

    if (await Utils.isConnected()) {

      ABHAController _abhaController = new ABHAController();

      var tokenValue = '';
      try {
        var response;
        Map<String, dynamic> jsonData = {
          "request_id": request_Id
        };
        _onLoading();
        response = await _abhaController.abhaAuthStatus(jsonData, '');
        Navigator.pop(context);
        if (response != null && response.statusCode == 200) {

          GetStatus fetchModes = GetStatus.fromJson(response.data);

           if (fetchModes.status=='waiting-confirmation'/*||fetchModes.status=='pending'*/){
            _abhaAuthConfirm();
          }
          else if (fetchModes.status=='completed'){

            if(fetchModes.auth!=null){
              var token  = fetchModes.auth?.accessToken??'';
              Utils.showToastMessage('ABHA Link Successfully');
              refresh();
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: true, abhaProfile: abhaProfile, accessToken: token,emailId: '')));
            }
          }
          else{
            _abhaAuthStatus();
          }

        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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

      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _abhaAuthConfirm() async {

    if (await Utils.isConnected()) {
      _onLoading();
      ABHAController _abhaController = new ABHAController();

      try {
        var response;
        Map<String, dynamic> jsonData = {
          "request_id": request_Id,
          "credential": {
            "demographic": {
              "name": abhaProfile.fullName??'',
              "gender": abhaProfile.gender??'',
              "dateOfBirth": abhaProfile.dateOfBirth??'',
              "identifier": {
                "type": "MOBILE",
                "value": abhaProfile.mobile
              }
            }
          }
        };

        response = await _abhaController.abhaAuthConfirm(jsonData, '');

        if (response != null && response.statusCode == 200) {

          Authconfirm authconfirm = Authconfirm.fromJson(response.data);
          if(authconfirm.success!){
            _abhaAuthStatus();
          }
          else {
            Utils.showToastMessage(Constant.tryAgainMsg);
          }


        } else {
          Utils.showToastMessage("Error: No response data received.");
        }
      } on DioError catch (e) {
        if (e.response?.statusCode == 500) {
          Utils.showToastMessage(
              "Server error: Unable to process the request.");
        } else if (e.response?.statusCode == 400) {
          AbhaErrorResponse abhaErrorResponse = AbhaErrorResponse.fromJson(e.response);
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
}