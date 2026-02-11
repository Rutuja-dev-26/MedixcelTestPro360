import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import '../../Database/Workorder/AssignPhlebotomistToRejectedWO.dart';
import '../../Database/Workorder/PhlebotomistRejectedWOList.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../controller/PhlebotomistAssignWorkorderList_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../model/receptionists/PhlebotomistsAssignTaskResponse.dart';
import '../../model/workorder/WorkorderAssignToPhlebotomists.dart';
import '../../common/utils.dart';
import '../../common/constant.dart';
import 'package:http/http.dart' as http;

import '../../model/workorder/phlebotomist_list.dart';

class RejectedListWorkorderAssignToPhlebotomist extends StatefulWidget {
  @override
  _RejectedListWorkorderAssignToPhlebotomistState createState() =>
      _RejectedListWorkorderAssignToPhlebotomistState();
}

class _RejectedListWorkorderAssignToPhlebotomistState
    extends State<RejectedListWorkorderAssignToPhlebotomist> {
  bool isLoading = false;
  late Future<WorkorderAssignToPhlebotomists?>? sampleDataFuture;
  TextEditingController verificationNoteController = TextEditingController();

  PhlebotomistList phlebotomistList = PhlebotomistList();
  DataPhlebotomist? selectedPhlebotomistList = DataPhlebotomist();

  @override
  void initState() {
    super.initState();
    sampleDataFuture = _fetchData();
    _fetchPhlebotomistsDetails();
  }

  Future<void> _fetchPhlebotomistsDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        Map<String, dynamic> jsonData = {};

        final response =
        await workorderController.getPhlebotomistsDetails(jsonData, token);

        if (response != null && response.statusCode == 200) {
          setState(() {
            phlebotomistList = PhlebotomistList.fromJson(response.data);
          });
        } else {
          print('Error: ${response?.statusCode} ${response?.data}');
        }
      } catch (e) {
        print('Error fetching referral doctors: $e'); // For debugging
      }
    } else
    {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('Phlebotomist_response')) {
            Map<String, dynamic> dataList =
            jsonDecode(result['Phlebotomist_response']);

            phlebotomistList = PhlebotomistList.fromJson(dataList);
          }
        }
        setState(() {
          phlebotomistList = phlebotomistList;
        });
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  void _showPhlebotomistsSelectionPopup(setStatePop) {
    final TextEditingController _searchController = TextEditingController();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final elementWidth = 100.0;
    final elementHeight = 100.0;

    final left = (screenWidth - elementWidth) / 2;
    final top = (screenHeight - elementHeight) / 2;
    showMenu(
      color: Colors.white,
      context: context,
      position: RelativeRect.fromLTRB(
          left,
          top,
          screenWidth - left - elementWidth,
          screenHeight - top - elementHeight), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 12.sp),
                        labelText: 'Search Phlebotomists',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setStatePop(() {});
                      },
                    ),
                    SizedBox(height: 10.h),
                    Container(
                        height: 200.h,
                        child: phlebotomistList.data!=null?
                        ListView(
                          children: phlebotomistList.data!
                              .where((doctor) => doctor.sName!
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((doctor) {
                            return ListTile(
                              title: Text(
                                '${doctor.sName}',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              onTap: () {
                                setStatePop(() {
                                  selectedPhlebotomistList = doctor;
                                });
                                Navigator.pop(context);
                                this.setState(() {});
                              },
                            );
                          }).toList(),
                        )
                            :Center(child: Text('No record found'))
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Close',
                          style: TextStyle(color: Colors.blue, fontSize: 12.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showInfoDialog(BuildContext context, String schedule_id ,String record, String iTestID) {
    selectedPhlebotomistList = null;
    verificationNoteController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Workorder Details',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setStateSb) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            _showPhlebotomistsSelectionPopup(setStateSb);
                          },
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 200.w,
                                  padding:
                                  EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        selectedPhlebotomistList == null ||
                                            selectedPhlebotomistList!
                                                .sName ==
                                                null
                                            ? 'Select Phlebotomists'
                                            : '${selectedPhlebotomistList!.sName}',
                                        style: TextStyle(fontSize: 12.sp),
                                      ),
                                      if (selectedPhlebotomistList != null &&
                                          selectedPhlebotomistList!.sName !=
                                              null)
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedPhlebotomistList = null;
                                            });
                                          },
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.grey,
                                            size: 16.sp,
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/addNote.svg',
                          width: 30.w,
                          height: 30.h,
                          color: Colors.pink,
                        ),
                        SizedBox(width: 30.w),
                        Container(
                          width: 160.w,
                          child: TextField(
                            keyboardType: TextInputType.multiline,
                            minLines: 1,
                            maxLines: 10,
                            controller: verificationNoteController,
                            style:
                            TextStyle(color: Colors.black, fontSize: 10.sp),
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20.0),
                                borderSide:
                                BorderSide(width: 1, color: Colors.pink),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20.0),
                                borderSide:
                                BorderSide(width: 1, color: Colors.pink),
                              ),
                              filled: true,
                              hintStyle: TextStyle(
                                  color: Colors.pink, fontSize: 10.sp),
                              hintText: "Add note",
                              fillColor: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            Container(
              height: 40.h,
              width: 70.w,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {

                  _saveDetails(
                      schedule_id,selectedPhlebotomistList?.iStaffID ?? 0,record,iTestID);
                  Navigator.of(context).pop();
                },
                child: Text('Save', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveDetails(String schedule_id,iSamplesToBeCollectedBy,String record,String iTestID) {
    if (iSamplesToBeCollectedBy == null || iSamplesToBeCollectedBy == 0) {
      Utils.showToastMessage('Select Phlebotomist');
    } else {
      _saveDetail(schedule_id, int.parse(iSamplesToBeCollectedBy),record,iTestID);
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

  Future<void> _saveDetail(String schedule_id, int iSamplesToBeCollectedBy,String record,String iTestID) async {

    Map<String, dynamic> requestBody = {
      "schedule_id": schedule_id,
      "iSamplesToBeCollectedBy": iSamplesToBeCollectedBy,
      "sRemarks": verificationNoteController.text,
      "service_id":iTestID,
    };
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    String jsonRequestBody = jsonEncode(requestBody);

    print('reque:$requestBody');

    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url =
            'https://api.medixcel.in/api/v6/app/phlebotomists/assign-task';

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken', // Replace with your token
          },
          body: jsonRequestBody,
        );

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          PhlebotomistsAssignTaskResponse Response =
          PhlebotomistsAssignTaskResponse.fromJson(jsonResponse);

          Utils.showToastMessage(Response.message ?? '');

          if (Response.success == true) {
            setState(() {
              sampleDataFuture = _fetchData();
            });

            _clearFormFields();
          }
          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else
    {
      _onLoading();
      try {

        await AssignPhlebotomistToRejectedWOTable.initializeDatabase();

        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': schedule_id,
          'request': jsonRequestBody,
          'details':record,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await AssignPhlebotomistToRejectedWOTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [schedule_id,userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {

          int result = await AssignPhlebotomistToRejectedWOTable.update(
              data,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [schedule_id,userId, 1]);

          print("Updated record, rows affected: $result");

          if (result >0) {
            Utils.showToastMessage('Data Uploaded to offline.');
          }

        } else {
          int result = await AssignPhlebotomistToRejectedWOTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            Utils.showToastMessage('Data Uploaded to offline.');
          }

        }


        List<Map<String, dynamic>> results = await AssignPhlebotomistToRejectedWOTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        print('Results AcceptRejectWorkorderTable $results');



      } catch (e) {
        print(e);
      } finally {
        Navigator.of(context).pop(1);
        setState(() {
          sampleDataFuture = _fetchData();
        });
      }
      //Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void _clearFormFields() {
    setState(() {
      selectedPhlebotomistList = null;
      verificationNoteController.clear();
    });
  }

  Future<WorkorderAssignToPhlebotomists?> _fetchData() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');


    if (await Utils.isConnected()) {
      setState(() {
        isLoading = true;
      });

      PhlebotomistassignworkorderlistController controller =
      PhlebotomistassignworkorderlistController();
      Map<String, dynamic> data = {
        /* "limit": "1",
        "page": "2",*/
        "bIsAccepted": "4",
      };

      try {
        final response = await controller.getList(data, token);

        if (response != null && response.statusCode == 200) {
          WorkorderAssignToPhlebotomists list =
          WorkorderAssignToPhlebotomists.fromJson(response.data!);
          return list;
        } else {
          String errorMessage =
              response?.data['message'] ?? 'Failed to load data';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        Utils.showToastMessage('Error: $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
    else
    {

      try {
        setState(() {
          isLoading = true;
        });

        List<Map<String, dynamic>> results =
        await PhlebotomistRejectedWOListTable.fetchRecords(
          "user_id=? AND isactive = ?",
          [userId, 1],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('rejectedData')) {
            var response = jsonDecode(result['rejectedData']);

            WorkorderAssignToPhlebotomists list =
            WorkorderAssignToPhlebotomists.fromJson(response!);
            return list;

          }
        }
      } catch (e) {
        print('Catch error $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
      //Utils.showToastMessage(Constant.internetConMsg);
    }
    return null;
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
                    'Workorder List',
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
                ],
              ),
            ),
            Spacer(),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: MediaQuery.of(context).size.height,
            child: FutureBuilder<WorkorderAssignToPhlebotomists?>(
              future: sampleDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData ||
                    snapshot.data == null ||
                    snapshot.data?.total == 0) {
                  return Center(child: Text('No data available.'));
                } else {
                  WorkorderAssignToPhlebotomists workorderAssignToPhlebotomists =
                  snapshot.data!;
        
                  return workorderAssignToPhlebotomists != null
                      ? Padding(
                    padding: const EdgeInsets.only(
                        left: 6.0, right: 6.0, top: 10.0),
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
                      child: Column(
                        children: [
                          Table(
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
                              1: FixedColumnWidth(75.0.w),
                              2: FixedColumnWidth(80.0.w),
                              3: FixedColumnWidth(75.0.w),
                             // 4: FixedColumnWidth(65.0.w),
                            },
                            children: [
                              TableRow(
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,),
                                children: [
        
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 10.h),
                                      child: Text(
                                        'Patient',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 10.h),
                                      child: Text(
                                        'Mobile',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 10.h),
                                      child: Text(
                                        'Address',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 10.h),
                                      child: Text(
                                        'Action',
                                        style: TextStyle(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Column(
                                children: workorderAssignToPhlebotomists.data!
                                    .map<Widget>((record) {
                                  return Table(
                                    border: TableBorder(
                                      top: BorderSide.none,
                                      left: BorderSide(
                                        color: Color(0xffececec),
                                        width: 1.5.w,
                                      ),
                                      right: BorderSide(
                                        color: Color(0xffececec),
                                        width: 1.5.w,
                                      ),
                                      bottom: BorderSide(
                                        color: Color(0xffececec),
                                        width: 1.5.w,
                                      ),
                                      verticalInside: BorderSide(
                                        color: Color(0xffececec),
                                        width: 1.5.w,
                                      ),
                                    ),
                                    columnWidths: {
                                      0: FixedColumnWidth(100.0.w),
                                      1: FixedColumnWidth(75.0.w),
                                      2: FixedColumnWidth(80.0.w),
                                      3: FixedColumnWidth(75.0.w),
                                    //  4: FixedColumnWidth(65.0.w),
                                    },
                                    children: [
                                      TableRow(
                                        decoration: BoxDecoration(
                                          color: workorderAssignToPhlebotomists.data!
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
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12.w,
                                                  vertical: 8.h),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    record.oPatient?.sPatientName??
                                                        'N/A',
                                                    style: TextStyle(
                                                        color:
                                                        Colors.black,
                                                        fontSize: 10.sp),
                                                    textAlign:
                                                    TextAlign.center,
                                                  ),
                                                  Text('(${record.oPatient?.sPatientNo})'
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
                                          /*Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12.w,
                                                  vertical: 12.h),
                                              child: Text(
                                                record.oPatient
                                                    ?.sPatientName ??
                                                    'N/A',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 12.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),*/
                                          Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12.w,
                                                  vertical: 8.h),
                                              child: Text(
                                                record.oPatient?.sMobile ??
                                                    'N/A',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12.w,
                                                  vertical: 8.h),
                                              child: Text(
                                                record.oPatient?.sAddress ??
                                                    'N/A',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 10.sp),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              width: 110.w,
                                              alignment: Alignment.center,
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                                mainAxisAlignment:
                                                MainAxisAlignment.center,
                                                children: [
                                                  GestureDetector(
                                                    onTap: () {
                                                      _showInfoDialog(
                                                          context,
                                                          record.scheduleId
                                                              .toString(),
                                                          jsonEncode(record),
                                                          record.iTestID
                                                              .toString());
                                                    },
                                                    child: Padding(
                                                      padding:
                                                      EdgeInsets.only(
                                                          top: 30,
                                                          bottom: 30),
                                                      child: ColorFiltered(
                                                        colorFilter:
                                                        ColorFilter.mode(
                                                            Colors.green,
                                                            BlendMode
                                                                .srcIn),
                                                        child: Text('Assign',
                                                            style: TextStyle(
                                                                fontSize:
                                                                7.sp,
                                                                fontWeight:
                                                                FontWeight
                                                                    .bold)),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      : Center(child: Text('No record found'));
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
