import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/ready_for_verification_controller.dart';
import 'package:medixcel_test_pro360/model/allUserHomeScreenDashboard/BulkTestVerification.dart';
import 'package:medixcel_test_pro360/model/labTechnician/ready_for_verification_class.dart';
import 'package:medixcel_test_pro360/screen/AllUser/VerificationScreen.dart';
import 'package:medixcel_test_pro360/screen/allUser/ProfileVerificationScreen.dart';
import '../../Database/AllUser/VerificationListDB.dart';
import '../../common/utils.dart';
import '../../controller/VerificationLevelTwoController.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../widget/offline_popup.dart';
import '../notification/notification_screen.dart';

class ScheduleService {
  final int iScheduleID;
  final int iServiceID;
  final String? iIsCultureTest;

  ScheduleService({
    required this.iScheduleID,
    required this.iServiceID,
    this.iIsCultureTest,
  });

  factory ScheduleService.fromJson(Map<String, dynamic> json) {
    return ScheduleService(
      iScheduleID: json['iScheduleID'],
      iServiceID: json['iServiceID'],
      iIsCultureTest: json['iIsCultureTest']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "iScheduleID": iScheduleID,
      "iServiceID": iServiceID,
      if (iIsCultureTest != null) "iIsCultureTest": iIsCultureTest,
    };
  }
}

class CheckableItem {
  final String scheduleId;
  final String testId;
  bool isNeedCheckBox;
  bool isChecked;

  CheckableItem({
    required this.scheduleId,
    required this.testId,
    required this.isNeedCheckBox,
    this.isChecked = false,
  });
}

class StatusOption {
  final String id;
  final String label;

  StatusOption({required this.id, required this.label});

  // Optional: Override equality to help DropdownButton compare instances
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          label == other.label;

  @override
  int get hashCode => id.hashCode ^ label.hashCode;

  @override
  String toString() => 'StatusOption(id: $id, label: $label)';
}

class Verificationlist extends StatefulWidget {
  final String bypass_verification;
  final String no_of_levels;

  Verificationlist(
      {required this.bypass_verification, required this.no_of_levels});

  @override
  _VerificationlistState createState() => _VerificationlistState();
}

class _VerificationlistState extends State<Verificationlist> {
  //date
  final ApiService apiService = ApiService();
  DateTime fromDate = DateTime.now();
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  var showDataFlag = false;

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];
  bool isSelectAllChecked = false; // Add this in your State
  String trueCountString = "0";
  String needCheckBoxCount = "0";

  List<CheckableItem> isCheckedList = [];

  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);
  String selectedDateText = '';
  List<StatusOption> statusOptions = [];
  StatusOption? selectedOption;

  bool nextArrowFlag = true, backArrowFlag = true;
  final ValueNotifier<List<DateTime>> collectionDates =
      ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);

  final VerificationLevelTwoController controller =
      VerificationLevelTwoController();
  List<VerificationData>? dataverificationlist = [];
  DateTime date = DateTime.now();

  bool isBulkVerificationEnabled = false;
/*
  void setCheckBoxData() {
    sampleDataFuture!.then((response) {
      if (response != null && response.data != null) {
        final data = Verificationlistresponse.fromJson(response.data!).data;
        setState(() {
          isCheckedList = List<bool>.filled(data!.length, false);
          trueCountString = isCheckedList.where((e) => e).length.toString();
        });
      }
    });
  }*/

  void bulkVerificationPopup() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(
                'Do you want to perform lab verification in bulk ?',
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp),
              ),
              //content: Text('We hate to see you leave...'),
              actions: <Widget>[
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);

                    if (widget.bypass_verification == "0") {
                      bulkTestVerification();
                    } else {
                      bulkAutoTestVerification();
                    }

                    /* Utils.showToastMessage(
                        "Bulk Verification Successfully Done.");*/
                  },
                  child: Text(
                    'Ok',
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.sp),
                  ),
                ),
              ],
            ));
  }

  void setCheckBoxData() {
    sampleDataFuture!.then((response) {
      if (response != null && response.data != null) {
        final data = Verificationlistresponse.fromJson(response.data!).data;

        if (data != null) {
          // Update isNeedCheckBox in the entries
          for (var entry in data) {
            final statusId = entry.iStatusID;

            bool hasValidSParameterValue =
                entry.aServiceAttachedParameters != null &&
                    entry.aServiceAttachedParameters!.any((param) =>
                        param.sParameterValue != null &&
                        param.sParameterValue!.trim().isNotEmpty);

            entry.isNeedCheckBox =
                (statusId == "4" && selectedOption?.id == "1") ||
                    (statusId == "7" && selectedOption?.id == "2") ||
                    ((statusId == "17" || statusId == "4" || statusId == "7") &&
                        selectedOption?.id == "3" &&
                        hasValidSParameterValue);
          }

          // Build checkable list with test IDs
          setState(() {
            isCheckedList = data
                .map((entry) => CheckableItem(
                      scheduleId: entry.scheduleId ?? "",
                      testId: entry.iTestID ?? "",
                      isNeedCheckBox: entry.isNeedCheckBox ??
                          false, // or whatever the field name is
                      isChecked: false,
                    ))
                .toList();

            trueCountString = '0';

            needCheckBoxCount =
                isCheckedList.where((e) => e.isNeedCheckBox).length.toString();

            if (needCheckBoxCount == trueCountString &&
                needCheckBoxCount != "0") {
              isSelectAllChecked = true;
            }
          });
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    selectedDateText = DateFormat('MMM d, yyyy').format(fromDate);
    sampleDataFuture = fetchVerificationDetails();
// Initialize isCheckedList once the future completes
    setCheckBoxData();

    buildStatusOptions();
  }

  void buildStatusOptions() {
    statusOptions.clear();

    if (widget.bypass_verification == "1") {
      statusOptions.add(StatusOption(id: '3', label: 'Bulk Verification'));
      selectedOption = statusOptions.first;
    } else {
      if (widget.no_of_levels == "2") {
        statusOptions
            .add(StatusOption(id: '1', label: 'Bulk Verification Level 1'));
        statusOptions
            .add(StatusOption(id: '2', label: 'Bulk Verification Level 2'));
      } else if (widget.no_of_levels == "1") {
        statusOptions
            .add(StatusOption(id: '1', label: 'Bulk Verification Level 1'));
      }
      if (statusOptions.isNotEmpty) {
        selectedOption = statusOptions.first;
      }
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await fetchVerificationDetails();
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
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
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

  Future<Response?>? fetchVerificationDetails() async {
    if (await Utils.isConnected()) {
      _onLoading();
      showDataFlag = true;
      final verificationLevel = 0;
      String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
      Map<String, dynamic> data = {
        'from_date': formattedFromDate,
        'to_date': formattedFromDate,
      };
      print('req_Param:$data');
      final box = GetStorage();
      String token = (box.read('token') ?? '');
      String userId = (box.read('iUserTypeId') ?? '');
      try {
        VerificationLevelTwoController controller =
            VerificationLevelTwoController();
        final response = await controller.getVerificationLevelDetails(
            data, token, verificationLevel);
        if (response != null && response.statusCode == 200) {
          print('Response list verification :${response.data}');
          Verificationlistresponse verificationLeveltwoDetails =
              Verificationlistresponse.fromJson(response.data!);
          setState(() {
            dataverificationlist = verificationLeveltwoDetails.data;
          });
          if (verificationLeveltwoDetails.data != null &&
              verificationLeveltwoDetails.data!.length > 0) {
            try {
              await VerificationlistTable.initializeDatabase();
              String response = jsonEncode(verificationLeveltwoDetails);
              Map<String, dynamic> data = {
                'user_id': userId,
                'from_date': formattedFromDate,
                'to_date': formattedFromDate,
                'response': response,
                'isactive': '1',
                'created_by': userId,
                'created_dt': DateTime.now().toIso8601String(),
              };
              bool recordExists = await VerificationlistTable.checkExistence(
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);
              print('recordExists $recordExists');
              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };
                int result = await VerificationlistTable.update(
                    updatedData,
                    "user_id = ? AND from_date = ? AND to_date = ?",
                    [data['user_id'], data['from_date'], data['to_date']]);
                int resultInsert = await VerificationlistTable.insert(data);
                print("Updated record, rows affected: $result");
                print("Insert record, rows affected: $resultInsert");
              } else {
                int result = await VerificationlistTable.insert(data);
                print("Inserted new record, rows affected: $result");
              }
              List<Map<String, dynamic>> allData =
                  await VerificationlistTable.selectAll();
              for (var record in allData) {
                print("Full record :");
                record.forEach((key, value) {
                  print('$key: $value');
                });
                print('ttt\n');
              }
            } catch (e) {
              print(e);
            }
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
          String errorMessage =
              response?.data['message'] ?? 'Invalid username or password';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        print('exception : $e');
      } finally {
        Navigator.pop(context);
      }
    } else {
      try {
        showOfflinePopup(context);
        // Format the date for the query
        String formattedFromDate =
            '${fromDate.toIso8601String().split('T')[0]}';

        // Retrieve stored user ID
        final box = GetStorage();
        String userId = (box.read('iUserTypeId') ?? '');

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await VerificationlistTable.checkExistence(
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
            [userId, formattedFromDate, formattedFromDate, '1']);

        print('Record exists: $recordExists');

        if (recordExists) {
          String whereClause =
              "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
          List<dynamic> whereArgs = [
            userId,
            formattedFromDate,
            formattedFromDate,
            '1'
          ];

          Map<String, dynamic>? record =
              await VerificationlistTable.getRecord(whereClause, whereArgs);

          if (record != null) {
            print("Record found:");
            record.forEach((key, value) {
              print('$key: $value');
            });

            String jsonString = record['response'];

            var decodedJson = jsonDecode(jsonString);

            Response response = Response(
              requestOptions: RequestOptions(path: 'https://example.com'),
              data: decodedJson,
            );

            Verificationlistresponse verificationLeveltwoDetails =
                Verificationlistresponse.fromJson(decodedJson);

            /* VerificationLeveltwoDetails verificationLeveltwoDetails =
            VerificationLeveltwoDetails.fromJson(decodedJson);*/

            setState(() {
              dataverificationlist = verificationLeveltwoDetails.data;
            });

            if (verificationLeveltwoDetails.data != null &&
                verificationLeveltwoDetails.data!.length > 0) {
              setState(() {
                showDataFlag = true;
              });
            } else {
              setState(() {
                showDataFlag = false;
              });
            }

            print('Data found .');

            return response;
          } else {
            print("No matching active record found.");
            Utils.showToastMessage('No Data Found');
          }
        } else {
          print("No data found with the specified criteria.");
          Utils.showToastMessage('No Data Found');
        }

        if (!recordExists) {
          setState(() {
            showDataFlag = false;
          });
          // Utils.showToastMessage(Constant.internetConMsg);
        }
      } catch (e) {
        print(e);
      }
    }
  }

/*
  void fetchVerificationDetails(
      {required DateTime fromDate, required DateTime toDate}) async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    final verificationLevel = 1;
    String formattedFromDate = formatDate(fromDate);
    String formattedToDate = formatDate(toDate);

    Map<String, dynamic> jsonData = {
      'from_date': formattedFromDate,
      'to_date': formattedToDate,

      /*


      'from_date': '2024-10-21',
      'to_date': '2024-10-21',

        */
    };

    print('Fetching verification details with token: $token');
    print(
        'Using dates: from_date=$formattedFromDate, to_date=$formattedToDate, Verification_level=$verificationLevel');

    try {
      final response = await controller.getVerificationLevelDetails(
          jsonData, token, verificationLevel);
      if (response != null) {
        print('Response received: ${response.data}');
        if (response.data['success'] == true) {
          setState(() {
            VerificationLeveltwoDetails verificationLeveltwoDetails =
                VerificationLeveltwoDetails.fromJson(response.data);
            dataverificationlist = verificationLeveltwoDetails.data;
          });
        } else {
          print(
              'Error: Response is not successful. Success flag: ${response.data['success']}');
        }
      } else {
        print('Error: Response is null.');
      }
    } catch (e) {
      print('Error occurred while fetching verification details: $e');
      print(
          'Request URL: /app/test-verification-list?from_date=$formattedFromDate&to_date=$formattedToDate&Verification_level=$verificationLevel');
    }
  }

  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
*/

  final ReadyForVerificationController _controller =
      ReadyForVerificationController();
  bool _isLoading = false;
  String? _message;
  TextEditingController _noteController = TextEditingController();
  Future<void> verifyTest(String? scheduleId, String? serviceId) async {
    final jsonData = {
      "schedule_id": scheduleId,
      "service_id": serviceId,
      "next_stage_id": 4,
      "note": _noteController.text,
      "iIsCultureTest": "",
    };
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Response? response =
          await _controller.getReadyForVerification(jsonData, token);

      if (response != null && response.statusCode == 200) {
        ReadyForVerificationClass result =
            ReadyForVerificationClass.fromJson(response.data);
        setState(() {
          _message = result.message ?? " ";
        });
      } else {}
    } catch (e) {
    } finally {}
  }

  Future<void> bulkTestVerification() async {
    _onLoading();

    List<ScheduleService> jsonData = [];
    for (int i = 0; i < isCheckedList.length; i++) {
      if (isCheckedList[i].isChecked) {
        jsonData.add(new ScheduleService(
            iScheduleID: int.parse(isCheckedList[i].scheduleId ?? ""),
            iServiceID: int.parse(isCheckedList[i].testId ?? ""),
            iIsCultureTest: "0"
        ));
      }
    }
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Response? response =
          await _controller.bulkTestVerification(jsonData, token);

      if (response != null && response.statusCode == 200) {
        BulkTestVerification result =
            BulkTestVerification.fromJson(response.data);
        setState(() {
          _message = result.data!.first.message ?? " ";
        });
        Utils.showToastMessage(_message!);
      } else {}
    } catch (e) {
    } finally {
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
      Navigator.pop(context);
    }
  }

  Future<void> bulkAutoTestVerification() async {
    _onLoading();

    List<ScheduleService> jsonData = [];
    for (int i = 0; i < isCheckedList.length; i++) {
      if (isCheckedList[i].isChecked) {
        jsonData.add(new ScheduleService(
            iScheduleID: int.parse(isCheckedList[i].scheduleId ?? ""),
            iServiceID: int.parse(isCheckedList[i].testId ?? ""),
            iIsCultureTest: "0"));
      }
    }
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Response? response =
          await _controller.bulkAutoTestVerification(jsonData, token);

      if (response != null && response.statusCode == 200) {
        BulkTestVerification result =
            BulkTestVerification.fromJson(response.data);
        setState(() {
          _message = result.data!.first.message ?? " ";
        });
        Utils.showToastMessage(_message!);
      } else {}
    } catch (e) {
    } finally {
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
      Navigator.pop(context);
    }
  }

  void _showVerificationDialog(String? scheduleId, String? serviceId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              Align(
                alignment: Alignment.center,
                child: Text(
                  "Are you ready to submit for verification?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                  hintText: "Add a note (optional)",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.black),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                verifyTest(scheduleId, serviceId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: Size(375, 812), minTextAdapt: true, splitScreenMode: true);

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
                      'Verification',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 13.sp,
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
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Container(
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            icon: Icon(
                                isBulkVerificationEnabled
                                    ? Icons.block
                                    : Icons.check_box,
                                color: isBulkVerificationEnabled
                                    ? Colors.white
                                    : Colors.white),
                            label: Text(
                              isBulkVerificationEnabled
                                  ? 'Disable Bulk Mode'
                                  : 'Enable Bulk Mode',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isBulkVerificationEnabled
                                  ? Colors.orange
                                  : Colors.blue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                isBulkVerificationEnabled =
                                    !isBulkVerificationEnabled;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    if (isBulkVerificationEnabled)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          DropdownButton<StatusOption>(
                            value: selectedOption,
                            hint: Text(
                              "Bulk Actions Available",
                              style: TextStyle(fontSize: 12),
                            ),
                            onChanged: (StatusOption? newValue) {
                              setState(() {
                                selectedOption = newValue;
                              });
                              setCheckBoxData();
                            },
                            items: statusOptions.map((option) {
                              return DropdownMenuItem<StatusOption>(
                                value: option,
                                child: Text(option.label,
                                    style: TextStyle(fontSize: 12)),
                              );
                            }).toList(),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: isSelectAllChecked,
                                activeColor: Colors.black,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isSelectAllChecked = value ?? false;

                                    if (isCheckedList.isNotEmpty) {
                                      for (int i = 0;
                                          i < isCheckedList.length;
                                          i++) {
                                        if (isCheckedList[i].isNeedCheckBox) {
                                          isCheckedList[i].isChecked =
                                              isSelectAllChecked;
                                        }
                                      }
                                    }

                                    trueCountString = isCheckedList
                                        .where((e) => e.isChecked)
                                        .length
                                        .toString();
                                    needCheckBoxCount = isCheckedList
                                        .where((e) => e.isNeedCheckBox)
                                        .length
                                        .toString();

                                    if (needCheckBoxCount == trueCountString &&
                                        needCheckBoxCount != "0") {
                                      isSelectAllChecked = true;
                                    }
                                  });
                                },
                              ),
                              Flexible(
                                child: Text(
                                  "Select All ($trueCountString Selected)",
                                  style: TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                    /* Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DropdownButton<StatusOption>(
                            value: selectedOption,
                            hint: Text("Bulk Actions Available",
                                style: TextStyle(fontSize: 12)),
                            onChanged: (StatusOption? newValue) {
                              setState(() {
                                selectedOption = newValue;
                              });
                              setCheckBoxData();
                            },
                            items: statusOptions.map((option) {
                              return DropdownMenuItem<StatusOption>(
                                value: option,
                                child: Text(option.label,
                                    style: TextStyle(fontSize: 12)),
                              );
                            }).toList(),
                          ),
                          SizedBox(
                            width: 20,
                          ),
                          Checkbox(
                            value: isSelectAllChecked,
                            activeColor:
                                Colors.black, // Set selected color to black
                            onChanged: (bool? value) {
                              setState(() {
                                isSelectAllChecked = value ?? false;

                                if (isCheckedList.isNotEmpty) {
                                  for (int i = 0;
                                      i < isCheckedList.length;
                                      i++) {
                                    if (isCheckedList[i].isNeedCheckBox) {
                                      isCheckedList[i].isChecked =
                                          isSelectAllChecked;
                                    }
                                  }
                                }

                                trueCountString = isCheckedList
                                    .where((e) => e.isChecked)
                                    .length
                                    .toString();

                                needCheckBoxCount = isCheckedList
                                    .where((e) => e.isNeedCheckBox)
                                    .length
                                    .toString();

                                if (needCheckBoxCount == trueCountString &&
                                    needCheckBoxCount != "0") {
                                  isSelectAllChecked = true;
                                }
                              });
                            },
                          ),
                          Text(
                            "Select All ($trueCountString Selected)",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),*/
                    if (isBulkVerificationEnabled)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              icon: Icon(Icons.check, color: Colors.white),
                              label: Text(
                                selectedOption?.id == "1"
                                    ? 'Do L1 Verification'
                                    : (selectedOption?.id == "2"
                                        ? 'Do L2 Verification'
                                        : 'Do Bulk Verification'),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                if (int.parse(trueCountString) > 0) {
                                  bulkVerificationPopup();
                                } else {
                                  Utils.showToastMessage(
                                      "Please select at least one test.");
                                }
                              },
                            ),
                          ],
                        ),
                      ),

                    SizedBox(
                      height: 10,
                    ), // Spacing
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
                                  //currentIndex.value = 1;
                                  if (index > 0) {
                                    currentIndex.value--;
                                  } else {
                                    currentIndex.value =
                                        collectionType.length - 1;
                                  }

                                  if (currentIndex.value == 1) {
                                    fromDate = DateTime.now();
                                  } else if (currentIndex.value == 2) {
                                    fromDate =
                                        DateTime.now().add(Duration(days: 1));
                                  } else if (currentIndex.value == 0) {
                                    fromDate = DateTime.now()
                                        .subtract(Duration(days: 1));
                                    //currentIndex.value = 1;
                                  }
                                  selectedDateText = DateFormat('MMM d, yyyy')
                                      .format(fromDate);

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
                                  sampleDataFuture = fetchVerificationDetails();
                                  setCheckBoxData();
                                  var a = '';
                                },
                              ),
                            ),
                            Text(
                              collectionType[index],
                              style: TextStyle(
                                  fontSize: 16.sp, color: Colors.black),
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
                                  selectedDateText = DateFormat('MMM d, yyyy')
                                      .format(fromDate);
                                  setState(() {
                                    nextArrowFlag;
                                    backArrowFlag;
                                    selectedDateText;
                                  });
                                  sampleDataFuture = null;
                                  sampleDataFuture = fetchVerificationDetails();
                                  setCheckBoxData();
                                  var a = '';
                                },
                              ),
                            ),
                          ],
                        );
                      },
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
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: showDataFlag
                          ? Column(
                              children: [
                                // You need to ensure the parent widget is constrained
                                Container(
                                  //  height: MediaQuery.of(context).size.height, // Set the height to screen height
                                  child: FutureBuilder<Response?>(
                                    future: sampleDataFuture,
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return Center(
                                            child: CircularProgressIndicator());
                                      } else if (snapshot.hasError) {
                                        return Center(
                                            child: Text(
                                                'Error: ${snapshot.error}'));
                                      } else if (!snapshot.hasData ||
                                          snapshot.data!.data == null) {
                                        return Center(
                                            child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 250.0),
                                          child: Text('No data available.'),
                                        ));
                                      } else {
                                        Verificationlistresponse
                                            verificationLeveltwoDetails =
                                            Verificationlistresponse.fromJson(
                                                snapshot.data!.data);

                                        return Card(
                                          elevation: 2,
                                          clipBehavior:
                                              Clip.antiAliasWithSaveLayer,
                                          shadowColor: Color(0xFFD3D3D3),
                                          color: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            side: new BorderSide(
                                                color: Color(0xFFD3D3D3),
                                                width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          ),
                                          child:
                                              verificationLeveltwoDetails !=
                                                      null
                                                  ? Table(
                                                      border: TableBorder(
                                                        left: BorderSide(
                                                          color: Colors
                                                              .grey.shade200,
                                                          width: 1,
                                                        ),
                                                        right: BorderSide(
                                                          color: Colors
                                                              .grey.shade200,
                                                          width: 1,
                                                        ),
                                                        top: BorderSide(
                                                          color: Colors
                                                              .grey.shade200,
                                                          width: 1,
                                                        ),
                                                        bottom: BorderSide(
                                                          color: Colors
                                                              .grey.shade200,
                                                          width: 1,
                                                        ),
                                                      ),
                                                      columnWidths: {
                                                        0: FixedColumnWidth(
                                                            40.0.w),
                                                        1: FixedColumnWidth(
                                                            90.0.w),
                                                        2: FixedColumnWidth(
                                                            95.0.w),
                                                        3: FixedColumnWidth(
                                                            75.0.w),
                                                        4: FixedColumnWidth(
                                                            60.0.w),
                                                      },
                                                      children: [
                                                        TableRow(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .blue.shade50,
                                                            borderRadius:
                                                                BorderRadius.vertical(
                                                                    top: Radius
                                                                        .circular(
                                                                            12)),
                                                          ),
                                                          children: [
                                                            Center(
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal:
                                                                            5.w,
                                                                        vertical:
                                                                            10.h),
                                                                child: Text(
                                                                  '',
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .blue
                                                                          .shade900,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10.sp),
                                                                ),
                                                              ),
                                                            ),
                                                            Center(
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal:
                                                                            5.w,
                                                                        vertical:
                                                                            10.h),
                                                                child: Text(
                                                                  'Patient',
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .blue
                                                                          .shade900,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10.sp),
                                                                ),
                                                              ),
                                                            ),
                                                            Center(
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal: 15
                                                                            .w,
                                                                        vertical:
                                                                            10.h),
                                                                child: Text(
                                                                  'Test Name',
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .blue
                                                                          .shade900,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10.sp),
                                                                ),
                                                              ),
                                                            ),
                                                            Center(
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal: 15
                                                                            .w,
                                                                        vertical:
                                                                            10.h),
                                                                child: Text(
                                                                  'Sample Type',
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .blue
                                                                          .shade900,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10.sp),
                                                                ),
                                                              ),
                                                            ),
                                                            Center(
                                                              child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal:
                                                                            5.w,
                                                                        vertical:
                                                                            10.h),
                                                                child: Text(
                                                                  'Action',
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .blue
                                                                          .shade900,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10.sp),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        ...verificationLeveltwoDetails
                                                            .data!
                                                            .asMap()
                                                            .entries
                                                            .map<TableRow>(
                                                                (entry) {
                                                          int index = entry.key;
                                                          var record =
                                                              entry.value;
                                                          bool showCheckbox =
                                                              false;

                                                          bool hasValidSParameterValue = record
                                                                      .aServiceAttachedParameters !=
                                                                  null &&
                                                              record
                                                                  .aServiceAttachedParameters!
                                                                  .any((param) =>
                                                                      param.sParameterValue !=
                                                                          null &&
                                                                      param
                                                                          .sParameterValue!
                                                                          .trim()
                                                                          .isNotEmpty);

                                                          if (entry.value
                                                                      .iStatusID ==
                                                                  "4" &&
                                                              selectedOption
                                                                      ?.id ==
                                                                  "1") {
                                                            showCheckbox = true;
                                                          } else if (entry.value
                                                                      .iStatusID ==
                                                                  "7" &&
                                                              selectedOption
                                                                      ?.id ==
                                                                  "2") {
                                                            showCheckbox = true;
                                                          } else {
                                                            if ((entry.value.iStatusID ==
                                                                        "17" ||
                                                                    entry.value
                                                                            .iStatusID ==
                                                                        "4" ||
                                                                    entry.value
                                                                            .iStatusID ==
                                                                        "7") &&
                                                                selectedOption
                                                                        ?.id ==
                                                                    "3") {
                                                              showCheckbox =
                                                                  true;
                                                            }
                                                          }
                                                          return TableRow(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: verificationLeveltwoDetails.data!.indexOf(
                                                                              record) %
                                                                          2 ==
                                                                      0
                                                                  ? Colors.white
                                                                  : Colors.blue
                                                                      .shade50,
                                                            ),
                                                            children: [
                                                              Center(
                                                                child: Padding(
                                                                  padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          5.w,
                                                                      vertical:
                                                                          10.h),
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .center,
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      if (isBulkVerificationEnabled &&
                                                                          showCheckbox &&
                                                                          hasValidSParameterValue)
                                                                        Checkbox(
                                                                          activeColor:
                                                                              Colors.blue,
                                                                          value:
                                                                              isCheckedList[index].isChecked, // index from ListView.builder
                                                                          onChanged:
                                                                              (value) {
                                                                            // print("object))00000");
                                                                            setState(() {
                                                                              isCheckedList[index].isChecked = value ?? false;
                                                                              trueCountString = isCheckedList.where((e) => e.isChecked).length.toString();

                                                                              needCheckBoxCount = isCheckedList.where((e) => e.isNeedCheckBox).length.toString();

                                                                              if (needCheckBoxCount == trueCountString && needCheckBoxCount != "0") {
                                                                                isSelectAllChecked = true;
                                                                              }
                                                                            });
                                                                          },
                                                                        ),
                                                                      if (!isBulkVerificationEnabled)
                                                                        Text(
                                                                          "${index + 1}",
                                                                          style:
                                                                              TextStyle(fontSize: 12),
                                                                        )
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                              Center(
                                                                child:
                                                                    GestureDetector(
                                                                  child:
                                                                      Padding(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            5.w,
                                                                        vertical:
                                                                            10.h),
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Text(
                                                                          record.sPatientName ??
                                                                              'N/A',
                                                                          style: TextStyle(
                                                                              color: Colors.black,
                                                                              fontSize: 10.sp),
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                        ),
                                                                        Text(
                                                                          '(${record.sPatientNo})' /*record.sPatientNo */ ??
                                                                              'N/A',
                                                                          style: TextStyle(
                                                                              color: Colors.black,
                                                                              fontSize: 8.sp),
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Center(
                                                                child:
                                                                    GestureDetector(
                                                                  child:
                                                                      Padding(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal: 15
                                                                            .w,
                                                                        vertical:
                                                                            10.h),
                                                                    child: Text(
                                                                      record.sTestName ??
                                                                          record
                                                                              .sProfileName!,
                                                                      style: TextStyle(
                                                                          color: Colors
                                                                              .black,
                                                                          fontSize:
                                                                              10.sp),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Center(
                                                                child: Padding(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal: 15
                                                                            .w,
                                                                        vertical: 10
                                                                            .h),
                                                                    child: SvgPicture
                                                                        .asset(
                                                                      imageSetSampleType(
                                                                          record.sTestName ??
                                                                              ''),
                                                                      height:
                                                                          20,
                                                                      width: 20,
                                                                    )),
                                                              ),
                                                              Center(
                                                                child:
                                                                    Container(
                                                                  padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          5.w,
                                                                      vertical:
                                                                          10.h),
                                                                  child:
                                                                      IconButton(
                                                                    icon: Icon(
                                                                        Icons
                                                                            .play_circle,
                                                                        size: 20
                                                                            .sp,
                                                                        color: Colors
                                                                            .blue),
                                                                    onPressed:
                                                                        () {
                                                                      if (record
                                                                              .iTestID !=
                                                                          "0") {
                                                                        openTestDashboard(
                                                                            context,
                                                                            record);
                                                                      } else {
                                                                        openProfileDashboard(
                                                                            context,
                                                                            record);
                                                                      }
                                                                    }
                                                                    /*async {

                                                      Response? response =
                                                      await fetchVerificationDetails();
                                                      if (response !=
                                                          null &&
                                                          response.statusCode ==
                                                              200) {
                                                        VerificationLeveltwoDetails
                                                        verificationDetails =
                                                        VerificationLeveltwoDetails
                                                            .fromJson(
                                                            response
                                                                .data!);
                                                        var scheduleId =
                                                            verificationDetails
                                                                .data
                                                                ?.first
                                                                .scheduleId;
                                                        var serviceId =
                                                            verificationDetails
                                                                .data
                                                                ?.first
                                                                .iTestID;
                                                        if (scheduleId !=
                                                            null &&
                                                            serviceId !=
                                                                null) {
                                                          //
                                                          //if(){

                                                          openDashboard(
                                                              context,
                                                              record);
                                                          //}else{
                                                          //  _showVerificationDialog(scheduleId, serviceId);
                                                          // }
                                                        } else {
                                                          print(
                                                              'Schedule ID or Service ID is missing.');
                                                        }
                                                      } else {
                                                        print(
                                                            'Failed to fetch verification details.');
                                                      }
                                                    }*/
                                                                    ,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        }).toList(),
                                                      ],
                                                    )
                                                  : Center(
                                                      child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 250.0),
                                                      child: Text(
                                                          'No record found'),
                                                    )),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            )
                          : Padding(
                              padding: EdgeInsets.only(top: 250),
                              child: Center(
                                child: Text('No record found'),
                              ),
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

  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' ||
        sSampleType == 'Blood' ||
        sSampleType == 'Red blood cell (RBC)') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' || sSampleType == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' ||
        sSampleType == 'Serum' ||
        sSampleType == 'Serum Lipase' ||
        sSampleType == 'Hemoglobin') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }

  List<VerificationData> getTestsByScheduleId({
    required VerificationData? record,
    required List<VerificationData>? lstData,
  }) {
    List<VerificationData> result = [];

    if (record == null || lstData == null) return result;

    // Add the record first
    result.add(record);

    for (VerificationData t in lstData) {
      if (t.scheduleId == record.scheduleId &&
          !_isSameVerificationData(t, record)) {
        result.add(t);
      }
    }

    return result;
  }

// Helper to check exact match
  bool _isSameVerificationData(VerificationData a, VerificationData b) {
    return a.scheduleId == b.scheduleId &&
        a.iTestID == b.iTestID &&
        a.sTestName == b.sTestName &&
        a.sStatus == b.sStatus;
  }

  void openTestDashboard(BuildContext context, VerificationData record) async {
    List<VerificationData> oneScheduleTestList = getTestsByScheduleId(
      record: record,
      lstData: dataverificationlist ?? [],
    );

    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => Verificationscreen(
        dataVrificationTwo: record,
        lstDataVrificationTwo: dataverificationlist ?? [],
        bypass_verification: widget.bypass_verification,
        no_of_levels: widget.no_of_levels,
        oneScheduleTestList: oneScheduleTestList ?? [],
      ),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
    }
  }

  void openProfileDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ProfileVerificationscreen(
          dataVrificationTwo: record!,
          lstDataVrificationTwo: dataverificationlist ?? [],
          bypass_verification: widget.bypass_verification,
          no_of_levels: widget.no_of_levels),
    ));
    print('MyHomePage  result: $result');
    if (result == 1) {
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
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
