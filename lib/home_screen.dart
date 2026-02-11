import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/controller/autosync.dart';
import 'package:medixcel_test_pro360/offline_screen.dart';
import 'package:medixcel_test_pro360/phlebotomist_home_screen.dart';
import 'package:medixcel_test_pro360/screen/AllUserHomeScreen.dart';
import 'package:medixcel_test_pro360/screen/abha/abha_screen.dart';
import 'package:medixcel_test_pro360/screen/about/about_us_screen.dart';
import 'package:medixcel_test_pro360/screen/allUser/AllUserScreen.dart';
import 'package:medixcel_test_pro360/screen/bill_screen/BillListScreen.dart';
import 'package:medixcel_test_pro360/screen/faq/faq_screen.dart';
import 'package:medixcel_test_pro360/screen/lab_manager/lab_manager_dashboard.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/LabTechniciansHomeScreen.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/lab_technician_home.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/view_save_sample_collection_offlinedata.dart';
import 'package:medixcel_test_pro360/screen/loginScreen/LoginScreen.dart';
import 'package:medixcel_test_pro360/screen/loginScreen/refresh_token.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pathologist_home_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/view_save_pathologist_details.dart';
import 'package:medixcel_test_pro360/screen/patient/add_patient_screen.dart';
import 'package:medixcel_test_pro360/screen/patient/search_patient_screen.dart';
import 'package:medixcel_test_pro360/screen/phlebotomist/ListOfWorkorderAssignToPhlebotomist.dart';
import 'package:medixcel_test_pro360/screen/profile/profile_screen.dart';
import 'package:medixcel_test_pro360/screen/profile/setting_screen.dart';
import 'package:medixcel_test_pro360/screen/receptionists/ReceptionistsDashboard.dart';
import 'package:medixcel_test_pro360/screen/receptionists/RejectedWorkorderAssignToPhlebotomist.dart';
import 'package:medixcel_test_pro360/screen/receptionists/receptionists_home.dart';

import 'package:medixcel_test_pro360/screen/reports/daily_reports_scereen.dart';
import 'package:medixcel_test_pro360/screen/workorder/work_order_list.dart';
import 'package:medixcel_test_pro360/widget/appbar_title.dart';
import 'Database/AddPatient/add_patient_offline_details_table.dart';
import 'Database/Profile/ProfileDB.dart';
import 'Database/Workorder/PhlebotomistAssignWorkorderList.dart';
import 'Database/Workorder/PhlebotomistRejectedWOList.dart';
import 'Database/Workorder/ProfileMasterWorkOrder.dart';
import 'Database/Workorder/WorkorderDropdown.dart';
import 'common/constant.dart';
import 'common/utils.dart';
import 'controller/PhlebotomistAssignWorkorderList_controller.dart';
import 'controller/home_controller.dart';
import 'controller/login_user_controller.dart';
import 'controller/notification_controller.dart';
import 'controller/profile_details_controller.dart';
import 'controller/search_patient_controller.dart';
import 'controller/workorder_controller.dart';
import 'model/LoginScreen/login_user.dart';
import 'model/abha/link/abha_profile.dart';
import 'model/menu/dynamic_menu.dart';
import 'model/notificationScreen/notification_class.dart';
import 'model/search_patient/search_patient.dart';
import 'model/workorder/ProfileMaster.dart';
import 'model/workorder/ProfileMasterResponce.dart';
import 'screen/offline_phlebotomist_request_data.dart';

class MainHomeScreen extends StatefulWidget {
  MainHomeScreen({Key? key, required this.currentIndex}) : super(key: key);
  int currentIndex = 0;

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  var title = 'Home';
  IconData titleIcon = Icons.bloodtype;
  Color titleIconColors = Colors.red;
  List<BottombarMenu> _menuItems = [];
  final box = GetStorage();
  List<Widget> _children = [];
  String iUserTypeId = '';

  bool hasNewNotification = false;
  late AnimationController _controllerAnimation;
  late Animation<double> _animation;
  bool _isAnimationInitialized = false;
  final Random _random = Random();
  AbhaProfile abhaProfile = new AbhaProfile();
  @override
  void initState() {
    super.initState();
    _children = [
      //PhlebotomistHomeScreen(),
      homePageWidget(),
      SearchPatientScreen(),
      AbhaScreen(
        isBottombarClick: false,
      ),
      ProfileScreen(
        isBottombarClick: false,
      )
    ];

    iUserTypeId = (box.read('iUserTypeId') ?? '');
    print('Logged in user type: $iUserTypeId');
    _workorderDropdown();
    _saveOfflineProfileData();
    _saveWorkorderAssignToPhlebotomistList();
    _saveRejectedPhlebotomistWorkorderList();
    _saveProfieTestListList();
    _refreshToken();
    homePageTitle();
    _controllerAnimation = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 10000,
      ),
    );

    Constant.tokenMobile = Utils.generateAbhaToken();

    _checkNewNotifications();
    bool _isAutoSyncEnabled = box.read(Constant.isAutoSyncEnabled) ?? false;
    if (_isAutoSyncEnabled) {
      AutosyncController autosyncController = new AutosyncController();
      autosyncController.syncdata();
    }
  }

  @override
  void dispose() {
    _controllerAnimation
        .dispose(); // Dispose of the controller to avoid memory leaks
    super.dispose();
  }

  Future<void> _checkNewNotifications() async {
    bool newNotificationArrived = await checkNewNotifications();

    if (newNotificationArrived) {
      _controllerAnimation.forward();
      setState(() {
        hasNewNotification = true;
      });

      /* if (_isAnimationInitialized) {
        _controller.repeat(reverse: true);
      }*/
    }
  }

  Future<bool> checkNewNotifications() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');

    final response =
        await NotificationScreenController().getNotificationDetails({}, token);

    if (response != null && response.data != null) {
      final notificationDetails = NotificationDetails.fromJson(response.data);
      var notificationCount = notificationDetails.recordsTotal ?? 0;
      return notificationCount > 0 ? true : false;
    }
    return false;
  }

  void _userLogin() async {
    final box = GetStorage();
    String username = (box.read('username') ?? '');
    String password = (box.read('password') ?? '');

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
          //box.write('isRememberMe', _rememberMe);
          box.write('username', username);
          box.write('password', password);
          box.write('token', loginUser.sToken);
          box.write('refreshtoken', loginUser.sRefreshToken);
          //_fetchMenus();
        } else {}
      } else {}
    } catch (e) {
    } finally {
      _fetchMenus();
      setState(() {});
    }
  }

  void _refreshToken() async {
    final box = GetStorage();
    String refreshtoken = (box.read('refreshtoken') ?? '');

    Map<String, dynamic> data = {
      "sType": "refresh_token",
      "sRefreshToken": refreshtoken
    };

    LoginUserController loginUserController = LoginUserController();
    try {
      final response = await loginUserController.getRefreshToken(data);
      if (response != null && response.statusCode == 200) {
        RefreshToken refreshToken = RefreshToken.fromJson(response.data);

        if (refreshToken.success == true) {
          box.write('token', refreshToken.sToken);
          //_fetchMenus();
        } else {}
      } else {}
    } catch (e) {
      print(e);
    } finally {
      _fetchMenus();
      setState(() {});
    }
  }

  void homePage(iUserType) {
    switch (iUserType) {
      case '12':
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => PhlebotomistHomeScreen(isHomeScreen: true)));

        break;
      case '5':
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ReceptionistsScreen(isHomeScreen: true)));
        break;
      //return ReceptionistsScreen();

      case '7':
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => LabTechnicianHomeScreen(isHomeScreen: true)));
        break;
    }
  }

  Widget homePageWidget() {
    String iUserTypeId = (box.read('iUserTypeId') ?? '');

    switch (iUserTypeId) {
      case '12':
        return PhlebotomistHomeScreen(
          isHomeScreen: false,
        );
        break;
      case '5':
        return ReceptionistsScreen(
          isHomeScreen: false,
        );
      //return ReceptionistsDashboardScreen();
      case '6':
        return LabManagerdashboardScreen() /*PathologistHomeScreen()*/;
        break;
      case '7':
        return LabTechnicianHomeScreen(
          isHomeScreen: false,
        );
        break;
      case '31':
        return Alluserscreen();
        // return AllUserHomeScreen() /*PathologistHomeScreen()*/;
        break;
      default:
        return Container();
    }
  }

  String homePageTitle() {
    String iUserTypeId = (box.read('iUserTypeId') ?? '');

    switch (iUserTypeId) {
      case '12':
        return 'Sample List To Collect';
        break;
      case '5':
        return 'Home';
        break;
      case '6':
        return 'Home';
        break;
      case '7':
        return 'Test sample list';
        break;
      case '31':
        return 'Home';
        break;
      default:
        return 'Home';
    }
  }


  Future<void> _fetchMenus() async {
    final HomeScreenController _controller = HomeScreenController();
    final box = GetStorage();
    String token = (box.read('token') ?? '');

    try {
      final response = await _controller.getMenuPermissions({}, token);

      if (response != null && response.data != null) {
        final dynamicMenuDetails = DynamicMenu.fromJson(response.data);
        setState(() {
          _menuItems = dynamicMenuDetails.bottombarMenu ?? [];
          //_menuItems.removeAt(3);
        });
      } else {
        _menuItems.add(BottombarMenu(
            menuid: 7,
            menuName: 'Logout',
            iconUrl: 'https://img.icons8.com/search'));

        setState(() {
          _menuItems;
        });
      }
    } catch (e) {
      _menuItems = [];
      _menuItems.add(BottombarMenu(
          menuid: 7,
          menuName: 'Logout',
          iconUrl: 'https://img.icons8.com/search'));
      _menuItems.add(BottombarMenu(
          menuid: 11,
          menuName: 'Workorders history',
          iconUrl: 'https://img.icons8.com/search'));

      setState(() {
        _menuItems;
      });
    } finally {
      String iUserTypeId = (box.read('iUserTypeId') ?? '');
      _menuItems.add(BottombarMenu(
          menuid: 8,
          menuName: 'Offline Data',
          iconUrl: 'https://img.icons8.com/search'));
      _menuItems.add(BottombarMenu(
          menuid: 9,
          menuName: 'Setting',
          iconUrl: 'https://img.icons8.com/search'));
      _menuItems.add(BottombarMenu(
          menuid: 13, // New menu ID for Bill
          menuName: 'Bill',
          iconUrl: 'https://img.icons8.com/search'));

      if (iUserTypeId == '12') {
        _menuItems.add(BottombarMenu(
            menuid: 11,
            menuName: 'Workorders history',
            iconUrl: 'https://img.icons8.com/search'));
        _menuItems.add(BottombarMenu(
            menuid: 10,
            menuName: 'Workorders Assigned',
            iconUrl: 'https://img.icons8.com/search'));
      } else if (iUserTypeId == '5') {
        _menuItems.add(BottombarMenu(
            menuid: 10,
            menuName: 'Workorders Assigned',
            iconUrl: 'https://img.icons8.com/search'));
      }


      setState(() {
        _menuItems;
      });
    }
  }

  static const TextStyle optionStyle =
      TextStyle(fontSize: 30, fontWeight: FontWeight.w500);

  bool drawerMenuClick = false;
  var _bottombar = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
     // label: 'Home',
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.search),
      //label: 'Search Patient',
      label: 'Search',
    ),
    /* BottomNavigationBarItem(
      icon: Icon(Icons.settings),
      label: 'Setting',
    ),*/

    BottomNavigationBarItem(
      icon: Icon(Icons.person_add_alt_1),
      //label: 'ABHA',
      label: 'ABHA',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_2_rounded),
     // label: 'My Profile',
      label: 'My Profile',
    ),
  ];

  void onTabTapped(int index) {
    if (index == 0) {
      title = homePageTitle();
      titleIcon = Icons.bloodtype;
      titleIconColors = Colors.red;
    } else if (index == 1) {
      title = 'Search Patient';
      titleIcon = Icons.search;
      titleIconColors = Colors.blue;
    } else if (index == 2) {
      /* title='Setting';
      titleIcon = Icons.settings;
      titleIconColors =Colors.blue;*/

      title = 'Create & link ABHA';
      titleIcon = Icons.add_link_rounded;
      titleIconColors = Colors.green;
    } else if (index == 3) {
      title = 'My Profile';
      titleIcon = Icons.person;
      titleIconColors = Colors.red;
    }
    setState(() {
      title;
      titleIcon;
      _currentIndex = index;
    });
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(15),
          // height: 270.h,
          child: _menuItems.isNotEmpty
              ? GridView.builder(
                  shrinkWrap: true,
                  itemCount: _menuItems.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        onBottomTabTapped(context, index);
                      },
                      child: Container(
                        // color: Colors.red,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                onMenuIcon(index),
                                color: Colors.blue,
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                _menuItems[index].menuName ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Center(
                  child:
                      Text("No menu items available.")), // Handle empty state
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Center(
              child: AppbarTitle(
            title: title,
            iconData: titleIcon,
            colors: Colors.red,
          )) /*Text('Welcome')*/,
          actions: [
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationScreen()),
                );
                setState(() {
                  hasNewNotification = false;
                });
                _controllerAnimation
                    .stop(); // Stop animation when icon is tapped.
              },
              child: Padding(
                padding: EdgeInsets.only(right: 15),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _controllerAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            _random.nextDouble() * 4 -
                                2, // Random X between -2 and 2
                            _random.nextDouble() * 4 -
                                2, // Random Y between -2 and 2
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: Colors.blue,
                            size: 28.sp,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: Center(child: _children[_currentIndex]),
        bottomNavigationBar: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                elevation: 15,
                currentIndex: _currentIndex,
                selectedItemColor: Colors.blue,
                onTap: onTabTapped,
                items: _bottombar,
              ),
              Positioned(
                bottom: 25.sp,
                child: GestureDetector(
                  onTap: _showBottomSheet,
                  child: Container(
                    child: Container(
                      width: 45.sp,
                      height: 45.sp,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white,
                        size: 35.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData onMenuIcon(int index) {
    IconData asset = Icons.info;
    switch (_menuItems[index].menuid) {
      case 1:
        asset = Icons.person_add;
        break;
      case 2:
        asset = Icons.person;
        break;
      case 3:
        asset = Icons.contact_phone_rounded;
        break;
      case 4:
        asset = Icons.add_link_rounded;
        break;
      case 5:
        asset = Icons.info;
        break;
      case 6:
        asset = Icons.bar_chart;
        break;
      case 7:
        asset = Icons.logout;
        break;
      case 8:
        asset = Icons.sync;
        break;
      case 9:
        asset = Icons.settings;
        break;
      case 10:
        asset = Icons.calendar_month_outlined;
        break;
      case 11:
        asset = Icons.history_edu_rounded;
        break;
      case 13:
        asset = Icons.receipt;
        break;

      default:
        Icons.info;
    }
    return asset;
  }

  Future<void> onBottomTabTapped(BuildContext context, int index) async {
    // Handle navigation based on the selected index
    switch (_menuItems[index].menuid) {
      case 1:
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => AddPatientScreen(
                  abhaflag: false,
                  abhaProfile: abhaProfile,
                  accessToken: '',
                  emailId: '',
                )));
        break;
      case 2:
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ProfileScreen(isBottombarClick: true)));
        //Navigator.of(context).push(MaterialPageRoute(builder: (context) => ReceptionistsScreen()));
        break;
      case 3:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => FaqScreen()));

        break;
      case 4:
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => AbhaScreen(
                  isBottombarClick: true,
                )));

        //Navigator.of(context).push(MaterialPageRoute(builder: (context) => LabManagerScreen()));
        break;
      case 5:
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => AboutUsScreen()));
        // Navigator.of(context).push(MaterialPageRoute(builder: (context) => PathologistHomeScreen()));
        break;
      case 6:
        Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => DailyReportsScreen()));
        break;
      case 7:
        logoutApp();
        break;
      case 8:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OfflineScreen(),
          ),
        );
        break;
      case 9:
        final result = await Navigator.of(context).push<int>(MaterialPageRoute(
          builder: (context) => SettingScreen(
            isBottombarClick: true,
          ),
        ));
        print('MyHomePage openLogin result: $result');
        if (result == 1) {
          bool _isAutoSyncEnabled =
              box.read(Constant.isAutoSyncEnabled) ?? false;
          if (_isAutoSyncEnabled) {
            AutosyncController autosyncController = new AutosyncController();
            autosyncController.syncdata();
          }
        }

      case 10:
        String iUserTypeId = (box.read('iUserTypeId') ?? '');
        if (iUserTypeId == '12') {
          final result =
              await Navigator.of(context).push<int>(MaterialPageRoute(
            builder: (context) => ListOfWorkorderAssignedToPhlebotomist(),
          ));
          print('MyHomePage openLogin result: $result');
          if (result == 1) {
            /*setState(() {
             _children = [
               //PhlebotomistHomeScreen(),
               homePageWidget(),
               SearchPatientScreen(),
               AbhaScreen(),
               ProfileScreen(isBottombarClick: false,)
             ];
           });*/
          }
        }
        else if (iUserTypeId == '5') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RejectedListWorkorderAssignToPhlebotomist(),
            ),
          );
        }

        break;
      case 11:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkOrderListScreen(),
          ),
        );
        break;
      case 12:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OfflineScreen(),
          ),
        );
        break;
      case 13:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Billlistscreen(),
          ),
        );
        break;
      default:
        Navigator.pop(context);
    }
  }

  Future<bool> _willPopCallback() async {
    return await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Do you want to exit this application?',
          style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14.sp),
        ),
        //content: Text('We hate to see you leave...'),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () {
              print("you choose no");
              Navigator.of(context).pop(false);
            },
            child: Text(
              'No',
              style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.sp),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              SystemChannels.platform.invokeMethod('SystemNavigator.pop');
              //SystemChannels.platform.invokeMethod('SystemNavigator.pop');
            },
            child: Text(
              'Yes',
              style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.sp),
            ),
          ),
        ],
      ),
    );
  }

  void logoutApp() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
              title: Text(
                'Do you want to logout?',
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp),
              ),
              //content: Text('We hate to see you leave...'),
              actions: <Widget>[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // background (button) color
                  ),
                  onPressed: () {
                    print("you choose no");
                    Navigator.of(context).pop(false);
                  },
                  child: Text(
                    'No',
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp),
                  ),
                ),
                ElevatedButton(
                   style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // background (button) color
                  ),
                  onPressed: () {
                    final box = GetStorage();
                    box.erase();
                    Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (Route<dynamic> route) => false);
                  },
                  child: Text(
                    'Yes',
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp),
                  ),
                ),
              ],
            ));
  }

  Future<void> _saveWorkorderAssignToPhlebotomistList() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      String userId = (box.read('iUserTypeId') ?? '');

      PhlebotomistassignworkorderlistController controller =
          PhlebotomistassignworkorderlistController();

      Map<String, dynamic> data = {
        "bIsAccepted": "0",
      };

      try {
        final response = await controller.getList(data, token);

        if (response != null && response.statusCode == 200) {
          String responseData = jsonEncode(response.data);
          try {
            await PhlebotomistAssignWorkorderListTable.initializeDatabase();

            List<Map<String, dynamic>> results =
                await PhlebotomistAssignWorkorderListTable.fetchRecords(
              'isactive = ?',
              ['1'],
            );
            print('results $results');

            Map<String, dynamic> data = {
              'user_id': userId,
              'allData': responseData,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            bool recordExists =
                await PhlebotomistAssignWorkorderListTable.checkExistence(
                    "user_id=? AND isactive = ?", [userId, 1]);

            print('recordExists ProfileTable $recordExists');

            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };
              int result = await PhlebotomistAssignWorkorderListTable.update(
                  updatedData, "user_id=? AND isactive = ?", [userId, 1]);

              int resultInsert =
                  await PhlebotomistAssignWorkorderListTable.insert(data);
            } else {
              int result =
                  await PhlebotomistAssignWorkorderListTable.insert(data);
            }

            List<Map<String, dynamic>> allData =
                await PhlebotomistAssignWorkorderListTable.selectAll();
            print("PhlebotomistAssignWorkorderListTable Full record:");
            for (var record in allData) {
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
          } catch (e) {
            print(e);
          }
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Failed to load data';
          print('Assign Phlebotomists List in Home $errorMessage');
        }
      } catch (e) {
        print('Error: $e');
      } finally {}
    }
  }

  Future<void> _saveProfieTestListList() async {
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String token = box.read('token') ?? '';
        String userId = (box.read('iUserTypeId') ?? '');
        final workorderController = WorkorderController();

        final response = await workorderController.getProfileMaster(token);
        print("Response: ${response?.data}");
        if (response != null &&
            response.statusCode == 200 &&
            response.data != null) {
          ProfileMasterResponce lst =
              ProfileMasterResponce.fromJson(response.data!);

          String encodedJson = jsonEncode(lst.toJson());
          print(encodedJson);

          Map<String, dynamic> data = {
            'Profilemaster_response': encodedJson,
            'user_id': userId,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };

          await ProfilemasterworkorderTable.initializeDatabase();

          bool recordExists = await ProfilemasterworkorderTable.checkExistence(
              "user_id=? AND isactive = ?", [userId, 1]);

          print('recordExists ProfilemasterworkorderTable $recordExists');

          if (recordExists) {
            Map<String, dynamic> updatedData = {
              'isactive': '0',
            };
            int result = await ProfilemasterworkorderTable.update(
                updatedData, "user_id=? AND isactive = ?", [userId, 1]);

            int resultInsert = await ProfilemasterworkorderTable.insert(data);
          } else {
            int result = await ProfilemasterworkorderTable.insert(data);
          }

          List<Map<String, dynamic>> allData =
              await ProfilemasterworkorderTable.selectAll();
          print("ProfilemasterworkorderTable Full record:");
          for (var record in allData) {
            record.forEach((key, value) {
              print('$key: $value');
            });
            print('ttt\n');
          }
        }
      } catch (e) {
        print(e);
      }
    }
  }

  Future<void> _saveRejectedPhlebotomistWorkorderList() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      String userId = (box.read('iUserTypeId') ?? '');

      PhlebotomistassignworkorderlistController controller =
          PhlebotomistassignworkorderlistController();

      Map<String, dynamic> data = {
        "bIsAccepted": "4",
      };

      try {
        final response = await controller.getList(data, token);

        if (response != null && response.statusCode == 200) {
          String responseData = jsonEncode(response.data);

          try {
            await PhlebotomistRejectedWOListTable.initializeDatabase();

            Map<String, dynamic> data = {
              'user_id': userId,
              'rejectedData': responseData,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            bool recordExists =
                await PhlebotomistRejectedWOListTable.checkExistence(
                    "user_id=? AND isactive = ?", [userId, 1]);

            print('recordExists PhlebotomistRejectedWOListTable $recordExists');

            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };
              int result = await PhlebotomistRejectedWOListTable.update(
                  updatedData, "user_id=? AND isactive = ?", [userId, 1]);

              int resultInsert =
                  await PhlebotomistRejectedWOListTable.insert(data);
            } else {
              int result = await PhlebotomistRejectedWOListTable.insert(data);
            }

            List<Map<String, dynamic>> allData =
                await PhlebotomistRejectedWOListTable.selectAll();
            print("PhlebotomistRejectedWOListTable Full record:");
            for (var record in allData) {
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
          } catch (e) {
            print(e);
          }
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Failed to load data';
          print('Reject Phlebotomists List in Home $errorMessage');
        }
      } catch (e) {
        print('Error: $e');
      } finally {}
    }
  }

  Future<void> _saveOfflineProfileData() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    ProfileDetailsController profileDetailsController =
        ProfileDetailsController();
    try {
      final response = await profileDetailsController.getProfileDetails(token);
      if (response != null && response.statusCode == 200) {
        String responseProfile = jsonEncode(response.data);
        try {
          await ProfileTable.initializeDatabase();

          List<Map<String, dynamic>> results = await ProfileTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          print('results $results');

          Map<String, dynamic> data = {
            'response': responseProfile,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };

          bool recordExists =
              await ProfileTable.checkExistence("isactive = ?", [1]);

          print('recordExists ProfileTable $recordExists');

          if (recordExists) {
            Map<String, dynamic> updatedData = {
              'isactive': '0',
            };
            int result =
                await ProfileTable.update(updatedData, "isactive = ?", [1]);
            int resultInsert = await ProfileTable.insert(data);
          } else {
            int result = await ProfileTable.insert(data);
          }

          List<Map<String, dynamic>> allData = await ProfileTable.selectAll();
          print("ProfileTable Full record:");
          for (var record in allData) {
            record.forEach((key, value) {
              print('$key: $value');
            });
            print('ttt\n');
          }
        } catch (e) {
          print(e);
        }
      } else {}
    } catch (e) {}
  }

  Future<void> _workorderDropdown() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    String responseRefferralDr = '';
    String responseTest = '';
    String responsePayment = '';
    String responsePatient = '';
    String responsePhlebotomists = '';

    WorkorderController workorderController = WorkorderController();

    if (await Utils.isConnected()) {
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '',
          'page': '1',
          'limit': '2',
        };

        final response =
            await workorderController.getTestDetails(jsonData, token);
        if (response != null && response.statusCode == 200) {
          responseTest = jsonEncode(response.data);
          print('responseTest $responseTest');
        }
      } catch (e) {
        print('Error fetching test details: $e');
      }
    } else {
      List<Map<String, dynamic>> results =
          await WorkorderdropdownTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      for (var result in results) {
        responseTest = result['test_response'];
      }
    }

    if (await Utils.isConnected()) {
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '',
          'page': '1',
          'limit': '20',
        };

        final response =
            await workorderController.getReferralDrDetails(jsonData, token);
        if (response != null && response.statusCode == 200) {
          responseRefferralDr = jsonEncode(response.data);

          print('responseRefferralDr $responseRefferralDr');
        } else {
          print('Error: ${response?.statusCode} ${response?.data}');
        }
      } catch (e) {
        print('Error fetching referral doctors: $e');
      }
    } else {
      List<Map<String, dynamic>> results =
          await WorkorderdropdownTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      for (var result in results) {
        responseRefferralDr = result['refferal_dr_response'];
      }
    }

    if (await Utils.isConnected()) {
      try {
        final response = await workorderController.getPaymentDetails(token);
        if (response != null && response.statusCode == 200) {
          responsePayment = jsonEncode(response.data);

          print('responsePayment $responsePayment');
        }
      } catch (e) {
        print('Error fetching payment details: $e');
      }
    } else {
      List<Map<String, dynamic>> results =
          await WorkorderdropdownTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      for (var result in results) {
        responsePayment = result['payment_response'];
      }
    }
    try {
      List<PatientData> patients = []; // Initialize the list

      List<Map<String, dynamic>> results =
          await AddPatientOfflineDetailsTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      for (var row in results) {
        var requestData = row['request'];

        if (requestData != null) {
          try {
            String dataString = requestData.toString();

            Map<String, dynamic> decodeDetails = jsonDecode(dataString);

            if (decodeDetails != null) {
              PatientData data = PatientData(
                iPatientID: row['patient_id'].toString() ?? '',
                sPatientNo: row['patient_no'] ?? '',
                sPatientName: decodeDetails['sFirstName'] +
                        ' ' +
                        decodeDetails['sLastName'] ??
                    '',
                sPatientFirstName: decodeDetails['sFirstName'] ?? '',
                sPatientMiddleName: '',
                sPatientLastName: decodeDetails['sLastName'] ?? '',
                sGender: decodeDetails['sGender'] ?? '',
                dDOB: decodeDetails['dDOB'] ?? '',
                iAge: decodeDetails['iAge'] ?? '',
                sEmail: decodeDetails['sEmail'] ?? '',
                sMobile: decodeDetails['sMobile'] ?? '',
              );

              patients.add(data);
            }
          } catch (e) {
            print('Error in patient list: $e');
          }
        }
      }

      responsePatient = jsonEncode(patients);
    } catch (e) {
      print('Error fetching Patient details: $e');
    }

    if (await Utils.isConnected()) {
      try {
        Map<String, dynamic> jsonData = {};

        final response =
            await workorderController.getPhlebotomistsDetails(jsonData, token);

        if (response != null && response.statusCode == 200) {
          responsePhlebotomists = jsonEncode(response.data);

          print('responsePhlebotomists :$responsePhlebotomists');
        }
      } catch (e) {
        print('Error fetching responsePhlebotomists: $e'); // For debugging
      }
    } else {
      List<Map<String, dynamic>> results =
          await WorkorderdropdownTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );
      print('results $results');

      for (var result in results) {
        responsePhlebotomists = result['Phlebotomist_response'];
      }
    }

    try {
      await WorkorderdropdownTable.initializeDatabase();
      Map<String, dynamic> data = {
        'patient_response': responsePatient,
        'refferal_dr_response': responseRefferralDr,
        'test_response': responseTest,
        'payment_response': responsePayment,
        'Phlebotomist_response': responsePhlebotomists,
        'isactive': '1',
        'created_by': userId,
        'created_dt': DateTime.now().toIso8601String(),
      };

      bool recordExists =
          await WorkorderdropdownTable.checkExistence("isactive = ?", [1]);

      print('recordExists WorkorderdropdownTable $recordExists');

      if (recordExists) {
        Map<String, dynamic> updatedData = {
          'isactive': '0',
        };

        int result = await WorkorderdropdownTable.update(
            updatedData, "isactive = ?", [1]);

        int resultInsert = await WorkorderdropdownTable.insert(data);

        print("Updated record, rows affected WorkorderdropdownTable: $result");
        print(
            "Insert record, rows affected WorkorderdropdownTable: $resultInsert");
      } else {
        int result = await WorkorderdropdownTable.insert(data);
        print(
            "Inserted new record, rows affected WorkorderdropdownTable: $result");
      }

      List<Map<String, dynamic>> allData =
          await WorkorderdropdownTable.selectAll();

      print("WorkorderdropdownTable Full record:");

      for (var record in allData) {
        record.forEach((key, value) {
          print('$key: $value');
        });

        print('ttt\n');
      }
    } catch (e) {
      print(e);
    }
  }
}

class DrawerMenuEntry {
  final String name;
  final IconData menuIcon;
  final Widget widget;
  DrawerMenuEntry(this.name, this.menuIcon, this.widget);
}

// old code  with static menu
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get_storage/get_storage.dart';
//
// import 'package:medixcel_test_pro360/phlebotomist_home_screen.dart';
// import 'package:medixcel_test_pro360/screen/abha/abha_screen.dart';
// import 'package:medixcel_test_pro360/screen/about/about_us_screen.dart';
// import 'package:medixcel_test_pro360/screen/faq/faq_screen.dart';
// import 'package:medixcel_test_pro360/screen/loginScreen/LoginScreen.dart';
// import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
// import 'package:medixcel_test_pro360/screen/pathologist/pathologist_home_screen.dart';
// import 'package:medixcel_test_pro360/screen/patient/add_patient_screen.dart';
// import 'package:medixcel_test_pro360/screen/patient/search_patient_screen.dart';
// import 'package:medixcel_test_pro360/screen/profile/profile_screen.dart';
// import 'package:medixcel_test_pro360/screen/reports/daily_reports_scereen.dart';
// import 'package:medixcel_test_pro360/widget/appbar_title.dart';
//
// class MainHomeScreen extends StatefulWidget {
//   MainHomeScreen({Key? key, required this.currentIndex}) : super(key: key);
//   int currentIndex = 0;
//
//   @override
//   State<MainHomeScreen> createState() => _MainHomeScreenState();
// }
//
// class _MainHomeScreenState extends State<MainHomeScreen> {
//   int _currentIndex = 0;
//   var title='Sample List To Collect';
//   IconData titleIcon = Icons.bloodtype;
//   Color titleIconColors =Colors.red;
//
//   static const TextStyle optionStyle =
//   TextStyle(fontSize: 30, fontWeight: FontWeight.w500);
//
//   bool drawerMenuClick= false;
//
//   final List<Widget> _children = [
//     PhlebotomistHomeScreen(),
//     SearchPatientScreen(),
//     AbhaScreen()
//     /*Text(
//       "ABHA",
//       style: optionStyle,
//     )*/,
//     ProfileScreen()
//     /* Text(
//       "Account",
//       style: optionStyle,
//     ),*/
//   ];
//
//
//   var _bottombar = [
//     BottomNavigationBarItem(
//       icon: Icon(Icons.home),
//       label: 'Home',
//     ),
//     BottomNavigationBarItem(
//       icon: Icon(Icons.search),
//       label: 'Search Patient',
//     ),
//     BottomNavigationBarItem(
//       icon: Icon(Icons.person_add_alt_1),
//       label: 'ABHA',
//     ),
//     BottomNavigationBarItem(
//       icon: Icon(Icons.person_2_rounded),
//       label: 'My Profile',
//     ),
//   ];
//
//   void onTabTapped(int index) {
//     if(index==0){
//       title='Sample List To Collect';
//       titleIcon = Icons.bloodtype;
//       titleIconColors =Colors.red;
//     }
//     else if(index==1){
//       title='Search Patient';
//       titleIcon = Icons.search;
//       titleIconColors =Colors.blue;
//     }
//
//     else if(index==2){
//       title='Create & link ABHA';
//       titleIcon = Icons.add_link_rounded;
//       titleIconColors =Colors.green;
//     }
//     else if(index==3){
//       title='My Profile';
//       titleIcon = Icons.person;
//       titleIconColors =Colors.red;
//     }
//     setState(() {
//       title;
//       titleIcon;
//       _currentIndex = index;
//     });
//   }
//
//   void _showBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       backgroundColor: Colors.white,
//       builder: (BuildContext context) {
//         return Container(
//           padding: EdgeInsets.all(15),
//           height: 220.h,
//           child: GridView.builder(
//             itemCount: menu_entries.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4,
//               crossAxisSpacing: 10,
//               mainAxisSpacing: 10,
//               childAspectRatio: 1.0, // Adjust this for item size
//             ),
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   /*Navigator.of(context).push(MaterialPageRoute(
//                       builder: (context) => FaqScreen()));*/
//                   onBottomTabTapped(context, index);
//
//                   // Navigator.pop(context); // Close bottom sheet after tap
//                 },
//                 child: Column(
//                   children: [
//                     Icon(
//                       menu_entries[index].menuIcon,
//                       color: Colors.blue,
//                       size: 30.sp,
//                     ),
//                     SizedBox(height: 8.h),
//                     Text(
//                       menu_entries[index].name,
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 11.sp,
//                         fontWeight: FontWeight.normal,
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _willPopCallback ,
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           automaticallyImplyLeading: false,
//           title: Center(child: AppbarTitle(title: title, iconData: titleIcon, colors: Colors.red,))/*Text('Welcome')*/,
//           actions: [
//             InkWell(
//               onTap: (){
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => NotificationScreen()),
//                 );
//               },
//               child: Padding(
//                 padding: EdgeInsets.only(right: 15),
//                 child: Stack(
//                   children: <Widget>[
//                     Icon(
//                       Icons.notifications_outlined,
//                       color: Colors.blue,
//                       size: 28.sp,
//                     ),
//                     Positioned(
//                       right: 0,
//                       child: Container(
//                         padding: EdgeInsets.all(1),
//                         decoration: BoxDecoration(
//                           color: Colors.red,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         constraints: BoxConstraints(
//                           minWidth: 12,
//                           minHeight: 12,
//                         ),
//                         child: Text(
//                           '9',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 8,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//         /*drawer: Drawer(
//           child: Container(
//             color: Colors.white,
//             child: Column(
//               children: [
//                 Container(
//                   color: Colors.blue[100],
//                   height: 220,
//                   width: double.infinity,
//                   child: Column(
//                     children: [
//                       SizedBox(height: 50),
//                       Text('Hi, Amey'),
//                       SizedBox(height: 20),
//                       Container(
//                         color: Colors.white,
//                         child: FittedBox(
//                           child: SvgPicture.asset(
//                             'assets/images/Transparent.svg',
//                             width: 100.w,
//                             height: 95.h,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//
//                 Expanded(
//                   child: ListView.separated(
//                     itemCount: menu_entries.length,
//                     itemBuilder: (context, index) {
//                       return InkWell(
//                         onTap: (){
//                          *//* setState(() {
//                             //drawerMenuClick = true;
//                            // _currentIndex=index;
//                           });*//*
//
//                           if(index==0){
//                              Navigator.of(context).push(
//               MaterialPageRoute(
//                 builder: (context) => AddPatientScreen(
//                 ),
//               ),
//             );
//                           }
//
//                         },
//                         child: Padding(
//                           padding: EdgeInsets.only(left: 5),
//                           child: ListTile(
//                             leading: Icon(
//                               menu_entries[index].menuIcon,
//                               color: Colors.blue,
//                             ),
//                             title: Text(
//                               menu_entries[index].name,
//                               style: TextStyle(
//                                 color: Colors.black,
//                                 fontWeight: FontWeight.normal,
//                                 fontSize: 12.sp,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                     separatorBuilder: (context, index) {
//                       return Divider();
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),*/
//         body: Center(child: _children[_currentIndex]),
//         bottomNavigationBar: Stack(
//           alignment: Alignment.center,
//           clipBehavior: Clip.none,
//           children: [
//             BottomNavigationBar(
//               type: BottomNavigationBarType.fixed,
//               backgroundColor: Colors.white,
//               elevation: 15,
//               currentIndex: _currentIndex,
//               selectedItemColor: Colors.blue,
//               onTap: onTabTapped,
//               items: _bottombar,
//             ),
//             Positioned(
//               bottom: 35.sp,
//               child: GestureDetector(
//                 onTap: _showBottomSheet,
//                 child: Container(
//                   width: 40.sp,
//                   height: 40.sp,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: Colors.blue,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         blurRadius: 10,
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.keyboard_arrow_down_rounded,
//                     color: Colors.white,
//                     size: 35.sp,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   final List<DrawerMenuEntry> menu_entries = [
//     DrawerMenuEntry('Add Patient', Icons.person_add, AddPatientScreen()),
//     DrawerMenuEntry('Create & link ABHA', Icons.add_link_rounded,AbhaScreen()),
//     DrawerMenuEntry('Reports', Icons.bar_chart, AbhaScreen()),
//     //DrawerMenuEntry('My Attendance', Icons.calendar_today_outlined, AbhaScreen()),
//     DrawerMenuEntry('My Profile', Icons.person, AbhaScreen()),
//     DrawerMenuEntry('Pathologist', Icons.person_add, PathologistHomeScreen()),
//     // DrawerMenuEntry('Settings', Icons.settings, AbhaScreen()),
//     // DrawerMenuEntry('Supply Management', Icons.store_rounded, AbhaScreen()),
//     DrawerMenuEntry('Contact Helpdesk', Icons.contact_phone_rounded, AbhaScreen()),
//     DrawerMenuEntry('About', Icons.info, AbhaScreen()),
//     DrawerMenuEntry('Logout', Icons.logout, AbhaScreen()),
//
//   ];
//
//   void onBottomTabTapped(BuildContext context,  int index) {
//
//     if (index==0) {
//       Navigator.of(context).push(MaterialPageRoute(
//           builder: (context) => AddPatientScreen()));
//     }
//
//     else if (index==2) {
//       Navigator.of(context).push(MaterialPageRoute(
//           builder: (context) => DailyReportsScreen()));
//     }
//     else if (index==6) {
//       Navigator.of(context).push(MaterialPageRoute(
//           builder: (context) => AboutUsScreen()));
//     }
//     else  if (index==5) {
//       Navigator.of(context).push(MaterialPageRoute(
//           builder: (context) => FaqScreen()));
//     }
//     else  if (index==4) {
//       Navigator.of(context).push(MaterialPageRoute(
//           builder: (context) => PathologistHomeScreen()));
//     }
//     else if (index==7) {
//       logoutApp();
//     }
//     else {
//       Navigator.pop(context);
//     }
//
//   }
//
//
//
//   Future<bool> _willPopCallback() async {
//     return await showDialog(context: context, builder: (_) => AlertDialog(
//       title: Text('Do you want to exit this application?',
//         style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),),
//       //content: Text('We hate to see you leave...'),
//       actions: <Widget>[
//         ElevatedButton(
//           onPressed: () {
//             print("you choose no");
//             Navigator.of(context).pop(false);
//           },
//           child: Text('No',
//             style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),),
//
//         ),
//         ElevatedButton(
//           onPressed: () {
//             SystemChannels.platform.invokeMethod('SystemNavigator.pop');
//             //SystemChannels.platform.invokeMethod('SystemNavigator.pop');
//           },
//           child: Text('Yes',
//             style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),),
//         ),
//       ],
//     ),);
//   }
//
//   void logoutApp(){
//     showDialog(
//         context: context, builder: (context) => AlertDialog(
//       title: Text('Do you want to logout?',
//         style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),),
//       //content: Text('We hate to see you leave...'),
//       actions: <Widget>[
//         ElevatedButton(
//           onPressed: () {
//             print("you choose no");
//             Navigator.of(context).pop(false);
//           },
//           child: Text('No',
//             style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             final box = GetStorage();
//             box.erase();
//             Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
//                 LoginScreen()), (Route<dynamic> route) => false);
//           },
//           child: Text('Yes',
//             style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),),
//         ),
//       ],
//     ));}
//
//
// }
//
//
//
// class DrawerMenuEntry {
//   final String name;
//   final IconData menuIcon;
//   final Widget widget;
//   DrawerMenuEntry(this.name, this.menuIcon, this.widget);
// }
//
