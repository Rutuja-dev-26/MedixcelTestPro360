import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_list_table.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/review_screen.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/sample_accession_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../controller/lab_technitian_controller.dart';
import '../../model/labTechnician/available_samples.dart';
import '../notification/notification_screen.dart';
//import 'package:medixcel_test_pro360/screen/LabTechnician/review_screen.dart';

class SampleAccessionListScreen extends StatefulWidget {
  final String title;
  final bool flag;

  SampleAccessionListScreen({required this.title, required this.flag});

  @override
  _SampleAccessionListScreenState createState() =>
      _SampleAccessionListScreenState();
}

class _SampleAccessionListScreenState extends State<SampleAccessionListScreen> {
  List<DataAvailableSamples> entries = [
    /* TestList('A23451','John Smith', 'Blood', 'assets/images/icons_drop_blood.svg', 'Sample Accession', 1, 2.0),
    TestList('A23452', 'John Smith','Urine', 'assets/images/icons_measuring_cup.svg', 'Sample Accession', 2, 3.0),
    TestList('A23453','John Smith', 'HCV', 'assets/images/icons_drop_blood.svg', 'Level-1 Review', 3, 4.0),
    TestList('A23454', 'John Smith','FTS', 'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 4, 4.5),
    TestList('A23455','John Smith', 'WBC Count', 'assets/images/icons_drop_blood.svg', 'Sample Accession', 5, 5.0),
    TestList('A23456', 'John Smith','Hemoglobin', 'assets/images/icons_measuring_cup.svg', 'Sample Accession', 6, 1.0),
    TestList('A23457','John Smith', 'Malaria', 'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 7, 2.0),
    TestList('A23458','John Smith', 'ESR', 'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 8, 1.0),
    TestList('A23459','John Smith', 'ESR', 'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 9, 2.0),
*/
  ];
  int totalSampleRecordCount = 0;
  String imageSetSampleType(sampleData) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sampleData == 'Whole Blood' || sampleData == 'Blood') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sampleData == 'Urine' || sampleData == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sampleData == 'serum' || sampleData == 'Serum') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }

  // final List<String> collectionType = ["Today's test list", "Yesterday's test list"];
  final List<String> collectionType = [
    'Yesterday\'s test list',
    'Today\'s test list',
    'Tomorrow\'s test list',
  ];
  var showDataFlag = false;
  bool nextArrowFlag = true, backArrowFlag = true;
  DateTime fromDate = DateTime.now();
  String selectedDateText = '';
  AvailableSamples? _availableSamples;
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);

  @override
  void initState() {
    selectedDateText =
        DateFormat('MMM d, yyyy').format(fromDate); // Format date
    _fetchLabTechnicianDetails();
  }
  bool _isLoading = false;
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchLabTechnicianDetails();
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
      _fetchLabTechnicianDetails();
      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: Size(375, 812), minTextAdapt: true, splitScreenMode: true);

    // Method to filter entries based on the status
    /* List<TestList> filterEntries(String status) {
      return entries.where((entry) => entry.status == status).toList();
    }*/

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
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
                      Icons.menu,
                      color: Colors.red,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Test Sample List',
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
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: 20.h), // Spacing
                  // Scrollable Text Value with Navigation Icons
                  ValueListenableBuilder<int>(
                    valueListenable: currentIndex,
                    builder: (context, index, child) {
                      // Format date

                      return Column(
                        children: [
                          Row(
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
                                      currentIndex.value = collectionType.length -
                                          1; // Go to last item
                                    }

                                    if (currentIndex.value == 1) {
                                      fromDate = DateTime.now();
                                    } else if (currentIndex.value == 2) {
                                      fromDate =
                                          DateTime.now().add(Duration(days: 1));
                                      ;
                                    } else if (currentIndex.value == 0) {
                                      fromDate = DateTime.now()
                                          .subtract(Duration(days: 1));
                                      //currentIndex.value = 1;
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
                                    _fetchLabTechnicianDetails();

                                    setState(() {
                                      backArrowFlag;
                                      nextArrowFlag;
                                      selectedDateText;
                                    });
                                  },
                                ),
                              ),
                              Text(
                                collectionType[index],
                                style:
                                TextStyle(fontSize: 16.sp, color: Colors.black),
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
                                      fromDate =
                                          DateTime.now().add(Duration(days: 1));
                                      ;
                                    } else if (currentIndex.value == 0) {
                                      fromDate = DateTime.now()
                                          .subtract(Duration(days: 1));
                                      // currentIndex.value = 1;
                                    }
                                    // sampleDataFuture = fetchSampleCollectionData();
                                    // _userLogin();
                                    //  fromDate = DateTime.now().subtract(Duration(days: 1));
                                    if (currentIndex.value == 2) {
                                      nextArrowFlag = false;
                                      backArrowFlag = true;
                                    } else {
                                      nextArrowFlag = true;
                                      backArrowFlag = true;
                                    }
                                    selectedDateText =
                                        DateFormat('MMM d, yyyy').format(fromDate);
                                    _fetchLabTechnicianDetails();
                                    setState(() {
                                      nextArrowFlag;
                                      backArrowFlag;
                                      selectedDateText;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () {
                              _selectDate(context);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.calendar_today,
                                    color: Colors.blue, size: 20.sp),
                                SizedBox(width: 5.w),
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
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 20.h),
                  // Header Row
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0.w),
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          //   height: 360.h,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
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
                              child: Table(
                                border: TableBorder(
                                  left: BorderSide(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                  right: BorderSide(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                  top: BorderSide(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                  bottom: BorderSide(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                ),
                                columnWidths: {
                                  0: FixedColumnWidth(80.0.w),
                                  1: FixedColumnWidth(140.0.w),
                                  2: FixedColumnWidth(80.0.w),
                                  3: FixedColumnWidth(60.0.w),
                                },
                                children: [
                                  // Header Row
                                  TableRow(
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius:
                                      BorderRadius.vertical(
                                          top:
                                          Radius.circular(
                                              12)),
                                    ),
                                    children: [
                                      Center(
                                        child: Container(
                                          padding:
                                          EdgeInsets.symmetric(horizontal: 15.w),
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
                                          padding:
                                          EdgeInsets.symmetric(horizontal: 15.w),
                                          height: 60.h,
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Test\nName',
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
                                      /*
                                          Center(
                                            child: Container(
                                              height: 60.h,
                                              alignment: Alignment.center,
                                              child: Text(
                                                'Test Progress',
                                                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                           */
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
                                  ...entries.map<TableRow>((entry) {
                                    return TableRow(
                                        decoration: BoxDecoration(
                                          color: entries
                                              .indexOf(
                                              entry) %
                                              2 ==
                                              0
                                              ? Colors.white
                                              : Colors.blue.shade50,
                                        ),
                                        children: [
                                      Center(
                                        child: Container(
                                          height: 50.h,
                                          alignment: Alignment.center,
                                          child: InkWell(
                                            onTap: (){
                                              openSampleList(context,entry);
                                            },
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  entry?.sPatientName??
                                                      'N/A',
                                                  style: TextStyle(
                                                      color:
                                                      Colors.black,
                                                      fontSize: 10.sp),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                Text('(${entry?.sPatientNo})'
                                                    /*record.sPatientNo */??
                                                    'N/A',
                                                  style: TextStyle(
                                                      color:
                                                      Colors.black,
                                                      fontSize: 8.sp),
                                                  textAlign:
                                                  TextAlign.center,
                                                )
                                              ],),
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Container(
                                          height: 50.h,
                                          alignment: Alignment.center,
                                          child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 15.w),
                                              child: Text(entry.sTestName ?? '',
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: 10.sp),
                                                  textAlign: TextAlign.center)),
                                        ),
                                      ),
                                      Center(
                                        child: Container(
                                          height: 50.h,
                                          alignment: Alignment.center,
                                          child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 15.w),
                                              child: SvgPicture.asset(
                                                  imageSetSampleType(
                                                      entry.sSampleLabel),
                                                  width: 20.w,
                                                  height: 20.h)),
                                        ),
                                      ),
                                      Center(
                                        child: Container(
                                          height: 50.h,
                                          alignment: Alignment.center,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 15.w),
                                            child: IconButton(
                                              icon: Icon(Icons.play_circle,
                                                  size: 20.sp, color: Colors.blue),
                                              onPressed: () {
                                                openSampleList(context,entry);

                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ]);
                                  }).toList()
                                ],
                              ),
                            ),
                          ), /*ValueListenableBuilder<List<TestList>>(
                           // valueListenable: ValueNotifier<List<TestList>>(filterEntries(widget.title)),
                            builder: (context, ent, child) {

                            },
                          )*/
                        ),
                        if(entries.length==0)
                          Align(alignment: Alignment.center,
                              child: Padding(padding: EdgeInsets.only(top: 200),
                                  child: Text('No data available.'))),
                      ],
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

  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
  }

  Future<Response?>? _fetchLabTechnicianDetails() async {
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';

    // Check for internet connectivity
    if (await Utils.isConnected()) {
      LabTechnicianHomeController _controller = LabTechnicianHomeController();
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');

      try {
        var jsonData = {
          'fromdate': formattedFromDate,
          'todate': formattedFromDate,
        };
        print('Request Data: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
        print('Token: $token');

        var response = await _controller.getAvailableSamples(jsonData, token);

        if (response != null && response.statusCode == 200) {
          print('Response Status Code: ${response.statusCode}');

          // Convert response data to JSON
          AvailableSamples _labTechnicianDetails = AvailableSamples.fromJson(response.data);
          String responseCount = jsonEncode(_labTechnicianDetails);

          // Data to store in the database
          Map<String, dynamic> data = {
            'user_id': userId,
            'from_date': formattedFromDate,
            'to_date': formattedFromDate,
            'response': responseCount,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };

          // Check if a record already exists for the same user and date range
          bool recordExists = await SampleAccessionListTable.checkExistence(
              "user_id = ? AND from_date = ? AND to_date = ?",
              [data['user_id'], data['from_date'], data['to_date']]
          );

          if (recordExists) {
            // Update existing record to set `isactive` to 0
            Map<String, dynamic> updatedData = {'isactive': '0'};
            await SampleAccessionListTable.update(
                updatedData,
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]
            );
          }

          // Insert or update the record in the local database
          await SampleAccessionListTable.insert(data);

          setState(() {
            entries = _labTechnicianDetails.data ?? [];
          });
        } else {
          // Handle API response errors
          setState(() {});
        }
      } catch (e) {
        // Handle exceptions
        setState(() {});
      }
    } else {
      // Offline mode: fetch data from the local database
      showOfflinePopup(context);
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if data exists in the local database for the specified criteria
      bool recordExists = await SampleAccessionListTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, formattedFromDate, formattedFromDate, '1']
      );

      if (recordExists) {
        // Define WHERE clause and arguments for retrieving the record
        String whereClause = "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [userId, formattedFromDate, formattedFromDate, '1'];

        // Fetch the record from the local database
        Map<String, dynamic>? record = await SampleAccessionListTable.getRecord(whereClause, whereArgs);

        if (record != null) {
          print("Record found in offline mode:");
          record.forEach((key, value) {
            print('$key: $value');
          });

          // Parse the JSON response data
          String jsonString = record['response'];
          var decodedJson = jsonDecode(jsonString);
          // Update UI state with offline data
          setState(() {
            AvailableSamples _availableSamples = AvailableSamples.fromJson(decodedJson);
            entries = _availableSamples.data ?? [];
            showDataFlag = _availableSamples.data != null && _availableSamples.data!.isNotEmpty;
          });
        } else {
          Utils.showToastMessage('No Data Found');
        }
      } else {
        Utils.showToastMessage('No Data Found');
      }
    }
  }

  void openSampleList(BuildContext context,var entry) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (context) => SampleAccessionScreen(
      dataAvailableSamples: entry,
    ),));
    print('MyHomePage sample list: $result');
    if(result==1){
      _fetchLabTechnicianDetails();
    }

  }
}

class TestList {
  final String patientID;
  final String name;
  final String testName;
  final String sampleTypeIcon;
  final String status;
  final int id;
  final double sliderValue;

  TestList(this.patientID, this.name, this.testName, this.sampleTypeIcon,
      this.status, this.id, this.sliderValue);
}
