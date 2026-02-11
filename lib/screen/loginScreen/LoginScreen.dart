import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/home_screen.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/login_user_controller.dart';
import '../../model/LoginScreen/login_user.dart';
import 'ForgotpassScreen.dart';
import 'login_with_otp_screen.dart';


class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController usernameController;
  late TextEditingController passwordController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool progressbar = false;
  bool _rememberMe = true;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // _userLogin();
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _userLogin() async {
    if (await Utils.isConnected()) {
      setState(() {
        progressbar = true;
      });


      if (_formKey.currentState?.validate() ?? false) {
        String username = usernameController.text;
        String password = passwordController.text;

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
              box.write('isRememberMe', _rememberMe);
              box.write('username', username);
              box.write('password', password);
              box.write('token', loginUser.sToken);
              box.write('refreshtoken', loginUser.sRefreshToken);
              box.write('iUserTypeId', loginUser.iUserTypeId);
              Utils.showToastMessage('Welcome');
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => MainHomeScreen(currentIndex: 0,)));
            }
            /* Utils.showToastMessage('Login Successful: ${loginUser.sMessage}');
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => MainHomeScreen(currentIndex: 0)),
            );
          }*/ else {
              Utils.showToastMessage('Login Failed: ${loginUser.sMessage}');
            }
          } else {
            String errorMessage =
                response?.data['message'] ?? 'Invalid username or password';
            Utils.showToastMessage(errorMessage);
          }
        } catch (e) {
          Utils.showToastMessage('Invalid username or password');
        } finally {
          setState(() {
            progressbar = false;
          });
        }
      }
    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(5.w),
          child: SingleChildScrollView(
            child: Center(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.0.w),
                      child: FittedBox(
                        child: SvgPicture.asset(
                          'assets/images/Transparent.svg',
                          width: 120.w,
                          height: 155.h,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: TextFormField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          labelStyle: TextStyle(fontSize: 14),
                          hintStyle: TextStyle(fontSize: 14),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(width: 1, color: Colors.grey),
                          ),
                          labelText: 'Username',
                          border: OutlineInputBorder(
                            borderSide:
                            BorderSide(color: Colors.grey, width: 1.w),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your username';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: TextFormField(
                        controller: passwordController,
                        obscureText:
                        _obscurePassword, // Use the state variable here
                        decoration: InputDecoration(
                          labelStyle: const TextStyle(fontSize: 14),
                          hintStyle: const TextStyle(fontSize: 14),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                            BorderSide(width: 1.w, color: Colors.grey),
                          ),
                          labelText: 'Password',
                          border: OutlineInputBorder(
                            borderSide:
                            BorderSide(color: Colors.grey, width: 1.w),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 15.h, horizontal: 18.w),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                    ),
                    // SizedBox(height: 5.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 48.h,
                            child: Switch(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value;
                                });
                              },
                              activeColor: Colors.white,
                              activeTrackColor: Colors.blue,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Remember Me',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    SizedBox(
                      width: 180.w,
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _userLogin,
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // SizedBox(height: 10.h),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ForgotPasswordScreen()),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    // SizedBox(height: 10.h),
                    Row(
                      children: [
                        SizedBox(width: 20.sp),
                        Container(
                          width: 130.sp,
                          child: Divider(
                            color: Colors.blue,
                            thickness: 2.0,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          width: 130.w,
                          child: Divider(
                            color: Colors.blue,
                            thickness: 2.0,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    SizedBox(
                      width: 180.w,
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LoginOTPScreen()),
                          );
                        },
                        child: Text(
                          'Login With OTP',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'New here? Unlock your access today!',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp,
                      ),
                    ),
                    /*  Text(
                      'Click below to request access and unlock your account',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp,
                      ),
                    ),*/
                    SizedBox(height: 10.h),
                    SizedBox(
                      width: 180.w,
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          final Uri url = Uri.parse("https://testpro360lims.medixcel.in/contact-us/");
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                            print("Could not launch the URL");
                          }
                        },
                        child: Text(
                          'Get Access Now',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),
                    RichText(
                      text: TextSpan(
                        text: 'Need help? Reach out to us at ',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 11.0,
                        ),
                        children: [
                          TextSpan(
                            text: 'testpro360support@plus91.in',
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.0,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                final Uri emailUri = Uri(
                                  scheme: 'mailto',
                                  path: 'testpro360support@plus91.in',
                                  queryParameters: {
                                    'subject': '',
                                    'body': '',
                                  },
                                );
                                if (await canLaunchUrl(emailUri)) {
                                  await launchUrl(emailUri, mode: LaunchMode.externalApplication);
                                } else {
                                  debugPrint("Could not launch email client");
                                }
                              },
                          ),
                        ],
                      ),
                    ),
                    // SizedBox(height: 10.h),
                    /*Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Column(
                        children: [
                          Text(
                            '©2024 All Rights Reserved. MediXcel™ is a registered',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            'trademark of Plus91 Technologies Pvt Ltd.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),*/
                  ],
                ),
              ),
            ),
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
}
