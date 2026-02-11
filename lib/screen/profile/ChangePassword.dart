import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/screen/profile/profile_screen.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../model/profile_details/ChangePasswordResponse.dart';

class ChangePasswordScreen extends StatefulWidget {
  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();

  }

  @override
  void dispose() {

    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _changePassword() {
    if (_formKey.currentState!.validate()) {
      _passwordChange();

    }
  }

  String? _validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Old password is required';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'New password is required';
    } else if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    } else if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar:AppBar(
          backgroundColor: Colors.white,
           title:  Text('Change Password',style: TextStyle(fontSize: 16.sp),),
        ) ,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Center(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20.0.h),
                      _buildPasswordField(
                        controller: _oldPasswordController,
                        label: 'Old Password',
                        obscureText: _obscureOldPassword,
                        toggleObscureText: () {
                          setState(() {
                            _obscureOldPassword = !_obscureOldPassword;
                          });
                        },
                      ),
                      SizedBox(height: 16.0.h),
                      _buildPasswordField(
                        controller: _newPasswordController,
                        label: 'New Password',
                        obscureText: _obscureNewPassword,
                        toggleObscureText: () {
                          setState(() {
                            _obscureNewPassword = !_obscureNewPassword;
                          });
                        },
                      ),
                      SizedBox(height: 16.0.h),
                      _buildPasswordField(
                        controller: _confirmPasswordController,
                        label: 'Confirm New Password',
                        obscureText: _obscureConfirmPassword,
                        toggleObscureText: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                      SizedBox(height: 20.0.h),
                      SizedBox(
                        width: 200.w,
                        height: 40.h,
                        child: ElevatedButton(
                          onPressed: _changePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                          child: Text(
                            'Change Password',
                            style: TextStyle(fontSize: 13.sp, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      SizedBox(height: 50.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
   );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback toggleObscureText,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelStyle: const TextStyle(fontSize: 14),
          hintStyle: const TextStyle(fontSize: 14),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(width: 1.w, color: Colors.grey),
          ),
          labelText: label,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey, width: 1.w),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 18.w),
          suffixIcon: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility : Icons.visibility_off,
              color: Colors.grey,
            ),
            onPressed: toggleObscureText,
          ),
        ),
        validator: label == 'Old Password'
            ? _validateOldPassword
            : label == 'New Password'
            ? _validateNewPassword
            : _validateConfirmPassword,
      ),
    );
  }

  Future<void> _passwordChange() async {
    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url = 'https://api.medixcel.in/api/v6/app/change-password';

        final box = GetStorage();
        String authToken = (box.read('token') ?? '');

        // Create the request body
        Map<String, dynamic> requestBody = {
          "sOldPassword": _oldPasswordController.text,
          "sNewPassword": _newPasswordController.text,
        };

        // Convert the Map to a JSON string
        String jsonRequestBody = jsonEncode(requestBody);

        // Make the POST request
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken',
          },
          body: jsonRequestBody,
        );

        // Handle the response
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          ChangePasswordResponse changePasswordResponse = ChangePasswordResponse.fromJson(jsonResponse);
          Utils.showToastMessage(changePasswordResponse.message ?? '');

          Navigator.pop(context);
          _oldPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();

          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
        print('Error: $e');
      } finally {
        Navigator.pop(context); // Dismiss loading dialog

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 10),
                Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }
}
