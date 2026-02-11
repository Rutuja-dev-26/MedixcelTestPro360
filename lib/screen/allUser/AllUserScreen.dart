import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/labManager/LabManagerDashboardCount.dart';
import 'package:medixcel_test_pro360/model/labTechnician/lab_technitian_class.dart';
import 'package:medixcel_test_pro360/screen/AllUser/AccessionList.dart';
import 'package:medixcel_test_pro360/screen/AllUser/CollectionList.dart';
import 'package:medixcel_test_pro360/screen/allUser/ProfileListScreen.dart';
import 'package:medixcel_test_pro360/screen/allUser/WorkorderList.dart';
import 'package:medixcel_test_pro360/screen/workorder/work_order_list.dart';
import 'package:medixcel_test_pro360/widget/offline_popup.dart';

import '../../Database/AllUser/AllUserDashboardCountDB.dart';
import '../../Database/AllUser/AllUserRFVDB.dart';
import '../../Database/AllUser/WorkflowStagesDB.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/all_user_home_controller.dart';
import '../../controller/daily_report_controller.dart';
import '../../controller/lab_technitian_controller.dart';
import '../../controller/sample_collection_controller.dart';
import '../../model/allUserHomeScreenDashboard/ReadyForVerificationClass.dart';
import '../../model/dailyReport/WorkflowStages.dart';
import '../../model/sample_collection/sample_collection_data.dart';
import '../lab_technicians/lab_technician_profile.dart';
import '../notification/notification_screen.dart';
import 'DashBoardScreen.dart';
import 'VerificationList.dart';

class Alluserscreen extends StatefulWidget {
  const Alluserscreen({super.key});

  @override
  State<Alluserscreen> createState() => _AlluserscreenState();
}

class _AlluserscreenState extends State<Alluserscreen> {
  AllUserHomeController readyForVerificationController =
  AllUserHomeController();
  bool _isLoading = false;
  LabTechnicianDetails? _labTechnicianDetails;
  int workOrderCount = 0;
  int accessionCount = 0;
  int collectionCount = 0;
  int verificationCount = 0;
  int TotalProfileCount = 0;

  String _errorMessage = '';
  String? bypassVerification;
  String? nooflevels;

  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
  }
  Future<void> fetchWorkflowStages() async {
    final DailyReportController _reportController = DailyReportController();
    bool isLoading = false;

    setState(() {
      isLoading = true;
    });

    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        var response = await _reportController.getWorkflowStages(token);
        if (response != null) {

          WorkflowStages workflowStagesData =
          workflowStagesFromJson(jsonEncode(response.data));

          try {
            await WorkflowstagesTable.initializeDatabase();

            String response = jsonEncode(workflowStagesData);

            Map<String, dynamic> data = {
              'user_id': userId,
              'response': response,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            bool recordExists = await WorkflowstagesTable.checkExistence(
                "user_id = ? AND isactive = ?", [userId, 1]);

            print('recordExists $recordExists');

            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await WorkflowstagesTable.update(
                  updatedData,
                  "user_id = ? AND isactive = ?",
                  [userId, 1]);

              int resultInsert = await WorkflowstagesTable.insert(data);

              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              int result = await WorkflowstagesTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }

            List<Map<String, dynamic>> allData =
            await WorkflowstagesTable.selectAll();

            for (var record in allData) {
              print("Full record  WorkflowstagesTable:");
              record.forEach((key, value) {
                print('$key: $value');
              });

              print('ttt\n');
            }
          } catch (e) {
            print(e);
          }


          print("workflowStages:$response");
        } else {
          print("Failed to load BillingReport details.");
        }
      } catch (error) {
        print("Error fetching BillingReport details: $error");
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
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
            bool recordExists =
            await AlluserdashboardcountTable.checkExistence(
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

              int resultInsert =
              await AlluserdashboardcountTable.insert(data);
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
              _errorMessage = '';
              workOrderCount =
                  _labTechnicianDetails?.workorder?.neww?.toInt() ?? 0;
              accessionCount =
                  (_labTechnicianDetails?.samples?.iAvailableToAssign ?? 0)
                      .toInt();
              /*collectionCount =
                  (_labTechnicianDetails?.samples?.collected ?? 0).toInt();*/
              verificationCount =
                  (_labTechnicianDetails?.tests?.iTestVerificationForSuperUser ??
                      0)
                      .toInt();
              TotalProfileCount = int.parse(_labTechnicianDetails?.profiles?.newpr ?? "0");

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
    } else {
      showOfflinePopup(context);
      // Retrieve stored user ID
      final box = GetStorage();
      String userId = (box.read('iUserTypeId') ?? '');

      // Check if a record with the same user_id, from_date, and to_date already exists
      bool recordExists =
      await AlluserdashboardcountTable.checkExistence(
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
        await AlluserdashboardcountTable.getRecord(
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
            _errorMessage = '';
            workOrderCount =
                _labTechnicianDetails?.workorder?.neww?.toInt() ?? 0;
            accessionCount =
                (_labTechnicianDetails?.samples?.iAvailableToAssign ?? 0)
                    .toInt();
            /*collectionCount =
                (_labTechnicianDetails?.samples?.collected ?? 0).toInt();*/
            verificationCount =
                (_labTechnicianDetails?.tests?.iTestForReadyForVerification ??
                    0)
                    .toInt();
            TotalProfileCount = int.parse(_labTechnicianDetails?.profiles?.newpr ?? "0");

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

  Future<void> readyForVerification() async {

    final box = GetStorage();

    String userId = (box.read('iUserTypeId') ?? '');
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      try {


        var response =
        await readyForVerificationController.readyForVerification(token);

        if (response != null && response.data != null) {
          print("Response data: ${response.data}");
          ReadyForVerification readyForVerification =
          ReadyForVerification.fromJson(response.data);

          try {

            // Initialize database
            await AlluserrfvTable.initializeDatabase();

            String responseSave = jsonEncode(response.data);

            String nol = readyForVerification.data!.noOfLevels!;
            String bpv = readyForVerification.data!.bypassVerification!;

            // Use only the response data in the `data` map
            Map<String, dynamic> data = {
              'user_id': userId,
              'by_pass_verification': bpv,
              'no_of_levels': nol,
              'response': responseSave,
              // Only store response.data, not the entire responsei
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            // Check if a record with the same user_id, from_date, and to_date already exists
            bool recordExists =
            await AlluserrfvTable.checkExistence(
                "user_id = ? AND isactive = ?",
                [userId, 1]);

            print('recordExists $recordExists');

            if (recordExists) {
              // Update existing record to set `isactive` to 0
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await AlluserrfvTable.update(
                  updatedData,
                  "user_id = ? AND isactive = ?",
                  [userId, 1]);

              int resultInsert =
              await AlluserrfvTable.insert(data);
              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              // Insert the new record
              int result = await AlluserrfvTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }
            // Fetch all records to see the updated data
            List<Map<String, dynamic>> allData =
            await AlluserrfvTable.selectAll();

            for (var record in allData) {
              print("Full record AlluserrfvTable:");
              record.forEach((key, value) {
                print('$key: $value');
              });
              print('ttt\n');
            }
            // Extract 'iTestForLevel1' from the response

          }
          catch(e){
          }

          setState(() {
            bypassVerification = readyForVerification.data!.bypassVerification!;
            nooflevels = readyForVerification.data!.noOfLevels!;
          });
        } else {
          print("Failed to get valid response.");
        }
      } catch (error) {
        print("Error: $error");
      }
    }
    else {

      try {
        bool recordExists =
        await AlluserrfvTable.checkExistence(
            "user_id = ? AND isactive = ?",
            [userId, '1']);

        print('Record exists: $recordExists');

        if (recordExists) {
          String whereClause =
              "user_id = ? AND isactive = ?";
          List<dynamic> whereArgs = [userId, '1'];

          Map<String, dynamic>? record =
          await AlluserrfvTable.getRecord(
              whereClause, whereArgs);

          if (record != null) {
            print("Record found:");
            record.forEach((key, value) {
              print('$key: $value');
            });
            String bpv = record['by_pass_verification'];
            String nol = record['no_of_levels'];


            setState(() {
              bypassVerification = bpv;
              nooflevels = nol;
            });
          }
        }
        if (!recordExists) {
          Utils.showToastMessage(Constant.internetConMsg);
        }
      }
      catch(e){

      }
    }
  }
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    setState(() {
      isLoading = true;
    });

    await fetchWorkflowStages();
    await _fetchCountDetails();
    await readyForVerification();
    await fetchSampleCollectionData();

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
      loadData();
    });

  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: isLoading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
            onRefresh: _onRefresh,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                          child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: _buildContainer("Workorder", workOrderCount)),
                        /*SizedBox(width: 2),
                        Expanded(child: _buildContainer("Collection", collectionCount)),
                        SizedBox(width: 2),
                        Expanded(child: _buildContainer("Accession", accessionCount)),
                        SizedBox(width: 2),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [*/
                        SizedBox(width: 2),
                        Expanded(child:_buildContainer("Verification Test", verificationCount)),
                        SizedBox(width: 2),
                        Expanded(child:_buildContainer("Verification Profile", TotalProfileCount)),
                        //Expanded(child: Container(),),
                        //SizedBox(width: 2),
                      ],
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => Dashboardscreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Dashboard',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 16.sp,
                          ),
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

  Widget _buildContainer(String title, int count) {
    Map<String, Color> titleColors = {
      "Workorder": Colors.green,
      "Accession": Colors.orange,
      "Collection": Colors.purple,
      "Verification Profile": Colors.indigo,
      "Verification Test": Colors.red,
    };

    return GestureDetector(
      onTap: () {
        print("$title clicked!");
        if (title == "Workorder") {

          openList(context,1);
          /* Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => WorkOrderList()));

          */
        }
        if (title == "Collection") {
          openList(context,3);
/*
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => Collectionlist()));

 */
        }
        if (title == "Accession") {
          openList(context,2);
/*
          Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => AccessionListScreen()));

 */
        }
        if (title == "Verification Test") {

          openList(context,4);
/*
          print(
              'bypassVerification ${bypassVerification} && no_of_levels=${nooflevels}');
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => Verificationlist(
                    bypass_verification: bypassVerification ?? "0",
                    no_of_levels: nooflevels ?? "",
                  )));

 */
        }
        if (title == "Verification Profile") {

          openList(context,5);
/*
          print(
              'bypassVerification ${bypassVerification} && no_of_levels=${nooflevels}');
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => Verificationlist(
                    bypass_verification: bypassVerification ?? "0",
                    no_of_levels: nooflevels ?? "",
                  )));

 */
        }
      },
      child: Card(
        elevation: 1,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shadowColor: Color(0xFFD3D3D3),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
          height: 110.h,
          padding: EdgeInsets.all(10.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 5.h),
              Container(
                height: 2.h,
                width: title.length * 8.sp,
                color: Colors.blue,
                margin: EdgeInsets.only(top: 2.h),
              ),
              SizedBox(height: 8.h),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: titleColors[title] ??
                      Colors.black, // Assign color based on title
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  void openList(BuildContext context, int pageNo) async {
    bool shouldRefresh = false;

    if (pageNo == 1) {
      final result1 = await Navigator.of(context)
          .push<int>(MaterialPageRoute(builder: (context) => WorkOrderList()));
      shouldRefresh = result1 == 1;
    }

    if (pageNo == 2) {
      final result2 = await Navigator.of(context)
          .push<int>(MaterialPageRoute(builder: (context) => AccessionListScreen()));
      shouldRefresh = result2 == 1;
    }

    if (pageNo == 3) {
      final result3 = await Navigator.of(context)
          .push<int>(MaterialPageRoute(builder: (context) => Collectionlist()));
      shouldRefresh = result3 == 1;
    }

    if (pageNo == 4) {
      final result4 = await Navigator.of(context).push<int>(MaterialPageRoute(
          builder: (context) => Verificationlist(
            bypass_verification: bypassVerification ?? "0",
            no_of_levels: nooflevels ?? "",
          )));
      shouldRefresh = result4 == 1;
    }
    if (pageNo == 5) {
      final result5 = await Navigator.of(context).push<int>(MaterialPageRoute(
          builder: (context) => Profilelistscreen()));
      shouldRefresh = result5 == 1;
    }

    if (shouldRefresh) {
      setState(() {
        isLoading = true;
      });

      await _fetchCountDetails();
      await fetchSampleCollectionData();

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchSampleCollectionData() async {


    if (await Utils.isConnected()) {

      print("called collectionCount");
      DateTime fromDate = DateTime.now();
      // var dd= fromDate.subtract(Duration(days: 2));
      String formattedFromDate = '${fromDate.toIso8601String().split('T')[0]}';


      Map<String, dynamic> data = {
        "fromdate": formattedFromDate,
        "token": "QOZYCbpzFf"
      };

      final box = GetStorage();
      String token = (box.read('token') ?? '');
      String userId = (box.read('iUserTypeId') ?? '');

      sampleCollectionController searchPatientController = sampleCollectionController();

      try {
        final response =
        await searchPatientController.getSuperuserSampleCollectionData(data, token);

        print(response);
        if (response != null && response.statusCode == 200) {
          // Check if the data exists
          SampleCollectionData sampleCollectionData =
          SampleCollectionData.fromJson(response.data!);

          if (sampleCollectionData.data != null && sampleCollectionData.data!.isNotEmpty) {


            setState(() {
              collectionCount = sampleCollectionData.data!.length;
            });
            print("collectionCount $collectionCount");

          } else {
            setState(() {
              collectionCount = sampleCollectionData.data!.length;
            });
          }
        } else {
          /*String errorMessage =
              response?.data['message'] ?? 'Invalid response from server';
          Utils.showToastMessage(errorMessage);*/
        }
      } catch (e) {
        // Utils.showToastMessage('Error occurred: ${e.toString()}');
      } finally {

      }
    } else {

    }
  }

}
