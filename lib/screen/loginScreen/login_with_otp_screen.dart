import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/home_screen.dart';
import 'package:medixcel_test_pro360/model/LoginScreen/login_otp.dart';
import 'package:medixcel_test_pro360/screen/loginScreen/LoginScreen.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/login_user_controller.dart';
import '../../model/LoginScreen/verify_otp.dart';

class LoginOTPScreen extends StatefulWidget {
  @override
  _LoginOTPScreenState createState() => _LoginOTPScreenState();
}

class _LoginOTPScreenState extends State<LoginOTPScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailMobileController = TextEditingController();
  bool _isOtpSent = false;
  bool _isResendEnabled = false;
  bool _isOtpVerified = false;
  late Timer _timer;
  int _remainingSeconds = 120;
  String _otpCode = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = 120;
      _isResendEnabled = false;
    });

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        setState(() {
          _isResendEnabled = true;
        });
        timer.cancel();
      }
    });
  }

  String _formatRemainingTime() {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(10.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5.0.w),
                            child: FittedBox(
                              child: SvgPicture.asset(
                                'assets/images/Transparent.svg',
                                width: 120.w,
                                height: 195.h,
                              ),
                            ),
                          ),
                          Text(
                            "Login with OTP",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 25.w),
                            child: TextFormField(
                              controller: _emailMobileController,
                              decoration: InputDecoration(
                                labelStyle: TextStyle(fontSize: 14),
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: OutlineInputBorder(
                                  borderSide:
                                  BorderSide(width: 1, color: Colors.grey),
                                ),
                                labelText: 'Mobile No.',
                                border: OutlineInputBorder(
                                  borderSide:
                                  BorderSide(color: Colors.grey, width: 1.w),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your mobile no.';
                                }

                                final emailRegex = RegExp(
                                    r'^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$');
                                final mobileRegex = RegExp(r'^[0-9]{10}$');

                                if (!emailRegex.hasMatch(value) &&
                                    !mobileRegex.hasMatch(value)) {
                                  return 'Please enter a valid email or 10-digit mobile number.';
                                }

                                return null;
                              },
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                          ),
                          SizedBox(height: 15.h),
                          SizedBox(
                            width: 125.w,
                            height: 40.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: !_isOtpSent?Colors.blue:Colors.grey[300],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed:(){
                                if(!_isOtpSent){
                                  _sendOtp();
                                };
                              } ,
                              child: Text(
                                'Send OTP',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          if (_isOtpSent)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 25.w),
                              child: PinCodeTextField(
                                appContext: context,
                                length: 6,
                                onChanged: (value) {
                                  _otpCode = value;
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
                          if (_isOtpSent)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Haven't received?",
                                    style: TextStyle(
                                        fontSize: 15.sp, color: Colors.blue),
                                  ),
                                  SizedBox(width: 10.w),
                                  if (_isResendEnabled)
                                    TextButton(
                                      onPressed: () {
                                        _sendOtp();
                                        /* setState(() {
                                          _startTimer();
                                        });*/
                                      },
                                      child: Text(
                                        'Resend OTP',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      'Retry ${_formatRemainingTime()}',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          if (_isOtpSent && !_isOtpVerified)
                            SizedBox(
                              width: 125.w,
                              height: 40.h,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _verifyOtp,
                                child: Text(
                                  'Verify OTP',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          if (_isOtpVerified)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              child: Text(
                                'Verified Successfully!',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          SizedBox(height: 10.h),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => LoginScreen()),
                              );
                            },
                            child: Text(
                              'Go Back to Sign In',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '©${DateTime.now().year} All Rights Reserved. MediXcel™ is a registered',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
              ),
              SizedBox(height: 0.5.h),
              Text(
                'trademark of Plus91 Technologies Pvt Ltd.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendOtp() async {
    if (_formKey.currentState!.validate()) {
      if (await Utils.isConnected()) {
        _onLoading();
        Map<String, dynamic> data = {
          "sClientKey": "QOZYCbpzFf",
          "sMobileNumber": _emailMobileController.text.trim()
        };
        LoginUserController loginUserController = LoginUserController();
        try {
          final response = await loginUserController.getLoginOTPResponse(data);
          if (response != null && response.statusCode == 200) {
            LoginOtp loginUser = LoginOtp.fromJson(response.data);
            if (loginUser.challengeMessage != null &&
                loginUser.challengeMessage!.isNotEmpty) {
              challenge_txn_id = loginUser.challengeTxnId ?? '';
              Utils.showToastMessage(loginUser.challengeMessage!);
              setState(() {
                _isOtpSent = true;
                _startTimer();
              });
            } else {
              String errorMsg = response!.data['message'] ?? Constant.tryAgainMsg;
              Utils.showToastMessage(errorMsg);
            }
          } else {
            String errorMsg = response!.data['message'] ?? Constant.tryAgainMsg;
            Utils.showToastMessage(errorMsg);
          }
        } catch (e) {
          Utils.showToastMessage("Something went wrong. Please try again.");
          print("Error in sending OTP: $e");
        } finally {
          Navigator.pop(context);
        }
      } else {
        Utils.showToastMessage(Constant.internetConMsg);
      }
    } else {
      _showToast("Please enter a valid mobile number");
    }
  }

  var challenge_txn_id='';

  Future<void> _verifyOtp() async {
    if (_formKey.currentState!.validate()) {
      if (await Utils.isConnected()) {
        /* setState(() {
        progressbar = true;
      });*/

        if(_otpCode!=''){
          if (_formKey.currentState?.validate() ?? false) {
            _onLoading();
            Map<String, dynamic> data = {
              "sClientKey": "QOZYCbpzFf",
              "challenge_txn_id": challenge_txn_id,
              "challenge_response": _otpCode
            };
            LoginUserController loginUserController = LoginUserController();
            try {
              final response = await loginUserController.verifyOTPResponse(data);
              if (response != null && response.statusCode == 200) {
                VerifyOtp verifyOtp = VerifyOtp.fromJson(response.data);
                Navigator.pop(context);
                if (verifyOtp.sMessage != null && verifyOtp.sMessage == 'Success') {
                  final box = GetStorage();
                  box.write('token', verifyOtp.sToken);
                  box.write('refreshtoken', verifyOtp.sRefreshToken);
                  box.write('iUserTypeId', verifyOtp.iUserTypeId);
                  box.write('loginwithOTP', true);
                  Utils.showToastMessage('Welcome');
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => MainHomeScreen(currentIndex: 0,)));

                  setState(() {
                    _isOtpVerified = true;
                  });
                }
                /* Utils.showToastMessage('Login Successful: ${loginUser.sMessage}');
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => MainHomeScreen(currentIndex: 0)),
            );
          }*/ else {
                  Utils.showToastMessage('Login Failed: ${verifyOtp.sMessage}');
                }
              }
              else if (response != null && response.statusCode == 401){
                Navigator.pop(context);
                VerifyOtp verifyOtp = VerifyOtp.fromJson(response.data);
                Utils.showToastMessage('Login Failed: ${verifyOtp.sMessage}');
              }
              else {
                Navigator.pop(context);
                String errorMessage =
                    response?.data['message'] ?? 'Invalid OTP';
                Utils.showToastMessage(errorMessage);
              }
            } catch (e) {
              Navigator.pop(context);
              setState(() {
                _isOtpVerified = false;
              });
              Utils.showToastMessage('Invalid OTP');
            } finally {

              /* setState(() {
              progressbar = false;
            });*/
            }
          }
        }
        else {
          Utils.showToastMessage('Enter a OTP');
        }

      }
      else {
        Utils.showToastMessage(Constant.internetConMsg);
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
