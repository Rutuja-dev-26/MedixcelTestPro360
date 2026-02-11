import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_list_table.dart';
import 'package:medixcel_test_pro360/common/utils.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/sample_accession_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';
import '../../Database/LabTechnician/sample_accession_viewdetails_table.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../model/labTechnician/assigned_sample_response.dart';
import '../../model/labTechnician/available_samples.dart';
import '../notification/notification_screen.dart';

class AccessionListScreen extends StatefulWidget {

  @override
  _AccessionListScreenState createState() =>
      _AccessionListScreenState();
}

class _AccessionListScreenState extends State<AccessionListScreen> {

  AssignedsampleResponse? _assignedsampleResponse;

  List<DataAvailableSamples> entries = [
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

    return  WillPopScope(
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
                      Icons.menu,
                      color: Colors.red,
                      size: 22.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Accession',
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
                          Navigator.of(context).pop(1);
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
                          if(entries.length!=0)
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
                                      0: FixedColumnWidth(100.0.w),
                                      1: FixedColumnWidth(100.0.w),
                                      2: FixedColumnWidth(80.0.w),
                                      3: FixedColumnWidth(80.0.w),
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
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 10.0,bottom: 10.0),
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
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 10.0,bottom: 10.0),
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
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 10.0,bottom: 10.0),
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
                                            child: Padding(
                                              padding: const EdgeInsets.only(top: 10.0,bottom: 10.0),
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
                                                child: InkWell(
                                                  onTap: (){
                                                    //openSampleList(context,entry);
                                                  },
                                                  child: Container(
                                                      padding: EdgeInsets.symmetric(
                                                          horizontal: 15.w,vertical: 10.h),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Text(
                                                            entry.sPatientName??
                                                                'N/A',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.black,
                                                                fontSize: 10.sp),
                                                            textAlign:
                                                            TextAlign.center,
                                                          ),
                                                          Text('(${entry.sPatientNo})'
                                                              /*record.sPatientNo */??
                                                              'N/A',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.black,
                                                                fontSize: 8.sp),
                                                            textAlign:
                                                            TextAlign.center,
                                                          )
                                                        ],)),
                                                ),
                                              ),
                                              Center(
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 15.w,vertical: 10.h),
                                                    child: Text(entry.sTestName ?? '',
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontSize: 10.sp),
                                                        textAlign: TextAlign.center)),
                                              ),
                                              Center(
                                                child: Container(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 15.w,vertical: 10.h),
                                                    child: SvgPicture.asset(
                                                        imageSetSampleType(
                                                            entry.sSampleLabel),
                                                        width: 20.w,
                                                        height: 20.h)),
                                              ),
                                              Center(
                                                child: Container(
          /*
                                                height: 50.h,
          */
                                                  alignment: Alignment.center,
                                                  child: Container(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 15.w),
                                                    child: IconButton(
                                                      icon: Icon(Icons.play_circle,
                                                          size: 20.sp, color: Colors.blue),
                                                      onPressed: () {
                                                        // openSampleList(context,entry);
                                                        //_saveSample(entry);
                                                        _showDialog(context,entry);
          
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
                            Center(
                                child: Padding(padding: EdgeInsets.only(top: 250),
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
      _onLoading();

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
      finally{
        setState(() {
          Navigator.of(context).pop();

        });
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
/*
  void openSampleList(BuildContext context,var entry) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (context) => SampleAccessionScreen(
      dataAvailableSamples: entry,
    ),));
    print('MyHomePage sample list: $result');
    if(result==1){
      _fetchLabTechnicianDetails();
    }

  }

 */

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



  void _showDialog(BuildContext context,DataAvailableSamples entry) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              "Do you want to accession this sample?",
              style: TextStyle(color: Colors.black, fontSize: 12),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No',
                style: TextStyle(color: Colors.blue, fontSize: 12),
              ),
            ),
            Container(
              height: 40,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {
                  _saveSample(entry);
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Yes',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }



  Future<void> _saveSample(DataAvailableSamples dataAvailableSamples) async {

    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {


      LabTechnicianHomeController _controller = LabTechnicianHomeController();

      try {
        _onLoading();
        //String currentDate = _getCurrentDate();
        var jsonData = {
          "iSampleInstanceID": dataAvailableSamples.iSampleInstanceID
        };

        var response = await _controller.assignSample(jsonData, token);
        if (response != null) {
          print('Response Status Code: ${response.statusCode}');

          if (response.statusCode == 200) {
            AssignedsampleResponse _assignedsampleResponse =
            AssignedsampleResponse.fromJson(response.data);

            if (_assignedsampleResponse.success!) {

              _fetchLabTechnicianDetails();
            }

            Utils.showToastMessage(_assignedsampleResponse.message ?? '');
          } else {
            setState(() {
              //_errorMessage = 'Failed to fetch data';
            });
          }
        } else {
          setState(() {
            //_errorMessage = 'Response is null';
          });
        }
      } catch (e) {
        setState(() {
          //_errorMessage = 'An error occurred: $e';
        });
      } finally {

        Navigator.of(context).pop();

      }
    } else {
      _onLoading();
      try {
        final box = GetStorage();
        Map<String, dynamic> requestBody = {
          "iSampleInstanceID": dataAvailableSamples.iSampleInstanceID
        };
        print('requestBody:$requestBody');
        String jsonRequestBody = jsonEncode(requestBody);

        // Handle the response

        // final jsonResponse = jsonDecode(response.body);
        // SubmitTestVerification Response = SubmitTestVerification.fromJson(jsonResponse);
        await SampleAccessionViewdetailsTable.initializeDatabase();
        String responseCount = jsonEncode(_assignedsampleResponse);

        // Use only the response data in the `data` map
        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': dataAvailableSamples.scheduleId ?? '',
          'request': jsonRequestBody,
          'data': jsonEncode(dataAvailableSamples),
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };
        bool recordExists =
        await SampleAccessionViewdetailsTable.checkExistence(
            "user_id = ? AND schedule_id = ?  AND isactive = ?",
            [userId, dataAvailableSamples.scheduleId ?? '', 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          /* // Update existing record to set `isactive` to 0
          Map<String, dynamic> updatedData = {
            'isactive': '0',
          };

          */

          int result = await SampleAccessionViewdetailsTable.update(
              data,
              "user_id = ? AND schedule_id = ?  AND isactive = ?",
              [userId, dataAvailableSamples.scheduleId ?? '', 1]);

          //int resultInsert = await SampleAccessionViewdetailsTable.insert(data);
          if (result> 0) {
            setState(() {
            });
          }
          print("Updated record, rows affected: $result");
          //print("Insert record, rows affected: $resultInsert");
        } else {
          // Insert the new record
          int result = await SampleAccessionViewdetailsTable.insert(data);
          if (result > 0) {
            setState(() {
            });
          }
          print("Inserted new record, rows affected: $result");
        }

        // Fetch all records to see the updated data
        List<Map<String, dynamic>> allData =
        await SampleAccessionViewdetailsTable.selectAll();

        for (var record in allData) {
          print("Full record save details patho:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          print('ddd\n');
        }

        Utils.showToastMessage('Data save to offline');
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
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

