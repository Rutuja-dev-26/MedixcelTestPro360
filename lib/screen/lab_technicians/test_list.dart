import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/review_screen.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/sample_accession_screen.dart';

import '../../Database/LabTechnician/Level1ReviewDB.dart';
import '../../Database/LabTechnician/WorkflowStagesDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/VerificationLevelTwoController.dart';
import '../../controller/ready_for_verification_controller.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../controller/workflow_stages_controller.dart';
import '../../model/allUserHomeScreenDashboard/BulkTestVerification.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../../widget/offline_popup.dart';
import '../AllUser/VerificationList.dart';
import '../notification/notification_screen.dart';
import 'LevelOneOfflineData.dart';
//import 'package:medixcel_test_pro360/screen/LabTechnician/review_screen.dart';

class TestListScreen extends StatefulWidget {
  @override
  _TestListScreenState createState() => _TestListScreenState();
}

class _TestListScreenState extends State<TestListScreen> {
  final List<TestList> entries = [
    TestList('A23451', 'John Smith', 'Blood',
        'assets/images/icons_drop_blood.svg', 'Sample Accession', 1, 2.0),
    TestList('A23452', 'John Smith', 'Urine',
        'assets/images/icons_measuring_cup.svg', 'Sample Accession', 2, 3.0),
    TestList('A23453', 'John Smith', 'HCV',
        'assets/images/icons_drop_blood.svg', 'Level-1 Review', 3, 4.0),
    TestList('A23454', 'John Smith', 'FTS',
        'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 4, 4.5),
    TestList('A23455', 'John Smith', 'WBC Count',
        'assets/images/icons_drop_blood.svg', 'Sample Accession', 5, 5.0),
    TestList('A23456', 'John Smith', 'Hemoglobin',
        'assets/images/icons_measuring_cup.svg', 'Sample Accession', 6, 1.0),
    TestList('A23457', 'John Smith', 'Malaria',
        'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 7, 2.0),
    TestList('A23458', 'John Smith', 'ESR',
        'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 8, 1.0),
    TestList('A23459', 'John Smith', 'ESR',
        'assets/images/icons_measuring_cup.svg', 'Level-1 Review', 9, 2.0),
  ];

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

  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;
  final ValueNotifier<List<DateTime>> collectionDates =
      ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);
  bool isBulkVerificationEnabled = false;
  List<CheckableItem> isCheckedList = [];
  String trueCountString = "0";
  String needCheckBoxCount = "0";

  final VerificationLevelTwoController controller =
      VerificationLevelTwoController();
  List<DataVrificationTwo>? dataverificationlist = [];
  DateTime date = DateTime.now();
  final ReadyForVerificationController _controller =
      ReadyForVerificationController();
  bool isSelectAllChecked = false; // Add this in your State

  @override
  void initState() {
    super.initState();

    setState(() {
      isBulkVerificationEnabled = false;
    });
    sampleDataFuture = fetchVerificationDetails();

    selectedDateText =
        DateFormat('MMM d, yyyy').format(fromDate); // Format date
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

  Future<Response?>? fetchVerificationDetails() async {
    if (await Utils.isConnected()) {
      showDataFlag = true;
      final verificationLevel = 1;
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
          VerificationLeveltwoDetails verificationLeveltwoDetails =
              VerificationLeveltwoDetails.fromJson(response.data!);
          if (verificationLeveltwoDetails.data != null &&
              verificationLeveltwoDetails.data!.length > 0) {
            try {
              await LevelOneReviewTable.initializeDatabase();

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

              bool recordExists = await LevelOneReviewTable.checkExistence(
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              print('recordExists $recordExists');

              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };

                int result = await LevelOneReviewTable.update(
                    updatedData,
                    "user_id = ? AND from_date = ? AND to_date = ?",
                    [data['user_id'], data['from_date'], data['to_date']]);

                int resultInsert = await LevelOneReviewTable.insert(data);

                print("Updated record, rows affected: $result");
                print("Insert record, rows affected: $resultInsert");
              } else {
                int result = await LevelOneReviewTable.insert(data);
                print("Inserted new record, rows affected: $result");
              }

              List<Map<String, dynamic>> allData =
                  await LevelOneReviewTable.selectAll();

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
        Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          /*isLoading = false;
          loadmoreFlag = false;*/
        });
      }
      // }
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
        bool recordExists = await LevelOneReviewTable.checkExistence(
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
              await LevelOneReviewTable.getRecord(whereClause, whereArgs);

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

            VerificationLeveltwoDetails verificationLeveltwoDetails =
                VerificationLeveltwoDetails.fromJson(decodedJson);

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

  Future<void> bulkTestVerification() async {
    _onLoading();

    List<ScheduleService> jsonData = [];
    for (int i = 0; i < isCheckedList.length; i++) {
      if (isCheckedList[i].isChecked) {
        jsonData.add(new ScheduleService(
            iScheduleID: int.parse(isCheckedList[i].scheduleId ?? ""),
            iServiceID: int.parse(isCheckedList[i].testId ?? "")));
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
        //setState(() {
        Utils.showToastMessage(result.data!.first.message ?? " ");
        // });
      } else {}
    } catch (e) {
    } finally {
      sampleDataFuture = null;
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
      Navigator.pop(context);
    }
  }

  void setCheckBoxData() {
    sampleDataFuture!.then((response) {
      if (response != null && response.data != null) {
        final data = Verificationlistresponse.fromJson(response.data!).data;

        if (data != null) {
          // Update isNeedCheckBox in the entries
          for (var entry in data) {
            final statusId = entry.iStatusID;

            entry.isNeedCheckBox = (statusId == "4");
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
            } else {
              isSelectAllChecked = false;
            }
          });
        }
      }
    });
  }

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
                    Navigator.of(context).pop(false);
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
                    bulkTestVerification();

                    Navigator.of(context).pop(false);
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

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context,
        designSize: Size(375, 812), minTextAdapt: true, splitScreenMode: true);

    List<TestList> filterEntries(String status) {
      return entries.where((entry) => entry.status == status).toList();
    }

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
          child: SingleChildScrollView(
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
                            style: TextStyle(color: Colors.white, fontSize: 13),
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
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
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
                                  } else {
                                    isSelectAllChecked = false;
                                  }
                                });
                              },
                            ),
                            Flexible(
                              child: Text(
                                "Select All ($trueCountString Selected)",
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check, color: Colors.white),
                          label: const Text(
                            'Do L1 Verification',
                            style: TextStyle(color: Colors.white, fontSize: 13),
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
                                  currentIndex.value = collectionType.length - 1;
                                }
          
                                if (currentIndex.value == 1) {
                                  fromDate = DateTime.now();
                                } else if (currentIndex.value == 2) {
                                  fromDate =
                                      DateTime.now().add(Duration(days: 1));
                                  ;
                                } else if (currentIndex.value == 0) {
                                  fromDate =
                                      DateTime.now().subtract(Duration(days: 1));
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
                                  fromDate =
                                      DateTime.now().subtract(Duration(days: 1));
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
                                          child:
                                              Text('Error: ${snapshot.error}'));
                                    } else if (!snapshot.hasData ||
                                        snapshot.data!.data == null) {
                                      return Center(
                                          child: Text('No data available.'));
                                    } else {
                                      VerificationLeveltwoDetails
                                          verificationLeveltwoDetails =
                                          VerificationLeveltwoDetails.fromJson(
                                              snapshot.data!.data);
          
                                      // ✅ Initialize isCheckedList so no RangeError occurs
                                      if (isCheckedList.length !=
                                          (verificationLeveltwoDetails
                                                  .data?.length ??
                                              0)) {
                                        isCheckedList =
                                            verificationLeveltwoDetails.data
                                                    ?.map((record) {
                                                  bool needCheckbox =
                                                      record.iStatusID == "4";
                                                  return CheckableItem(
                                                    scheduleId:
                                                        record.scheduleId ?? "",
                                                    testId: record.iTestID ?? "",
                                                    isChecked: false,
                                                    isNeedCheckBox: needCheckbox,
                                                  );
                                                }).toList() ??
                                                [];
                                      }
                                      return Card(
                                        elevation: 2,
                                        clipBehavior: Clip.antiAliasWithSaveLayer,
                                        shadowColor: Color(0xFFD3D3D3),
                                        color: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          side: new BorderSide(
                                              color: Color(0xFFD3D3D3),
                                              width: 0.5),
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                        ),
                                        child: verificationLeveltwoDetails != null
                                            ? Table(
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
                                                  0: FixedColumnWidth(40.0.w),
                                                  1: FixedColumnWidth(90.0.w),
                                                  2: FixedColumnWidth(95.0.w),
                                                  3: FixedColumnWidth(75.0.w),
                                                  4: FixedColumnWidth(60.0.w),
                                                  /*     0: FixedColumnWidth(100.0.w),
                                                  1: FixedColumnWidth(110.0.w),
                                                  2: FixedColumnWidth(75.0.w),
                                                  3: FixedColumnWidth(75.0.w),*/
                                                },
                                                children: [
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
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal: 5.w,
                                                                  vertical: 10.h),
                                                          child: Text(
                                                            '',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Patient',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Test Name',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Sample Type',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w,
                                                                  vertical: 8.h),
                                                          child: Text(
                                                            'Action',
                                                            style: TextStyle(
                                                                color: Colors.blue
                                                                    .shade900,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 10.sp),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  ...verificationLeveltwoDetails
                                                      .data!
                                                      .asMap()
                                                      .entries
                                                      .map<TableRow>((entry) {
                                                    int index = entry.key;
                                                    var record = entry.value;
                                                    bool showCheckbox = false;
          
                                                    if (entry.value.iStatusID ==
                                                        "4") {
                                                      showCheckbox = true;
                                                    }
          
                                                    return TableRow(
                                                      decoration: BoxDecoration(
                                                        color: verificationLeveltwoDetails
                                                                        .data!
                                                                        .indexOf(
                                                                            record) %
                                                                    2 ==
                                                                0
                                                            ? Colors.white
                                                            : Colors.blue.shade50,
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
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .center,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              children: [
                                                                if (isBulkVerificationEnabled &&
                                                                    showCheckbox)
                                                                  Checkbox(
                                                                    activeColor:
                                                                        Colors
                                                                            .blue,
                                                                    value: isCheckedList[
                                                                            index]
                                                                        .isChecked, // index from ListView.builder
                                                                    onChanged:
                                                                        (value) {
                                                                      // print("object))00000");
                                                                      setState(
                                                                          () {
                                                                        isCheckedList[index]
                                                                                .isChecked =
                                                                            value ??
                                                                                false;
                                                                        trueCountString = isCheckedList
                                                                            .where((e) =>
                                                                                e.isChecked)
                                                                            .length
                                                                            .toString();
          
                                                                        needCheckBoxCount = isCheckedList
                                                                            .where((e) =>
                                                                                e.isNeedCheckBox)
                                                                            .length
                                                                            .toString();
          
                                                                        if (needCheckBoxCount ==
                                                                                trueCountString &&
                                                                            needCheckBoxCount !=
                                                                                "0") {
                                                                          isSelectAllChecked =
                                                                              true;
                                                                        } else {
                                                                          isSelectAllChecked =
                                                                              false;
                                                                        }
                                                                      });
                                                                    },
                                                                  ),
                                                                if (!isBulkVerificationEnabled)
                                                                  Text(
                                                                    "${index + 1}",
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                            12),
                                                                  )
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: GestureDetector(
                                                            child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          8.h),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    record?.sPatientName ??
                                                                        'N/A',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .black,
                                                                        fontSize:
                                                                            10.sp),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  ),
                                                                  Text(
                                                                    '(${record?.sPatientNo})' /*record.sPatientNo */ ??
                                                                        'N/A',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .black,
                                                                        fontSize:
                                                                            8.sp),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  )
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Center(
                                                          child: GestureDetector(
                                                            child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          12.h),
                                                              child: Text(
                                                                record.sTestName ??
                                                                    'N/A',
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
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          12.w,
                                                                      vertical:
                                                                          12.h),
                                                              child: SvgPicture
                                                                  .asset(
                                                                imageSetSampleType(
                                                                    record.sTestName ??
                                                                        ''),
                                                                height: 20,
                                                                width: 20,
                                                              )),
                                                        ),
                                                        Center(
                                                          child: Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                              horizontal: 12.w,
                                                            ),
                                                            child: IconButton(
                                                              icon: Icon(
                                                                  Icons
                                                                      .play_circle,
                                                                  size: 20.sp,
                                                                  color: Colors
                                                                      .blue),
                                                              onPressed: () {
                                                                var a = record
                                                                        .aResultApprovalActionHistory ??
                                                                    [];
                                                                openDashboard(
                                                                    context,
                                                                    record);
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  }).toList(),
                                                ],
                                              )
                                            : Align(
                                                alignment: Alignment.center,
                                                child: Text('No record found')),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          )
                        : Padding(
                            padding: EdgeInsets.only(top: 200),
                            child: Align(
                              alignment: Alignment.center,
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
