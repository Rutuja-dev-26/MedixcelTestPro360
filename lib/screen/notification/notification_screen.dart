import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';

import '../../controller/notification_controller.dart';
import '../../model/notificationScreen/notification_class.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationScreenController _controller = NotificationScreenController();
  List<NotificationData> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    final response = await _controller.getNotificationDetails({}, token);

    if (response != null && response.data != null) {
      final notificationDetails = NotificationDetails.fromJson(response.data);
      setState(() {
        _notifications = notificationDetails.data ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String formatNotificationTime(DateTime notificationDateTime) {
    final Duration difference = DateTime.now().difference(notificationDateTime);

    if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()}w'; // Weeks
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d'; // Days
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h'; // Hours
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m'; // Minutes
    } else {
      return 'just now';
    }
  }
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchNotifications();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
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
                    Icons.notifications_outlined,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Notification',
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
            Spacer(),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator()) // Loading indicator
          : _notifications.isEmpty
          ? Center(
        child: Text(
          'No notifications found',
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      )
          : SafeArea(
            child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: SingleChildScrollView(
            padding: EdgeInsets.all(12.0),
            child: Column(children:
              _notifications.asMap().entries.map((entry) {
                int index = entry.key;
                NotificationData notification = entry.value;
            
                // Check for null and parse the notification date time
                DateTime? notificationDateTime;
                try {
                  if (notification.notificationDateTime != null) {
                    notificationDateTime = DateTime.parse(notification.notificationDateTime!);
                  } else {
                    // Provide a fallback DateTime (e.g., current time or another suitable default)
                    notificationDateTime = DateTime.now();
                  }
                } catch (e) {
                  // Handle parsing error, set a default time if necessary
                  notificationDateTime = DateTime.now();
                }
            
                return Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: new BorderSide(color: index.isEven ? Colors.blue.withOpacity(0.1) : Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Row(children: [
                    Expanded(flex: 2,
                    child: Container(
                      //color: Colors.blueGrey,
                      child: Padding(
                      padding: EdgeInsets.only(left: 15, top: 5, bottom: 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.notificationDescription ?? '',
                            style: TextStyle(
                              fontSize: 11.sp,
                              //fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                                      ),
                    ),),
                  /*Container(color: Colors.blue,width: 2, height: double.infinity,),*/
                  Expanded(flex: 1,
                    child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/images/icons_check.svg',
                          width: 20.w,
                          height: 20.h,
                        ),
                        // Format and show the notification time
                        Text(
                          formatNotificationTime(notificationDateTime), // Use formatted time here
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold
                          ),
                        ),
                        Icon(
                          Icons.more_horiz_outlined,
                          color: Colors.blue.shade200,
                          size: 30.sp,
                        ),
                      ],
                    ),
                  ),),
            
                    ],),
                );
              }).toList(),
            )
            
            /*Table(
              border: TableBorder.all(color: Colors.grey),
              columnWidths: {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
              },
              children: _notifications.asMap().entries.map((entry) {
                int index = entry.key;
                NotificationData notification = entry.value;
            
                // Check for null and parse the notification date time
                DateTime? notificationDateTime;
                try {
                  if (notification.notificationDateTime != null) {
                    notificationDateTime = DateTime.parse(notification.notificationDateTime!);
                  } else {
                    // Provide a fallback DateTime (e.g., current time or another suitable default)
                    notificationDateTime = DateTime.now();
                  }
                } catch (e) {
                  // Handle parsing error, set a default time if necessary
                  notificationDateTime = DateTime.now();
                }
            
                return TableRow(
                  decoration: BoxDecoration(
                    color: index.isEven ? Colors.blue.withOpacity(0.1) : Colors.white,
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.notificationDescription ?? '',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/images/icons_check.svg',
                            width: 20.w,
                            height: 20.h,
                          ),
                          // Format and show the notification time
                          Text(
                            formatNotificationTime(notificationDateTime), // Use formatted time here
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey,
                            ),
                          ),
                          Icon(
                            Icons.more_horiz_outlined,
                            color: Colors.grey,
                            size: 30.sp,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),*/
                    ),
                  ),
          ),
    );
  }
}
