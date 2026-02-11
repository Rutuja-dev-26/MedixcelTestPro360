import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/model/workorder/ProfileMasterResponce.dart';
import 'package:medixcel_test_pro360/model/workorder/TestProfileResponse.dart';
import 'package:medixcel_test_pro360/screen/workorder_with_test_profile/workorder_with_test_profile.dart';
import '../../Database/AddDoctor/add_doctor_offline_details _table.dart';
import '../../Database/Workorder/ProfileMasterWorkOrder.dart';
import '../../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/add_doctor_controller.dart';
import '../../controller/search_patient_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../model/search_patient/search_patient.dart';
import '../../model/workorder/AddDoctor.dart';
import '../../model/workorder/PaymentModel.dart';
import '../../model/workorder/ReferralDoctor.dart';
import 'package:http/http.dart' as http;
import '../../model/workorder/phlebotomist_list.dart';
import '../../model/workorder/workorder_response.dart';
import '../notification/notification_screen.dart';
import '../patient/search_patient_screen.dart';

class PaymentMode {
  final String paymentMode;
  final String paymentModeID;

  PaymentMode({
    required this.paymentMode,
    required this.paymentModeID,
  });

  factory PaymentMode.fromJson(Map<String, dynamic> json) {
    return PaymentMode(
      paymentMode: json['sPaymentMode'] ?? '', // Default to an empty string
      paymentModeID: json['iPaymentModelD'] ?? '', // Default to an empty string
    );
  }
}

class ReferralDr {
  final String iReferralID;
  final String sReferralTitle;
  final String sReferralName;

  ReferralDr({
    required this.iReferralID,
    required this.sReferralTitle,
    required this.sReferralName,
  });

  // fromJson factory constructor
  factory ReferralDr.fromJson(Map<String, dynamic> json) {
    return ReferralDr(
      iReferralID: json['iReferralID'],
      sReferralTitle: json['sReferralTitle'],
      sReferralName: json['sReferralName'],
    );
  }
}

class SelectedTestProfileResponse {
  final TestProfileResponse testSelected;
  final bool isCancelled;

  SelectedTestProfileResponse({
    required this.testSelected,
    required this.isCancelled,
  });

  Map<String, dynamic> toJson() {
    return {
      'testSelected': testSelected,
      'isCancelled': isCancelled,
    };
  }

  factory SelectedTestProfileResponse.fromJson(Map<String, dynamic> json) {
    return SelectedTestProfileResponse(
      testSelected: json['testSelected'],
      isCancelled: json['isCancelled'],
    );
  }
}

class Service {
  final String serviceId;
  final String serviceName;

  Service({required this.serviceId, required this.serviceName});

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['iServiceID'],
      serviceName: json['sServiceName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iServiceID': serviceId,
      'sServiceName': serviceName,
    };
  }
}
// Cancelled Service inside Profile
class CancelledServiceInProfile {
  final String profileId;
  final List<String> cancelledServiceIds;

  CancelledServiceInProfile({
    required this.profileId,
    required this.cancelledServiceIds,
  });

  factory CancelledServiceInProfile.fromJson(Map<String, dynamic> json) {
    return CancelledServiceInProfile(
      profileId: json['iProfileIDForValidation'],
      cancelledServiceIds: List<String>.from(json['aCancledService']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iProfileIDForValidation': profileId,
      'aCancledService': cancelledServiceIds,
    };
  }
}
// Cancelled Profile Amount
class CancelledProfileAmount {
  final String profileId;
  final double amount;

  CancelledProfileAmount({required this.profileId, required this.amount});

  factory CancelledProfileAmount.fromJson(Map<String, dynamic> json) {
    final String key = json.keys.first;
    return CancelledProfileAmount(
      profileId: key,
      amount: double.parse(json[key]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      profileId: amount.toString(),
    };
  }
}

class AddWorkorderScreen extends StatefulWidget {
  String accessToken;
  String sHealthID;
  AddWorkorderScreen(
      {Key? key,
        required this.accessToken,
        required this.sHealthID,
        })
      : super(key: key);
  @override
  _AddWorkorderScreenState createState() => _AddWorkorderScreenState();
}

class _AddWorkorderScreenState extends State<AddWorkorderScreen> {
  PaymentModel paymentModel = PaymentModel();
  ReferralDoctor referralDoctor = ReferralDoctor();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _discountAmountController =
  TextEditingController();
  List<TestProfileResponse> lstTestProfile = [];
  List<SelectedTestProfileResponse> selectedTests = [];
  List<Service> services = [];
  List<CancelledServiceInProfile> cancelledServicesInProfiles = [];
  List<CancelledProfileAmount> cancelledProfilesAmounts = [];
  List<String> profiles = [];
  final TextEditingController _pendingController = TextEditingController();
  PaymentMode? selectedPaymentMode;
  List<PaymentMode> paymentModes = [];
  List<ReferralDr> doctors = [];
  List<Test> testNames = [];
  ReferralDr? selectedDoctor;
  bool amountInvalid = false;
  Test? selectedTest;
  // List<Map<String, dynamic>> selectedTests = [];
  double totalAmount = 0.0;
  PatientData? selectedPatient;
  List<PatientData> patients = [];
  bool isLoading = false;
  List<PatientData> patientList = [];

  TextEditingController dobController = TextEditingController();
  List<SamplecollectionType> samplecollectionType = [
    SamplecollectionType(type: 'In Lab', id: 1),
    SamplecollectionType(type: 'Home', id: 2),
  ];

  SamplecollectionType? selectedsampleCollectionType;
  PhlebotomistList phlebotomistList = PhlebotomistList();
  DataPhlebotomist? selectedPhlebotomistList = DataPhlebotomist();

  @override
  void initState() {
    super.initState();
    _fetchReferralDrDetails();
    _fetchPaymentDetails();
    _fetchTestDetails();
    _fetchPhlebotomistsDetails();
    _getProfileMasterDetails();
    dobController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  }
  Future<void> _getProfileMasterDetails() async {
    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');

    try {
      List<Map<String, dynamic>> results =
      await ProfilemasterworkorderTable.fetchRecords(
        'user_id =? AND isactive = ?',
        [userId, '1'],
      );

      print('results $results');

      List<TestProfileResponse> tempProfiles = [];

      for (var result in results) {
        if (result.containsKey('Profilemaster_response')) {
          var decodedJson = jsonDecode(result['Profilemaster_response']);
          ProfileMasterResponce profileList =
          ProfileMasterResponce.fromJson(decodedJson);

          for (var item in profileList.data!) {
            TestProfileResponse data = TestProfileResponse(
              isprofile: true,
              testData: null,
              profileData: item,
            );
            tempProfiles.add(data);
          }
        }
      }

      // Add profiles at the end
      setState(() {
        lstTestProfile.addAll(tempProfiles);
      });
    } catch (e) {
      print('Catch error $e');
    }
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
            // Map the response data to ReferralDr objects
            /*doctors = referralDoctor.data?.map((doc) => ReferralDr(
            iReferralID: doc.iReferralID ?? '', // Default to an empty string if null
            sReferralTitle: doc.sReferralTitle ?? '', // Default to an empty string if null
            sReferralName: doc.sReferralName ?? '', // Default to an empty string if null
          )).toList() ?? [];*/
          });
        } else {
          // Handle non-200 responses
          print('Error: ${response?.statusCode} ${response?.data}');
          // Show an error message to the user
        }
      } catch (e) {
        // Handle error
        print('Error fetching referral doctors: $e'); // For debugging
        // Optionally show an error message to the user
      }
    } else {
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

  void _showPhlebotomistsSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 140, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300, // Set width for the popup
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
                        _fetchReferralDrDetails();
                        setState(() {}); // Trigger rebuild on search
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200, // Set a height for the list
                        child: phlebotomistList.data!=null
                            ?  ListView(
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
                                setState(() {
                                  selectedPhlebotomistList =
                                      doctor; // Update selected doctor
                                });
                                Navigator.pop(context); // Close the popup
                                // Call setState in the parent widget to update UI
                                this.setState(() {});
                              },
                            );
                          }).toList(),
                        )
                            :Center(
                            child: Text('No record found')

                        )
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Close the popup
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

  Future<void> _fetchTestDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    WorkorderController workorderController = WorkorderController();

    if (await Utils.isConnected()) {
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '',
          'page': '1',
          'limit': '2',
        };

        final response =
        await workorderController.getTestDetails(jsonData, token);
        if (response != null && response.statusCode == 200) {
          List<Test> tempTestNames = (response.data['data'] as List)
              .map((test) => Test(
            iServiceID: test['iServiceID'],
            sServiceName: test['sServiceName'],
            sServiceType: test['sServiceType'],
            iRate: double.parse(test['iRate']),
          ))
              .toList();

          List<TestProfileResponse> tempTests = tempTestNames.map((item) {
            return TestProfileResponse(
              isprofile: false,
              testData: item,
              profileData: null,
            );
          }).toList();


          setState(() {
            testNames = tempTestNames;
            lstTestProfile = tempTests; // Start with tests only
          });

          // After adding tests, now fetch profiles
          await _getProfileMasterDetails();
        }
      } catch (e) {
        print(e);
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        print('results $results');

        List<Test> tempTestNames = [];

        for (var result in results) {
          if (result.containsKey('test_response')) {
            var response = jsonDecode(result['test_response']);
            List<dynamic> dataList = response['data'];

            for (var item in dataList) {
              Test data = Test.fromJson(item);
              tempTestNames.add(data);
            }
          }
        }

        List<TestProfileResponse> tempTests = tempTestNames
            .map((item) => TestProfileResponse(
          isprofile: false,
          testData: item,
          profileData: null,
        ))
            .toList();

        setState(() {
          testNames = tempTestNames;
          lstTestProfile = tempTests; // Start with tests only
        });

        // After adding tests, now fetch profiles
        await _getProfileMasterDetails();
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  Future<void> _fetchReferralDrDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        Map<String, dynamic> jsonData = {
          'sKeywords': '', // Set a keyword if needed, otherwise keep it empty
          'page': '1',
          'limit': '20' // Adjust as needed
        };

        final response =
        await workorderController.getReferralDrDetails(jsonData, token);

        if (response != null && response.statusCode == 200) {
          setState(() {
            referralDoctor = ReferralDoctor.fromJson(response.data);
            // Map the response data to ReferralDr objects
            doctors = referralDoctor.data
                ?.map((doc) => ReferralDr(
              iReferralID: doc.iReferralID ?? '',
              // Default to an empty string if null
              sReferralTitle: doc.sReferralTitle ?? '',
              // Default to an empty string if null
              sReferralName: doc.sReferralName ??
                  '', // Default to an empty string if null
            ))
                .toList() ??
                [];
          });
        } else {
          // Handle non-200 responses
          print('Error: ${response?.statusCode} ${response?.data}');
          // Show an error message to the user
        }
      } catch (e) {
        // Handle error
        print('Error fetching referral doctors: $e'); // For debugging
        // Optionally show an error message to the user
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('refferal_dr_response')) {
            var response = jsonDecode(result['refferal_dr_response']);

            List<dynamic> dataList = response['data'];

            for (var item in dataList) {
              ReferralDr data = ReferralDr.fromJson(item);
              doctors.add(data);
            }
          }
        }
        setState(() {
          doctors = doctors;
        });
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  Future<void> _fetchPaymentDetails() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';

    if (await Utils.isConnected()) {
      WorkorderController workorderController = WorkorderController();
      try {
        final response = await workorderController.getPaymentDetails(token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            paymentModel = PaymentModel.fromJson(response.data);

            paymentModes = paymentModel.aPaymentModes
                ?.map((mode) => PaymentMode(
              paymentMode: mode.sPaymentMode ?? '',
              paymentModeID: mode.iPaymentModeID ??
                  '', // Use a default value or handle null
            ))
                .toList() ??
                [];
          });
        }
      } catch (e) {
        // Handle error
        print(e); // For debugging
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('payment_response')) {
            var response = jsonDecode(result['payment_response']);

            List<dynamic> dataList = response['aPaymentModes'];

            for (var item in dataList) {
              PaymentMode data = PaymentMode.fromJson(item);
              paymentModes.add(data);
            }
          }
        }
        setState(() {
          paymentModes = paymentModes;
        });
      } catch (e) {
        print('Catch error $e');
      }
    }
  }

  void _showPatientNameSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 100, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, patientSetState) {
              return Container(
                width: 300, // Set width for the popup
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 12.sp),
                        labelText: 'Search Patient Name',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          setState(() {
                            patientList.clear();
                            _searchPatient(value, patientSetState);
                          });
                        } else {
                          setState(() {
                            patientList.clear();
                            _searchPatient('', patientSetState);
                          });
                        }
                      },
                    ),
                    SizedBox(height: 10),
                    // Loading Indicator
                    if (isLoading)
                      Center(
                        child: SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.0,
                          ),
                        ),
                      ),
                    /*
                    Container(
                      height: 200, // Set a height for the list
                      child: (patientList.length>0)? ListView.builder(
                        itemCount: patientList.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(
                              '${patientList[index].sPatientName} (${patientList[index].sPatientNo})',
                              style: TextStyle(fontSize: 12.sp),
                            ),
                            onTap: () {
                              setState(() {
                                selectedPatient = patientList[index];
                              });
                              Navigator.pop(context);
                              this.setState(() {});
                            },
                          );
                        },
                      )
                          :
                      Center(
                        child: Text('No record found'),
                      ),
                    ),

                     */
                    Container(
                      height: 200.h, // Fixed height for the container
                      child: (patientList
                          .isNotEmpty) // Check if the list has items
                          ? ListView.builder(
                        itemCount: patientList.length,
                        itemBuilder: (context, index) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.0,
                                horizontal:
                                5.0), // Control the vertical space here
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedPatient = patientList[
                                  index]; // Update selected patient
                                });
                                Navigator.pop(
                                    context); // Close the current screen
                                this.setState(
                                        () {}); // Trigger a rebuild if necessary
                              },
                              child: Text(
                                '${patientList[index].sPatientName} (${patientList[index].sPatientNo})', // Display patient name
                                style: TextStyle(
                                    fontSize: 12.sp), // Set font size
                              ),
                            ),
                          );
                        },
                      )
                          : Center(
                          child: Text(
                              'No record found')), // Message when no data is available
                    ),

                    SizedBox(height: 10.h),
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController fnameController = TextEditingController();
  TextEditingController mnameController = TextEditingController();
  TextEditingController lnameController = TextEditingController();
  TextEditingController degreeController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final AddDoctorController _controller = AddDoctorController();
  final _formKey = GlobalKey<FormState>();
  Future<String> _generateNewDoctorId() async {
    // Ensure the database is initialized first
    await AddDoctorOfflineDetailsTable.initializeDatabase();
    // Get the last patient ID from the database
    int lastId = await AddDoctorOfflineDetailsTable.getLastPatientId() ?? 0;
    int nextIdNumber = lastId + 1;
    String newDoctorId = '000${nextIdNumber.toString()}';
    print('Generated new Doctor ID: $newDoctorId');
    return newDoctorId;
  }
  AddDoctor? addDoctor;
  Future<String?> _addDoctorsDetails(BuildContext context) async {
    final box = GetStorage();
    String newDoctorId = await _generateNewDoctorId();
    String userId = box.read('iUserTypeId') ?? '';
    String token = box.read('token') ?? '';

    Map<String, dynamic> doctorData = {
      "sTitle": "Dr",
      "sFname": fnameController.text,
      "sMname": mnameController.text,
      "sLname": lnameController.text,
      "sDegree": degreeController.text,
      "sMobile": mobileController.text,
      "sEmail": emailController.text,
      "sAddress": addressController.text,
    };

    print("🔹 API Request Body: $doctorData");

    if (await Utils.isConnected()) {
      try {
        final response = await _controller.addDoctorDetails(doctorData, token);
        if (response != null && response.statusCode == 200) {
          final addDoctor = AddDoctor.fromJson(response.data);
          print("✅ API Response: ${response.data}");

          // Add newly added doctor directly to the list
          setState(() {
            doctors.add(ReferralDr(
              iReferralID: newDoctorId,
              sReferralTitle: "Dr",
              sReferralName: "${fnameController.text} ${lnameController.text}",
            ));
          });

          _clearTextFields();
          Navigator.of(context).pop();
          _fetchReferralDrDetails(); // Refresh full list

          return addDoctor.message ?? "Doctor added successfully!";
        } else {
          print("⚠️ API response unsuccessful with status: ${response?.statusCode}");
          return "Failed to add doctor online.";
        }
      } catch (e) {
        print("❌ Exception during API call: $e");
        return "Error adding doctor online.";
      }
    } else {
      _onLoading();
      try {
        print('📦 Offline request body: $doctorData');

        String jsonRequestBody = jsonEncode(doctorData);

        Map<String, dynamic> data = {
          "doctor_no": newDoctorId,
          "doctor_id": '',
          'user_id': userId,
          'request': jsonRequestBody,
          'data': jsonRequestBody,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        int result = await AddDoctorOfflineDetailsTable.insert(data);
        print("✅ Inserted new record, rows affected: $result");

        if (result > 0) {
          setState(() {
            doctors.add(ReferralDr(
              iReferralID: newDoctorId,
              sReferralTitle: "Dr",
              sReferralName: "${fnameController.text} ${lnameController.text}",
            ));
          });

          Utils.showToastMessage('Doctor saved offline successfully.');
          Navigator.of(context).pop();
          return "Doctor added offline successfully!";
        } else {
          print("⚠️ Insert operation failed.");
          return "Failed to save doctor offline.";
        }
      } catch (e) {
        print("❌ Exception during offline save: $e");
        return "Error saving doctor offline.";
      }
    }
  }
  void _clearTextFields() {
    fnameController.clear();
    mnameController.clear();
    lnameController.clear();
    degreeController.clear();
    mobileController.clear();
    emailController.clear();
    addressController.clear();
  }
  Widget _buildEndDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Blue App Bar Style Header
          Container(
            color: Colors.blue,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 16.0),
            child: Center(
              child: Text(
                "Add Doctor Details",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: fnameController,
                      decoration: InputDecoration(
                        labelText: " First Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the first name";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: mnameController,
                      decoration: InputDecoration(
                        labelText: "Middle Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                    ),
                    TextFormField(
                      controller: lnameController,
                      decoration: InputDecoration(
                        labelText: "Last Name",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the last name";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: degreeController,
                      decoration: InputDecoration(
                        labelText: "Degree",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter the degree";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: mobileController,
                      style: TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: "Mobile Number",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        counterText: "",
                      ),
                      maxLength: 10,
                      keyboardType: TextInputType.phone,
                    ),
                    TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email Id",
                        labelStyle: TextStyle(color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      style: TextStyle(fontSize: 12),
                      // validator: (value) {
                      //   if (value == null || value.isEmpty) {
                      //     return "Please enter the email id";
                      //   }
                      //   String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
                      //   RegExp regExp = RegExp(emailPattern);
                      //   if (!regExp.hasMatch(value)) {
                      //     return "Please enter a valid email address";
                      //   }
                      //   return null;
                      // },
                    ),
                    TextFormField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: "Address",
                        labelStyle: TextStyle(
                            color: Colors.grey, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      maxLines: 2,
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.0),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            String? message = await _addDoctorsDetails(context);

                            print(" Final Result Message: $message");

                            if (message != null && message.toLowerCase().contains("successfully")) {
                              Navigator.pop(context);
                            }

                            Utils.showToastMessage(message ?? "An unexpected error occurred.");
                          }
                        },
                        child: Text(
                          '+ Add Doctor',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _showReferralDrSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 150, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 300, // Set width for the popup
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      style: TextStyle(fontSize: 11.sp),
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(fontSize: 12.sp),
                        labelText: 'Search Referral Doctor',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {}); // Trigger rebuild on search
                      },
                    ),
                    //SizedBox(height: 10),

                    Container(
                        height: 200, // Set a height for the list
                        child: doctors.isNotEmpty
                            ?ListView(
                          padding: EdgeInsets.symmetric(
                              horizontal: 5.0), // Adjust as needed

                          children: doctors
                              .where((doctor) => doctor.sReferralName
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((doctor) {
                            return Container(
                              height: 40.h,
                              child: ListTile(
                                title: Text(
                                  '${doctor.sReferralTitle}. ${doctor.sReferralName}',
                                  style: TextStyle(fontSize: 12.sp),
                                ),
                                onTap: () {
                                  setState(() {
                                    selectedDoctor =
                                        doctor; // Update selected doctor
                                  });
                                  Navigator.pop(context); // Close the popup
                                  // Call setState in the parent widget to update UI
                                  this.setState(() {});
                                },
                              ),
                            );
                          }).toList(),
                        )
                            :Center(
                            child: Text('No record found')

                        )
                    ),

                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Future.delayed(Duration(milliseconds: 100), () {
                                _scaffoldKey.currentState?.openEndDrawer();
                              });
                            },
                            child: Text(
                              '+ Add',
                              style: TextStyle(color: Colors.blue, fontSize: 12.sp),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Close',
                              style: TextStyle(color: Colors.red, fontSize: 12.sp),
                            ),
                          ),
                        ],
                      ),

                    )
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  void showDuplicateProfileTestPopup(BuildContext context,
      TestProfileResponse item, List<Map<String, String>> list) {
    bool isContinueWithCancel = false; // Moved outside to persist state
    TextEditingController actualController = new TextEditingController();
    TextEditingController updatedPriceController = new TextEditingController();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Duplicate Test",
      pageBuilder: (context, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Duplicate Tests",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: Icon(Icons.close, color: Colors.black),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                            Divider(color: Colors.grey),
                            SizedBox(height: 20),

                            if (item.isprofile == true)
                              _buildKeyValueRow("Profile Name",
                                  item.profileData?.profileName ?? ""),
                            if (item.isprofile == true)
                              _buildKeyValueRow(
                                  "Profile Price",
                                  item.profileData?.profilePrice.toString() ??
                                      ""),
                            if (item.isprofile == true)
                              _buildKeyValueRow("Profile Price Type",
                                  item.profileData?.profilePriceTypeName ?? ""),

                            SizedBox(height: 20),

                            if (item.isprofile == true)
                              ListView.builder(
                                itemCount: list.length,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final testItem = list[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        _buildInfoText(testItem['message'] ??
                                            'No message'),
                                        _buildKeyValueRow("Test Price",
                                            testItem['price'] ?? 'N/A'),
                                      ],
                                    ),
                                  );
                                },
                              ),

                            SizedBox(height: 20),

                            if (isContinueWithCancel)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 110,
                                        child: Text("Actual Price :",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      SizedBox(
                                        width: 100,
                                        child: TextField(
                                          readOnly: true,
                                          controller: actualController,
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(),
                                            isDense: true,
                                            contentPadding:
                                            EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 110,
                                        child: Text("Updated Price :",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      SizedBox(
                                        width: 100,
                                        child: TextField(
                                          controller: updatedPriceController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(),
                                            isDense: true,
                                            contentPadding:
                                            EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: !isContinueWithCancel
                          ? Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _buildActionButton(
                                  "Continue with Cancelled",
                                  Colors.blue,
                                      () {
                                    double totalPrice =
                                        item.profileData?.profilePrice ??
                                            0.0;
                                    double sumOfDuplicateTest =
                                    getTotalPrice(list);
                                    setState(() {
                                      isContinueWithCancel = true;
                                      actualController.text =
                                          (totalPrice).toString();
                                      updatedPriceController.text =
                                          (totalPrice - sumOfDuplicateTest)
                                              .toString();
                                    });
                                  },
                                ),
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: _buildActionButton(
                                  "Continue",
                                  Colors.blue[900]!,
                                      () {
                                    _addTest(item, false);
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: _buildActionButton(
                                  "Close",
                                  Colors.amber.shade900,
                                      () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            ],
                          )
                          : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildActionButton(
                            "Confirm",
                            Colors.red.shade500,
                                () {
                              List<String> cancelledServiceId = list
                                  .map((d) => d['id']
                                  .toString()) // Ensure it's String
                                  .toSet()
                                  .toList(); // Convert Set back to List

                              CancelledServiceInProfile c =
                              new CancelledServiceInProfile(
                                  profileId: item
                                      .profileData?.profileId
                                      .toString() ??
                                      "",
                                  cancelledServiceIds:
                                  cancelledServiceId ?? []);

                              CancelledProfileAmount ca =
                              new CancelledProfileAmount(
                                  profileId: item
                                      .profileData?.profileId
                                      .toString() ??
                                      "",
                                  amount: double.parse(
                                      updatedPriceController
                                          .text) ??
                                      0.0);

                              setState(() {
                                cancelledServicesInProfiles.add(c);
                                cancelledProfilesAmounts.add(ca);
                                profiles.add(item.profileData?.profileId
                                    .toString() ??
                                    "");

                                // Update profile price
                                item.profileData?.profilePrice =
                                    double.parse(
                                        updatedPriceController.text);

                                final duplicateIds =
                                list.map((d) => d['id']).toSet();

                                // Reset duplicate test prices to 0

                                for (var test
                                in item.profileData?.profileTests ??
                                    []) {
                                  final testId = test.iTestID.toString();
                                  if (duplicateIds.contains(testId)) {
                                    test.price = 0.0;
                                  }
                                }

                                /* // Remove tests whose ID is in the duplicate list
                                      item.profileData?.profileTests
                                          .removeWhere(
                                        (test) => duplicateIds
                                            .contains(test.iTestID.toString()),
                                      );*/
                              });

                              _addTest(item, false);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  double getTotalPrice(List<Map<String, String>> list) {
    double total = 0.0;

    for (var item in list) {
      final priceStr = item['price'];
      if (priceStr != null) {
        // Try to parse the string to a double
        final price = double.tryParse(priceStr);
        if (price != null) {
          total += price;
        }
      }
    }

    return total;
  }

  Widget _buildInfoText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: TextStyle(fontWeight: FontWeight.w700)),
    );
  }
  void showDuplicateTestPopup(String msg, TestProfileResponse item) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Duplicate Test",
      pageBuilder: (context, animation, secondaryAnimation) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Duplicate Tests",
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: Icon(Icons.close, color: Colors.black),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        Divider(color: Colors.grey),

                        if (msg != null)
                          _buildInfoText(
                            msg,
                          ),
                        if (item.isprofile == true && msg != null)
                          SizedBox(height: 20),

                        if (item.isprofile == true)
                          _buildKeyValueRow("Profile Name",
                              item.profileData?.profileName ?? ""),
                        if (item.isprofile == true)
                          _buildKeyValueRow("Profile Price ",
                              item.profileData?.profilePrice.toString() ?? ""),
                        if (item.isprofile == true)
                          _buildKeyValueRow("Profile Price Type ",
                              item.profileData?.profilePriceTypeName ?? ""),

                        SizedBox(height: 20),
                        if (item.isprofile == true)
                          ListView.builder(
                            itemCount:
                            item.profileData?.profileTests?.length ?? 0,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final testItem =
                              item.profileData?.profileTests![index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildInfoText(
                                        testItem?.sTestName! ?? 'No message'),
                                    _buildKeyValueRow("Test Price",
                                        testItem?.price.toString() ?? 'N/A'),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),

                // Bottom fixed buttons
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          "Continue with Cancelled",
                          Colors.blue,
                              () {
                            setState(() {
                              String? price = "0.0";
                              if (item.isprofile!) {
                                item.profileData?.profilePrice =
                                    double.parse(price);
                              } else {
                                item.testData?.iRate = double.parse(price);
                              }
                            });
                            _addTest(item, true);
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      SizedBox(width: 5),
                      Expanded(
                        child: _buildActionButton(
                          "Continue",
                          Colors.blue[900]!,
                              () {
                            //_addTest(item, false);
                            Navigator.of(context).pop();

                            _addTest(item, false);
                          },
                        ),
                      ),
                      SizedBox(width: 5),
                      Expanded(
                        child: _buildActionButton(
                          "Close",
                          Colors.amber.shade900,
                              () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildKeyValueRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 140,
              child: Text("$key :",
                  style: TextStyle(fontWeight: FontWeight.w700))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
  List<Map<String, String>> findDuplicateTestsWithSelected({
    required TestProfileResponse item,
    required List<SelectedTestProfileResponse> selectedTests,
  }) {
    final List<Map<String, String>> duplicates = [];

    if (item.isprofile == true) {
      final currentProfileTests = item.profileData?.profileTests ?? [];

      for (var test in currentProfileTests) {
        final testId = test.iTestID.toString();
        final testName = test.sTestName;
        final testPrice = test.price.toStringAsFixed(0);

        for (var selected in selectedTests) {
          if (!selected.isCancelled) {
            if (selected.testSelected.isprofile == true) {
              final selectedProfileName =
                  selected.testSelected.profileData?.profileName ??
                      "Unnamed Profile";
              final selectedTestsInProfile =
                  selected.testSelected.profileData?.profileTests ?? [];

              if (selectedTestsInProfile
                  .any((t) => t.iTestID.toString() == testId)) {
                duplicates.add({
                  'id': testId,
                  'message':
                  "$testName is already present in Test Profile: $selectedProfileName",
                  'price': testPrice,
                });
              }
            } else {
              final selectedTestId =
                  selected.testSelected.testData?.iServiceID ?? '';
              if (selectedTestId == testId) {
                final selectedName =
                    selected.testSelected.testData?.sServiceName ??
                        "Unnamed Test";

                duplicates.add({
                  'id': testId,
                  'message':
                  "$testName is already present as a Single Test: $selectedName",
                  'price': testPrice,
                });
              }
            }
          }
        }
      }
    } else {
      // Case: item is a Single Test
      final newTestId = item.testData?.iServiceID ?? '';
      final testName = item.testData?.sServiceName ?? 'Unnamed Test';
      final testPrice = item.testData?.iRate.toStringAsFixed(0) ?? '0';

      for (var selected in selectedTests) {
        if (!selected.isCancelled) {
          if (selected.testSelected.isprofile == true) {
            final profileName =
                selected.testSelected.profileData?.profileName ??
                    "Unnamed Profile";
            final profileTests =
                selected.testSelected.profileData?.profileTests ?? [];

            if (profileTests
                .any((test) => test.iTestID.toString() == newTestId)) {
              duplicates.add({
                'id': newTestId,
                'message':
                "$testName already exists inside Test Profile: $profileName",
                'price': testPrice,
              });
            }
          } else {
            final selectedTestId =
                selected.testSelected.testData?.iServiceID ?? '';
            if (selectedTestId == newTestId) {
              final selectedName =
                  selected.testSelected.testData?.sServiceName ??
                      "Unnamed Test";

              duplicates.add({
                'id': newTestId,
                'message':
                "$testName already exists as a Single Test: $selectedName",
                'price': testPrice,
              });
            }
          }
        }
      }
    }
    return duplicates;
  }

  void _showProfileSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position: RelativeRect.fromLTRB(100, 200, 0, 0),
      items: [
        PopupMenuItem(
          padding: EdgeInsets.zero,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: 260.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Search Test',
                          labelStyle: TextStyle(fontSize: 12.sp),
                          border: OutlineInputBorder(),
                        ),
                        style: TextStyle(fontSize: 11.sp),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    SizedBox(height: 5),
                    Container(
                      height: 200,
                      child: lstTestProfile.isNotEmpty
                          ? ListView(
                        children: lstTestProfile.where((item) {
                          final name = item.isprofile == true
                              ? item.profileData?.profileName ?? ''
                              : item.testData?.sServiceName ?? '';
                          return name.toLowerCase().contains(
                              _searchController.text.toLowerCase());
                        }).map((item) {
                          final isProfile = item.isprofile == true;
                          final name = isProfile
                              ? item.profileData?.profileName ?? ''
                              : item.testData?.sServiceName ?? '';
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              bool isDuplicate = false;
                              String? duplicateName;
                              String? msg;
                              bool isAllMatch = false;

                              for (var data in selectedTests) {
                                if (data.testSelected
                                    .toJson()
                                    .toString() ==
                                    item.toJson().toString() &&
                                    data.isCancelled == false) {
                                  isDuplicate = true;
                                  isAllMatch = true;
                                  duplicateName = item.isprofile == true
                                      ? item.profileData?.profileName
                                      : item.testData?.sServiceName;

                                  msg = "${duplicateName} already exist";

                                  break;
                                }
                              }

                              if (!isDuplicate &&
                                  item.isprofile == false) {
                                final newTestId =
                                    item.testData?.iServiceID;
                                for (var data in selectedTests) {
                                  if (data.testSelected?.isprofile ==
                                      true) {
                                    final tests = data.testSelected
                                        ?.profileData?.profileTests ??
                                        [];

                                    if (tests.any((test) =>
                                    test.iTestID.toString() ==
                                        newTestId) &&
                                        data.isCancelled == false) {
                                      isDuplicate = true;
                                      duplicateName =
                                          item.testData?.sServiceName;

                                      msg =
                                      "$duplicateName already exist in the ${data.testSelected.profileData?.profileName ?? ""}";

                                      break;
                                    }
                                  }
                                }
                              }
                              if (!isDuplicate &&
                                  item.isprofile == true) {
                                final tests =
                                    item.profileData?.profileTests ?? [];

                                for (var test in tests) {
                                  final newTestId =
                                  test.iTestID.toString();

                                  for (var data in selectedTests) {
                                    if (!data.isCancelled) {
                                      if (data.testSelected.isprofile ==
                                          false) {
                                        // Check inside Single Verf (already handled)
                                        if (data.testSelected.testData
                                            ?.iServiceID ==
                                            newTestId) {
                                          isDuplicate = true;
                                          duplicateName = duplicateName ==
                                              null
                                              ? test.sTestName
                                              : "$duplicateName, ${test.sTestName}";
                                        }
                                      } else {
                                        // ✅ ELSE PART: Check inside other selected profiles
                                        final otherProfileName = data
                                            .testSelected
                                            .profileData
                                            ?.profileName ??
                                            "Unnamed Profile";
                                        final otherProfileTests = data
                                            .testSelected
                                            .profileData
                                            ?.profileTests ??
                                            [];

                                        if (otherProfileTests.any((t) =>
                                        t.iTestID.toString() ==
                                            newTestId)) {
                                          isDuplicate = true;
                                          duplicateName = duplicateName ==
                                              null
                                              ? "${test.sTestName} (in $otherProfileName)"
                                              : "$duplicateName, ${test.sTestName} (in $otherProfileName)";
                                        }
                                      }
                                    }
                                  }
                                }

                                msg =
                                "$duplicateName already exist in the ${item.profileData?.profileName}";
                              }

                              if (isAllMatch && isDuplicate) {
                                Navigator.pop(context);
                                Utils.showToastMessage(msg!);
                              } else if (isDuplicate) {
                                Navigator.pop(context);

                                if (item.isprofile == true) {
                                  List<Map<String, String>>
                                  duplicateList =
                                  findDuplicateTestsWithSelected(
                                    item: item,
                                    selectedTests: selectedTests,
                                  );

                                  showDuplicateProfileTestPopup(
                                      context, item, duplicateList);
                                } else {
                                  showDuplicateTestPopup(msg!, item);
                                  print(
                                      "Duplicate found: $duplicateName");
                                }
                              } else {
                                _addTest(item, false);
                                Navigator.pop(context);
                                print(
                                    "Added: ${item.isprofile == true ? item.profileData?.profileName : item.testData?.sServiceName}");
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 12.0),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: TextStyle(fontSize: 12.sp)),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.isprofile!
                                          ? Colors.green
                                          : Colors.blue,
                                      borderRadius:
                                      BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      isProfile
                                          ? "Test Profile" //item.profileData!.profilePriceTypeName!
                                          : item.testData!.sServiceType!,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Container(
                                    margin: EdgeInsets.only(top: 2),
                                    height: 2,
                                    color: Colors.blue,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      )
                          : Center(child: Text('No record found')),
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Close',
                            style:
                            TextStyle(color: Colors.blue, fontSize: 12.sp)),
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
  void _showTestSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();

    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 200, 0, 0), // Adjust position as needed
      items: [
        PopupMenuItem(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    style: TextStyle(fontSize: 11.sp),
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelStyle: TextStyle(fontSize: 12.sp),
                      labelText: 'Search Test',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {}); // Trigger rebuild on search
                    },
                  ),
                  //SizedBox(height: 10),
                  Container(
                      height: 200, // Set a height for the list
                      width: double.maxFinite,
                      child:testNames.isNotEmpty
                          ?  ListView(
                        padding: EdgeInsets.symmetric(horizontal: 5.0),
                        children: testNames
                            .where((test) => test.sServiceName
                            .toLowerCase()
                            .contains(_searchController.text.toLowerCase()))
                            .map((test) {
                          return Container(
                            height: 40.h,
                            child: ListTile(
                              title: Text(
                                test.sServiceName,
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              onTap: () {
                                // _addTest(test); // Add selected test
                                Navigator.pop(context); // Close the popup
                              },
                            ),
                          );
                        }).toList(),
                      )
                          :Center(
                          child: Text('No record found')

                      )
                  ),
                  SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the popup
                      },
                      child: Text('Close',
                          style:
                          TextStyle(color: Colors.blue, fontSize: 12.sp)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _addTest(TestProfileResponse test, bool flag) {
    SelectedTestProfileResponse t =
    new SelectedTestProfileResponse(testSelected: test, isCancelled: flag);
    selectedTests.add(t);

    setState(() {
      totalAmount += (test.isprofile == true
          ? test.profileData!.profilePrice ?? 0.0
          : test.testData?.iRate ?? 0.0);

      double discountPercentage = double.tryParse(
          _discountController.text.replaceAll('%', '').trim()) ??
          0.0;

      double discountAmount = totalAmount * (discountPercentage / 100.0);
      _discountAmountController.text = discountAmount.toStringAsFixed(2);

      // Update amount controller
      // _amountController.text = '${totalAmount.toStringAsFixed(2)}';
      double discountAmmount =
          double.tryParse(_discountAmountController.text) ?? 0.0;
      double amount = double.tryParse(_amountController.text) ?? 0.0;
      double finalAmount = totalAmount;

      _pendingController.text =
      '${(finalAmount - discountAmmount - amount).toStringAsFixed(2)}';

      // Calculate and update discount amount
      //double discountAmount = totalAmount - finalAmount;
      //_discountAmountController.text = '${discountAmount.toStringAsFixed(2)}';
    });
  }

  void _removeTest(int index) {
    setState(() {
      totalAmount -= (selectedTests[index].testSelected?.isprofile == true
          ? selectedTests[index].testSelected?.profileData!.profilePrice ?? 0.0
          : selectedTests[index].testSelected?.testData?.iRate ?? 0.0);

      selectedTests.removeAt(index);

      // Update amount controller
      //  _amountController.text = '${totalAmount.toStringAsFixed(2)}';

      // Calculate and update pending amount
      double finalAmount = _calculateFinalAmount();
      //  _pendingController.text = '${finalAmount.toStringAsFixed(2)}';

      // Calculate and update discount amount
      double discountAmount = totalAmount - finalAmount;
      _discountAmountController.text = '${discountAmount.toStringAsFixed(2)}';

      double discountAmmount =
          double.tryParse(_discountAmountController.text) ?? 0.0;
      double amount = double.tryParse(_amountController.text) ?? 0.0;

      _pendingController.text =
      '${(totalAmount - discountAmmount - amount).toStringAsFixed(2)}';

      selectedTests.remove(index);
    });
  }

  double _calculatePendingAmount() {
    double pendingAmount;
    double discountAmount = _calculateDiscount();
    double amount = double.parse(_amountController.text);

    pendingAmount = totalAmount - (discountAmount + amount);

    return pendingAmount;
  }

  double _calculateDiscount() {
    // Parse the discount percentage from the controller text
    double discountPercentage =
        double.tryParse(_discountController.text.replaceAll('%', '').trim()) ??
            0.0;

    return totalAmount * (discountPercentage / 100.0);
  }

  double _calculateFinalAmount() {
    return totalAmount - _calculateDiscount();
  }
  Future<void> _selectDate(BuildContext context) async {
    DateTime today = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      selectableDayPredicate: (DateTime day) {
        return day.year == today.year &&
            day.month == today.month &&
            day.day == today.day;
      },
    );

    if (pickedDate != null) {
      setState(() {
        dobController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
    }
  }
  Widget _buildRow(String label, Widget widget, double height) {
    return Row(
      children: [
        Container(
          height: height,
          width: 120.w, // Fixed width for the label
          child: Align(
            alignment: Alignment
                .centerLeft, // Align label to the left and center vertically
            child: Text(label, style: TextStyle(fontSize: 12.sp)),
          ),
        ),
        SizedBox(width: 10.sp),
        Expanded(
          child: Container(
            height: height,
            child: widget,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: Size(375, 812), minTextAdapt: true);

    return  WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        onEndDrawerChanged: (isOpened) {
          if (!isOpened) {
            _clearTextFields();
          }
        },
        endDrawer: SafeArea(child: _buildEndDrawer()),
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: <Widget>[Container()],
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
                      'Workorder',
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
                      onTap: () {},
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

        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20.0.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRow(
                    'Patient Name',
                    GestureDetector(
                      onTap: _showPatientNameSelectionPopup,
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                selectedPatient != null
                                    ? '${selectedPatient!.sPatientName}'
                                    : 'Select Patient Name',
                                style: TextStyle(fontSize: 12.sp),
                                overflow: TextOverflow
                                    .ellipsis, // Add ellipsis if text overflows
                                softWrap: true,
                              ),
                            ),
                            if (selectedPatient !=
                                null) // Show remove button conditionally
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedPatient =
                                    null; // Reset the selected value
                                  });
                                },
                                child: Icon(
                                  Icons.close, // Cross icon
                                  color: Colors.grey,
                                  size: 16.sp,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    45.h, // Set the height of the row
                  ),
                  SizedBox(height: 20.sp),
          
                  _buildRow(
                      'Select Date',
                      TextField(
                        onTap: () {
                          _selectDate(context);
                        },
                        style: TextStyle(fontSize: 12.sp),
                        controller: dobController, // Use the existing controller
                        readOnly: true,
                        decoration: InputDecoration(
                          suffixIcon: Icon(Icons.calendar_month_outlined),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 1.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 12.0.sp, horizontal: 16.0),
                        ),
                      ),
                      45.h),
                  SizedBox(height: 10.sp),
                  _buildRow(
                    'Sample collection',
                    DropdownButtonFormField<SamplecollectionType>(
                      hint: Text(
                        'Sample collection',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      items: samplecollectionType.map((paymentMode) {
                        return DropdownMenuItem<SamplecollectionType>(
                          value: paymentMode,
                          child: Text(
                            paymentMode.type,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedsampleCollectionType =
                              value; // Update selected payment mode
                        });
                      },
                      value:
                      selectedsampleCollectionType, // Bind to the selected payment mode
                      isExpanded: true, // Make the dropdown take the full width
                    ),
                    50.h, // Set the height of the row
                  ),
          
                  SizedBox(height: 10.sp),
                  _buildRow(
                    'Phlebotomists',
                    GestureDetector(
                      onTap: _showPhlebotomistsSelectionPopup,
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                selectedPhlebotomistList == null ||
                                    selectedPhlebotomistList!.sName == null
                                    ? 'Select Phlebotomists'
                                    : '${selectedPhlebotomistList!.sName}',
                                style: TextStyle(fontSize: 12.sp),
                                overflow: TextOverflow
                                    .ellipsis, // Add ellipsis if text overflows
                                softWrap: true,
                              ),
                            ),
                            if (selectedPhlebotomistList != null &&
                                selectedPhlebotomistList!.sName !=
                                    null) // Show remove button conditionally
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedPhlebotomistList =
                                    null; // Reset the selected value
                                  });
                                },
                                child: Icon(
                                  Icons.close, // Cross icon
                                  color: Colors.grey,
                                  size: 16.sp,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    45.h, // Set the height of the row
                  ),
          
                  SizedBox(height: 10.sp),
          
                  _buildRow(
                    'Referral Doctor',
                    GestureDetector(
                      onTap: _showReferralDrSelectionPopup,
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                selectedDoctor != null
                                    ? '${selectedDoctor!.sReferralTitle}. ${selectedDoctor!.sReferralName}'
                                    : 'Select Referral Doctor',
                                style: TextStyle(fontSize: 12.sp),
                                overflow: TextOverflow
                                    .ellipsis, // Add ellipsis if text overflows
                                softWrap: true,
                              ),
                            ),
                            if (selectedDoctor !=
                                null) // Show remove button conditionally
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedDoctor =
                                    null;
                                    _fetchReferralDrDetails();
                                  });
                                },
                                child: Icon(
                                  Icons.close, // Cross icon
                                  color: Colors.grey,
                                  size: 16.sp,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    45.h, // Set the height of the row
                  ),
                  SizedBox(height: 10.sp),
                  // Select Test Dropdown
                  _buildRow(
                      'Select Test',
                      GestureDetector(
                        onTap:
                        _showProfileSelectionPopup, // _showTestSelectionPopup,
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            selectedTest?.sServiceName ?? 'Select Test',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ),
                      ),
                      45.h),
                  SizedBox(height: 10.sp),
                  if (selectedTests.isNotEmpty)
                    Table(
                      border: TableBorder(
                        top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        left: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        right: BorderSide(color: Color(0xffececec), width: 1.5.w),
                        bottom:
                        BorderSide(color: Color(0xffececec), width: 1.5.w),
                        horizontalInside:
                        BorderSide(color: Color(0xffececec), width: 1.5.w),
                      ),
                      columnWidths: {
                        0: FixedColumnWidth(115.w), // Test column
                        1: FixedColumnWidth(110.w), // Service Type column
                        2: FixedColumnWidth(70.w), // Rate column
                        3: FixedColumnWidth(40.w), // Delete button column
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: Colors.lightBlue[50]),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                alignment: Alignment.centerLeft,
                                child: Text('Test',
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                alignment: Alignment.centerLeft,
                                child: Text('Service Type',
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                alignment: Alignment.centerLeft,
                                child: Text('Rate',
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text('',
                                  style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black)), // Empty for header
                            ),
                          ],
                        ),
                        ...selectedTests.asMap().entries.map((entry) {
                          int index = entry.key;
                          var test = entry.value;
                          return TableRow(
                            decoration: BoxDecoration(
                                color: test.isCancelled == true
                                    ? Colors.red.shade200
                                    : Colors.white),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      test.testSelected?.isprofile == true
                                          ? test.testSelected?.profileData!
                                          .profileName ??
                                          ""
                                          : test.testSelected?.testData
                                          ?.sServiceName ??
                                          "",
                                      style: TextStyle(fontSize: 11.sp)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      test.testSelected?.isprofile == true
                                          ? "Test Profile"
                                          : test.testSelected?.testData
                                          ?.sServiceType ??
                                          "",
                                      style: TextStyle(fontSize: 11.sp)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      test.testSelected?.isprofile == true
                                          ? test.testSelected?.profileData!
                                          .profilePrice
                                          .toString() ??
                                          ""
                                          : test.testSelected?.testData?.iRate
                                          .toString() ??
                                          "",
                                      style: TextStyle(fontSize: 11.sp)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: IconButton(
                                    icon: Icon(Icons.delete,
                                        color: Colors.red, size: 16.sp),
                                    onPressed: () {
                                      _removeTest(index);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
          
                  SizedBox(height: 10.sp),
                  _buildRow(
                      'Total Amount (₹)',
                      Text(
                        ':  ${totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      20.h),
                  SizedBox(height: 20.sp),
          
                  _buildRow(
                    'Payment Mode *',
                    DropdownButtonFormField<PaymentMode>(
                      hint: Text(
                        'Select Payment Mode',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      items: paymentModes.map((paymentMode) {
                        return DropdownMenuItem<PaymentMode>(
                          value: paymentMode,
                          child: Container(
                            height: 20.h,
                            child: Text(
                              paymentMode.paymentMode,
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedPaymentMode =
                              value; // Update selected payment mode
                        });
                      },
                      value:
                      selectedPaymentMode, // Bind to the selected payment mode
                      isExpanded: true, // Make the dropdown take the full width
                    ),
                    50.h, // Set the height of the row
                  ),
                  SizedBox(height: 10.sp),
                  _buildRow('Amount', StatefulBuilder(
                    builder: (context, setStateB) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  style: TextStyle(fontSize: 12.sp),
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    setState(() {
                                      double enteredAmount =
                                          double.tryParse(value) ?? 0.0;
                                      double discountAmount = double.tryParse(
                                          _discountAmountController.text) ??
                                          0.0;
          
                                      // ✅ Validation check
                                      amountInvalid = enteredAmount > totalAmount;
          
                                      // ✅ Update pending value
                                      if (totalAmount == 0.0) {
                                        _pendingController.text =
                                            (enteredAmount - discountAmount)
                                                .toStringAsFixed(2);
                                      } else {
                                        _pendingController.text = (totalAmount -
                                            enteredAmount -
                                            discountAmount)
                                            .toStringAsFixed(2);
                                      }
                                    });
          
                                    setStateB(() {}); // local rebuild
                                  },
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: amountInvalid
                                            ? Colors.red
                                            : Colors.grey,
                                        width: 1.0,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: amountInvalid
                                            ? Colors.red
                                            : Colors.grey,
                                        width: 1.0,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: amountInvalid
                                            ? Colors.red
                                            : Colors.purple.shade900,
                                        width: 1.5,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 12.0.sp,
                                      horizontal: 16.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (amountInvalid)
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Amount cannot exceed total amount.',
                                style:
                                TextStyle(color: Colors.red, fontSize: 10.sp),
                              ),
                            ),
                        ],
                      );
                    },
                  ), amountInvalid ? 70.h : 53.h),
          
                  SizedBox(height: 20.sp),
          
                  _buildRow(
                    'Discount',
                    StatefulBuilder(
                      builder: (context, setState) {
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: TextStyle(fontSize: 12.sp),
                                controller:
                                _discountController, // Use the existing controller
                                keyboardType:
                                TextInputType.number, // Show numeric keyboard
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderSide:
                                    BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 12.0.sp, horizontal: 16.0),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    // Calculate and update pending amount
                                    double finalAmount = _calculateFinalAmount();
                                    double enteredAmount =
                                        double.tryParse(value) ?? 0.0;
                                    double amount =
                                        double.tryParse(_amountController.text) ??
                                            0.0;
          
                                    if (totalAmount == 0.0) {
                                      if (amount == 0.0) {
                                        double discountAmount = finalAmount;
                                        _discountAmountController.text =
                                        '${discountAmount.toStringAsFixed(2)}';
          
                                        double pendingAmount = discountAmount;
                                        _pendingController.text =
                                            pendingAmount.toStringAsFixed(2);
                                      } else {
                                        double discountAmount =
                                            totalAmount - finalAmount;
                                        _discountAmountController.text =
                                        '${discountAmount.toStringAsFixed(2)}';
          
                                        double pendingAmount =
                                            totalAmount - (amount + discountAmount);
                                        _pendingController.text =
                                            pendingAmount.toStringAsFixed(2);
                                      }
                                    } else {
                                      if (amount == 0.0) {
                                        double discountAmount =
                                            totalAmount - finalAmount;
                                        _discountAmountController.text =
                                        '${discountAmount.toStringAsFixed(2)}';
          
                                        double pendingAmount =
                                            totalAmount - discountAmount;
                                        _pendingController.text =
                                            pendingAmount.toStringAsFixed(2);
                                      } else {
                                        double discountAmount =
                                            totalAmount - finalAmount;
                                        _discountAmountController.text =
                                        '${discountAmount.toStringAsFixed(2)}';
          
                                        double pendingAmount =
                                            totalAmount - (amount + discountAmount);
                                        _pendingController.text =
                                            pendingAmount.toStringAsFixed(2);
                                      }
                                    }
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                                width:
                                8.0), // Add some space between the TextField and the %
                            Text('%',
                                style: TextStyle(
                                    fontSize: 12.sp)), // Display the % symbol
                          ],
                        );
                      },
                    ),
                    45.h,
                  ),
                  SizedBox(height: 10.sp),
          
                  _buildRow(
                    '',
                    StatefulBuilder(
                      builder: (context, setState) {
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: TextStyle(fontSize: 12.sp),
                                controller:
                                _discountAmountController, // Use the existing controller
                                keyboardType:
                                TextInputType.number, // Show numeric keyboard
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderSide:
                                    BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 12.0.sp, horizontal: 16.0),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    double enteredAmount =
                                        double.tryParse(value) ?? 0.0;
          
                                    double discount =
                                        (enteredAmount / totalAmount) * 100;
          
                                    _discountController.text =
                                        discount.toStringAsFixed(2);
          
                                    double amount =
                                        double.tryParse(_amountController.text) ??
                                            0.0;
          
                                    double pending =
                                        totalAmount - (amount + enteredAmount);
                                    _pendingController.text =
                                        pending.toStringAsFixed(2);
                                  });
                                },
                              ),
                            ),
                            SizedBox(
                                width:
                                8.0), // Add some space between the TextField and the %
                            Text('₹',
                                style: TextStyle(
                                    fontSize: 12.sp)), // Display the % symbol
                          ],
                        );
                      },
                    ),
                    45.h,
                  ),
          
                  SizedBox(height: 10.sp),
                  _buildRow(
                      'Pending',
                      TextField(
                        style: TextStyle(fontSize: 12.sp),
                        controller:
                        _pendingController, // Use the existing controller
                        readOnly: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 1.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 12.0.sp, horizontal: 16.0),
                        ),
                      ),
                      45.h),
          
                  SizedBox(height: 20.sp),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle save logic here
                        validation();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: Text('Save',
                          style: TextStyle(fontSize: 12.sp, color: Colors.white)),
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

  void validation() {
    if (selectedPatient?.iPatientID == null) {
      Utils.showToastMessage('Select Patient');
    } else if (dobController.text.isEmpty) {
      Utils.showToastMessage('Select Date');
    } else if (selectedTests.length == 0) {
      Utils.showToastMessage('Select Test');
    }
    else if (_amountController.text.isNotEmpty &&
        selectedPaymentMode?.paymentModeID == null) {
      Utils.showToastMessage('Please select a payment mode');
    } else if (_amountController.text.isNotEmpty && amountInvalid) {
      Utils.showToastMessage('Amount cannot exceed total amount');
    }
    /*else if (_amountController.text.isEmpty && selectedPaymentMode?.paymentModeID==null) {
      Utils.showToastMessage('Select Payment Mode');
    } else if (amountInvalid) {
      Utils.showToastMessage('Amount cannot exceed total amount');
    }
    else if (_amountController.text.isEmpty) {
       Utils.showToastMessage('Enter Amount');
    }*/
    else if (_amountController.text.isEmpty) {
      // Utils.showToastMessage('Enter Amount');
      _amountController.text = '0.0';
      _savePatientDetails();
    } else {
      _savePatientDetails();
    }
  }

  Future<void> _savePatientDetails() async {
    bool refresh = false;

    var inputFormat = DateFormat('dd/MM/yyyy');
    var date1 = inputFormat.parse(dobController.text);

    var outputFormat = DateFormat('yyyy-MM-dd');
    // var date2 = outputFormat.format(date1);
    var date2 = DateFormat('yyyy-MM-dd').format(DateTime.now());
    List<int> cancelService = [];
    services = [];
    profiles = [];

    for (var a in selectedTests) {
      if (a.testSelected.isprofile == true) {
        // only store profile IDs
        profiles.add(a.testSelected.profileData?.profileId.toString() ?? '');
      } else {
        // it’s a test
        Service s = Service(
          serviceId: a.testSelected.testData?.iServiceID.toString() ?? "",
          serviceName: a.testSelected.testData?.sServiceName.toString() ?? "",
        );
        services.add(s);

        // if cancelled, mark in cancelService
        if (a.isCancelled == true) {
          cancelService.add(int.parse(a.testSelected.testData!.iServiceID));
        }
      }
    }


    Map<String, dynamic> requestBody = {
      "iPatientID": selectedPatient?.iPatientID ?? '0',
      "iReferralID": selectedDoctor?.iReferralID ?? '0',
      "iSamplesToBeCollectedAt": selectedsampleCollectionType?.id ?? 0,
      "iSamplesToBeCollectedBy": selectedPhlebotomistList?.iStaffID ?? 0,
      "schedule_date": date2 /*dobController.text*/,
      "schedule_time": "00:00:00",
      "sScheduleNotes": "",
      "aServices": services ?? [],
      "aCancleServices": cancelService ?? [],
      "aCancledServiceArryInProfile": cancelledServicesInProfiles ?? [],
      "aCanclledProfilesAmount": cancelledProfilesAmounts ?? [],
      "aProfiles": profiles ?? [],
      "aPaymentDetails": {
        "iPaymentMode": selectedPaymentMode?.paymentModeID ?? 0,
        "sPaymentNote": selectedPaymentMode?.paymentMode ?? '',
        "iPaymentDiscount": double.parse(_discountAmountController.text) ?? 0.0,
        "iAmountPaid": double.parse(_amountController.text) ?? 0.0
      },
      "schedule_ndhb_token": widget.accessToken ?? '',
      "schedule_ndhb_health_id": widget.sHealthID ?? ''
    };
    String patient = jsonEncode(selectedPatient);
    print("request: ${jsonEncode(requestBody)}");

    Map<String, dynamic> data = {
      "iPatientID": selectedPatient?.iPatientID ?? '0',
      "sReferralName": selectedDoctor?.sReferralName ?? '',
      "date": date2 /*dobController.text*/,
      "phlebotomist": selectedPhlebotomistList?.sName ?? '',
      "Sample_Collection": selectedsampleCollectionType?.type ?? '',
      "amount": _amountController.text ?? "",
      "paymentModes": selectedPaymentMode?.paymentMode ?? '',
      "totalAmount": totalAmount ?? 0.0,
      "patient": patient
    };

    String jsonRequestBody = jsonEncode(requestBody);
    String details = jsonEncode(data);
    String patientNumber = jsonEncode(selectedPatient?.sPatientNo ?? '0');
    String iPatientID = jsonEncode(selectedPatient?.iPatientID ?? '0');
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');
    String selectedTestsJson =
    jsonEncode(selectedTests.map((e) => e.toJson()).toList());

    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url = 'https://api.medixcel.in/api/v6/app/addWorkorder';

        final box = GetStorage();
        // Create the request body
        /*
        Map<String, dynamic> requestBody = {
          "iPatientID": selectedPatient?.iPatientID ?? '0',
          "iReferralID": selectedDoctor?.iReferralID??'0',
          "iSamplesToBeCollectedAt": selectedsampleCollectionType?.id??0,
          "iSamplesToBeCollectedBy": selectedPhlebotomistList?.iStaffID??0,
          "schedule_date": dobController.text,
          "schedule_time": "00:00:00",
          "sScheduleNotes": "",
          "aServices":selectedTests,
          "aPaymentDetails": {
            "iPaymentMode":  selectedPaymentMode?.paymentModeID ?? 0,
            "sPaymentNote":selectedPaymentMode?.paymentMode ?? '',
            "iPaymentDiscount":double.parse(_discountAmountController.text)??0.0,
            "iAmountPaid":double.parse(_amountController.text)??0.0
          }
        };

        // Convert the Map to a JSON string
        String jsonRequestBody = jsonEncode(requestBody);


         */
        // Make the POST request
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken', // Replace with your token
          },
          body: jsonRequestBody,
        );

        print("request: ${jsonEncode(requestBody)}");

        // Handle the response
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          WorkorderResponse workorderResponse =
          WorkorderResponse.fromJson(jsonResponse);
          Utils.showToastMessage(workorderResponse.sMessage ?? '');
          Navigator.pop(context);
          refresh = true;

          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        if (refresh) {
          Navigator.of(context).pop(1);
        } else {
          Navigator.pop(context);
        }
      }
    } else {
      try {
        _onLoading();

        await WorkorderRequestTable.initializeDatabase();

        Map<String, dynamic> data = {
          'patientNumber': jsonDecode(patientNumber),
          'iPatientID': jsonDecode(iPatientID),
          'user_id': userId,
          'request': jsonRequestBody,
          'details': details,
          'selectedTests': selectedTestsJson,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await WorkorderRequestTable.checkExistence(
            "iPatientID= ? AND patientNumber = ? AND isactive=?",
            [iPatientID, patientNumber, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          Map<String, dynamic> updatedData = {
            'isactive': '0',
          };

          int result = await WorkorderRequestTable.update(
              updatedData,
              "iPatientID= ? AND patientNumber = ? AND isactive=?",
              [iPatientID, patientNumber, 1]);

          int resultInsert = await WorkorderRequestTable.insert(data);

          print("Updated record, rows affected: $result");
          print("Insert record, rows affected: $resultInsert");

          if (resultInsert > 0) {
            Navigator.pop(context);
            refresh = true;
          }
        } else {
          int result = await WorkorderRequestTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            Navigator.pop(context);
            refresh = true;
          }
        }

        List<Map<String, dynamic>> results =
        await WorkorderRequestTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        if (results.isNotEmpty) {
          for (var row in results) {
            print('Data WorkorderRequestTable');
            print('iPatientID: ${row['iPatientID']}, '
                'patientNumber:${row['patientNumber']}, '
                'Request:${row['request']}');
            print('IsActive: ${row['isactive']}, '
                'CreatedBy: ${row['created_by']},'
                'CreatedDt: ${row['created_dt']}');
          }
        } else {
          print('No active requests found.');
        }

        Utils.showToastMessage('Data Uploaded to offline.');

        // Utils.showToastMessage(Constant.internetConMsg);
      } catch (e) {
        print('Error ::: $e');
      } finally {
        if (refresh) {
          Navigator.of(context).pop(1);
        } else {
          Navigator.pop(context);
        }
      }
    }
  }

  void _searchPatient(String searchText, var patientSetState) async {
    int pageNumber = 1;
    if (await Utils.isConnected()) {
      setState(() {
        isLoading = true; // Start loading
      });

      Map<String, dynamic> data = {
        "sKeyword": searchText,
        "page": pageNumber,
        "token": "QOZYCbpzFf"
      };

      final box = GetStorage();
      String token = (box.read('token') ?? '');

      SearchPatientController searchPatientController =
      SearchPatientController();

      try {
        final response =
        await searchPatientController.getSearchPatient(data, token);
        if (response != null && response.statusCode == 200) {
          SearchPatient searchPatientData =
          SearchPatient.fromJson(response.data);

          patientSetState(() {
            patientList = searchPatientData.data ?? [];
          });

          print('P:$patientList');
        } else {
          String errorMessage = response?.data['message'] ?? 'Invalid search';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = true; // Start loading
      });

      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');

        for (var result in results) {
          if (result.containsKey('patient_response')) {
            // Decode the JSON string and map each item to PatientData
            List<dynamic> response = jsonDecode(result['patient_response']);

            // Convert each item in response to PatientData
            List<PatientData> patientResponse =
            response.map((item) => PatientData.fromJson(item)).toList();

            patientList = patientResponse;
          }
        }

        patientSetState(() {
          patientList = patientList ?? [];
        });

        print('P:$patientList');
      } catch (e) {
        print('Error in Patient list $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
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
}

class SamplecollectionType {
  final String type;
  final int id;

  SamplecollectionType({required this.type, required this.id});
}
Widget _buildActionButton(
    String text,
    Color color,
    VoidCallback onPressed,
    /* {double height = 40, double width = 100}*/
    ) {
  return Container(
    /*height: height,
      width: width,*/
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Container(
      child: TextButton(
        onPressed: onPressed,
        child: Container(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 10.0),
          ),
        ),
      ),
    ),
  );
}
