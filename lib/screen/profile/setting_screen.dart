import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';

import '../../common/constant.dart';
import '../notification/notification_screen.dart';

class SettingScreen extends StatefulWidget {

  final bool isBottombarClick;
  SettingScreen({required this.isBottombarClick});

  @override
  _SettingScreenState createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _isAutoSyncEnabled = false;
  final box = GetStorage();

  @override
  void initState() {
    setState(() {
      _isAutoSyncEnabled = box.read(Constant.isAutoSyncEnabled) ?? false;
    });

  }

  @override
  Widget build(BuildContext context) {
    return  WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar:   widget.isBottombarClick ?
        AppBar(
          backgroundColor: Colors.white,
          title: Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop(1);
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
                      Icons.settings,
                      color: Colors.red,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Settings',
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
                      onTap: () {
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
        ):null,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Auto-Sync Toggle
                Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Auto-Sync',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[800],
                      ),
                    ),
                    subtitle: Text(
                      _isAutoSyncEnabled
                          ? 'Auto-Sync is enabled'
                          : 'Auto-Sync is disabled',
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                    ),
                    value: _isAutoSyncEnabled,
                    onChanged: (value) {
                      setState(() {
                        _isAutoSyncEnabled = value;
                        box.write(Constant.isAutoSyncEnabled, _isAutoSyncEnabled);
                      });
                    },
                    activeColor: Colors.blue,
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: Colors.grey[300],
                  ),
                )
          
          
              ],
            ),
          ),
        ),
      ),
    );
  }
}
