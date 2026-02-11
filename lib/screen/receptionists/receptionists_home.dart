import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/receptionists/receptionist_profile_screen.dart';
import 'package:medixcel_test_pro360/screen/receptionists/receptionists_test_screen.dart';
import '../../controller/ReceptionlistTestController.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../model/abha/link/abha_profile.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/labTechnician/lab_technitian_class.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/receptionists/receptionist_data_list.dart';
import '../lab_technicians/lab_profile_verification_screen.dart';
import '../lab_technicians/review_screen.dart';
import '../notification/notification_screen.dart';
import '../patient/add_patient_screen.dart';
import '../workorder/work_order_list.dart';
import 'add_workorder.dart';
import 'package:medixcel_test_pro360/model/labTechnician/verification_leveltwo_details.dart' as lab;
import 'package:medixcel_test_pro360/model/receptionists/receptionist_data_list.dart' as rec;

class ReceptionistsScreen extends StatefulWidget {
  final bool isHomeScreen;
  ReceptionistsScreen({required this.isHomeScreen});
  //const ReceptionistsScreen({Key? key}) : super(key: key);

  @override
  _ReceptionistsScreenState createState() => _ReceptionistsScreenState();
}

class _ReceptionistsScreenState extends State<ReceptionistsScreen> {

  // Count variables
  int totalRegister = 0;
  int assignedToCollect =0;
  int sampleCompleted = 0;
  int workorderCreated =0;
  int testInProgress = 0;
  int reportCreated = 0;
  int totalProfileCount = 0;
  DateTime fromDate = DateTime.now();
  bool isLoading = false;
  var showDataFlag = false;
  List<DataVrificationTwo>? dataverificationlist = [];
  Verificationlistresponse? verificationList;

  /* final List<ReceptionistsEntry> entries = [
    ReceptionistsEntry('A23451', 'John Smith', 'assets/images/icons_drop_blood.svg', 'assets/images/note.svg', 'assets/images/icons_circled_play.svg','Assigned to collect', 1, Colors.green,6.0),
    ReceptionistsEntry('A23452', 'Sarah Sam', 'assets/images/icons_measuring_cup.svg', 'assets/images/id.svg', 'assets/images/icons_play.svg','Sample Completed', 2, Colors.blue,1.0),
    ReceptionistsEntry('A23453', 'Seema Gupta', 'assets/images/icons_drop_blood.svg', 'assets/images/testtube.svg', 'assets/images/icons_play.svg','Workorder Created', 3, Colors.red,3.0),
    ReceptionistsEntry('A23454', 'Raj Gupta', 'assets/images/icons_measuring_cup.svg', 'assets/images/testtube.svg', 'assets/images/icons_check.svg','Workorder Created', 4, Colors.yellow,2.5),
    ReceptionistsEntry('A23455', 'Content', 'assets/images/icons_drop_blood.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_check.svg', 'Test in progress', 5, Colors.red,4.0),
    ReceptionistsEntry('A23456', 'Content', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_play.svg', 'assets/images/icons_time_machine.svg','Report Created', 6, Colors.blue,3.0),
    ReceptionistsEntry('A23457', 'Content', 'assets/images/icons_measuring_cup.svg', 'assets/images/cross.svg', 'assets/images/icons_cancel.svg', 'Report Created', 7, Colors.red,1.0),

  ];*/

  /*
  final List<String> collectionType = [
    "Today's Registration Details",
    "Yesterday's Registration Details"
  ];



  final List<DateTime> collectionDates = [
    DateTime.now(), // Today's date
    DateTime.now().subtract(Duration(days: 1)), // Yesterday's date
  ];

   */
  final sampleTypes = [
    {

      'image': 'assets/images/icons_drop_blood.svg',
      'displayName': 'Blood',
      // 'displayName': 'Whole Blood / Blood / RBC',
    },
    {

      'image': 'assets/images/icons_measuring_cup.svg',
      'displayName': 'Urine',
    },
    {

      'image': 'assets/images/icons_blood_type2.svg',
      'displayName': ' All other samples',
    },
  ];

  final LabTechnicianHomeController _controller = LabTechnicianHomeController();
  LabTechnicianDetails? _labTechnicianDetails;
  final ApiService apiService = ApiService();
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];

  bool _isLoading = false;
  String _errorMessage = '';

  //DateTime date = DateTime.now(); // Get the date from the array
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;

  List<DataReceptionist> receptionistData = [];
  /*final List<DateTime> collectionDates = [
    DateTime.now(), // Today's date
    DateTime.now().subtract(Duration(days: 1)), // Yesterday's date
  ];

   */

  void showSamplePopup() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Legend Codes',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
          ),
          content: SizedBox(
            width: 300, // Set width if necessary
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: sampleTypes.map((sample) {
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          sample['image'] ?? '',
                          height: 20.h,
                          width: 20.w,
                        ), // Adjust height as needed
                        SizedBox(width: 10.w), // Space between image and text
                        Expanded(
                          child: Text(
                            sample['displayName'] ?? '',
                            textAlign: TextAlign.left,
                            style: TextStyle(fontSize: 11.sp), // Set font size to 11 sp
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10), // Space between rows
                  ],
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  int selectedTab = 0;

  final ValueNotifier<List<DateTime>> collectionDates =
  ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);




  @override
  void initState() {
    super.initState();
    selectedDateText = DateFormat('MMM d, yyyy').format(DateTime.now()); // Format date
    _countDetails();
    // _fetchSearchProfileData(104);
    //_fetchReceptionistData(101);
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _countDetails();
  }

  Future<Response?>? _fetchSearchProfileData(var iStatus) async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    final jsonData = {
      "dFromDate": formattedFromDate,
      "dToDate": formattedFromDate,
      "iStatus": iStatus
    };
    print("request _fetchReceptionistData $jsonData");
    setState(() {
      isLoading = true; // Start loading
    });

    try {
      final Response? response =
      await ReceptionlistTestController().searchProfile(jsonData, token);

      if (response != null && response.statusCode == 200) {
        Verificationlistresponse verificationLeveltwoDetails =
        Verificationlistresponse.fromJson(response.data!);
        if (iStatus == 104) {
          setState(() {
            verificationList = verificationLeveltwoDetails;
            // _TotalProfileCount = dataverificationlist?.length?.toInt() ?? 0;
          });
        }

        if (verificationLeveltwoDetails?.data != null &&
            (verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
          setState(() {
            showDataFlag = true;
          });
        } else {
          setState(() {
            showDataFlag = false;
          });
        }

        return response;
      } else {
        print("Failed to fetch data: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Exception occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _countDetails() async {
    setState(() {
      _isLoading = true;
    });

    final box = GetStorage();
    String token = (box.read('token') ?? '');

    try {
      String currentDate = selectedDateText;

      DateTime parsedDate = DateFormat('MMM dd, yyyy').parse(currentDate);
      String formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);

      var jsonData = {
        'fromdate': formattedDate,
        'todate': formattedDate,
      };

      print('Request Datar: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
      print('Token: $token');

      Response? response = await _controller.getlabTechnicianDetails(jsonData, token);

      if (response != null) {
        print('Response Status Code: ${response.statusCode}');
        print('Response Data: ${response.data}');

        if (response.statusCode == 200) {
          setState(() {
            _labTechnicianDetails = LabTechnicianDetails.fromJson(response.data);
            totalRegister = _labTechnicianDetails?.patients?.newp?.toInt() ?? 0;
            assignedToCollect = _labTechnicianDetails?.samples?.iSamplesAssingedToCollect?.toInt() ?? 0;
            sampleCompleted = _labTechnicianDetails?.samples?.collected?.toInt() ?? 0;
            workorderCreated = _labTechnicianDetails?.workorder?.neww?.toInt() ?? 0;
            testInProgress = _labTechnicianDetails?.tests?.iTestInProgess?.toInt() ?? 0;
            reportCreated = _labTechnicianDetails?.tests?.iTestReportsCreated?.toInt() ?? 0;
            totalProfileCount = int.tryParse(_labTechnicianDetails?.profiles?.newpr ?? '0') ?? 0;
            _errorMessage = '';
          });
        } else {
          setState(() {
            _errorMessage = 'Failed to fetch data';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Response is null';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 1)),
    );

    if (pickedDate != null) {
      fromDate = pickedDate;
      sampleDataFuture = null;
      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
        _countDetails();


      });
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

  Future<void> _fetchReceptionistData(var iStatus) async {
    _onLoading();
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    final jsonData = {
      "iSampleNo": "",
      "iPatientID": "",
      "iServiceID": "",
      "iReferralID": "",
      "dFromDate": formattedFromDate,
      "dToDate": formattedFromDate,
      "iStatus": iStatus
    };
    print("request _fetchReceptionistData $jsonData");
    setState(() {
      _isLoading = true; // Start loading
    });

    try {

      final Response? response =
      iStatus==101?await ReceptionlistTestController().getTodaysRegistredPatientsTestsList(jsonData, token)
          :await ReceptionlistTestController().getReceptionlist(jsonData, token);
      receptionistData=[];
      if (response != null && response.statusCode == 200) {
        ReceptionistDataList receptionistDataList = ReceptionistDataList.fromJson(response.data);
        if(receptionistDataList.recordsTotal!>0){

          if(iStatus==104){
            if(receptionistDataList.data!=null){
              var seen = Set<String>();
              receptionistData = receptionistDataList.data!.where((element) => seen.add(element.scheduleId!)).toList();
              print(receptionistData);
            }
          }
          else if (iStatus==101){
            if(receptionistDataList.data!=null){
              var seen = Set<String>();
              receptionistData = receptionistDataList.data!.where((element) => seen.add(element.sPatientNo!)).toList();
              print(receptionistData);
            }
          }
          else {
            receptionistData = receptionistDataList.data!;
          }


        }

        setState(() {
          receptionistDataList;
          receptionistData;
        });
        //print("Data fetched successfully: ${receptionistDataList} records");
      } else {
        print("Failed to fetch data: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Exception occurred: $e");
    } finally {
      Navigator.pop(context);
      setState(() {
        _isLoading = false; // End loading
      });
    }
  }

  void _showFilterMenu(BuildContext context) {
    showMenu(
      color: Colors.white,
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 0, 0),
      items: [
        PopupMenuItem<String>(
          value: 'Search Test',
          child: Text('Search Test', style: TextStyle(fontSize: 12.sp)),
          onTap: () async {
            final result = await Navigator.of(context).push<int>(MaterialPageRoute(
                builder: (context) => ReceptionistsTestsScreen()));
            if (result == 1) {
              _countDetails();
            }
            //Navigator.of(context).push(MaterialPageRoute(builder: (context) => ReceptionistsTestsScreen()));
          },
        ),
        PopupMenuItem<String>(
          value: '+ Add Workorder',
          child: Text('+ Add Workorder', style: TextStyle(fontSize: 12.sp)),
          onTap: () async {
            final result = await Navigator.of(context).push<int>(MaterialPageRoute(
                builder: (context) => AddWorkorderScreen(
                  sHealthID: '',
                  accessToken: '',
                )));
            if (result == 1) {
              _countDetails();
            }
           // Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddWorkorderScreen()));
          },
        ),
        PopupMenuItem<String>(
          value: '+ Add Patient',
          child: Text('+ Add Patient', style: TextStyle(fontSize: 12.sp)),
          onTap: () async {
            AbhaProfile abhaProfile = new AbhaProfile();
            final result = await Navigator.of(context).push<int>(MaterialPageRoute(
                builder: (context) => AddPatientScreen(abhaflag: false, abhaProfile: abhaProfile, accessToken: '',emailId: '')));
            if (result == 1) {
              _countDetails();
            }
            //Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: false, abhaProfile: abhaProfile, accessToken: '',emailId: '')));
          },
        ),

        PopupMenuItem<String>(
          value: 'Workorder History',
          child: Text('Workorder History', style: TextStyle(fontSize: 12.sp)),
          onTap: () async {
            final result = await Navigator.of(context).push<int>(MaterialPageRoute(
                builder: (context) => WorkOrderListScreen()));
            if (result == 1) {
              _countDetails();
            }
            //Navigator.of(context).push(MaterialPageRoute(builder: (context) => WorkOrderListScreen()));
          },
        ),


      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: widget.isHomeScreen ?AppBar(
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
                    Icons.blind,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Dashboard',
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
      ):null,
      body: SafeArea(
          child: Stack(children: [
            RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(0),
                  child: Column(
                    children: [
                      ValueListenableBuilder<int>(
                        valueListenable: currentIndex,
                        builder: (context, index, child) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Visibility(
                                visible: backArrowFlag,
                                child: IconButton(
                                  icon: Icon(Icons.arrow_back_ios,
                                      color: Colors.blue, size: 17.sp),
                                  onPressed: () {
                                    if (index > 0) {
                                      currentIndex.value--;
                                    } else {
                                      currentIndex.value = collectionType.length - 1;
                                    }

                                    if (currentIndex.value == 1) {
                                      fromDate = DateTime.now();
                                    } else if (currentIndex.value == 2) {
                                      fromDate = DateTime.now().add(Duration(days: 1));
                                      ;
                                    } else if (currentIndex.value == 0) {
                                      fromDate =
                                          DateTime.now().subtract(Duration(days: 1));
                                    }
                                    selectedDateText =
                                        DateFormat('MMM d, yyyy').format(fromDate);

                                    if (currentIndex.value == 0) {
                                      backArrowFlag = false;
                                      nextArrowFlag = true;
                                    } else {
                                      backArrowFlag = true;
                                      nextArrowFlag = true;
                                    }

                                    setState(() {
                                      backArrowFlag;
                                      nextArrowFlag;
                                      selectedDateText;
                                    });
                                    sampleDataFuture = null;
                                    _countDetails();
                                    var a = '';
                                  },
                                ),
                              ),
                              Text(
                                collectionType[index],
                                style: TextStyle(fontSize: 16.sp, color: Colors.black),
                              ),
                              Visibility(
                                visible: nextArrowFlag,
                                child: IconButton(
                                  icon: Icon(Icons.arrow_forward_ios,
                                      color: Colors.blue, size: 17.sp),
                                  onPressed: () {
                                    if (index < collectionType.length - 1) {
                                      currentIndex.value++;
                                    } else {
                                      currentIndex.value = 0; // Go to first item
                                    }

                                    if (currentIndex.value == 1) {
                                      fromDate = DateTime.now();
                                    } else if (currentIndex.value == 2) {
                                      fromDate = DateTime.now().add(Duration(days: 1));
                                      ;
                                    } else if (currentIndex.value == 0) {
                                      fromDate =
                                          DateTime.now().subtract(Duration(days: 1));
                                      // currentIndex.value = 1;
                                    }
                                    if (currentIndex.value == 2) {
                                      nextArrowFlag = false;
                                      backArrowFlag = true;
                                    } else {
                                      nextArrowFlag = true;
                                      backArrowFlag = true;
                                    }
                                    selectedDateText =
                                        DateFormat('MMM d, yyyy').format(fromDate);
                                    setState(() {
                                      nextArrowFlag;
                                      backArrowFlag;
                                      selectedDateText;
                                    });
                                    sampleDataFuture = null;
                                    _countDetails();
                                    var a = '';
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      Stack(children: [
                        GestureDetector(
                          onTap: () {
                            _selectDate(context);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today, color: Colors.blue, size: 20.sp),
                              // Calendar icon
                              SizedBox(width: 5.w),
                              // Space between icon and date text
                              Text(
                                selectedDateText,
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            icon: Icon(Icons.more_vert, size: 20.sp),
                            onPressed: () {
                              _showFilterMenu(context);
                            },
                          ),
                        ),
                      ],),

                      SizedBox(height: 10.h), // Spacing

                      // New Row with Count Containers
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildCountContainer(
                            title: 'Total Register',
                            count: totalRegister,
                            icon: 'assets/images/ShareScreen.svg',
                            iconColor: Colors.blue,
                            countColor: Colors.red[900]!,
                            selected: selectedTab==1?true:false,// Background color
                            onTap: () {
                              setState(() {
                                selectedTab = 1;
                              });
                              _fetchReceptionistData(101);// Show all entries
                            },
                          ),
                          _buildCountContainer(
                            title: 'Assigned to collect',
                            count: assignedToCollect,
                            icon: 'assets/images/id.svg',
                            iconColor: Colors.blue,
                            countColor: Colors.red, // Background color
                            selected: selectedTab==2?true:false,// Background color
                            onTap: () {
                              setState(() {
                                selectedTab = 2;
                              });
                              _fetchReceptionistData(102);// Show all entries
                              //filteredEntries.value = entries.where((entry) => entry.status == 'Assigned to collect').toList(); // Filter for Under Review
                            },
                          ),
                          _buildCountContainer(
                            title: 'Sample Completed',
                            count: sampleCompleted,
                            icon: 'assets/images/check.svg',
                            iconColor: Colors.green,
                            countColor: Colors.green, // Background color
                            selected: selectedTab==3?true:false,// Background color
                            onTap: () {
                              setState(() {
                                selectedTab = 3;
                              });
                              _fetchReceptionistData(103);// Show all entries
                              // filteredEntries.value = entries.where((entry) => entry.status == 'Sample Completed').toList(); // Filter for Test Completed
                            },
                          ),

                        ],
                      ),

                      SizedBox(height: 3.h), // Spacing

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildCountContainer(
                            title: 'Workorder Created',
                            count: workorderCreated,
                            icon: 'assets/images/icons_play.svg',
                            iconColor: Colors.blue,
                            countColor: Colors.blue, // Background color
                            selected: selectedTab==4?true:false,// Background color
                            onTap: () {
                              setState(() {
                                selectedTab = 4;
                              });
                              _fetchReceptionistData(104);
                            },
                          ),
                          _buildTestProfileCountContainer(
                            title: 'Test / Profile',
                            count: testInProgress,
                            profileCount: totalProfileCount,
                            icon: 'assets/images/icons_microscope.svg',
                            iconColor: Colors.red,
                            countColor: Colors.red,
                            isTestSelected: selectedTab == 5,
                            isProfileSelected: selectedTab == 7,
                            showIcon: false,
                            onTestTap: () {
                              setState(() {
                                selectedTab = 5;
                              });
                              _fetchReceptionistData(105);
                            },
                            onProfileTap: () {
                              setState(() {
                                selectedTab = 7;
                              });
                              _fetchSearchProfileData(104);
                              },
                          ),
                          _buildCountContainer(
                            title: 'Report Created',
                            count: reportCreated,
                            icon: 'assets/images/note.svg',
                            iconColor: Colors.green,
                            countColor: Colors.green, // Background color
                            selected: selectedTab==6?true:false,// Background color
                            onTap: () {
                              setState(() {
                                selectedTab = 6;
                              });
                              _fetchReceptionistData(106);// Show all entries
                              // filteredEntries.value = entries.where((entry) => entry.status == 'Report Created').toList(); // Filter for Test Completed
                            },
                          ),

                        ],
                      ),

                      SizedBox(height: 5.h), // Spacing

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.w),
                        child: selectedTab == 7
                            ? (verificationList != null &&
                            verificationList!.data != null &&
                            verificationList!.data!.isNotEmpty)
                            ? Card(
                          elevation: 2,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          shadowColor: Color(0xFFD3D3D3),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Table(
                            border: TableBorder(
                              left: BorderSide(color: Colors.grey.shade200, width: 1),
                              right: BorderSide(color: Colors.grey.shade200, width: 1),
                              top: BorderSide(color: Colors.grey.shade200, width: 1),
                              bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                            ),
                            columnWidths: {
                              0: FixedColumnWidth(90.0.w),
                              1: FixedColumnWidth(110.0.w),
                              2: FixedColumnWidth(75.0.w),
                              3: FixedColumnWidth(75.0.w),
                            },
                            children: [
                              // Header Row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                ),
                                children: [
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                                      height: 60.h,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Patient',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                                      height: 60.h,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Profile Name',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Total Tests',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Action',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Data Rows
                              ...verificationList!.data!.map<TableRow>((record) {
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: verificationList!.data!.indexOf(record) % 2 == 0
                                        ? Colors.white
                                        : Colors.blue.shade50,
                                  ),
                                  children: [
                                    Center(
                                      child: GestureDetector(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                record.sPatientName ?? 'N/A',
                                                style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                              Text(
                                                '(${record.sPatientNo})' ?? 'N/A',
                                                style: TextStyle(color: Colors.black, fontSize: 8.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: GestureDetector(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                          child: Text(
                                            record.sProfileName ?? 'N/A',
                                            style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                                        child: Text(
                                          record.aTestDetais?.length.toString() ?? 'N/A',
                                          style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.play_circle,
                                            size: 20.sp,
                                            color: record.iStatusID == '10' ? Colors.green : Colors.blue,
                                          ),
                                          onPressed: () {
                                            var a = record.aResultApprovalActionHistory ?? [];
                                            if (record.iTestID != "0") {
                                              openDashboard(context, record);
                                            } else {
                                              openProfileDashboard(context, record);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        )
                            : Center(child: Text('No record found'))
                            : (receptionistData.isNotEmpty)
                            ? Card(
                          elevation: 2,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          shadowColor: Color(0xFFD3D3D3),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Table(
                            border: TableBorder(
                              left: BorderSide(color: Colors.grey.shade200, width: 1),
                              right: BorderSide(color: Colors.grey.shade200, width: 1),
                              top: BorderSide(color: Colors.grey.shade200, width: 1),
                              bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                            ),
                            columnWidths: {
                              0: FixedColumnWidth(90.0.w),
                              1: FixedColumnWidth(140.0.w),
                              2: FixedColumnWidth(120.0.w),
                            },
                            children: [
                              TableRow(
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                ),
                                children: [
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                                      height: 60.h,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Patient',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Sample\nType',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Status',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              ...receptionistData.map<TableRow>((entry) {
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: receptionistData.indexOf(entry) % 2 == 0
                                        ? Colors.white
                                        : Colors.blue.shade50,
                                  ),
                                  children: [
                                    Center(
                                      child: GestureDetector(
                                        onTap: () {
                                          // Add navigation logic if needed
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 7),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  entry.sPatientName ?? 'N/A',
                                                  style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                                  textAlign: TextAlign.center,
                                                ),
                                                Text(
                                                  '(${entry.sPatientNo})' ?? 'N/A',
                                                  style: TextStyle(color: Colors.black, fontSize: 8.sp),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    (entry.oSampleData != null && entry.oSampleData!.isNotEmpty)
                                        ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 0.0, bottom: 0.0),
                                        child: Container(
                                          height: 50.h,
                                          alignment: Alignment.center,
                                          child: Wrap(
                                            spacing: 8.0,
                                            runSpacing: 8.0,
                                            alignment: WrapAlignment.center,
                                            children: [
                                              for (var data in entry.oSampleData!)
                                                SvgPicture.asset(
                                                  imageSetSampleType(data),
                                                  height: 21,
                                                  width: 21,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                        : Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                                          child: Text('N/A',
                                              style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                              textAlign: TextAlign.center),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                                          child: Text(
                                            (entry.sStatus != null && entry.sStatus!.isNotEmpty)
                                                ? entry.sStatus!
                                                : 'N/A',
                                            style: TextStyle(color: Colors.black, fontSize: 10.sp),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        )
                            : Center(child: Padding(
                          padding: EdgeInsets.only(top: 100),
                          child: Text(selectedTab == 0 ? '' : 'No record found'),
                        )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: FloatingActionButton.small(
                backgroundColor: Colors.white,
                onPressed: showSamplePopup,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0.0, right: 0.0),
                  child: Icon(
                    Icons.info_outlined,
                    color: Colors.blue,
                    size: 25.sp,
                  ),
                ),
              ),
            ),
          ],
          ),
      ),
      );

  }
  void openDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ReviewScreen(
        dataVrificationTwo: record,
        lstDataVrificationTwo: dataverificationlist ?? [],
      ),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      sampleDataFuture = null;
      sampleDataFuture = _fetchSearchProfileData(104);
    }
  }

  void openProfileDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ReceptionistProfileScreen(
          dataVrificationTwo: record!,
          lstDataVrificationTwo: [],
          bypass_verification: "0",
          no_of_levels: "2"),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      sampleDataFuture = null;
      sampleDataFuture = _fetchSearchProfileData(104);
    }
  }

  Widget _buildTestProfileCountContainer({
    required String title,
    required int count,
    required int profileCount,
    required String icon,
    required Color iconColor,
    required Color countColor,
    required bool isTestSelected,
    required bool isProfileSelected,
    required VoidCallback onTestTap,
    required VoidCallback onProfileTap,
    bool showIcon = true,
  }) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: Color(0xFFD3D3D3),
      color : Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        width: 113.w,
        height: 70.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 10.w), // Fixed space on the left
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: onTestTap,
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: isTestSelected ? Colors.green : countColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w), // Space around separator
                      Text(
                        ' / ',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: countColor,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      GestureDetector(
                        onTap: onProfileTap,
                        child: Text(
                          '$profileCount',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: isProfileSelected ? Colors.green : countColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w), // Space for icon or empty
                if (showIcon)
                  Container(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      icon,
                      width: 20.w,
                      height: 20.h,
                      color: iconColor,
                    ),
                  ),
                SizedBox(width: 10.w), // Fixed space on the right
              ],
            ),
          ],
        ),
      ),
    );
  }
  // Method to build individual count containers
  Widget _buildCountContainer({
    required String title,
    required int count,
    required String icon,
    required Color iconColor,
    required Color countColor,
    required bool selected,// Parameter for count color
    required VoidCallback onTap, // Added onTap callback
  }) {

    return GestureDetector(
      onTap: onTap, // Trigger the onTap callback
      child:  Card(
        elevation: 2,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shadowColor: Color(0xFFD3D3D3),
        color: selected?Colors.blue.shade50:Colors.white,
        shape: RoundedRectangleBorder(
          side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
          width: 113.w,
          height: 70.h,
          /*decoration: BoxDecoration(
            color: selected?Colors.lightBlue[200]:Colors.lightBlue[50],
            borderRadius: BorderRadius.circular(5.0),
            border: Border.all(color: Colors.blue, width: 1.5.w),
          ),*/
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center, // Center the row
                children: [
                  SizedBox(width: 10.w), // Fixed space on the left
                  Expanded(
                    child: Center(
                      child: Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: countColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w), // Space between count and icon
                  /*Icon(
                    icon,
                    color: iconColor,
                    size: 20.sp,
                  ),*/
                  Container(
                    //height: 50.h,
                    alignment: Alignment.center,
                    child: SvgPicture.asset(icon,
                      width: 20.w,
                      height: 20.h,
                      color: iconColor,
                    ),
                  ),
                  SizedBox(width: 10.w), // Fixed space on the right
                ],
              ),
            ],
          ),
        ),
      ),
    );

  }


  String imageSet(var otTestValue){
    String imageName = 'assets/images/icons_check.svg';
    /*for (var value in otTestValue) {

    }*/
    if(otTestValue=='1'){
      imageName = 'assets/images/icons_play.svg';
    }
    return imageName;
  }

  String imageSetSampleType(rec.OSampleData sampleData){
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sampleData.sSampleType == 'Whole Blood' || sampleData.sSampleType == 'Blood'){
      imageName = 'assets/images/icons_drop_blood.svg';
    }
    else if(sampleData.sSampleType == 'Urine'||sampleData.sSampleType == 'urine'){
      imageName = 'assets/images/icons_measuring_cup.svg';
    }
    else if(sampleData.sSampleType == 'serum'||sampleData.sSampleType == 'Serum'){
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }
}




class ReceptionistsEntry {
  final String patientID;
  final String name;
  final String sampleTypeIcon;
  final String sampleCollectedIcon;
  final String statusIcon;
  final String status;
  final int id;
  final Color colors;
  final double sliderValue;

  ReceptionistsEntry(this.patientID, this.name, this.sampleTypeIcon, this.sampleCollectedIcon, this.statusIcon, this.status, this.id, this.colors,this.sliderValue);
}
