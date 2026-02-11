import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../notification/notification_screen.dart';


class AboutUsScreen extends StatefulWidget {
  @override
  _AboutUsScreenState createState() => _AboutUsScreenState();
}
class _AboutUsScreenState extends State<AboutUsScreen> {

  String about_us = 'Plus91 Technologies, based in Pune, is a pioneering digital healthcare company established in 2009. We specialize in delivering innovative technology solutions for the global healthcare sector and have successfully partnered with over 1,000 healthcare facilities across 24 countries. Our flagship offering, the MediXcel platform, includes various services such as electronic medical records (EMRs), laboratory and hospital information systems, and healthcare analytics tailored for clinics, laboratories, and hospitals. Moreover, Plus91 is proud to serve as a partner of the National Health Authority (NHA) and the Ayushman Bharat Digital Mission (ABDM) demonstrating our commitment to enhancing healthcare services.';

  String overviewtext = 'Our integrated application is designed to enhance the efficiency and management of laboratory operations by supporting key roles such as Receptionists, Lab Technicians, and Lab Managers. It streamlines workflows, improves reporting accuracy, ensures regulatory compliance, and optimizes processes like patient registration, test management, billing, and report generation. By automating routine tasks and integrating laboratory instruments, the system reduces errors, facilitates seamless operations, and enables real-time monitoring, ultimately improving overall lab performance and patient satisfaction.';

  var versionName;
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }


  @override
  void initState() {

    getVersion();

  }

  getVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    versionName = packageInfo.version;
    setState(() {
      versionName;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Initialize ScreenUtil
    ScreenUtil.init(context, designSize: Size(375, 812), minTextAdapt: true);

    return Scaffold(
      backgroundColor: Colors.white,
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
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'About Us',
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
                    onTap: (){

                      Navigator.pop(context);
                    },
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
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.white,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(8.0.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.all(5.w),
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
                      child: Container(
                        // width: 310.w,
                        width: double.infinity,
                        padding: EdgeInsets.all(5.w),
                        // height: 100.h,
                        /*decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.blue, width: 1.w),
                          borderRadius: BorderRadius.circular(12.w),
                        ),*/
                        child: Padding(
                          padding: EdgeInsets.all(10.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Text(
                              'About Us',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10,),
                            Text(
                            about_us,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.black,
                            ),
                          )],),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
        
                  Padding(
                    padding: EdgeInsets.all(5.w),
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
                      child: Container(
                        // width: 310.w,
                        width: double.infinity,
                          padding: EdgeInsets.all(5.w),
                        // height: 100.h,
                       /* decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.blue, width: 1.w),
                          borderRadius: BorderRadius.circular(12.w),
                        ),*/
                        child:
                        Padding(
                          padding: EdgeInsets.all(10.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Overview of LIMS',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 10,),
                              Text(
                                overviewtext,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.black,
                                ),
                              )
        
                            ],),
                        )
        
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.only(left: 16.w),
                    child: Row(
                      children: [
                        Icon(
                          Icons.public,
                          color: Colors.blue,
                          size: 24.sp,
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () => _launchURL('https://www.plus91online.com'),
                          child: Text(
                            'WWW.Plus91online.com',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.only(left: 16.w),
                    child: Row(
                      children: [
                        Icon(
                          Icons.business,
                          color: Colors.blue,
                          size: 24.sp,
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () => _launchURL(Constant.linkedinUrl),
                          child: Text(
                            'Plus91 Technology Pvt Ltd',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.blue, // Set underline color to blue
        
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.only(left: 16.w),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.blue,
                          size: 24.sp,
                        ),
                        SizedBox(width: 10.w),
                        Flexible(
                          child: InkWell(
                            onTap: (){
                              Utils.launchMap(Constant.companyAdress);
                            },
                            child: Container(
                              child: Text(
                                maxLines: 2,
                                Constant.companyAdress,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.only(left: 16.w),
                    child: Row(
                      children: [
                        Icon(
                          Icons.phone_android,
                          color: Colors.blue,
                          size: 24.sp,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'V ${versionName}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


}
