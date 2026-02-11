import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/controller/update_app_controller.dart';
import 'package:medixcel_test_pro360/home_screen.dart';
import 'package:medixcel_test_pro360/model/LoginScreen/update_app.dart';
import 'package:medixcel_test_pro360/screen/loginScreen/LoginScreen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final UpdateAppController _updateAppController = UpdateAppController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    _controller.forward();

    _checkAppVersion();
  }

  Future<void> _checkAppVersion() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String deviceType;
    if (Platform.isAndroid) {
      deviceType = "Android";
    } else if (Platform.isIOS) {
      deviceType = "iOS";
    } else {
      deviceType = "Unknown";
    }
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentVersion = packageInfo.version;

    try {
      final requestData = {
        "device_type": deviceType,
        "version_code": currentVersion,
        "sClientKey": "QOZYCbpzFf"
      };
      print("upadte:$requestData");
      final response = await _updateAppController.updatedApp(requestData, '');

      if (response != null && response.statusCode == 200) {
        final data = UpdateApp.fromJson(response.data);

        if (data.success == true && data.released == true) {
            _showUpdateDialog(data.versionNotes??'');
            //_navigateToNextScreen();

        }
        else {
          _navigateToNextScreen();
        }
      }

    } catch (e) {
      print("Error checking app version: $e");
      _navigateToNextScreen();
    }
  }

  void _navigateToNextScreen() {
    final box = GetStorage();
    var value = (box.read('isRememberMe') ?? false);

    if (value) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => MainHomeScreen(currentIndex: 0)),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }


  void _showUpdateDialog(String? versionNotes) {
    String staticMessage =
        'A new version of the app is available. Please update to continue.';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Center(
            child: Text(
              'Update Required',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                HtmlWidget(
                  versionNotes?.isNotEmpty == true ? versionNotes! : staticMessage,
                  textStyle: TextStyle(
                    fontSize: 10.sp,
                    //fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Divider(
              thickness: 2.0,
              color: Colors.grey,
            ),
            TextButton(
              onPressed: () async {
                if (Platform.isAndroid) {
                  if (await canLaunch(Constant.playStoreLink)) {
                    await launch(Constant.playStoreLink);
                  }
                }
                else {
                  _navigateToNextScreen();
                }
                print('Redirecting to app store for update...');
              },
              child: Center(
                child: Text(
                  'UPDATE NOW',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: SvgPicture.asset(
            'assets/images/Transparent.svg',
            width: 200.w,
            height: 200.h,
          ),
        ),
      ),
    );
  }
}
