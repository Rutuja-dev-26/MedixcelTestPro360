import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/controller/login_user_controller.dart';
import 'package:medixcel_test_pro360/model/LoginScreen/ForgotPass.dart';
import 'package:medixcel_test_pro360/screen/loginScreen/LoginScreen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController emailController;
  late TextEditingController usernameController;
  final LoginUserController _loginUserController = LoginUserController();

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    usernameController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    usernameController.dispose();
    super.dispose();
  }
Future<void> _sendForgotPasswordRequest() async {
  if (_formKey.currentState!.validate()) {
    if (await Utils.isConnected()) {

    String username = usernameController.text;
    String email = emailController.text;

    Map<String, dynamic> jsonData = {
      "sUserName": username,
      "sEmailId": email,
      "sClientKey": "QOZYCbpzFf",
    };

    print("Input Data: $jsonData");

    try {
      Response? response = await _loginUserController.getForgotPassResponse(
          jsonData);

      if (response != null && response.data != null) {
        ForgetPass forgotPassResponse = ForgetPass.fromJson(response.data);
        if (forgotPassResponse.sMessage == "success") {
          Utils.showToastMessage("Resent link sent successfully");
        } else {
          Utils.showToastMessage("Error: ${forgotPassResponse.sMessage ??
              'Failed to reset password'}");
        }
        print("Response: ${forgotPassResponse.sMessage}");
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
  }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:
        Center(
          child: Container(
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
                  Icons.person_2_rounded,
                  color: Colors.blue,
                  size: 22.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Forgot Password',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 20.sp),
                  SvgPicture.asset(
                    'assets/images/Transparent.svg',
                    width: 120.w,
                    height: 195.h,
                  ),
                 // SizedBox(height: 40.sp),
                  TextFormField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      hintText: 'Enter username',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.sp),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
                        horizontal: 16.sp,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your username';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.sp),
                  TextFormField(
                    controller: emailController,
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.sp),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14.sp,
                        horizontal: 16.sp,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      } else if (!RegExp(
                              r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                          .hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.sp),
                  ElevatedButton(
                    onPressed: _sendForgotPasswordRequest,
                    child: Text(
                      'Send a link to reset my password',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 30.sp, vertical: 12.sp),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.sp),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.sp),
                  TextButton(
                   onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        },
        
                    child: Text(
                      'Sign In',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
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
}
