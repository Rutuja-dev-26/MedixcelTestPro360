import 'dart:convert';
import 'package:medixcel_test_pro360/controller/autosync.dart';
import 'package:medixcel_test_pro360/screen/allUser/OfflineVerificationList.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/OfflineRFVDetails.dart';
import 'package:medixcel_test_pro360/screen/phlebotomist/OfflinePhlebotomistWorkorderList.dart';
import 'package:medixcel_test_pro360/screen/receptionists/OfflineRejectedWorkorderListAssignToPhlebotomist.dart';
import 'package:medixcel_test_pro360/screen/receptionists/add_workorder.dart';
import 'package:medixcel_test_pro360/screen/workorder/offlineAddedDoctorData.dart';
import '../../model/lab_manager/verification_leveltwo_details.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/LevelOneRequestSaveData.dart';
import 'package:medixcel_test_pro360/Database/LabTechnician/sample_accession_viewdetails_table.dart';
import 'package:medixcel_test_pro360/Database/Phlebotomist/TestDetailsRequestDB.dart';
import 'package:medixcel_test_pro360/Database/Workorder/SaveWorkorderRequestDB.dart';
import 'package:medixcel_test_pro360/common/constant.dart';
import 'package:medixcel_test_pro360/controller/add_patient_controller.dart';
import 'package:medixcel_test_pro360/controller/lab_technitian_controller.dart';
import 'package:medixcel_test_pro360/controller/sample_collection_controller.dart';
import 'package:medixcel_test_pro360/model/labTechnician/available_samples.dart';
import 'package:medixcel_test_pro360/model/labTechnician/submit_test_verification.dart';
import 'package:medixcel_test_pro360/model/labTechnician/verification_leveltwo_details.dart';
import 'package:medixcel_test_pro360/model/sample_collection/sample_collection_data.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/LevelOneOfflineData.dart';
import 'package:medixcel_test_pro360/screen/lab_technicians/view_save_sample_collection_offlinedata.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import 'package:medixcel_test_pro360/screen/offline_phlebotomist_request_data.dart';
import 'package:medixcel_test_pro360/screen/pathologist/view_save_pathologist_details.dart';
import 'package:medixcel_test_pro360/screen/patient/view_offline_added_patient.dart';
import 'package:medixcel_test_pro360/screen/workorder/OfflineWorkOrderData.dart';
import 'package:medixcel_test_pro360/screen/workorder/ViewOfflineWorkorderDetails.dart';

import 'Database/AddDoctor/add_doctor_offline_details _table.dart';
import 'Database/AddPatient/add_patient_offline_details_table.dart';
import 'Database/AllUser/SaveLabParameterDB.dart';
import 'Database/AllUser/VerificationDataSaveDB.dart';
import 'Database/LabTechnician/SaveRFVData.dart';
import 'Database/Workorder/AcceptRejectWorkorder.dart';
import 'Database/Workorder/AssignPhlebotomistToRejectedWO.dart';
import 'Database/Workorder/WorkorderDropdown.dart';
import 'Database/labManager/Pathologist_review_offline_details.dart';
import 'common/utils.dart';
import 'controller/VerificationLevelTwoController.dart';
import 'controller/add_doctor_controller.dart';
import 'controller/ready_for_verification_controller.dart';
import 'controller/workorder_controller.dart';
import 'model/addPatient/add_patient.dart';
import 'model/labTechnician/ready_for_verification_class.dart';
import 'model/workorder/AddDoctor.dart';
import 'model/workorder/ReferralDoctor.dart';
import 'package:dio/dio.dart' as dio;

class offlineScreenMenu {
  final String title;
  final int menuId;
  offlineScreenMenu(this.menuId, this.title);
}

class OfflineScreen extends StatefulWidget {
  @override
  _OfflineScreenState createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  final box = GetStorage();
  String iUserTypeId = "";
  int syncSampleAccession = 0;
  int unsyncSampleAccession = 0;
  int syncTestLevelOne = 0;
  int unsyncTestLevelOne = 0;
  int syncPhlebotomist = 0;
  int unsyncPhlebotomist = 0;
  int syncTestLevelTwo = 0;
  int unsyncTestLevelTwo = 0;
  int syncAddedPatient = 0;
  int unsyncAddedPatient = 0;
  int syncAddedWorkOrder = 0;
  int unsyncAddedWorkOrder = 0;
  int syncAccRejWO = 0;
  int unsyncAccRejWO = 0;
  int syncRejectedWO = 0;
  int unsyncRejectedWO = 0;
  int syncDoctor = 0;
  int unsyncDoctor = 0;
  int syncVerification = 0;
  int unsyncVerification = 0;
  int syncRFVerification = 0;
  int unsyncRFVerification = 0;
  List<offlineScreenMenu> menuList = [
    offlineScreenMenu(1, "Patient"),
    offlineScreenMenu(2, "Work order"),
    offlineScreenMenu(3, "Sample Collection"),
    offlineScreenMenu(4, "Sample Accession"),
    //offlineScreenMenu(5, "Test Level 1"),
    //offlineScreenMenu(6, "Test Level 2"),
    //offlineScreenMenu(7, "Workorder List"),

    //offlineScreenMenu(8, "Rejected Workorder"),
    offlineScreenMenu(9, "Doctor"),
    //offlineScreenMenu(10, "Verification"),
  ];
  void _onLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: new Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                new CircularProgressIndicator(),
                SizedBox(
                  width: 10,
                ),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _getDetails();
    iUserTypeId = (box.read('iUserTypeId') ?? '');

    if (iUserTypeId == "12" || iUserTypeId == "5") {
      menuList.insert(5, offlineScreenMenu(8, "Rejected Workorder"));
    }

    if (iUserTypeId == "7") {
      menuList.insert(5, offlineScreenMenu(11, "Ready For Verification"));

      menuList.insert(6, offlineScreenMenu(5, "Test Level 1"));
    }

    if (iUserTypeId == "6") {
      menuList.insert(5, offlineScreenMenu(6, "Test Level 2"));
    }

    if (iUserTypeId == "31") {
      menuList.insert(5, offlineScreenMenu(10, "Verification"));
    }
  }

  bool _isLoading = true;
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _getDetails();
  }

  Future<void> _getDetails() async {
    final box = GetStorage();
    String userId = box.read('iUserTypeId') ?? '';

    try {
      List<Map<String, dynamic>> resultsyncRFVerification =
      await SaverfvdataTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncRFVerification = resultsyncRFVerification.length;
      });
    } catch (e) {
      print("Error fetching syncRFVerification: $e");
    }
    try {
      List<Map<String, dynamic>> resultunsyncRFVerification =
      await SaverfvdataTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncRFVerification = resultunsyncRFVerification.length;
      });
    } catch (e) {
      print("Error fetching unsyncRFVerification: $e");
      print('print count');
    }

    try {
      List<Map<String, dynamic>> resultsyncVerification =
      await VerificationdatasaveTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncVerification = resultsyncVerification.length;
      });
    } catch (e) {
      print("Error fetching resultsyncVerification: $e");
    }
    try {
      List<Map<String, dynamic>> resultsunsyncVerification =
      await VerificationdatasaveTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncVerification = resultsunsyncVerification.length;
      });
    } catch (e) {
      print("Error fetching unsyncVerification: $e");
      print('print count');
    }
    try {
      List<Map<String, dynamic>> resultsUnsyncDoctor =
      await AddDoctorOfflineDetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncDoctor = resultsUnsyncDoctor.length;
      });
    } catch (e) {
      print("Error fetching Unsync Doctor: $e");
    }
    try {
      List<Map<String, dynamic>> resultsSyncDoctor =
      await AddDoctorOfflineDetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncDoctor = resultsSyncDoctor.length;
      });
    } catch (e) {
      print("Error fetching sync Doctor: $e");
      print('print count');
    }
    try {
      List<Map<String, dynamic>> resultsUnsyncSA =
      await SampleAccessionViewdetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncSampleAccession = resultsUnsyncSA.length;
      });
    } catch (e) {
      print("Error fetching Unsync Sample Accession: $e");
    }
    try {
      List<Map<String, dynamic>> resultsUnsyncAP =
      await AddPatientOfflineDetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncAddedPatient = resultsUnsyncAP.length;
      });
    } catch (e) {
      print("Error fetching Unsync Add Patient: $e");
    }
    try {
      List<Map<String, dynamic>> resultsUnsyncPD =
      await PathologistReviewDetailsRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncTestLevelTwo = resultsUnsyncPD.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsUnsync =
      await TestDetailsRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncPhlebotomist = resultsUnsync.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsUnsyncWO =
      await WorkorderRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncAddedWorkOrder = resultsUnsyncWO.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsUnsyncLO =
      await LevelOneSaveRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncTestLevelOne = resultsUnsyncLO.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsSyncSA =
      await SampleAccessionViewdetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncSampleAccession = resultsSyncSA.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsSyncAP =
      await AddPatientOfflineDetailsTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncAddedPatient = resultsSyncAP.length;
        // unsyncAddedPatient = 3;
      });
    } catch (e) {
      print('print count');
    }
    try {
      List<Map<String, dynamic>> resultsSyncPD =
      await PathologistReviewDetailsRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncTestLevelTwo = resultsSyncPD.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsSync =
      await TestDetailsRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncPhlebotomist = resultsSync.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultsSyncWO =
      await WorkorderRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncAddedWorkOrder = resultsSyncWO.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultSyncLO =
      await LevelOneSaveRequestTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncTestLevelOne = resultSyncLO.length;
      });
    } catch (e) {}

    try {
      List<Map<String, dynamic>> resultsSyncAccRejWO =
      await AcceptRejectWorkorderTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '0'],
      );
      setState(() {
        syncAccRejWO = resultsSyncAccRejWO.length;
      });
    } catch (e) {}
    try {
      List<Map<String, dynamic>> resultUnSyncAccRejWO =
      await AcceptRejectWorkorderTable.fetchRecords(
        'user_id = ? AND isactive = ?',
        [userId, '1'],
      );
      setState(() {
        unsyncAccRejWO = resultUnSyncAccRejWO.length;
      });
    } catch (e) {}

    if (iUserTypeId == "12") {
      //phlebo
      try {
        List<Map<String, dynamic>> resultsSyncAccRejWO =
        await AcceptRejectWorkorderTable.fetchRecords(
          'isactive = ?',
          ['0'],
        );
        setState(() {
          syncRejectedWO = resultsSyncAccRejWO.length;
        });
      } catch (e) {}
      try {
        List<Map<String, dynamic>> resultUnSyncAccRejWO =
        await AcceptRejectWorkorderTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        setState(() {
          unsyncRejectedWO = resultUnSyncAccRejWO.length;
        });
      } catch (e) {}
    }
    if (iUserTypeId == "5") {
      //recep

      try {
        List<Map<String, dynamic>> resultsSyncRejectedWO =
        await AssignPhlebotomistToRejectedWOTable.fetchRecords(
          'user_id = ? AND isactive = ?',
          [userId, '0'],
        );
        setState(() {
          syncRejectedWO = resultsSyncRejectedWO.length;
        });
      } catch (e) {}
      try {
        List<Map<String, dynamic>> resultUnSyncRejectedWO =
        await AssignPhlebotomistToRejectedWOTable.fetchRecords(
          'user_id = ? AND isactive = ?',
          [userId, '1'],
        );
        setState(() {
          unsyncRejectedWO = resultUnSyncRejectedWO.length;
        });
      } catch (e) {}
    }
  }

  List<int> getCount(String mainTitle) {
    switch (mainTitle) {
      case 'Patient':
        return [syncAddedPatient, unsyncAddedPatient];
      case 'Work order':
        return [syncAddedWorkOrder, unsyncAddedWorkOrder];
      case 'Sample Collection':
        return [syncPhlebotomist, unsyncPhlebotomist];
      case 'Sample Accession':
        return [syncSampleAccession, unsyncSampleAccession];
      case 'Test Level 1':
        return [syncTestLevelOne, unsyncTestLevelOne];
      case 'Test Level 2':
        return [syncTestLevelTwo, unsyncTestLevelTwo];
    /* case 'Workorder List':
        return [syncAccRejWO, unsyncAccRejWO];

      */
      case 'Rejected Workorder':
        return [syncRejectedWO, unsyncRejectedWO];
      case 'Doctor':
        return [syncDoctor, unsyncDoctor];
      case 'Verification':
        return [syncVerification, unsyncVerification];
      case 'Ready For Verification':
        return [syncRFVerification, unsyncRFVerification];
      default:
        return [0, 0];
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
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
                    Icons.sync,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Offline Data',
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
          child: Padding(
            padding: EdgeInsets.all(20),
            child: GridView.builder(
              itemCount: menuList.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: (1 / .8),
                crossAxisSpacing: 5,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                return buildPatientContainer(
                  mainTitle: menuList[index].title,
                  subTitles: ['Sync', 'Unsync'],
                  counts: getCount(menuList[index].title),
                  width: 180.w,
                  height: 150.h,
                  colorCount: [Colors.green, Colors.red],
                  onTap: () => openScreen(menuList[index].menuId),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void openScreen(int menId) {
    if (menId == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ViewAddPatientDetailsScreen(),
          // OfflinePhlebotomistRequestTestData(),
        ),
      );
    } else if (menId == 2) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => OfflineWorkOrderData(),
        ),
      );
    } else if (menId == 3) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => OfflinePhlebotomistRequestTestData(),
        ),
      );
    } else if (menId == 4) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => ViewSaveSampleDetailsScreen()),
      );
    } else if (menId == 5) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LevelOneTestData(),
        ),
      );
    } else if (menId == 6) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => ViewSavePathologistDetailsScreen()),
      );
    } /* else if (menId == 7) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => OfflinePhlebotomistWorkorderList()),
      );
    } */
    else if (menId == 8) {
      if (iUserTypeId == "12") {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => OfflinePhlebotomistWorkorderList()),
        );
      }
      if (iUserTypeId == "5") {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => OfflineRejectedWorkorderList()),
        );
      }
    } else if (menId == 9) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => ViewAddDoctorDetailsScreen()),
      );
    } else if (menId == 10) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => Offlineverificationlist()),
      );
    } else if (menId == 11) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => OfflinerfvdetailsScreen()),
      );
    }
  }

  Widget buildPatientContainer({
    required String mainTitle,
    required List<String> subTitles,
    required List<int> counts,
    required double width,
    required double height,
    required List<Color> colorCount,
    required VoidCallback onTap,
  }) {
    double leftPadding;
    double rightPadding;

    switch (subTitles.length) {
      case 2:
        leftPadding = 4.0;
        rightPadding = 18.0;
        break;
      case 3:
        leftPadding = 4.0;
        rightPadding = 10.0;
        break;
      case 4:
        leftPadding = 4.0;
        rightPadding = 6.0;
        break;
      default:
        leftPadding = 4.0;
        rightPadding = 16.0;
        break;
    }

    return GestureDetector(
      onTap: onTap,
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
          width: width,
          height: height,
          /*decoration: BoxDecoration(
            color: Colors.lightBlue[50],
            borderRadius: BorderRadius.circular(5.0),
            border: Border.all(color: Colors.blue, width: 1.5.w),
          ),*/
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mainTitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Container(
                      height: 2.h,
                      width: mainTitle.length * 8.sp,
                      color: Colors.blue,
                      margin: EdgeInsets.only(top: 2.h),
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(subTitles.length, (index) {
                        return Padding(
                          padding: EdgeInsets.only(
                              left: leftPadding, right: rightPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subTitles[index],
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.black,
                                ),
                              ),
                              Container(
                                height: 1.h,
                                width: subTitles[index].length * 7.sp,
                                color: Colors.black,
                                margin: EdgeInsets.only(top: 2.h),
                              ),
                              SizedBox(height: 2.h),
                              Center(
                                child: Text(
                                  // getCount(mainTitle),
                                  counts[index].toString(),
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: colorCount[index],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    GestureDetector(
                      onTap: onTap,
                      child: Text(
                        "View Details",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    sync(mainTitle);
                  },
                  child: Icon(
                    Icons.sync,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void sync(String mainTitle) {
    switch (mainTitle) {
      case 'Patient':
        _saveOfflinePatientDetail();
        break;
      case 'Work order':
        saveOfflineDataWO();
        break;
      case 'Sample Collection':
        saveOfflineDataSampleCollection();
        break;
      case 'Sample Accession':
        _saveOfflineSampleDetail();
        break;
      case 'Test Level 1':
        saveOfflineData();
        break;
      case 'Test Level 2':
        saveOfflinePathologistDetail();
        break;
    /*
      case 'Workorder List':
        saveAcceptRejectWODetail();
        break;
        */
      case 'Rejected Workorder':
        if (iUserTypeId == "12") {
          //phlebo
          saveAcceptRejectWODetail();
        }
        if (iUserTypeId == "5") {
          //recep
          saveRejectWODetail();
        }
        break;
      case 'Doctor':
        _saveOfflineDoctorDetails();
        break;
      case 'Verification':
        _saveOfflineVerificationDetails();
        break;
      case 'Ready For Verification':
        _saveOfflineRFVerificationDetails();
        break;
      default:
        break;
    }
  }

  Future<String> _generateNewDoctorId() async {
    // Ensure the database is initialized first
    await AddDoctorOfflineDetailsTable.initializeDatabase();

    // Get the last patient ID from the database
    int lastId = await AddDoctorOfflineDetailsTable.getLastPatientId() ?? 0;

    // Increment the last ID by 1 to generate the new patient ID
    int nextIdNumber = lastId + 1;
    String newDoctorId = '000${nextIdNumber.toString()}';

    // Print the generated patient ID
    print('Generated new Doctor ID: $newDoctorId');

    return newDoctorId;
  }

  AddDoctor? addDoctor;
  TextEditingController fnameController = TextEditingController();
  TextEditingController mnameController = TextEditingController();
  TextEditingController lnameController = TextEditingController();
  TextEditingController degreeController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final AddDoctorController _controller = AddDoctorController();
  List<ReferralDr> doctors = [];
  ReferralDoctor referralDoctor = ReferralDoctor();
  Future<void> _fetchReferralDrDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '',
          'page': '1',
          'limit': '20'
        };

        final response =
        await workorderController.getReferralDrDetails(jsonData, token);

        if (response != null && response.statusCode == 200) {
          setState(() {
            referralDoctor = ReferralDoctor.fromJson(response.data);

            // Convert API data to ReferralDr list
            doctors = referralDoctor.data
                ?.map((doc) => ReferralDr(
              iReferralID: doc.iReferralID ?? '',
              sReferralTitle: doc.sReferralTitle ?? '',
              sReferralName: doc.sReferralName ?? '',
            ))
                .toList() ??
                [];
          });
        } else {
          print('Error: ${response?.statusCode} ${response?.data}');
        }
      } catch (e) {
        print('Error fetching referral doctors: $e');
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        List<ReferralDr> offlineDoctors = [];

        for (var result in results) {
          if (result.containsKey('refferal_dr_response')) {
            var response = jsonDecode(result['refferal_dr_response']);

            List<dynamic> dataList = response['data'];
            for (var item in dataList) {
              ReferralDr data = ReferralDr.fromJson(item);
              offlineDoctors.add(data);
            }
          }
        }

        // Append offline doctors to the main list
        setState(() {
          doctors = [...doctors, ...offlineDoctors];
        });
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  Future<void> _saveOfflineRFVerificationDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');
    List<Offlinerfvdetails> offlineDataList = [];

    if (await Utils.isConnected()) {
      _onLoading();

      try {
        List<Map<String, dynamic>> results =
        await SaverfvdataTable.fetchRecords(
            'user_id = ? AND isactive = ?', [userId, 1]);

        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);

          offlineDataList.add(
            Offlinerfvdetails(
                Saverfvdata_id: row['Saverfvdata_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                data: data,
                isactive: row['isactive']),
          );
        }

        setState(() {
          offlineDataList;
        });

        for (var offlineData in offlineDataList) {
          try {
            String schedule_id = offlineData.schedule_id;

            if (await Utils.isConnected()) {
              if (offlineData.request != "" || offlineData.request.isNotEmpty) {
                try {
                  final requestParamter = jsonDecode(offlineData.request);

                  ReadyForVerificationController _controller =
                  ReadyForVerificationController();

                  dio.Response? response = await _controller
                      .getReadyForVerification(requestParamter, token);

                  if (response != null && response.statusCode == 200) {
                    ReadyForVerificationClass result =
                    ReadyForVerificationClass.fromJson(response.data);

                    print(result);

                    try {
                      Map<String, dynamic> data = {
                        'isactive': '0',
                      };
                      int result = await SaverfvdataTable.update(
                          data,
                          "schedule_id= ? AND user_id = ? AND isactive=?",
                          [schedule_id, userId, 1]);

                      print('$schedule_id  RVF Complete');
                    } catch (e) {
                      print('Sync RFV chane Error:$e');
                    }
                  }
                } catch (e) {
                  print('Error In Add Lab Parameters: $e');
                }
              }
            } else {
              Utils.showToastMessage(Constant.internetConMsg);
            }
          } catch (e) {
            print('ERROR Sync RFVerification $e');
          }
        }
      } catch (e) {
        print('ERROR syncing offline RFVerification details: $e');
      } finally {
        try {
          List<Map<String, dynamic>> resultsyncRFVerification =
          await SaverfvdataTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '0'],
          );
          setState(() {
            syncRFVerification = resultsyncRFVerification.length;
          });
        } catch (e) {
          print("Error fetching syncRFVerification: $e");
        }
        try {
          List<Map<String, dynamic>> resultunsyncRFVerification =
          await SaverfvdataTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '1'],
          );
          setState(() {
            unsyncRFVerification = resultunsyncRFVerification.length;
          });
        } catch (e) {
          print("Error fetching unsyncRFVerification: $e");
          print('print count');
        }
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _saveOfflineVerificationDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');
    List<OfflineverificationlistData> offlineDataList = [];

    if (await Utils.isConnected()) {
      _onLoading();

      try {
        List<Map<String, dynamic>> results =
        await VerificationdatasaveTable.fetchRecords(
            'user_id = ? AND isactive = ?', [userId, 1]);

        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);

          offlineDataList.add(
            OfflineverificationlistData(
                Verificationdatasave_id:
                row['Verificationdatasave_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                requestLabParameter: row['requestLabParameter'],
                requestRFV: row['requestRFV'],
                requestLevelOne: row['requestLevelOne'],
                requestLevelTwo: row['requestLevelTwo'],
                data: data,
                isactive: row['isactive']),
          );
        }

        setState(() {
          offlineDataList;
        });

        for (var offlineData in offlineDataList) {
          try {
            String schedule_id = offlineData.schedule_id;

            if (await Utils.isConnected()) {
              if (offlineData.requestLabParameter != "" ||
                  offlineData.requestLabParameter.isNotEmpty) {
                try {
                  Map<String, dynamic> requestLabParameter =
                  jsonDecode(offlineData.requestLabParameter);

                  VerificationLevelTwoController controller =
                  VerificationLevelTwoController();

                  dio.Response? response = await controller.getLabParameters(
                      requestLabParameter, token);

                  if (response != null && response.data['success'] == true) {
                    print("lab parameter response: $response");
                  } else {
                    print(response?.data['message'] ?? 'Error occurred');
                  }
                } catch (e) {
                  print('Error In Add Lab Parameters: $e');
                }
              }

              if (offlineData.requestRFV != "" ||
                  offlineData.requestRFV.isNotEmpty) {
                try {
                  Map<String, dynamic> requestRFV =
                  jsonDecode(offlineData.requestRFV);

                  ReadyForVerificationController _controller =
                  ReadyForVerificationController();

                  dio.Response? response = await _controller
                      .getReadyForVerification(requestRFV, token);

                  if (response != null) {
                    ReadyForVerificationClass result =
                    ReadyForVerificationClass.fromJson(response.data);
                    if (response.statusCode == 200) {
                      print('Ready For verification result $result');
                    }
                  }
                } catch (e) {
                  print('Error in RFV:$e');
                }
              }

              if (offlineData.requestLevelOne != "" ||
                  offlineData.requestLevelOne.isNotEmpty) {
                try {
                  Map<String, dynamic> requestLevelOne =
                  jsonDecode(offlineData.requestLevelOne);

                  final url =
                      'https://api.medixcel.in/api/v6/app/test-verification';

                  final response = await http.post(
                    Uri.parse(url),
                    headers: {
                      'Content-Type': 'application/json',
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode(requestLevelOne),
                  );

                  if (response.statusCode == 200) {
                    final jsonResponse = jsonDecode(response.body);
                    SubmitTestVerification Response =
                    SubmitTestVerification.fromJson(jsonResponse);

                    if (Response.success == true) {}

                    print('Request successful: ${response.body}');
                  } else {
                    print(
                        'Request failed: ${response.statusCode}, ${response.body}');
                  }
                } catch (e) {
                  print('Error in Level One:$e');
                }
              }

              if (offlineData.requestLevelTwo != "" ||
                  offlineData.requestLevelTwo.isNotEmpty) {
                try {
                  Map<String, dynamic> requestLevelTwo =
                  jsonDecode(offlineData.requestLevelTwo);

                  final url =
                      'https://api.medixcel.in/api/v6/app/test-verification';

                  final response = await http.post(
                    Uri.parse(url),
                    headers: {
                      'Content-Type': 'application/json',
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode(requestLevelTwo),
                  );

                  if (response.statusCode == 200) {
                    final jsonResponse = jsonDecode(response.body);
                    SubmitTestVerification Response =
                    SubmitTestVerification.fromJson(jsonResponse);

                    if (Response.success == true) {}

                    print('Request successful: ${response.body}');
                  } else {
                    print(
                        'Request failed: ${response.statusCode}, ${response.body}');
                  }
                } catch (e) {
                  print('Error in Level Two:$e');
                }
              }

              try {
                Map<String, dynamic> data = {
                  'isactive': '0',
                };
                int result = await VerificationdatasaveTable.update(
                    data,
                    "schedule_id= ? AND user_id = ? AND isactive=?",
                    [schedule_id, userId, 1]);

                print('$schedule_id is verified');
              } catch (e) {
                print('Sync status chane Error:$e');
              }
            } else {
              Utils.showToastMessage(Constant.internetConMsg);
            }
          } catch (e) {
            print('ERROR Sync Verification $e');
          }
        }
      } catch (e) {
        print('ERROR syncing offline Verification details: $e');
      } finally {
        try {
          List<Map<String, dynamic>> resultsyncVerification =
          await VerificationdatasaveTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '0'],
          );
          setState(() {
            syncVerification = resultsyncVerification.length;
          });
        } catch (e) {
          print("Error fetching resultsyncVerification: $e");
        }
        try {
          List<Map<String, dynamic>> resultsunsyncVerification =
          await VerificationdatasaveTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '1'],
          );
          setState(() {
            unsyncVerification = resultsunsyncVerification.length;
          });
        } catch (e) {
          print("Error fetching unsyncVerification: $e");
          print('print count');
        }
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _saveOfflineDoctorDetails() async {
    List<AddDoctorDetailsOfflineData> offlineDoctorDataList = [];
    final box = GetStorage();
    String userId = box.read('iUserTypeId') ?? '';

    if (await Utils.isConnected()) {
      try {
        final AddDoctorController addDoctorController = AddDoctorController();
        List<Map<String, dynamic>> results =
        await AddDoctorOfflineDetailsTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive DESC');

        for (var row in results) {
          offlineDoctorDataList.add(
            AddDoctorDetailsOfflineData(
              id: row['AddDoctorOfflineDetailsTable_id'].toString(),
              user_id: row['user_id'].toString(),
              doctor_id: row['doctor_id'].toString(),
              doctor_no: row['doctor_no'].toString(),
              request: row['request'],
              isactive: row['isactive'].toString(),
            ),
          );
        }

        for (var doctor in offlineDoctorDataList) {
          bool isRecordSync = await AddDoctorOfflineDetailsTable.checkExistence(
              "AddDoctorOfflineDetailsTable_id = ? AND isactive = ?",
              [doctor.id, 1]);

          if (isRecordSync) {
            String doctorNo = doctor.doctor_no;
            String id = doctor.doctor_no;

            try {
              Map<String, dynamic> jsonRequestBody = jsonDecode(doctor.request);
              if (await Utils.isConnected()) {
                _onLoading();
                try {
                  String authToken = box.read('token') ?? '';

                  // Send the doctor data to the API
                  final response = await addDoctorController.addDoctorDetails(
                      jsonRequestBody, authToken);

                  if (response != null && response.statusCode == 200) {
                    final jsonResponse = response.data;
                    AddDoctor submitAddDoctorResponse =
                    AddDoctor.fromJson(jsonResponse);

                    if (submitAddDoctorResponse.success == true) {
                      // bool recordExists = await AddDoctorOfflineDetailsTable.checkExistence(
                      //     "AddDoctorOfflineDetailsTable_id = ? AND isactive = ?",
                      //     [doctor.id, '1']
                      // );

                      // if (recordExists) {
                      try {
                        Map<String, dynamic> updatedData = {
                          'AddDoctorOfflineDetailsTable_id': doctor.id,
                          // 'doctor_no': submitAddDoctorResponse.,
                          // 'doctor_id': submitAddDoctorResponse.,
                          'isactive': '0'
                        };

                        int result = await AddDoctorOfflineDetailsTable.update(
                            updatedData,
                            "AddDoctorOfflineDetailsTable_id = ? AND isactive = ?",
                            [doctor.id, '1']);
                        print(
                            "Doctor ID $doctorNo marked as synced, rows affected: $result");
                      } catch (e) {}
                    }

                    // }
                    // else {
                    //   print(' Sync failed for Doctor ID $doctorNo - Invalid response code');
                    // }
                  } else {
                    print(
                        ' Request failed for Doctor ID $doctorNo - ${response?.statusCode}, ${response?.data}');
                  }
                } catch (e) {
                  print(
                      ' ERROR during online request for Doctor ID $doctorNo: $e');
                } finally {
                  Navigator.pop(context); // Dismiss loading indicator
                }
              } else {
                Utils.showToastMessage(
                    'Doctor data saved offline due to no internet connection.');
              }
            } catch (e) {
              print(' ERROR parsing request data for Doctor ID $doctorNo: $e');
            }
          }
        }
      } catch (e) {
        print('ERROR syncing offline doctor details: $e');
      } finally {
        try {
          List<Map<String, dynamic>> resultsUnsyncDoctor =
          await AddDoctorOfflineDetailsTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '0'],
          );
          setState(() {
            syncDoctor = resultsUnsyncDoctor.length;
          });
        } catch (e) {
          print("Error fetching Unsync Doctor: $e");
        }
        try {
          List<Map<String, dynamic>> resultsSyncDoctor =
          await AddDoctorOfflineDetailsTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '1'],
          );
          setState(() {
            unsyncDoctor = resultsSyncDoctor.length;
          });
        } catch (e) {
          print("Error fetching sync Doctor: $e");
          print('print count');
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveOfflineDataWO() async {
    List<TestDetailsOfflineDataWo> offlineDataListWo = [];
    if (await Utils.isConnected()) {
      try {
        _onLoading();
        final box = GetStorage();

        String authToken = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');

        List<Map<String, dynamic>> results =
        await WorkorderRequestTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive Desc');

        for (var row in results) {
          try {
            print('Raw details content: ${row['details']}');

            var detailsJson = jsonDecode(row['details']);

            print('Decoded detailsJson type: ${detailsJson.runtimeType}');

            if (detailsJson is Map<String, dynamic> &&
                detailsJson['patient'] is String) {
              detailsJson['patient'] = jsonDecode(detailsJson['patient']);
            }

            // Now create Details from the modified detailsJson
            Details details = Details.fromJson(detailsJson);

            offlineDataListWo.add(
              TestDetailsOfflineDataWo(
                WorkorderRequest_id: row['WorkorderRequest_id'].toString(),
                iPatientID: row['iPatientID'],
                patientNumber: row['patientNumber'],
                request: row['request'],
                details: details,
                isactive: row['isactive'],
              ),
            );
          } catch (e) {
            print('Error decoding details: $e');
          } finally {
            for (var offlineData in offlineDataListWo) {
              try {
                Map<String, dynamic> requests = jsonDecode(offlineData.request);

                String iPatientID = (offlineData.iPatientID).toString();

                String patientNumber = (offlineData.patientNumber).toString();

                String patientNo = patientNumber;
                bool isrecordSync = await WorkorderRequestTable.checkExistence(
                    "WorkorderRequest_id= ?  AND isactive=?",
                    [offlineData.WorkorderRequest_id, 1]);
                if (isrecordSync) {
                  if (await Utils.isConnected()) {
                    bool issubmited = false;

                    if (iPatientID == null ||
                        iPatientID == '' ||
                        iPatientID == 'null') {
                      List<Map<String, dynamic>> results =
                      await AddPatientOfflineDetailsTable.fetchRecords(
                        'patient_no= ? AND isactive = ?',
                        [patientNumber, '1'],
                      );

                      for (var row in results) {
                        var requestData = row['request'];

                        Map<String, dynamic> jsonRequestBody =
                        jsonDecode(requestData);

                        final AddPatientController addPatientController =
                        AddPatientController();

                        // Check for internet connection before each upload attempt
                        if (await Utils.isConnected()) {
                          // _onLoading(); // Show loading indicator for sync process

                          String authToken = box.read('token') ?? '';

                          // Attempt to send data to the API
                          final response = await addPatientController
                              .addPatientResponse(authToken, jsonRequestBody);

                          // Check for successful response
                          if (response != null && response.statusCode == 200) {
                            final jsonResponse = response.data;

                            AddPatient submitAddPatientResponse =
                            AddPatient.fromJson(jsonResponse);

                            iPatientID = submitAddPatientResponse.iPatientId
                                .toString() ??
                                '';
                            patientNumber =
                                submitAddPatientResponse.sPatientNo ?? '';

                            requests['iPatientID'] = iPatientID;

                            // Verify successful API response code
                            if (submitAddPatientResponse.sCode == 200) {
                              // Check if the record exists in the local DB and mark as synced
                              bool recordExists =
                              await AddPatientOfflineDetailsTable
                                  .checkExistence(
                                "patient_no = ? AND isactive = ?",
                                [patientNo, '1'],
                              );
                              if (recordExists) {
                                Map<String, dynamic> updatedData = {
                                  'patient_no':
                                  submitAddPatientResponse.sPatientNo,
                                  'patient_id':
                                  submitAddPatientResponse.iPatientId,
                                  'isactive': '1'
                                };
                                int result =
                                await AddPatientOfflineDetailsTable.update(
                                  updatedData,
                                  "patient_no = ? AND isactive = ?",
                                  [patientNo, '1'],
                                );
                                print(
                                    "Record for Patient ID $patientNo marked as synced, rows affected: $result");
                              }

                              bool isrecordExists =
                              await WorkorderRequestTable.checkExistence(
                                  "iPatientID= ? AND patientNumber= ?  AND isactive=?",
                                  ['', patientNo, 1]);

                              print('recordExists $recordExists');

                              String enReq = jsonEncode(requests);

                              if (isrecordExists) {
                                Map<String, dynamic> updatedData = {
                                  'patientNumber':
                                  submitAddPatientResponse.sPatientNo,
                                  'iPatientID':
                                  submitAddPatientResponse.iPatientId,
                                  'request': enReq
                                };

                                int result = await WorkorderRequestTable.update(
                                    updatedData,
                                    "iPatientID= ? AND patientNumber= ? AND isactive=?",
                                    ['', patientNo, 1]);

                                print("Updated record, rows affected: $result");
                              }
                            }
                          }

                          try {
                            final url =
                                'https://api.medixcel.in/api/v6/app/addWorkorder';

                            String jsonRequestBody = jsonEncode(requests);

                            final response = await http.post(
                              Uri.parse(url),
                              headers: {
                                'Content-Type': 'application/json',
                                'Authorization': 'Bearer $authToken',
                                // Replace with your token
                              },
                              body: jsonRequestBody,
                            );

                            if (response != null &&
                                response.statusCode == 200) {
                              issubmited = true;
                              final jsonResponse = jsonDecode(response.body);
                            }

                            if (issubmited) {
                              bool recordExists =
                              await WorkorderRequestTable.checkExistence(
                                  "patientNumber= ?  AND isactive=?",
                                  [patientNo, 1]);

                              print('recordExists $recordExists');

                              if (recordExists) {
                                Map<String, dynamic> updatedData = {
                                  'patientNumber': patientNumber,
                                  'isactive': '0',
                                };

                                int result = await WorkorderRequestTable.update(
                                    updatedData,
                                    "patientNumber= ?  AND isactive=?",
                                    [patientNo, 1]);

                                print("Updated record, rows affected: $result");
                              }

                              bool isExists =
                              await AddPatientOfflineDetailsTable
                                  .checkExistence(
                                "patient_no = ? AND isactive = ?",
                                [patientNumber, '1'],
                              );

                              if (isExists) {
                                Map<String, dynamic> updatedData = {
                                  'isactive': '0'
                                };

                                int result =
                                await AddPatientOfflineDetailsTable.update(
                                  updatedData,
                                  "patient_no = ? AND isactive = ?",
                                  [patientNumber, '1'],
                                );
                              }
                            }
                          } catch (e) {
                            Utils.showToastMessage('Please try again');
                          } finally {
                            //Navigator.pop(context);
                          }
                        }
                      }
                    } else {
                      try {
                        final url =
                            'https://api.medixcel.in/api/v6/app/addWorkorder';

                        String jsonRequestBody = jsonEncode(requests);

                        final response = await http.post(
                          Uri.parse(url),
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $authToken',
                            // Replace with your token
                          },
                          body: jsonRequestBody,
                        );

                        if (response != null && response.statusCode == 200) {
                          issubmited = true;
                          final jsonResponse = jsonDecode(response.body);
                        }

                        if (issubmited) {
                          bool recordExists =
                          await WorkorderRequestTable.checkExistence(
                              "patientNumber= ?  AND isactive=?",
                              [patientNo, 1]);

                          print('recordExists $recordExists');

                          if (recordExists) {
                            Map<String, dynamic> updatedData = {
                              'patientNumber': patientNumber,
                              'isactive': '0',
                            };

                            int result = await WorkorderRequestTable.update(
                                updatedData,
                                "patientNumber= ?  AND isactive=?",
                                [patientNo, 1]);

                            print("Updated record, rows affected: $result");
                          }

                          bool isExists = await AddPatientOfflineDetailsTable
                              .checkExistence(
                            "patient_no = ? AND isactive = ?",
                            [patientNumber, '1'],
                          );

                          if (isExists) {
                            Map<String, dynamic> updatedData = {
                              'isactive': '0'
                            };

                            int result =
                            await AddPatientOfflineDetailsTable.update(
                              updatedData,
                              "patient_no = ? AND isactive = ?",
                              [patientNumber, '1'],
                            );
                          }
                        }
                      } catch (e) {
                        Utils.showToastMessage('Please try again');
                      } finally {
                        //Navigator.pop(context);
                      }
                    }
                  } else {
                    Utils.showToastMessage(Constant.internetConMsg);
                  }
                }
              } catch (e) {
                print('ERROR TTT $e');
              }
            }
          }
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
        try {
          List<Map<String, dynamic>> resultsSyncWO =
          await WorkorderRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncAddedWorkOrder = resultsSyncWO.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsUnsyncWO =
          await WorkorderRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncAddedWorkOrder = resultsUnsyncWO.length;
          });
        } catch (e) {}

        try {
          List<Map<String, dynamic>> resultsSyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncAddedPatient = resultsSyncAP.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsUnsyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncAddedPatient = resultsUnsyncAP.length;
          });
        } catch (e) {
          print("Error fetching Unsync Add Patient: $e");
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveOfflineDataSampleCollection() async {
    List<TestDetailsOfflineData> offlineDataListSampleCollection = [];
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String token = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');
        List<Map<String, dynamic>> results =
        await TestDetailsRequestTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive Desc');
        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);
          offlineDataListSampleCollection.add(
            TestDetailsOfflineData(
              id: row['TestDetailsRequest_id'].toString(),
              user_id: row['user_id'].toString(),
              schedule_id: row['schedule_id'].toString(),
              request: row['request'],
              details: data,
              isactive: row['isactive'],
            ),
          );
        }
        for (var offlineData in offlineDataListSampleCollection) {
          try {
            bool isrecordSync = await TestDetailsRequestTable.checkExistence(
                "TestDetailsRequest_id= ?  AND isactive=?",
                [offlineData.id, 1]);
            if (isrecordSync) {
              List<dynamic> requests = jsonDecode(offlineData.request);
              String schedule_id = offlineData.schedule_id;
              if (await Utils.isConnected()) {
                _onLoading();
                bool issubmited = false;
                sampleCollectionController searchPatientController =
                sampleCollectionController();
                try {
                  final response = await searchPatientController
                      .insertSampleCollectionBulk(requests, token);

                  if (response != null && response.statusCode == 200) {
                    if (response.data['success'] == true) {
                      issubmited = true;
                      //Utils.showToastMessage('Sample submitted successfully');
                    } else {
                      String errorMessage = response.data['message'] ?? '';
                      Utils.showToastMessage(errorMessage);
                    }
                  } else {
                    String errorMessage = response?.data['message'] ?? '';
                    Utils.showToastMessage(errorMessage);
                  }
                  if (issubmited) {
                    bool recordExists =
                    await TestDetailsRequestTable.checkExistence(
                        "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                    print('recordExists $recordExists');

                    if (recordExists) {
                      Map<String, dynamic> updatedData = {
                        'isactive': '0',
                      };
                      int result = await TestDetailsRequestTable.update(
                          updatedData,
                          "schedule_id= ?  AND isactive=?",
                          [schedule_id, 1]);
                      print("Updated record, rows affected: $result");
                    }
                    /*
              setState(() {
                _fetchData();
              });

               */
                  }
                } catch (e) {
                  Utils.showToastMessage('Please try again');
                } finally {
                  Navigator.pop(context);
                }
              } else {
                Utils.showToastMessage(Constant.internetConMsg);
              }
            }
          } catch (e) {
            print('ERROR TTT $e');
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsSync =
          await TestDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncPhlebotomist = resultsSync.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsUnsync =
          await TestDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncPhlebotomist = resultsUnsync.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _saveOfflineSampleDetail() async {
    List<SampleCollectionDetailsOfflineData> offlineSampleDataList = [];
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        final LabTechnicianHomeController labTechnicianHomeController =
        LabTechnicianHomeController();
        String userId = box.read('iUserTypeId') ?? '';
        List<Map<String, dynamic>> results =
        await SampleAccessionViewdetailsTable.fetchRecordsByOrder(
            'user_id = ?AND isactive = ?', [userId, '1'], 'isactive Desc');
        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataAvailableSamples data =
          DataAvailableSamples.fromJson(decodeDetails);

          offlineSampleDataList.add(
            SampleCollectionDetailsOfflineData(
                id: row['SampleAccessionViewdetailsTable_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive: row['isactive']),
          );
        }
        for (var row in offlineSampleDataList) {
          String schedule_id = row.schedule_id;

          try {
            Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);
            bool isrecordSync =
            await SampleAccessionViewdetailsTable.checkExistence(
                "SampleAccessionViewdetailsTable_id= ?  AND isactive=?",
                [row.id, 1]);
            if (isrecordSync) {
              if (await Utils.isConnected()) {
                _onLoading();
                try {
                  String authToken = box.read('token') ?? '';

                  final response = await labTechnicianHomeController
                      .assignSample(jsonRequestBody, authToken);

                  if (response != null && response.statusCode == 200) {
                    final jsonResponse = response.data;
                    SubmitTestVerification submitTestVerificationResponse =
                    SubmitTestVerification.fromJson(jsonResponse);

                    if (submitTestVerificationResponse.success == true) {
                      bool recordExists =
                      await SampleAccessionViewdetailsTable.checkExistence(
                        "schedule_id = ? AND isactive = ?",
                        [schedule_id, '1'],
                      );

                      if (recordExists) {
                        Map<String, dynamic> updatedData = {'isactive': '0'};

                        int result =
                        await SampleAccessionViewdetailsTable.update(
                          updatedData,
                          "schedule_id= ?  AND isactive=?",
                          [schedule_id, '1'],
                        );

                        print("Updated record, rows affected offline: $result");
                      }
                    }

                    print('Request successful: ${response.data}');
                  } else {
                    print(
                        'Request failed: ${response?.statusCode}, ${response?.data}');
                  }
                } catch (e) {
                  print('ERROR during online request: $e');
                } finally {
                  Navigator.pop(context);
                }
              } else {
                Utils.showToastMessage('Data saved offline');
              }
            }
          } catch (e) {
            print('ERROR parsing request data: $e');
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsUnsyncSA =
          await SampleAccessionViewdetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncSampleAccession = resultsUnsyncSA.length;
          });
        } catch (e) {
          print("Error fetching Unsync Sample Accession: $e");
        }
        try {
          List<Map<String, dynamic>> resultsSyncSA =
          await SampleAccessionViewdetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncSampleAccession = resultsSyncSA.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveOfflineData() async {
    List<TestDetailsOfflineData> offlineDataList = [];
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String authToken = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');

        List<Map<String, dynamic>> results =
        await LevelOneSaveRequestTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive Desc');
        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          DataVrificationTwo data = DataVrificationTwo.fromJson(decodeDetails);

          offlineDataList.add(
            TestDetailsOfflineData(
                id: row['TestDetailsRequest_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive: row['isactive']),
          );
        }

        for (var offlineData in offlineDataList) {
          try {
            Map<String, dynamic> requests = jsonDecode(offlineData.request);
            String jsonRequestBody = jsonEncode(requests);

            String schedule_id = offlineData.schedule_id;

            if (await Utils.isConnected()) {
              _onLoading();

              bool issubmited = false;

              try {
                List<Map<String, dynamic>> results =
                await SavelabparameterTable.fetchRecords(
                    'user_id = ? AND schedule_id = ? AND isactive = ?',
                    [userId, schedule_id, 1]);

                for (var row in results) {
                  try {
                    VerificationLevelTwoController controller =
                    VerificationLevelTwoController();
                    dio.Response? response = await controller.getLabParameters(
                        row['request'], authToken);
                    print("lab parameter request: $row['request']");

                    if (response != null && response.data['success'] == true) {
                      print("lab parameter response: $response");
                      print('Lab Parameters added successfully!');

                      Map<String, dynamic> updatedData = {
                        'isactive': '0',
                      };

                      int result = await SavelabparameterTable.update(
                          updatedData,
                          'user_id = ? AND schedule_id = ? AND isactive = ?',
                          [userId, schedule_id, 1]);

                      print("Updated record, rows affected: $result");
                    } else {
                      print(response?.data['message'] ?? 'Error occurred');
                    }
                  } catch (e) {
                    print('Error: $e');
                  }
                }
              } catch (e) {
                print('Error to save lab data while level one sync :::$e');
              }

              try {
                final url =
                    'https://api.medixcel.in/api/v6/app/test-verification';

                final response = await http.post(
                  Uri.parse(url),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $authToken',
                    // Replace with your token
                  },
                  body: jsonRequestBody,
                );

                if (response != null && response.statusCode == 200) {
                  final jsonResponse = jsonDecode(response.body);
                  SubmitTestVerification Response =
                  SubmitTestVerification.fromJson(jsonResponse);
                  //Utils.showToastMessage(Response.message ?? '');

                  if (Response.success == true) {
                    issubmited = true;
                  } else {
                    String errorMessage = Response.message ?? '';
                    Utils.showToastMessage(errorMessage);
                  }
                }

                if (issubmited) {
                  bool recordExists =
                  await LevelOneSaveRequestTable.checkExistence(
                      "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

                  print('recordExists $recordExists');

                  if (recordExists) {
                    Map<String, dynamic> updatedData = {
                      'isactive': '0',
                    };

                    int result = await LevelOneSaveRequestTable.update(
                        updatedData,
                        "schedule_id= ?  AND isactive=?",
                        [schedule_id, 1]);

                    print("Updated record, rows affected: $result");
                  }
                }
              } catch (e) {
                Utils.showToastMessage('Please try again');
              } finally {
                Navigator.pop(context);
              }
            } else {
              Utils.showToastMessage(Constant.internetConMsg);
            }
          } catch (e) {
            print('ERROR TTT $e');
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultSyncLO =
          await LevelOneSaveRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncTestLevelOne = resultSyncLO.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsUnsyncLO =
          await LevelOneSaveRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncTestLevelOne = resultsUnsyncLO.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _saveOfflinePatientDetail() async {
    List<AddPatientDetailsOfflineData> offlinePatientDataList = [];
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        final AddPatientController addPatientController =
        AddPatientController();
        String userId = box.read('iUserTypeId') ?? '';
        List<Map<String, dynamic>> results =
        await AddPatientOfflineDetailsTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive Desc');

        for (var row in results) {
          var decodeDetails = jsonDecode(row['data']);
          offlinePatientDataList.add(
            AddPatientDetailsOfflineData(
                id: row['AddPatientOfflineDetailsTable_id'].toString(),
                user_id: row['user_id'].toString(),
                patient_id: row['patient_id'].toString(),
                patient_no: row['patient_no'].toString(),
                request: row['request'],
                isactive: row['isactive'].toString()),
          );
        }
        for (var row in offlinePatientDataList) {
          bool isrecordSync = await TestDetailsRequestTable.checkExistence(
              "AddPatientOfflineDetailsTable_id= ?  AND isactive=?",
              [row.id, 1]);
          if (isrecordSync) {
            String patientNo = row.patient_no;
            String id = row.patient_id;
            if (id == null || id == '') {
              try {
                // Decode stored JSON request data for the patient
                Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

                // Check for internet connection before each upload attempt
                if (await Utils.isConnected()) {
                  _onLoading(); // Show loading indicator for sync process
                  try {
                    String authToken = box.read('token') ?? '';

                    // Attempt to send data to the API
                    final response = await addPatientController
                        .addPatientResponse(authToken, jsonRequestBody);

                    // Check for successful response
                    if (response != null && response.statusCode == 200) {
                      final jsonResponse = response.data;
                      AddPatient submitAddPatientResponse =
                      AddPatient.fromJson(jsonResponse);
                      // Verify successful API response code
                      if (submitAddPatientResponse.sCode == 200) {
                        // Check if the record exists in the local DB and mark as synced
                        bool recordExists =
                        await AddPatientOfflineDetailsTable.checkExistence(
                          "patient_no = ? AND isactive = ?",
                          [patientNo, '1'],
                        );

                        if (recordExists) {
                          // Update the record to mark it as inactive (synced)
                          Map<String, dynamic> updatedData = {
                            'patient_no': submitAddPatientResponse.sPatientNo,
                            'patient_id': submitAddPatientResponse.iPatientId,
                            'isactive': '0'
                          };
                          int result =
                          await AddPatientOfflineDetailsTable.update(
                            updatedData,
                            "patient_no = ? AND isactive = ?",
                            [patientNo, '1'],
                          );
                          print(
                              "Record for Patient ID $patientNo marked as synced, rows affected: $result");
                        }

                        List<Map<String, dynamic>> resultss =
                        await WorkorderRequestTable.fetchRecords(
                            "patientNumber= ?  AND isactive=?",
                            [patientNo, 1]);

                        for (var row in resultss) {
                          Map<String, dynamic> reque =
                          jsonDecode(row['request']);

                          reque['iPatientID'] =
                              submitAddPatientResponse.iPatientId;

                          bool isrecordExists =
                          await WorkorderRequestTable.checkExistence(
                              "patientNumber= ?  AND isactive=?",
                              [patientNo, 1]);

                          print('recordExists $recordExists');

                          String enReq = jsonEncode(reque);
                          if (isrecordExists) {
                            Map<String, dynamic> updatedData = {
                              'patientNumber':
                              submitAddPatientResponse.sPatientNo,
                              'iPatientID': submitAddPatientResponse.iPatientId,
                              'request': enReq,
                              'isactive': '0',
                            };

                            int result = await WorkorderRequestTable.update(
                                updatedData,
                                "patientNumber= ? AND isactive=?",
                                [patientNo, 1]);

                            print("Updated record, rows affected: $result");
                          }
                        }
                      } else {
                        print(
                            'Sync failed for Patient ID $patientNo - Invalid response code');
                      }
                    } else {
                      print(
                          'Request failed for Patient ID $patientNo - ${response?.statusCode}, ${response?.data}');
                    }
                  } catch (e) {
                    print(
                        'ERROR during online request for Patient ID $patientNo: $e');
                  } finally {
                    Navigator.pop(context); // Dismiss loading indicator
                  }
                } else {
                  Utils.showToastMessage(
                      'Data saved offline due to no internet connection.');
                }
              } catch (e) {
                print(
                    'ERROR parsing request data for Patient ID $patientNo: $e');
              }
            }
          }
        }
        //Utils.showToastMessage('Offline data sync attempt complete.');
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsSyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncAddedPatient = resultsSyncAP.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsUnsyncAP =
          await AddPatientOfflineDetailsTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncAddedPatient = resultsUnsyncAP.length;
          });
        } catch (e) {
          print("Error fetching Unsync Add Patient: $e");
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveOfflinePathologistDetail() async {
    List<PathalogistDetailsOfflineData> offlinePathologistDataList = [];
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String userId = (box.read('iUserTypeId') ?? '');
        String authToken = (box.read('token') ?? '');

        List<Map<String, dynamic>> results =
        await PathologistReviewDetailsRequestTable.fetchRecordsByOrder(
            'user_id = ? AND isactive = ?', [userId, 1], 'isactive DESC');
        for (var row in results) {
          // Assuming each row contains 'request' and 'details' as sub-data
          // These would be extracted from the row as needed.
          // List<Map<String, dynamic>> decodeRequest=jsonDecode(row['request']);

          // var decodeRequest=jsonDecode(row['request']);
          var decodeDetails = jsonDecode(row['data']);
          DataVerificationTwo data =
          DataVerificationTwo.fromJson(decodeDetails);

          offlinePathologistDataList.add(
            PathalogistDetailsOfflineData(
                id: row['PathologistReviewDetailsRequestTable_id'].toString(),
                user_id: row['user_id'].toString(),
                schedule_id: row['schedule_id'].toString(),
                request: row['request'],
                details: data,
                isactive: row['isactive']),
          );
        }
        for (var row in offlinePathologistDataList) {
          bool isrecordSync =
          await PathologistReviewDetailsRequestTable.checkExistence(
              "PathologistReviewDetailsRequestTable_id = ?  AND isactive =?",
              [row.id, 1]);

          if (isrecordSync) {
            String schedule_id = row.schedule_id;

            try {
              List<Map<String, dynamic>> results =
              await SavelabparameterTable.fetchRecords(
                  'user_id = ? AND schedule_id = ? AND isactive = ?',
                  [userId, schedule_id, 1]);

              for (var row in results) {
                try {
                  VerificationLevelTwoController controller =
                  VerificationLevelTwoController();
                  dio.Response? response = await controller.getLabParameters(
                      row['request'], authToken);
                  print("lab parameter request: $row['request']");

                  if (response != null && response.data['success'] == true) {
                    print("lab parameter response: $response");
                    print('Lab Parameters added successfully!');

                    Map<String, dynamic> updatedData = {
                      'isactive': '0',
                    };

                    int result = await SavelabparameterTable.update(
                        updatedData,
                        'user_id = ? AND schedule_id = ? AND isactive = ?',
                        [userId, schedule_id, 1]);

                    print("Updated record, rows affected: $result");
                  } else {
                    print(response?.data['message'] ?? 'Error occurred');
                  }
                } catch (e) {
                  print('Error: $e');
                }
              }
            } catch (e) {
              print('Error to save lab data while level Two sync :::$e');
            }

            try {
              // Parse the request data as a Map, not a List
              Map<String, dynamic> jsonRequestBody = jsonDecode(row.request);

              if (await Utils.isConnected()) {
                _onLoading();
                try {
                  final url =
                      'https://api.medixcel.in/api/v6/app/test-verification';

                  final response = await http.post(
                    Uri.parse(url),
                    headers: {
                      'Content-Type': 'application/json',
                      'Authorization': 'Bearer $authToken',
                    },
                    body: jsonEncode(
                        jsonRequestBody), // Encode Map to JSON string
                  );

                  // Handle the response
                  if (response.statusCode == 200) {
                    final jsonResponse = jsonDecode(response.body);
                    SubmitTestVerification Response =
                    SubmitTestVerification.fromJson(jsonResponse);
                    // Utils.showToastMessage(Response.message ?? '');

                    if (Response.success == true) {
                      bool recordExists =
                      await PathologistReviewDetailsRequestTable
                          .checkExistence(
                          "schedule_id = ? AND isactive = ?", [
                        schedule_id,
                        '1'
                      ]); // Ensure '1' is a string if stored that way
                      print(
                          'Checking existence for schedule_id: $schedule_id with isactive: 1');

                      print('recordExists offline $recordExists');

                      if (recordExists) {
                        Map<String, dynamic> updatedData = {
                          'isactive': '0',
                        };

                        int result =
                        await PathologistReviewDetailsRequestTable.update(
                            updatedData,
                            "schedule_id= ?  AND isactive=?",
                            [schedule_id, 1]);

                        print(
                            "Updated record, rows affected updated ofline: $result");
                      }
                    }

                    print('Request successful: ${response.body}');
                  } else {
                    print(
                        'Request failed: ${response.statusCode}, ${response.body}');
                  }
                } catch (e) {
                  print('ERROR during online request: $e');
                } finally {
                  Navigator.pop(context);
                }
              } else {
                Utils.showToastMessage('Data saved offline');
              }
            } catch (e) {
              print('ERROR parsing request data: $e');
            }
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsUnsyncPD =
          await PathologistReviewDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncTestLevelTwo = resultsUnsyncPD.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultsSyncPD =
          await PathologistReviewDetailsRequestTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncTestLevelTwo = resultsSyncPD.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveRejectWODetail() async {
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        List<Map<String, dynamic>> results =
        await AssignPhlebotomistToRejectedWOTable.fetchRecords(
            'user_id = ? AND isactive=?', [userId, 1]);
        for (var row in results) {
          try {
            // Parse the request data as a Map, not a List
            Map<String, dynamic> jsonRequestBody = jsonDecode(row['request']);

            String jsonRequest = jsonEncode(jsonRequestBody);
            String scheduleID = row['schedule_id'].toString();

            try {
              final url =
                  'https://api.medixcel.in/api/v6/app/phlebotomists/assign-task';

              final response = await http.post(
                Uri.parse(url),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization':
                  'Bearer $authToken', // Replace with your token
                },
                body: jsonRequest,
              );

              if (response.statusCode == 200) {
                bool recordExists =
                await AssignPhlebotomistToRejectedWOTable.checkExistence(
                    "schedule_id= ?  AND isactive=?", [scheduleID, 1]);

                print('recordExists $recordExists');

                if (recordExists) {
                  Map<String, dynamic> updatedData = {
                    'isactive': '0',
                  };

                  int result = await AssignPhlebotomistToRejectedWOTable.update(
                      updatedData,
                      "schedule_id= ?  AND isactive=?",
                      [scheduleID, 1]);

                  print("Updated record, rows affected: $result");
                }

                print('Request successful: ${response.body}');
              } else {
                print(
                    'Request failed: ${response.statusCode}, ${response.body}');
              }
            } catch (e) {
              print('ERROR during online request: $e');
            }
          } catch (e) {
            print('ERROR parsing request data: $e');
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsSyncRejectedWO =
          await AssignPhlebotomistToRejectedWOTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '0'],
          );
          setState(() {
            syncRejectedWO = resultsSyncRejectedWO.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultUnSyncRejectedWO =
          await AssignPhlebotomistToRejectedWOTable.fetchRecords(
            'user_id = ? AND isactive = ?',
            [userId, '1'],
          );
          setState(() {
            unsyncRejectedWO = resultUnSyncRejectedWO.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveAcceptRejectWODetail() async {
    if (await Utils.isConnected()) {
      try {
        final box = GetStorage();
        String authToken = (box.read('token') ?? '');
        String userId = (box.read('iUserTypeId') ?? '');

        List<Map<String, dynamic>> results =
        await AcceptRejectWorkorderTable.fetchRecords(
            'user_id = ? AND isactive=?', [userId, 1]);
        for (var row in results) {
          try {
            // Parse the request data as a Map, not a List
            Map<String, dynamic> jsonRequestBody = jsonDecode(row['request']);

            String jsonRequest = jsonEncode(jsonRequestBody);
            String scheduleID = row['schedule_id'].toString();

            try {
              final url =
                  'https://api.medixcel.in/api/v6/app/phlebotomists/accept-reject-tasks';

              final response = await http.post(
                Uri.parse(url),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization':
                  'Bearer $authToken', // Replace with your token
                },
                body: jsonRequest,
              );

              if (response.statusCode == 200) {
                bool recordExists =
                await AcceptRejectWorkorderTable.checkExistence(
                    "schedule_id= ?  AND isactive=?", [scheduleID, 1]);

                print('recordExists $recordExists');

                if (recordExists) {
                  Map<String, dynamic> updatedData = {
                    'isactive': '0',
                  };

                  int result = await AcceptRejectWorkorderTable.update(
                      updatedData,
                      "schedule_id= ?  AND isactive=?",
                      [scheduleID, 1]);

                  print("Updated record, rows affected: $result");
                }

                print('Request successful: ${response.body}');
              } else {
                print(
                    'Request failed: ${response.statusCode}, ${response.body}');
              }
            } catch (e) {
              print('ERROR during online request: $e');
            }
          } catch (e) {
            print('ERROR parsing request data: $e');
          }
        }
      } catch (e) {
      } finally {
        try {
          List<Map<String, dynamic>> resultsSyncAccRejWO =
          await AcceptRejectWorkorderTable.fetchRecords(
            'isactive = ?',
            ['0'],
          );
          setState(() {
            syncRejectedWO = resultsSyncAccRejWO.length;
          });
        } catch (e) {}
        try {
          List<Map<String, dynamic>> resultUnSyncAccRejWO =
          await AcceptRejectWorkorderTable.fetchRecords(
            'isactive = ?',
            ['1'],
          );
          setState(() {
            unsyncRejectedWO = resultUnSyncAccRejWO.length;
          });
        } catch (e) {}
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
}

class TestDetailsOfflineData {
  final String id;
  final String user_id;
  final String schedule_id;
  final String request;
  final DataVrificationTwo details;
  final String isactive;
  TestDetailsOfflineData(
      {required this.id,
        required this.user_id,
        required this.schedule_id,
        required this.request,
        required this.details,
        required this.isactive});
}

class SampleCollectionDetailsOfflineData {
  final String id;
  final String user_id;
  final String schedule_id;
  final String request;
  final DataAvailableSamples details;
  final String isactive;

  SampleCollectionDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.schedule_id,
    required this.request,
    required this.details,
    required this.isactive,
  });
}

class TestDetailsOfflineDataWo {
  final String WorkorderRequest_id;
  final String iPatientID;
  final String patientNumber;
  final String request;
  final Details details;
  final String isactive;

  TestDetailsOfflineDataWo({
    required this.WorkorderRequest_id,
    required this.iPatientID,
    required this.patientNumber,
    required this.request,
    required this.details,
    required this.isactive,
  });
}

class AddDoctorDetailsOfflineData {
  final String id;
  final String user_id;
  final String doctor_no;
  final String doctor_id;
  final String request;
  final String isactive;

  // final PatientData details;

  AddDoctorDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.doctor_no,
    required this.doctor_id,
    required this.request,
    required this.isactive,
  });
}
