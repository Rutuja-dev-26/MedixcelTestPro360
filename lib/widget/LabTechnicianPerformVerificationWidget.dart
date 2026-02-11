import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:medixcel_test_pro360/model/allUserHomeScreenDashboard/ProfileRFVResponse.dart';

import '../Database/AllUser/VerificationDataSaveDB.dart';
import '../common/utils.dart';
import '../controller/ready_for_verification_controller.dart';
import '../controller/workflow_stages_controller.dart';
import '../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../model/labTechnician/ready_for_verification_class.dart';
import '../model/labTechnician/submit_test_verification.dart';
import '../model/labTechnician/verification_leveltwo_details.dart';
import '../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../screen/AllUser/VerificationScreen.dart';

class Labtechnicianperformverificationwidget extends StatefulWidget {
  final String? buttonName;
  final List<VerificationData> lstDataVrificationTwo;
  final VerificationData dataVrificationTwo;
  final String bypass_verification;
  final String no_of_levels;
  final List<int> aServices;
  final List<int> deptID;
  final int iScheduleID;
  final int iProfileID;
  final int status;

  final void Function(List<ATestDetais> aTestDetais)? onStatusChanged; // Callback for rating change

  Labtechnicianperformverificationwidget(
      {required this.buttonName,
        required this.lstDataVrificationTwo,
        required this.dataVrificationTwo,
        required this.bypass_verification,
        required this.no_of_levels,
        required this.aServices,
        required this.deptID,
        required this.iScheduleID,
        required this.iProfileID,
        required this.status,
        required this.onStatusChanged
      });
  @override
  _LabtechnicianperformverificationwidgetState createState() =>
      _LabtechnicianperformverificationwidgetState();
}

class _LabtechnicianperformverificationwidgetState extends State<Labtechnicianperformverificationwidget> {
  String buttonVisibility = "0";
  List<VerificationData>? dataverificationlist = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController verificationNoteController = TextEditingController();
  List<WorkflowOptions> workflowOptions = [];
  WorkflowOptions? selectedWorkflowOption;
  TextEditingController _noteController = TextEditingController();
  bool _isButtonClicked = false; // State variable to track button click

  final List<Map<String, String>> verificationOptions = [
    {'key': '1', 'value': 'Accepted'},
    {'key': '0', 'value': 'Rejected'},
  ];
  String? selectedWorkflowOptions;
  WorkflowStageDropdown workflowStageDropdown = new WorkflowStageDropdown();

  List<AServiceAttachedParameters>?
  lstServiceAttachedParameters; //List<WorkflowOptions> workflowOptions=[];
  String? verificationStatus; // To hold the selected verification status

  Future<void> _fetchWorkflowStagesDetails() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      String token = box.read('token') ?? '';

      WorkflowStagesController controller = WorkflowStagesController();
      try {
        final jsonData = {
          /*
        "schedule_id": "252",
        "iTestID": "8"
         */
          "schedule_id": widget.dataVrificationTwo.scheduleId ?? '',
          "iTestID": widget.aServices.first ?? '',
        };

        print("Request Parameters: $jsonData");

        final response = await controller.getWorkFlowDropDown(jsonData, token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            workflowStageDropdown =
                WorkflowStageDropdown.fromJson(response.data);

            workflowOptions = workflowStageDropdown.data
                ?.map((mode) => WorkflowOptions(
              key: mode.iStageID ?? '',
              value: mode.sStageName ??
                  '', // Use a default value or handle null
            ))
                .toList() ??
                [];
            selectedWorkflowOption = workflowOptions[0];
          });
        }
      } catch (e) {
        // Handle error
        print(e); // For debugging
      }
    } else {
      try {
        setState(() {
          workflowOptions = [
            WorkflowOptions(key: '4', value: 'Test Completed in Machine'),
            WorkflowOptions(key: '12', value: 'Test Cancelled'),
            WorkflowOptions(key: '13', value: 'Test Rejected'),
            WorkflowOptions(key: '14', value: 'Test Code Updated')
          ];
          selectedWorkflowOption = workflowOptions[0];
        });
      } catch (e) {
        print(e);
      }
    }
  }

  bool isLabParameterEmpty = false;

  @override
  void initState() {

    final box = GetStorage();
    String t = (box.read('token') ?? '');

    print("::  $t   ::");

    _fetchWorkflowStagesDetails();
    super.initState();
    setState(() {
      if (widget.status == 10) {
        buttonVisibility = "3";
      } else if (widget.status == 4) {
        buttonVisibility = "1";
      } else if (widget.status == 7) {
        buttonVisibility = "2";
      } else {
        buttonVisibility = "0";
      }
    });

    dataverificationlist = widget.lstDataVrificationTwo;
    //lstServiceAttachedParameters =
    // widget.lstDataVrificationTwo.first.aServiceAttachedParameters;
    // Check if lstDataVrificationTwo is not empty before accessing the first element
    if (widget.lstDataVrificationTwo.isNotEmpty) {
      lstServiceAttachedParameters =
          widget.lstDataVrificationTwo.first.aServiceAttachedParameters;
    } else {
      lstServiceAttachedParameters = [];
    }

    bool hasParameterValue =
        widget.dataVrificationTwo.aServiceAttachedParameters != null &&
            widget.dataVrificationTwo.aServiceAttachedParameters!.any((param) =>
            param.sParameterValue != null &&
                param.sParameterValue!.trim().isNotEmpty);

    setState(() {
      isLabParameterEmpty = !hasParameterValue;
    });
  }

  void _clearFormFields() {
    // Reset each controller for the parameter value text fields
    for (var parameter in lstServiceAttachedParameters ?? []) {
      parameter.sParameterValue = ''; // Reset the parameter value
    }
    _formKey.currentState?.reset();
  }

  @override
  void dispose() {
    _clearFormFields();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (buttonVisibility == "1")
          Container(
            padding: EdgeInsets.only(left: 8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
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
                      hint: Text(
                        (buttonVisibility == "1"
                              ? 'Select L1 Verification Status'
                              : 'Select Verification Status'),
                          style: TextStyle(fontSize: 11.sp)),
                      onChanged: (String? newValue) {
                        setState(() {
                          verificationStatus = newValue;
                          verificationNoteController
                              .clear(); // Clear note when status changes
                        });
                      },
                      items: verificationOptions.map<DropdownMenuItem<String>>(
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

                if (verificationStatus == 'Rejected' &&
                    workflowOptions.length != 0) ...[
                  // Show workflow status dropdown if Rejected
                  SizedBox(height: 10.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Workflow Status:',
                        style: TextStyle(
                            fontSize: 11.sp, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 10.w),
                      // Space between label and dropdown

                      DropdownButton<WorkflowOptions>(
                        value: selectedWorkflowOption,
                        /*hint: Text('Select Workflow Status:',
                                    style: TextStyle(fontSize: 11.sp)),*/
                        onChanged: (WorkflowOptions? newOption) {
                          setState(() {
                            selectedWorkflowOption = newOption;
                          });
                        },
                        items: workflowOptions
                            .map<DropdownMenuItem<WorkflowOptions>>((option) {
                          return DropdownMenuItem<WorkflowOptions>(
                            value: option,
                            child: Text(option.value,
                                style: TextStyle(fontSize: 11.sp)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ],

                SizedBox(height: 5.h), // Space below the dropdowns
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
                    // Space between image and text field

                    Container(
                      width: 160.w,
                      child: TextField(
                        keyboardType: TextInputType.multiline,
                        minLines: 1,
                        maxLines: 10,
                        controller: verificationNoteController,
                        style: TextStyle(color: Colors.black, fontSize: 10.sp),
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
                          hintStyle:
                          TextStyle(color: Colors.pink, fontSize: 10.sp),
                          hintText: "Add note on Report",
                          fillColor: Colors.white70,
                        ),
                      ),
                    ),

                    SizedBox(width: 10.w),
                    Container(
                      width: 130.w, // Set your desired width
                      height: 30.h, // Set your desired height
                      decoration: BoxDecoration(
                        color: Colors.green, // Background color
                        borderRadius:
                        BorderRadius.circular(20), // Rounded corners
                      ),
                      child: Material(
                        color: Colors.transparent,
                        // Make the container material transparent
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          // Ensure the ripple effect is also rounded
                          onTap: _saveDetails,
                          // Action when tapped
                          child: Center(
                            child: Text(
                              'Save Review Result',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 10.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (buttonVisibility == "0")
          Container(
            //width: 210.w,
            //height: 30.h,
            decoration: BoxDecoration(
              color: Colors.green, // Background color
              borderRadius: BorderRadius.circular(20),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  _showVerificationDialog();
                },
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      widget.buttonName ?? 'Ready For Verification',
                      style: TextStyle(color: Colors.white, fontSize: 10.sp),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (buttonVisibility == "3")
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/images/icons_microscope.svg',
                  width: 30.w,
                  height: 30.h,
                  color: Colors.green,
                  alignment: Alignment.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Sample Assigned & Verified',
                  style: TextStyle(
                      color: Colors.green,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                /*SizedBox(height: 8.0),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(1);
                  },
                  child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.blue, // Solid blue background
                      borderRadius:
                      BorderRadius.circular(100), // Circular shape
                      border: Border.all(
                          color: Colors.blue, width: 2), // Blue outline
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back,
                            color: Colors.white), // Icon in white
                        SizedBox(width: 8),
                        Text(
                          "Go Back",
                          style: TextStyle(
                            color: Colors.white, // Text in white
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(width: 10.h)
                      ],
                    ),
                  ),
                ),*/
              ],
            ),
          ),
      ],
    );
  }

  void _showVerificationDialog() {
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
                verifyTest();
                Navigator.pop(context);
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

  Future<void> verifyTest() async {
    _onLoading();

    ReadyForVerificationController _controller =
    ReadyForVerificationController();

    final jsonData = {
      "aServices": widget.aServices ?? [],
      "iScheduleID": widget.iScheduleID ?? 0,
      "iProfileID": widget.iProfileID ?? 0
    };
    String jsonRequestBody = jsonEncode(jsonData);

    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        Response? response =
        await _controller.readyForProfileVerification(jsonData, token);

        if (response != null) {
          ProfileRfvResponse result =
          ProfileRfvResponse.fromJson(response.data);
          if (response.statusCode == 200) {

            try {
              for(int i=0; i<result.aCurrentStatus!.length; i++){
                String serviceId= (result.aCurrentStatus?[i].iServiceID??0).toString();
                var currentStatusId= result.aCurrentStatus?[i].currentStatusId??'';
                for(int j=0; j<widget.dataVrificationTwo.aTestDetais!.length; j++){
                  if(serviceId==widget.dataVrificationTwo.aTestDetais?[j].iTestID){
                    widget.dataVrificationTwo.aTestDetais?[j].iStatusID = currentStatusId;
                  }
                }
              }
              widget.onStatusChanged!(widget.dataVrificationTwo.aTestDetais??[]);
            }
            catch(e){
              print(e);
            }
            print('Ready For verification result $result');


            if (result.aCurrentStatus?.first?.currentStatusId == "10") {
              //Navigator.of(context).pop(1);
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            } else {
              if (result.aCurrentStatus?.first?.currentStatusId == "4") {
                if (widget.no_of_levels == "1" || widget.no_of_levels == "2") {
                  setState(() {
                    buttonVisibility = "1";
                  });
                }
              }
            }
          }

          Utils.showToastMessage(result.message!);
        } else {}
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else {
      //showOfflinePopup(context);
      try {
        await VerificationdatasaveTable.initializeDatabase();

        String details = jsonEncode(widget.dataVrificationTwo);

        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': widget.dataVrificationTwo.scheduleId,
          'requestLabParameter': "",
          'requestRFV': jsonRequestBody,
          'requestLevelOne': "",
          'requestLevelTwo': "",
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await VerificationdatasaveTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.dataVrificationTwo.scheduleId, userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          Map<String, dynamic> updatedData = {
            'requestRFV': jsonRequestBody,
          };

          int result = await VerificationdatasaveTable.update(
              updatedData,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [widget.dataVrificationTwo.scheduleId, userId, 1]);

          print("Updated record, rows affected: $result");

          if (result > 0) {
            if (widget.bypass_verification == "1") {
              //Navigator.of(context).pop(1);
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });

              // removeCaseFromTheList(scheduleId);
            } else {
              if (widget.bypass_verification == "0") {
                if (widget.no_of_levels == "2") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else if (buttonVisibility == "1") {
                    setState(() {
                      buttonVisibility = "2";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                } else if (widget.no_of_levels == "1") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });

                    //removeCaseFromTheList(scheduleId);
                  }
                }
              }
            }
          }
        } else {
          // If record doesn't exist, insert the new record
          int result = await VerificationdatasaveTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            if (widget.bypass_verification == "1") {
              //Navigator.of(context).pop(1);
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
              // removeCaseFromTheList(scheduleId);
            } else {
              if (widget.bypass_verification == "0") {
                if (widget.no_of_levels == "2") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else if (buttonVisibility == "1") {
                    setState(() {
                      buttonVisibility = "2";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                } else if (widget.no_of_levels == "1") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                }
              }
            }
          }
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
      Utils.showToastMessage('Data save to offline mode');
    }
  }
  List<VerificationService> removeDuplicateServices(List<VerificationService> services) {
    final seenIds = <int>{};
    final uniqueList = <VerificationService>[];

    for (var service in services) {
      if (!seenIds.contains(service.iServiceID)) {
        seenIds.add(service.iServiceID);
        uniqueList.add(service);
      }
    }

    return uniqueList;
  }
  Future<void> _saveDetail() async {
    /* List<Map<String, dynamic>> labParameters =
        widget.dataVrificationTwo.aServiceAttachedParameters!.map((parameter) {
      return {
        "iParameterID": parameter.iParameterID ?? "",
        "iFieldTypeID": parameter.iFieldTypeID ?? "",
        "sFieldLabel": parameter.sFieldLabel ?? "",
        "sFieldName": parameter.sFieldName ?? "",
        "sParameterValue": parameter.sParameterValue ?? "",
        "sParameterUnit": parameter.sParameterUnit ?? "",
      };
    }).toList();
*/
    /* Map<String, dynamic> requestBody = {
      "iPatientID": widget.dataVrificationTwo.iPatientID ?? '',
      "schedule_id": widget.dataVrificationTwo.scheduleId ?? '',
      "iTestID": widget.dataVrificationTwo.iTestID ?? '',
      "sVerificationStatus": verificationStatus,
      "iStageID": selectedWorkflowOption?.key ?? '',
      "sStageName": selectedWorkflowOption?.value ?? '',
      "sVerificationRemarks": verificationNoteController.text ?? '',
      "aLabParameters": labParameters
    };
    */

    List<VerificationService> verificationList = [];

    for (int i = 0; i < widget.aServices.length; i++) {
      final serviceId = widget.aServices[i];
      final departmentId =
      widget.deptID[i]; // must be same length or handle index check

      verificationList.add(
        VerificationService(
          iServiceID: serviceId,
          iServiceTypeIDForSave: departmentId,
          verificationStatus:
          verificationStatus == "Accepted" ? 1 : 0, // default accept
          verificationRemarks: verificationNoteController.text ?? '',
        ),
      );
    }
    verificationList = removeDuplicateServices(verificationList);
    Map<String, dynamic> requestBody = {
      "aServices": verificationList,
      "iScheduleID": widget.iScheduleID ?? 0,
      "iPatientID": int.parse(widget.dataVrificationTwo.iPatientID ?? "0"),
      "iProfileID": widget.iProfileID ?? 0,
      "sVerificationStatus": verificationStatus
    };

    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    String jsonRequestBody = jsonEncode(requestBody);

    print('reque:$requestBody');
    _onLoading();

    if (await Utils.isConnected()) {
      try {
        final url =
            'https://api.medixcel.in/api/v6/app/profile/test-verification';

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken',
          },
          body: jsonRequestBody,
        );

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          SubmitTestVerification Response =
          SubmitTestVerification.fromJson(jsonResponse);
          Utils.showToastMessage(Response.message ?? '');

          if (Response.success == true) {
            // List<ATestDetais>? aTestDetais = [];
            try {
              for(int i=0; i<Response.aCurrentStatus!.length; i++){
                String serviceId= (Response.aCurrentStatus?[i].iServiceID??0).toString();
                var currentStatusId= Response.aCurrentStatus?[i].currentStatusId??'';
                for(int j=0; j<widget.dataVrificationTwo.aTestDetais!.length; j++){
                  if(serviceId==widget.dataVrificationTwo.aTestDetais?[j].iTestID){
                    widget.dataVrificationTwo.aTestDetais?[j].iStatusID = currentStatusId;
                  }
                }
              }
              widget.onStatusChanged!(widget.dataVrificationTwo.aTestDetais??[]);
            }
            catch(e){
              print(e);
            }


            // if (widget.no_of_levels == "1") {
            //   setState(() {
            //     buttonVisibility = "3";
            //     _isButtonClicked = true;
            //   });
            // }
            if (buttonVisibility == "1" &&
                Response.message !=
                    "Level 1 and Level 2 verifications have been successfully accepted"){
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            }
            // if (widget.no_of_levels == "1") {
            //   if (buttonVisibility == "1" &&
            //       Response.message !=
            //           "Level 1 and Level 2 verifications have been successfully accepted") {
            //     setState(() {
            //       buttonVisibility = "3";
            //     });
            //   } else {
            //     setState(() {
            //       buttonVisibility = "3";
            //       _isButtonClicked = true;
            //     });
            //   }
            // }
            /*
            setState(() {
              _isButtonClicked = true;
            });

             */
            _clearVerificationFields();
          }

          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else {
      try {
        await VerificationdatasaveTable.initializeDatabase();

        String details = jsonEncode(widget.dataVrificationTwo);

        Map<String, dynamic> dataLevelOne = {
          'user_id': userId,
          'schedule_id': widget.dataVrificationTwo.scheduleId,
          'requestLabParameter': "",
          'requestRFV': "",
          'requestLevelOne': jsonRequestBody,
          'requestLevelTwo': "",
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        Map<String, dynamic> dataLevelTwo = {
          'user_id': userId,
          'schedule_id': widget.dataVrificationTwo.scheduleId,
          'requestLabParameter': "",
          'requestRFV': "",
          'requestLevelOne': "",
          'requestLevelTwo': jsonRequestBody,
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await VerificationdatasaveTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.dataVrificationTwo.scheduleId, userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          int result = 0;

          if (buttonVisibility == "1") {
            Map<String, dynamic> data = {
              'requestLevelOne': jsonRequestBody,
            };

            result = await VerificationdatasaveTable.update(
                data,
                "schedule_id= ? AND user_id = ? AND isactive=?",
                [widget.dataVrificationTwo.scheduleId, userId, 1]);
          }

          if (buttonVisibility == "2") {
            Map<String, dynamic> data = {
              'requestLevelTwo': jsonRequestBody,
            };

            result = await VerificationdatasaveTable.update(
                data,
                "schedule_id= ? AND user_id = ? AND isactive=?",
                [widget.dataVrificationTwo.scheduleId, userId, 1]);
          }

          print("Updated record, rows affected: $result");

          if (result > 0) {
            if (widget.no_of_levels == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
              //removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
            }
            // if (widget.no_of_levels == "2") {
            //   if (buttonVisibility == "1") {
            //     setState(() {
            //       buttonVisibility = "2";
            //     });
            //   } else {
            //     setState(() {
            //       buttonVisibility = "3";
            //       _isButtonClicked = true;
            //     });
            //     //removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
            //   }
            // }
            /*
            setState(() {
              _isButtonClicked = true;
            });

             */
            _clearVerificationFields();
          }
        } else {
          int result = 0;
          if (buttonVisibility == "1") {
            result = await VerificationdatasaveTable.insert(dataLevelOne);
          }

          if (buttonVisibility == "2") {
            result = await VerificationdatasaveTable.insert(dataLevelTwo);
          }

          if (result > 0) {
            if (widget.no_of_levels == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
              //removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
            }
            // if (widget.no_of_levels == "2") {
            //   if (buttonVisibility == "1") {
            //     setState(() {
            //       buttonVisibility = "2";
            //     });
            //   } else {
            //     setState(() {
            //       buttonVisibility = "3";
            //       _isButtonClicked = true;
            //     });
            //     // removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
            //   }
            // }
            /*
            setState(() {
              _isButtonClicked = true;
            });

             */
            _clearVerificationFields();
          }
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
      Utils.showToastMessage('Data save to offline mode');
    }
  }

  void _saveDetails() {
    /* bool hasValidSParameterValue =
        widget.dataVrificationTwo.aServiceAttachedParameters != null &&
            widget.dataVrificationTwo.aServiceAttachedParameters!.any((param) =>
                param.sParameterValue != null &&
                param.sParameterValue!.trim().isNotEmpty);

    if (!hasValidSParameterValue && widget.bypass_verification == "0") {
      Utils.showToastMessage('Please add lab Parameter.');
    } else*/
    if (verificationStatus == null) {
      Utils.showToastMessage(buttonVisibility == "1"
          ? 'Select L1 Verification Status'
          : 'Select Verification Status');
    } /*else if (verificationStatus == 'Rejected' &&
        selectedWorkflowOption?.value == null) {
      Utils.showToastMessage('Select Workflow Status');
    }*/
    /*else if (verificationNoteController.text == null ||
        verificationNoteController.text == '') {
      Utils.showToastMessage('Enter Note On Report');
    }
     */
    else {
      _saveDetail();
    }
  }

  void _clearVerificationFields() {
    setState(() {
      verificationStatus = null; // Reset verification dropdown
      selectedWorkflowOption = null; // Reset workflow dropdown
      verificationNoteController.clear(); // Clear note text field
    });
  }
}

class VerificationService {
  final int iServiceID;
  final int iServiceTypeIDForSave;
  final int verificationStatus;
  final String verificationRemarks;

  VerificationService({
    required this.iServiceID,
    required this.iServiceTypeIDForSave,
    required this.verificationStatus,
    required this.verificationRemarks,
  });

  factory VerificationService.fromJson(Map<String, dynamic> json) {
    return VerificationService(
      iServiceID: json['iServiceID'],
      iServiceTypeIDForSave: json['iServiceTypeIDForSave'],
      verificationStatus: json['verificationStatus'],
      verificationRemarks: json['verificationRemarks'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iServiceID': iServiceID,
      'iServiceTypeIDForSave': iServiceTypeIDForSave,
      'verificationStatus': verificationStatus,
      'verificationRemarks': verificationRemarks,
    };
  }
}
