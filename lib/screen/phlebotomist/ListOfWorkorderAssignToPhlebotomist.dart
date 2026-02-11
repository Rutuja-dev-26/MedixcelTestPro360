import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';
import '../../Database/Workorder/AcceptRejectWorkorder.dart';
import '../../Database/Workorder/PhlebotomistAssignWorkorderList.dart';
import '../../controller/PhlebotomistAssignWorkorderList_controller.dart';
import '../../model/sample_collection/accept_reject_tasks.dart';
import '../../model/workorder/WorkorderAssignToPhlebotomists.dart';
import '../../common/utils.dart';
import '../../common/constant.dart';
import 'package:http/http.dart' as http;

class ListOfWorkorderAssignedToPhlebotomist extends StatefulWidget {
  @override
  _ListOfWorkorderAssignedToPhlebotomistState createState() =>
      _ListOfWorkorderAssignedToPhlebotomistState();
}

class _ListOfWorkorderAssignedToPhlebotomistState
    extends State<ListOfWorkorderAssignedToPhlebotomist> {
  bool isLoading = false;
  late Future<WorkorderAssignToPhlebotomists?>? sampleDataFuture;
  String? verificationStatus;
  TextEditingController verificationNoteController = TextEditingController();
  WorkorderAssignToPhlebotomists? list;

  final List<Map<String, String>> verificationOptions = [
    {'key': '1', 'value': 'Accepted'},
    {'key': '0', 'value': 'Rejected'},
  ];
  @override
  void initState() {
    super.initState();
    sampleDataFuture = _fetchData();
  }

  void _showInfoDialog(BuildContext context, String schedule_id,String iTestID,String record) {
    verificationNoteController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Rejection Remark',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          content: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setStateSb) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
/*
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Verify:',
                              style: TextStyle(
                                  fontSize: 11.sp, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 10.w),
                            // Space between label and dropdown
                            DropdownButton<String>(
                              value: verificationStatus,
                              hint: Text('Select Verification Status',
                                  style: TextStyle(fontSize: 11.sp)),
                              onChanged: (String? newValue) {
                                setStateSb(() {
                                  verificationStatus =
                                      newValue; // Update verificationStatus
                                  verificationNoteController
                                      .clear(); // Clear note when status changes
                                });
                              },
                              items: verificationOptions
                                  .map<DropdownMenuItem<String>>(
                                      (Map<String, String> option) {
                                    return DropdownMenuItem<String>(
                                      value: option['value'],
                                      // Use the key as value
                                      child: Text(option['value']!,
                                          style: TextStyle(fontSize: 11.sp)),
                                    );
                                  }).toList(),
                            ),
                          ],
                        ),

                        SizedBox(height: 5.h), // Space below the dropdowns

 */
                      Row(
                        children: [
                          // SVG Image
                          SvgPicture.asset(
                            'assets/images/addNote.svg',
                            width: 30.w,
                            height: 30.h,
                            color: Colors.pink,
                          ),
                          SizedBox(width: 10.w),

                          Container(
                            width: 160.w,
                            child: TextField(
                              keyboardType: TextInputType.multiline,
                              minLines: 1,
                              maxLines: 10,
                              controller: verificationNoteController,
                              style: TextStyle(
                                  color: Colors.black, fontSize: 10.sp),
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
                  _saveDetails(schedule_id, iTestID,false,record);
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

  void _saveDetails(String schedule_id,String iTestID, bool bAcceptTask,String record) {
    if (verificationNoteController.text == null ||
        verificationNoteController.text == '') {
      Utils.showToastMessage('Enter Remark');
    } else {
      _saveDetail(schedule_id,iTestID,bAcceptTask,record);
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

  Future<void> _saveDetail(String schedule_id,String iTestID, bool bAcceptTask,String record) async {
    Map<String, dynamic> requestBody = {
      "schedule_id": schedule_id,
      "bAcceptTask": bAcceptTask,
      "sRemarks": verificationNoteController.text,
      "service_id":iTestID,
    };
    print("requestBody$requestBody");
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    String jsonRequestBody = jsonEncode(requestBody);

    print('reque:$requestBody');

    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url =
            'https://api.medixcel.in/api/v6/app/phlebotomists/accept-reject-tasks';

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
          AcceptRejectTasks Response = AcceptRejectTasks.fromJson(jsonResponse);

          // Utils.showToastMessage(Response.message ?? '');

          if (Response.success == true) {
            if (bAcceptTask == true) {
              Utils.showToastMessage('Accepted Successfully');
              _clearFormFields();
            } else {
              Utils.showToastMessage('Rejected Successfully');
              _clearFormFields();
            }
          }
          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        Navigator.of(context).pop(1);
        setState(() {
          sampleDataFuture = _fetchData();
        });
      }
    }
    else

    {
      _onLoading();
      try {
        await AcceptRejectWorkorderTable.initializeDatabase();

        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': schedule_id,
          'request': jsonRequestBody,
          'details':record,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await AcceptRejectWorkorderTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [schedule_id,userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {

          int result = await AcceptRejectWorkorderTable.update(
              data,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [schedule_id,userId, 1]);

          print("Updated record, rows affected: $result");

          if (result >0) {
            Utils.showToastMessage('Data Uploaded to offline.');
          }

        } else {
          int result = await AcceptRejectWorkorderTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            Utils.showToastMessage('Data Uploaded to offline.');
          }

        }


        List<Map<String, dynamic>> results = await AcceptRejectWorkorderTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        print('Results AcceptRejectWorkorderTable $results');




        int AcceptRejectValue=0;

        if(bAcceptTask==true){
          AcceptRejectValue=1;
        }
        else if (bAcceptTask==false){
          AcceptRejectValue=2;
        }


        if (list!.data != null) {
          for (int i = 0; i < list!.data!.length; i++) {
            var data = list!.data![i];
            if (data.scheduleId == schedule_id) {
              list!.data![i] = data.copyWith(reqStatus: AcceptRejectValue.toString());
              break;
            }
          }
        }


        String updatedListData=jsonEncode(list);

        bool recordExistsWO = await PhlebotomistAssignWorkorderListTable.checkExistence(
            "user_id = ? AND isactive=?",
            [userId, 1]);

        print('recordExists PhlebotomistAssignWorkorderListTable $recordExistsWO');

        if (recordExistsWO) {
          Map<String, dynamic> updatedData = {
            'allData':updatedListData,
            'isactive': '1',
          };
          int result = await PhlebotomistAssignWorkorderListTable.update(
              updatedData,
              "user_id = ? AND isactive=?",
              [userId, 1]);
        }

        //print updated data
        List<Map<String, dynamic>> resultsData = await PhlebotomistAssignWorkorderListTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        print('result data updated PhlebotomistAssignWorkorderListTable $resultsData');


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
      verificationStatus = null;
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
        "bIsAccepted": "0",
      };

      try {
        final response = await controller.getList(data, token);

        if (response != null && response.statusCode == 200) {
          print("Response Data: ${response.data}");

          list =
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
    else {
      try {
        setState(() {
          isLoading = true;
        });

        List<Map<String, dynamic>> results =
        await PhlebotomistAssignWorkorderListTable.fetchRecords(
          "user_id=? AND isactive = ?", [userId,1],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('allData')) {
            var response = jsonDecode(result['allData']);

            list =
                WorkorderAssignToPhlebotomists.fromJson(response);
            return list;

          }
        }

      } catch (e) {
        print('Catch error $e');
      }
      finally{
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
                              builder: (context) => NotificationScreen()
                          ),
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
                                0: FixedColumnWidth(90.0.w),
                                1: FixedColumnWidth(75.0.w),
                                2: FixedColumnWidth(70.0.w),
                                3: FixedColumnWidth(100.0.w),
                               // 4: FixedColumnWidth(65.0.w),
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
                                            horizontal: 12.w, vertical: 8.h),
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
                                            horizontal: 12.w, vertical: 8.h),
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
                                            horizontal: 12.w, vertical: 8.h),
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
                                        0: FixedColumnWidth(90.0.w),
                                        1: FixedColumnWidth(75.0.w),
                                        2: FixedColumnWidth(70.0.w),
                                        3: FixedColumnWidth(100.0.w),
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
                                           /* Center(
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
                                                      fontSize: 10.sp),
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
          
                                            if (record.reqStatus == "0")
                                              Center(
                                                child: Container(
                                                  // width: 110.w,
                                                  alignment: Alignment.center,
                                                  child: Column(
                                                    children: [
                                                      SizedBox(height: 10.sp),
                                                      SizedBox(
                                                        width: 50
                                                            .sp, // Increased width
                                                        height: 20
                                                            .sp, // Increased height
                                                        child: ElevatedButton(
                                                          style: ElevatedButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                            Colors.green,
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                vertical: 2
                                                                    .sp), // Padding for better text fit
                                                          ),
                                                          onPressed: () {
          
                                                            record.reqStatus='1';
                                                            String? iTestID = record.iTestID;
                                                            _saveDetail(
                                                                record
                                                                    .scheduleId
                                                                    .toString(),
                                                                iTestID!,
                                                                true,
                                                                jsonEncode(record)
                                                            );
                                                          },
                                                          child: Text(
                                                            'Accept',
                                                            style: TextStyle(
                                                              fontSize: 8
                                                                  .sp, // Adjusted font size
                                                              fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                              color:
                                                              Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
          
                                                      SizedBox(height: 10.sp),
          
                                                      // "Cancel" button
                                                      SizedBox(
                                                        width: 50
                                                            .sp, // Increased width
                                                        height: 20
                                                            .sp, // Increased height
                                                        child: ElevatedButton(
                                                          style: ElevatedButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                            Colors.red,
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                vertical:
                                                                2.sp),
                                                          ),
                                                          onPressed: () {
          
                                                            record.reqStatus='2';
                                                            String? iTestID = record.iTestID;
          
                                                            _showInfoDialog(
                                                              context,
                                                              record
                                                                  .scheduleId
                                                                  .toString(),
                                                              iTestID!,
                                                              jsonEncode(record),);
                                                          },
                                                          child: Text(
                                                            'Reject',
                                                            style: TextStyle(
                                                              fontSize: 8
                                                                  .sp, // Adjusted font size
                                                              fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                              color:
                                                              Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(height: 10.sp),
          
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (record.reqStatus == "1")
                                              Center(
                                                child: Container(
                                                  // width: 110.w,
                                                  alignment: Alignment.center,
                                                  child: Column(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                        EdgeInsets.only(
                                                          top: 30,
                                                        ),
                                                        child: ColorFiltered(
                                                          colorFilter:
                                                          ColorFilter.mode(
                                                              Colors.green,
                                                              BlendMode
                                                                  .srcIn),
                                                          child: Text('Accepted',
                                                              style: TextStyle(
                                                                  fontSize:
                                                                  7.sp,
                                                                  fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (record.reqStatus == "2")
                                              Center(
                                                child: Container(
                                                  // width: 110.w,
                                                  alignment: Alignment.center,
                                                  child: Column(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                        EdgeInsets.only(
                                                          top: 30,
                                                        ),
                                                        child: ColorFiltered(
                                                          colorFilter:
                                                          ColorFilter.mode(
                                                              Colors.red,
                                                              BlendMode
                                                                  .srcIn),
                                                          child: Text('Rejected',
                                                              style: TextStyle(
                                                                  fontSize:
                                                                  7.sp,
                                                                  color: Colors.red,
                                                                  fontWeight:
                                                                  FontWeight
                                                                      .bold)),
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
      ),
    );
  }
}
