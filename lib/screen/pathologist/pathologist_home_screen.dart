import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/labManager/LabManagerDashboardCount.dart';
import 'package:medixcel_test_pro360/controller/VerificationLevelTwoController.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/model/labTechnician/lab_technitian_class.dart';
import 'package:medixcel_test_pro360/model/labTechnician/verification_leveltwo_details.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pathologist_review_screen.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../Database/AllUser/AllUserDashboardCountDB.dart';
import '../../Database/labManager/Pathologist_offline_details.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/ReceptionlistTestController.dart';
import '../../controller/ready_for_verification_controller.dart';
import '../../controller/sample-collection_controller_old.dart';
import '../../model/allUserHomeScreenDashboard/BulkTestVerification.dart';
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/receptionists/receptionist_data_list.dart';
import '../AllUser/VerificationList.dart';
import '../allUser/ProfileVerificationScreen.dart';
import '../notification/notification_screen.dart'; // Import for date formatting

class PathologistHomeScreen extends StatefulWidget {
  const PathologistHomeScreen({Key? key}) : super(key: key);

  @override
  _PathologistHomeScreenState createState() => _PathologistHomeScreenState();
}

class _PathologistHomeScreenState extends State<PathologistHomeScreen> {
  int totalRecordCount = 0;
  int _totalTestCount = 0;
  int _TestCompleteCount = 0;
  int _TotalProfileCount = 0;
  int _workOrderCount = 0;
  int selectedTab = 0;
  String iPatientID = '';
  bool isLoading = false;
  List<dynamic> verificationData = [];
  String errorMessage = '';
  List<int> patientIDs = [];
  List<dynamic> verificationDetails = [];
  List<DataVrificationTwo>? dataverificationlist = [];
  VerificationLeveltwoDetails? _verificationLeveltwoDetails;

  bool isBulkVerificationEnabled = false;
  List<CheckableItem> isCheckedList = [];
  String trueCountString = "0";
  String needCheckBoxCount = "0";
  final ReadyForVerificationController _controllerV =
      ReadyForVerificationController();
  bool isSelectAllChecked = false; // Add this in your State

  final List<PathologistEntry> entries = [
    PathologistEntry(
        'A23451',
        'John Smith',
        'assets/images/icons_drop_blood.svg',
        'assets/images/icons_home.svg',
        'assets/images/icons_circled_play.svg',
        'Under Review',
        1,
        Colors.green,
        2.0),
    PathologistEntry(
        'A23452',
        'Sarah Sam',
        'assets/images/icons_measuring_cup.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_play.svg',
        'Under Review',
        2,
        Colors.yellow,
        3.0),
    PathologistEntry(
        'A23453',
        'Seema Gupta',
        'assets/images/icons_drop_blood.svg',
        'assets/images/icons_centralized_network.svg',
        'assets/images/icons_play.svg',
        'Under Review',
        3,
        Colors.pink,
        4.0),
    PathologistEntry(
        'A23454',
        'Raj Gupta',
        'assets/images/icons_measuring_cup.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_check.svg',
        'Test Completed',
        4,
        Colors.red,
        4.5),
    PathologistEntry(
        'A23455',
        'Content',
        'assets/images/icons_drop_blood.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_check.svg',
        'Test Completed',
        5,
        Colors.green,
        5.0),
    PathologistEntry(
        'A23456',
        'Content',
        'assets/images/icons_measuring_cup.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_time_machine.svg',
        'Under Review',
        6,
        Colors.red,
        1.0),
    PathologistEntry(
        'A23457',
        'Content',
        'assets/images/icons_measuring_cup.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_cancel.svg',
        'Under Review',
        7,
        Colors.blue,
        2.0),
    PathologistEntry(
        'A23458',
        'Content',
        'assets/images/icons_measuring_cup.svg',
        'assets/images/icons_microscope.svg',
        'assets/images/icons_refresh.svg',
        'Under Review',
        8,
        Colors.purple,
        1.0),
  ];
  //date
  final ApiService apiService = ApiService();
  DateTime fromDate = DateTime.now();
  final box = GetStorage();
  late Future<Response?>? sampleDataFuture;
  var showDataFlag = false;
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(1);

  final List<String> collectionType = [
    'Yesterday\'s Collection',
    'Today\'s Collection',
    'Tomorrow\'s Collection',
  ];

  //DateTime date = DateTime.now(); // Get the date from the array
  String selectedDateText = '';

  bool nextArrowFlag = true, backArrowFlag = true;

  /*final List<DateTime> collectionDates = [
    DateTime.now(), // Today's date
    DateTime.now().subtract(Duration(days: 1)), // Yesterday's date
  ];

   */

  final ValueNotifier<List<DateTime>> collectionDates =
      ValueNotifier<List<DateTime>>([
    DateTime.now(),
    DateTime.now().subtract(Duration(days: 1)),
  ]);

  final VerificationLevelTwoController controller =
      VerificationLevelTwoController();
  DateTime date = DateTime.now();
  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' ||
        sSampleType == 'Blood' ||
        sSampleType == 'Red blood cell (RBC)') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' ||
        sSampleType == 'urine' ||
        sSampleType == 'Lipid profile') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' ||
        sSampleType == 'Serum' ||
        sSampleType == 'Serum Lipase' ||
        sSampleType == 'Hemoglobin') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }

  @override
  void initState() {
    super.initState();
    selectedTab = 1;
    _onRefresh();
    _fetchLabTechnicianDetails();
    // _fetchSearchProfileData(104);
    setState(() {
      isBulkVerificationEnabled = false;
    });
    // _fetchCountDetails();
    sampleDataFuture = fetchVerificationDetails();
    // sampleDataFuture = _fetchSearchProfileData(104);
    setCheckBoxData();
    selectedDateText =
        DateFormat('MMM d, yyyy').format(fromDate); // Format date
  }

  bool _isLoading = false;
  Future<void> _onRefresh() async {
    setState(() {
      isLoading = true;
      showDataFlag = false;
      dataverificationlist = null;
    });

    // Always refresh dashboard counts
    await _fetchLabTechnicianDetails();

    // Reload data based on currently selected tab
    if (selectedTab == 0) {
      sampleDataFuture = fetchVerificationDetails();
      setCheckBoxData();
    } else if (selectedTab == 1) {
      sampleDataFuture = _fetchReceptionistData(104);
    } else if (selectedTab == 2) {
      sampleDataFuture = _fetchReceptionistData(106);
    } else if (selectedTab == 3) {
      sampleDataFuture = _fetchSearchProfileData(104);
    }

    setState(() {
      isLoading = false;
    });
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
      sampleDataFuture = fetchVerificationDetails();
      sampleDataFuture = _fetchSearchProfileData(104);
      _fetchLabTechnicianDetails();

      setState(() {
        selectedDateText = DateFormat('MMM d, yyyy').format(pickedDate);
        sampleDataFuture = _fetchSearchProfileData(104);
      });
      setCheckBoxData();
      if (selectedTab == 0) {
        sampleDataFuture = fetchVerificationDetails();
        setCheckBoxData();
      } else if (selectedTab == 1) {
        sampleDataFuture = _fetchReceptionistData(104);
      } else if (selectedTab == 2) {
        sampleDataFuture = _fetchReceptionistData(106);
      } else if (selectedTab == 3) {
        sampleDataFuture = _fetchSearchProfileData(104);
      }
    }
  }

  Future<Response?>? _fetchSearchProfileData(var iStatus) async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String formattedFromDate = DateFormat('yyyy-MM-dd').format(fromDate);
    final jsonData = {
      "dFromDate": formattedFromDate,
      "dToDate": formattedFromDate,
      "iStatus": iStatus,
    };
    print("Request _fetchSearchProfileData: $jsonData");

    setState(() {
      isLoading = true; // Start loading
    });

    try {
      final Response? response =
          await ReceptionlistTestController().searchProfile(jsonData, token);

      if (response != null && response.statusCode == 200) {
        Verificationlistresponse verificationList =
            Verificationlistresponse.fromJson(response.data!);
        print("Response data: ${response.data}");

        setState(() {
          if (verificationList.data != null &&
              verificationList.data!.isNotEmpty) {
            showDataFlag = true;
            _TotalProfileCount = verificationList.data!.length;
          } else {
            showDataFlag = false;
            _TotalProfileCount = 0;
          }
        });
        return response;
      } else {
        print(
            "Failed to fetch data: ${response?.statusCode} - ${response?.statusMessage}");
        setState(() {
          showDataFlag = false;
          _TotalProfileCount = 0;
        });
        Utils.showToastMessage(
            "Failed to fetch profiles: ${response?.statusMessage ?? 'Unknown error'}");
      }
    } catch (e) {
      print("Exception in _fetchSearchProfileData: $e");
      setState(() {
        showDataFlag = false;
        _TotalProfileCount = 0;
      });
      Utils.showToastMessage("Error fetching profiles: $e");
    } finally {
      setState(() {
        isLoading = false; // End loading
      });
    }
    return null;
  }

  Future<void> _fetchCountDetails() async {
    LabTechnicianHomeController _controller = LabTechnicianHomeController();

    String currentDate = _getCurrentDate();
    if (await Utils.isConnected()) {
      setState(() {
        _isLoading = true;
      });
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');

      try {
        var jsonData = {
          'fromdate': currentDate,
          'todate': currentDate,
        };

        print(
            'Request Data: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
        print('Token: $token');

        var response =
            await _controller.getlabTechnicianDetails(jsonData, token);
        if (response != null) {
          print('Response Status Code: ${response.statusCode}');
          print('Response Data: ${response.data}');

          if (response.statusCode == 200) {
            _labTechnicianDetails =
                LabTechnicianDetails.fromJson(response.data);
            // Initialize database
            await AlluserdashboardcountTable.initializeDatabase();
            String responseCount = jsonEncode(_labTechnicianDetails);

            // Use only the response data in the `data` map
            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': currentDate,
              'to_date': currentDate,
              'response':
                  responseCount, // Only store response.data, not the entire response
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists = await AlluserdashboardcountTable.checkExistence(
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            print('recordExists $recordExists');

            if (recordExists) {
              // Update existing record to set `isactive` to 0
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await AlluserdashboardcountTable.update(
                  updatedData,
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              int resultInsert = await AlluserdashboardcountTable.insert(data);
              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              // Insert the new record
              int result = await AlluserdashboardcountTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }
            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData =
                await AlluserdashboardcountTable.selectAll();

            for (var record in allData) {
              print("Full record:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
            // Extract 'iTestForLevel1' from the response

            setState(() {
              _labTechnicianDetails;
              errorMessage = '';
              _workOrderCount =
                  _labTechnicianDetails?.workorder?.neww?.toInt() ?? 0;
            });
          } else {
            setState(() {
              errorMessage = 'Failed to fetch data';
            });
          }
        } else {
          setState(() {
            errorMessage = 'Response is null';
          });
        }
      } catch (e) {
        setState(() {
          errorMessage = 'An error occurred: $e';
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      showOfflinePopup(context);
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists = await AlluserdashboardcountTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, currentDate, currentDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        // Define the WHERE clause and arguments for active records
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [userId, currentDate, currentDate, '1'];

        // Fetch the record
        Map<String, dynamic>? record =
            await AlluserdashboardcountTable.getRecord(whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          String jsonString = record['response'];
          var decodedJson = jsonDecode(jsonString);
          _labTechnicianDetails = LabTechnicianDetails.fromJson(decodedJson);

          setState(() {
            _labTechnicianDetails;
            errorMessage = '';
            _workOrderCount =
                _labTechnicianDetails?.workorder?.neww?.toInt() ?? 0;
          });

          print('Data found .');
        } else {
          print("No matching active record found.");
          Utils.showToastMessage('No Data Found');
        }
      } else {
        print("No data found with the specified criteria.");
        Utils.showToastMessage('No Data Found');
      }

      if (!recordExists) {
        Utils.showToastMessage(Constant.internetConMsg);
      }
    }
  }

  Future<Response?>? _fetchReceptionistData(var iStatus) async {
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
      isLoading = true; // Start loading
    });

    try {
      final Response? response =
          await ReceptionlistTestController().getReceptionlist(jsonData, token);
      print("📥 Response Data: ${response}");
      if (response != null && response.statusCode == 200) {
        _verificationLeveltwoDetails =
            VerificationLeveltwoDetails.fromJson(response.data);
        dataverificationlist = _verificationLeveltwoDetails?.data;

        // if (iStatus == 104) {
        //   setState(() {
        //     // _totalTestCount = dataverificationlist?.length?.toInt() ?? 0;
        //     _TotalProfileCount = dataverificationlist?.length?.toInt() ?? 0;
        //     _workOrderCount = dataverificationlist?.length?.toInt() ?? 0;
        //   });
        // }

        if (iStatus == 106) {
          _TestCompleteCount = dataverificationlist?.length?.toInt() ?? 0;
        }

        if (_verificationLeveltwoDetails?.data != null &&
            (_verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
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
        isLoading = false; // End loading
      });
    }
  }

  Future<Response?>? fetchVerificationDetails() async {
    totalRecordCount = 0;
    String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';
    if (await Utils.isConnected()) {
      showDataFlag = true;
      final verificationLevel = 2;

      Map<String, dynamic> data = {
        'from_date': formattedFromDate,
        'to_date': formattedFromDate,
      };
      print('req_Param:$data');
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');
      VerificationLevelTwoController controller =
          VerificationLevelTwoController();
      try {
        final response = await controller.getVerificationLevelDetails(
            data, token, verificationLevel);

        if (response != null) {
          print('========= API RESPONSE =========');
          print('Status Code: ${response.statusCode}');
          print('Headers: ${response.headers}');
          print('Request Path: ${response.requestOptions.path}');
          print('Response Data: ${jsonEncode(response.data)}');
          print('================================');
        }
        if (response != null && response.statusCode == 200) {
          _verificationLeveltwoDetails =
              VerificationLeveltwoDetails.fromJson(response.data!);
          // Initialize database
          await PathologistDetailsTable.initializeDatabase();
          String responseCount = jsonEncode(_verificationLeveltwoDetails);

          // Use only the response data in the `data` map
          Map<String, dynamic> data = {
            'user_id': userId,
            'from_date': formattedFromDate,
            'to_date': formattedFromDate,
            'response': responseCount,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };
          bool recordExists = await PathologistDetailsTable.checkExistence(
              "user_id = ? AND from_date = ? AND to_date = ?",
              [data['user_id'], data['from_date'], data['to_date']]);

          print('recordExists $recordExists');

          if (recordExists) {
            // Update existing record to set `isactive` to 0
            Map<String, dynamic> updatedData = {
              'isactive': '0',
            };

            int result = await PathologistDetailsTable.update(
                updatedData,
                "user_id = ? AND from_date = ? AND to_date = ?",
                [data['user_id'], data['from_date'], data['to_date']]);

            int resultInsert = await PathologistDetailsTable.insert(data);
            print("Updated record, rows affected: $result");
            print("Insert record, rows affected: $resultInsert");
          } else {
            // Insert the new record
            int result = await PathologistDetailsTable.insert(data);
            print("Inserted new record, rows affected: $result");
          }

          // Fetch all records to see the updated data
          List<Map<String, dynamic>> allData =
              await PathologistDetailsTable.selectAll();

          for (var record in allData) {
            print("Full record:");
            record.forEach((key, value) {
              print('$key: $value');
            });
            print('ttt\n');
          }
          dataverificationlist = _verificationLeveltwoDetails?.data;
          totalRecordCount = dataverificationlist?.length?.toInt() ?? 0;

          if (_verificationLeveltwoDetails?.data != null &&
              (_verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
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
      } finally {}
    } else {
      showOfflinePopup(context);
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists = await PathologistDetailsTable.checkExistence(
          "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
          [userId, formattedFromDate, formattedFromDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        // Define the WHERE clause and arguments for active records
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [
          userId,
          formattedFromDate,
          formattedFromDate,
          '1'
        ];

        // Fetch the record
        Map<String, dynamic>? record =
            await PathologistDetailsTable.getRecord(whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          String jsonString = record['response'];

          var decodedJson = jsonDecode(jsonString);
          Response response = Response(
            requestOptions: RequestOptions(
                path:
                    'https://example.com'), // Provide requestOptions (you can use a dummy URL if needed)
            data:
                decodedJson, // JSON data (this will be the body of the response)
          );

          _verificationLeveltwoDetails =
              VerificationLeveltwoDetails.fromJson(decodedJson);
          dataverificationlist = _verificationLeveltwoDetails?.data;
          totalRecordCount = dataverificationlist?.length?.toInt() ?? 0;
          if (_verificationLeveltwoDetails?.data != null &&
              (_verificationLeveltwoDetails?.data?.length ?? 0) > 0) {
            setState(() {
              showDataFlag = true;
            });
          } else {
            setState(() {
              showDataFlag = false;
            });
          }

          setState(() {
            _verificationLeveltwoDetails;
          });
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
        Utils.showToastMessage(Constant.internetConMsg);
      }
    }
  }

  final LabTechnicianHomeController _controller = LabTechnicianHomeController();
  LabTechnicianDetails? _labTechnicianDetails;
  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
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
          await _controllerV.bulkTestVerification(jsonData, token);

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

            entry.isNeedCheckBox = (statusId == "7");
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
                    Navigator.of(context).pop(false);

                    bulkTestVerification();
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

  Future<void> _fetchLabTechnicianDetails() async {
    _totalTestCount = 0;
    _TestCompleteCount = 0;
    String currentDate = '${fromDate.toIso8601String().split('T')[0]}';
    if (await Utils.isConnected()) {
      setState(() {
        isLoading = true;
      });
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');
      String token = (box.read('token') ?? '');

      try {
        var jsonData = {
          'fromdate': currentDate,
          'todate': currentDate,
        };

        print(
            'Request Data: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
        print('Token: $token');

        Response? response =
            await _controller.getlabTechnicianDetails(jsonData, token);
        if (response != null) {
          print('Response Status Code: ${response.statusCode}');
          print('Response Dataaaa: ${response.data}');

          if (response.statusCode == 200) {
            _labTechnicianDetails =
                LabTechnicianDetails.fromJson(response.data);
            // Initialize database
            await LabManagerDashboardCountlistTable.initializeDatabase();
            String responseCount = jsonEncode(_labTechnicianDetails);

            // Use only the response data in the `data` map
            Map<String, dynamic> data = {
              'user_id': userId,
              'from_date': currentDate,
              'to_date': currentDate,
              'response':
                  responseCount, // Only store response.data, not the entire response
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists =
                await LabManagerDashboardCountlistTable.checkExistence(
                    "user_id = ? AND from_date = ? AND to_date = ?",
                    [data['user_id'], data['from_date'], data['to_date']]);

            print('recordExists $recordExists');

            if (recordExists) {
              // Update existing record to set `isactive` to 0
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await LabManagerDashboardCountlistTable.update(
                  updatedData,
                  "user_id = ? AND from_date = ? AND to_date = ?",
                  [data['user_id'], data['from_date'], data['to_date']]);

              int resultInsert =
                  await LabManagerDashboardCountlistTable.insert(data);
              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              // Insert the new record
              int result = await LabManagerDashboardCountlistTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }
            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData =
                await LabManagerDashboardCountlistTable.selectAll();

            for (var record in allData) {
              print("Full record:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
            int testCompletedCount =
                (_labTechnicianDetails?.tests?.completed ?? 0).toInt();
            int totalTestCount =
                (_labTechnicianDetails?.tests?.newt ?? 0).toInt();

            int profileCount =
                int.parse(_labTechnicianDetails?.profiles?.newpr ?? "0");
            setState(() {
              _labTechnicianDetails;
              _TestCompleteCount = testCompletedCount;
              _totalTestCount = totalTestCount;
              _TotalProfileCount = profileCount;
              print('Test Completed Count: $testCompletedCount');
              errorMessage = '';
            });
          } else {
            setState(() {
              errorMessage = 'Failed to fetch data';
            });
          }
        } else {
          setState(() {
            errorMessage = 'Response is null';
          });
        }
      } catch (e) {
        setState(() {
          errorMessage = 'An error occurred: $e';
        });
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      showOfflinePopup(context);
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists =
          await LabManagerDashboardCountlistTable.checkExistence(
              "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?",
              [userId, currentDate, currentDate, '1']);

      print('Record exists: $recordExists');

      if (recordExists) {
        // Define the WHERE clause and arguments for active records
        String whereClause =
            "user_id = ? AND from_date = ? AND to_date = ? AND isactive = ?";
        List<dynamic> whereArgs = [userId, currentDate, currentDate, '1'];

        // Fetch the record
        Map<String, dynamic>? record =
            await LabManagerDashboardCountlistTable.getRecord(
                whereClause, whereArgs);

        if (record != null) {
          print("Record found:");
          record.forEach((key, value) {
            print('$key: $value');
          });
          String jsonString = record['response'];
          var decodedJson = jsonDecode(jsonString);
          _labTechnicianDetails = LabTechnicianDetails.fromJson(decodedJson);
          setState(() {
            _labTechnicianDetails;
          });
          print('Data found .');
        } else {
          print("No matching active record found.");
          Utils.showToastMessage('No Data Found');
        }
      } else {
        print("No data found with the specified criteria.");
        Utils.showToastMessage('No Data Found');
      }

      if (!recordExists) {
        Utils.showToastMessage(Constant.internetConMsg);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    final ValueNotifier<List<PathologistEntry>> filteredEntries =
        ValueNotifier<List<PathologistEntry>>(entries);
    return Scaffold(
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
                    Icons.blind,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Test sample list',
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
                SizedBox(height: 10.h),
                if (selectedTab == 0)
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
                if (isBulkVerificationEnabled && selectedTab == 0)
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
                          'Do L2 Verification',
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
                SizedBox(height: 20.h), // Spacing
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCountContainer(
                      title: 'Total Test',
                      count: _totalTestCount,
                      icon: 'assets/images/icons_play.svg',
                      iconColor: Colors.blue,
                      countColor: Colors.red[900]!,
                      selected:
                          selectedTab == 1 ? true : false, // Background color
                      onTap: () {
                        // filteredEntries.value = entries; // Show all entries
                        setState(() {
                          selectedTab = 1;
                        });
                        sampleDataFuture = _fetchReceptionistData(104);
                      },
                    ),
                    _buildCountContainer(
                      title: 'Under Review',
                      count: totalRecordCount,
                      icon: 'assets/images/icons_microscope.svg',
                      iconColor: Colors.red,
                      countColor: Colors.red,
                      selected:
                          selectedTab == 0 ? true : false, // Background color
                      onTap: () {
                        //filteredEntries.value = entries.where((entry) => entry.status == 'Under Review').toList(); // Filter for Under Review
                        setState(() {
                          selectedTab = 0;
                        });
                        sampleDataFuture = fetchVerificationDetails();
                        setCheckBoxData();
                      },
                    ),
                    _buildCountContainer(
                      title: 'Test Completed',
                      count: _TestCompleteCount,
                      icon: 'assets/images/check.svg',
                      iconColor: Colors.green,
                      countColor: Colors.green,
                      selected:
                          selectedTab == 2 ? true : false, // Background color
                      onTap: () {
                        //filteredEntries.value = entries.where((entry) => entry.status == 'Test Completed').toList(); // Filter for Test Completed
                        setState(() {
                          selectedTab = 2;
                        });
                        sampleDataFuture = _fetchReceptionistData(106);
                      },
                    ),
                    _buildCountContainer(
                      title: 'Total Profile',
                      count: _TotalProfileCount,
                      icon: 'assets/images/icons_play.svg',
                      iconColor: Colors.blue,
                      countColor: Colors.blue,
                      selected:
                          selectedTab == 3 ? true : false, // Background color
                      onTap: () {
                        setState(() {
                          selectedTab = 3;
                        });
                        sampleDataFuture = _fetchSearchProfileData(104);
                      },
                    ),
                  ],
                ),
                SizedBox(height: 5.h), // Spacing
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
                              setState(() {
                                selectedTab = 0;
                              });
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
                              } else if (currentIndex.value == 3) {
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
                              // sampleDataFuture = null;
                              sampleDataFuture = fetchVerificationDetails();
                              _fetchLabTechnicianDetails();
                              sampleDataFuture = _fetchSearchProfileData(104);

                              setCheckBoxData();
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
                              setState(() {
                                selectedTab = 0;
                              });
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
                              } else if (currentIndex.value == 3) {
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
                              if (currentIndex.value == 3) {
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
                              sampleDataFuture = fetchVerificationDetails();
                              _fetchLabTechnicianDetails();
                              sampleDataFuture = _fetchSearchProfileData(104);

                              setCheckBoxData();

                              var a = '';
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                // Scrollable Text Value with Navigation Icons
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = 0;
                    });
                    _selectDate(context);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today,
                          color: Colors.blue, size: 20.sp),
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0.w),
                  child: isLoading
                      ? Center(child: CircularProgressIndicator())
                      : showDataFlag
                          ? Container(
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
                                      snapshot.data == null) {
                                    return Center(
                                        child: Text('No data available.'));
                                  } else if (selectedTab == 3) {
                                    Verificationlistresponse verificationList =
                                        Verificationlistresponse.fromJson(
                                            snapshot.data!.data);

                                    return Card(
                                      elevation: 2,
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                      shadowColor: Color(0xFFD3D3D3),
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        side: BorderSide(
                                            color: Color(0xFFD3D3D3),
                                            width: 0.5),
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                      ),
                                      child: verificationList.data != null &&
                                              verificationList.data!.isNotEmpty
                                          ? Table(
                                              border: TableBorder(
                                                left: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                right: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                top: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                bottom: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                              ),
                                              columnWidths: {
                                                0: FixedColumnWidth(90.0.w),
                                                1: FixedColumnWidth(110.0.w),
                                                2: FixedColumnWidth(75.0.w),
                                                3: FixedColumnWidth(75.0.w),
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
                                                      child: Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    15.w),
                                                        height: 60.h,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          'Patient',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    15.w),
                                                        height: 60.h,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          'Profile Name',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        height: 60.h,
                                                        alignment:
                                                            Alignment.center,
                                                        child: Text(
                                                          'Total Tests',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        height: 60.h,
                                                        alignment:
                                                            Alignment.center,
                                                        child: Text(
                                                          'Action',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                ...verificationList.data!
                                                    .asMap()
                                                    .entries
                                                    .map<TableRow>((entry) {
                                                  int index = entry.key;
                                                  var record = entry.value;
                                                  bool showCheckbox = false;

                                                  if (entry.value.iStatusID ==
                                                      "7") {
                                                    showCheckbox = true;
                                                  }
                                                  return TableRow(
                                                    decoration: BoxDecoration(
                                                      color: verificationList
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
                                                                record.sPatientName ??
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
                                                                '(${record.sPatientNo ?? 'N/A'})',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        8.sp),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ],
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
                                                                      8.h),
                                                          child: Text(
                                                            record.sProfileName ??
                                                                'N/A',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize:
                                                                    10.sp),
                                                            textAlign: TextAlign
                                                                .center,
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
                                                          child: Text(
                                                            record.aTestDetais
                                                                    ?.length
                                                                    .toString() ??
                                                                '0',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize:
                                                                    10.sp),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Container(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w),
                                                          child: IconButton(
                                                            icon: Icon(
                                                              Icons.play_circle,
                                                              size: 20.sp,
                                                              color:
                                                                  record.iStatusID ==
                                                                          '10'
                                                                      ? Colors
                                                                          .green
                                                                      : Colors
                                                                          .blue,
                                                            ),
                                                            onPressed: () {
                                                              var a = record
                                                                      .aResultApprovalActionHistory ??
                                                                  [];
                                                              if (record
                                                                      .iTestID !=
                                                                  "0") {
                                                                openDashboard(
                                                                    context,
                                                                    record);
                                                              } else {
                                                                openProfileDashboard(
                                                                    context,
                                                                    record);
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }).toList(),
                                              ],
                                            )
                                          : Center(
                                              child: Text('No record found')),
                                    );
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
                                                    record.iStatusID == "7";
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
                                        side: BorderSide(
                                            color: Color(0xFFD3D3D3),
                                            width: 0.5),
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                      ),
                                      child: verificationLeveltwoDetails.data !=
                                                  null &&
                                              verificationLeveltwoDetails
                                                  .data!.isNotEmpty
                                          ? Table(
                                              border: TableBorder(
                                                left: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                right: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                top: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                                bottom: BorderSide(
                                                    color: Colors.grey.shade200,
                                                    width: 1),
                                              ),
                                              columnWidths: {
                                                0: FixedColumnWidth(40.0.w),
                                                1: FixedColumnWidth(90.0.w),
                                                2: FixedColumnWidth(95.0.w),
                                                3: FixedColumnWidth(75.0.w),
                                                4: FixedColumnWidth(60.0.w),

                                                /* 0: FixedColumnWidth(90.0.w),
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
                                                      child: Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    15.w),
                                                        height: 60.h,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          'Patient',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    15.w),
                                                        height: 60.h,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          'Test Name',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        height: 60.h,
                                                        alignment:
                                                            Alignment.center,
                                                        child: Text(
                                                          'Sample Type',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: Container(
                                                        height: 60.h,
                                                        alignment:
                                                            Alignment.center,
                                                        child: Text(
                                                          'Action',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .blue.shade900,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 10.sp,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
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
                                                      "7") {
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
                                                                record.sPatientName ??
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
                                                                '(${record.sPatientNo ?? 'N/A'})',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        8.sp),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ],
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
                                                                      8.h),
                                                          child: Text(
                                                            record.sTestName ??
                                                                'N/A',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize:
                                                                    10.sp),
                                                            textAlign: TextAlign
                                                                .center,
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
                                                          child:
                                                              SvgPicture.asset(
                                                            imageSetSampleType(
                                                                record.sTestName ??
                                                                    ''),
                                                            height: 20,
                                                            width: 20,
                                                          ),
                                                        ),
                                                      ),
                                                      Center(
                                                        child: Container(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      12.w),
                                                          child: IconButton(
                                                            icon: Icon(
                                                              Icons.play_circle,
                                                              size: 20.sp,
                                                              color:
                                                                  record.iStatusID ==
                                                                          '10'
                                                                      ? Colors
                                                                          .green
                                                                      : Colors
                                                                          .blue,
                                                            ),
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
                                          : Center(
                                              child: Text('No record found')),
                                    );
                                  }
                                },
                              ),
                            )
                          : Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 200.h),
                                child: Text('No record found'),
                              ),
                            ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Method to build individual count containers
  Widget _buildCountContainer({
    required String title,
    required int count,
    required String icon,
    required bool selected,
    required Color iconColor,
    required Color countColor, // Parameter for count color
    required VoidCallback onTap, // Added onTap callback
  }) {
    return GestureDetector(
      onTap: onTap, // Trigger the onTap callback
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shadowColor: Color(0xFFD3D3D3),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
          width: 85.w,
          height: 70.h,
          /* decoration: BoxDecoration(
            color: selected?Colors.lightBlue[200]:Colors.lightBlue[50],
            borderRadius: BorderRadius.circular(2.0),
            border: Border.all(color: Colors.blue, width: 1.5.w),
          ),*/
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 8.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center, // Center the row
                children: [
                  //SizedBox(width: 5.w), // Fixed space on the left
                  Expanded(
                    child: Center(
                      child: Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: countColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 5.w), // Space between count and icon
                  /*Icon(
                    icon,
                    color: iconColor,
                    size: 20.sp,
                  ),*/
                  Container(
                    //height: 50.h,
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      icon,
                      width: 15.w,
                      height: 15.h,
                      color: iconColor,
                    ),
                  ),
                  SizedBox(width: 15.w), // Fixed space on the right
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openProfileDashboard(BuildContext context, var record) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => ProfileVerificationscreen(
        dataVrificationTwo: record!,
        lstDataVrificationTwo: [],
        bypass_verification: "0",
        no_of_levels: "2",
      ),
    ));
    print('MyHomePage result: $result');
    if (result == 1) {
      setState(() {
        // Reload based on current tab
        if (selectedTab == 0) {
          sampleDataFuture = fetchVerificationDetails();
          setCheckBoxData();
        } else if (selectedTab == 1) {
          sampleDataFuture = _fetchReceptionistData(104);
        } else if (selectedTab == 2) {
          sampleDataFuture = _fetchReceptionistData(106);
        } else if (selectedTab == 3) {
          sampleDataFuture = _fetchSearchProfileData(104);
        }

        showDataFlag = false; // Optional: force refresh UI
      });
    }
  }

  void openDashboard(BuildContext context, var record) async {
    setState(() {
      selectedTab = 0;
    });
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (context) => PathologistReviewScreen(
        dataVrificationTwo: record,
        lstDataVrificationTwo: dataverificationlist ?? [],
      ),
    ));
    print('MyHomePage openLogin result: $result');
    if (result == 1) {
      setState(() {
        if (selectedTab == 0) {
          sampleDataFuture = fetchVerificationDetails();
          setCheckBoxData();
        } else if (selectedTab == 1) {
          sampleDataFuture = _fetchReceptionistData(104);
        } else if (selectedTab == 2) {
          sampleDataFuture = _fetchReceptionistData(106);
        } else if (selectedTab == 3) {
          sampleDataFuture = _fetchSearchProfileData(104);
        }
      });
    }
  }
}

class PathologistEntry {
  final String patientID;
  final String name;
  final String sampleTypeIcon;
  final String sampleCollectedIcon;
  final String statusIcon;
  final String status;
  final int id;
  final Color colors;
  final double sliderValue;

  PathologistEntry(
      this.patientID,
      this.name,
      this.sampleTypeIcon,
      this.sampleCollectedIcon,
      this.statusIcon,
      this.status,
      this.id,
      this.colors,
      this.sliderValue);
}
