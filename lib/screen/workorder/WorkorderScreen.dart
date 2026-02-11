import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/Database/Workorder/WorkorderDropdown.dart';

import '../../Database/AddDoctor/add_doctor_offline_details _table.dart';
import '../../Database/Workorder/SaveWorkorderRequestDB.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/add_doctor_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../home_screen.dart';
import '../../model/search_patient/search_patient.dart';
import '../../model/workorder/AddDoctor.dart';
import '../../model/workorder/PaymentModel.dart';
import '../../model/workorder/ReferralDoctor.dart';
import 'package:http/http.dart' as http;

import '../../model/workorder/phlebotomist_list.dart';
import '../../model/workorder/workorder_response.dart';
import '../notification/notification_screen.dart';
import '../patient/search_patient_screen.dart';

class Test {
  final String iServiceID;
  final String sServiceName;
  final String sServiceType;
  final double iRate;

  Test({
    required this.iServiceID,
    required this.sServiceName,
    required this.sServiceType,
    required this.iRate,
  });

  factory Test.fromJson(Map<String, dynamic> json) {
    return Test(
      iServiceID: json['iServiceID'],
      sServiceName: json['sServiceName'],
      sServiceType: json['sServiceType'],
      iRate: (json['iRate'] is String)
          ? double.parse(json['iRate'])
          : (json['iRate'] as num).toDouble(),
    );
  }
}

class PaymentMode {
  final String paymentMode;
  final String paymentModeID;

  PaymentMode({
    required this.paymentMode,
    required this.paymentModeID,
  });

  factory PaymentMode.fromJson(Map<String, dynamic> json) {
    return PaymentMode(
      paymentMode: json['sPaymentMode'] ?? '',
      paymentModeID: json['iPaymentModelD'] ?? '',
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

  factory ReferralDr.fromJson(Map<String, dynamic> json) {
    return ReferralDr(
      iReferralID: json['iReferralID'],
      sReferralTitle: json['sReferralTitle'],
      sReferralName: json['sReferralName'],
    );
  }
}

class WorkorderScreen extends StatefulWidget {
  String patientNumber;
  String iPatientID;
  PatientData patient;
  String accessToken;
  String sHealthID;
  bool abhaflag;

  WorkorderScreen(
      {Key? key,
        required this.patientNumber,
        required this.iPatientID,
        required this.patient,
        required this.accessToken,
        required this.sHealthID,
        required this.abhaflag
      })
      : super(key: key);

  @override
  _WorkorderScreenState createState() => _WorkorderScreenState();
}

class _WorkorderScreenState extends State<WorkorderScreen> {
  PaymentModel paymentModel = PaymentModel();
  ReferralDoctor referralDoctor = ReferralDoctor();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _discountAmountController =
  TextEditingController();
  final TextEditingController _pendingController = TextEditingController();

  PaymentMode? selectedPaymentMode; // Initialize this in your class
  String? _doctorNumber;
  bool _isDoctorAdded = false;
  num? _doctorId;
  List<PaymentMode> paymentModes = []; // Define paymentModes here
  List<ReferralDr> doctors = [];
  List<Test> testNames = []; // Initialize an empty list for test names
  ReferralDr? selectedDoctor; // Nullable if no initial selection
  Test? selectedTest; // To hold the selected test

  List<Map<String, dynamic>> selectedTests = [];
  double totalAmount = 0.0;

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
  }

//save offline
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
                        setState(() {}); // Trigger rebuild on search
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200, // Set a height for the list
                        child: phlebotomistList.data!=null
                            ?ListView(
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
          setState(() {
            // Map response data to Test objects
            testNames = (response.data['data'] as List)
                .map((test) => Test(
              iServiceID: test['iServiceID'], // Parse to int
              sServiceName: test['sServiceName'],
              sServiceType: test['sServiceType'],
              iRate: double.parse(
                  test['iRate']), // Ensure to parse as double
            ))
                .toList();
          });
        }
      } catch (e) {
        // Handle error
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

        for (var result in results) {
          if (result.containsKey('test_response')) {
            var response = jsonDecode(result['test_response']);

            List<dynamic> dataList = response['data'];

            for (var item in dataList) {
              Test data = Test.fromJson(item);
              testNames.add(data);
            }
          }
        }
        setState(() {
          testNames = testNames;
        });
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
          'sKeywords': '',
          'page': '1',
          'limit': '20'
        };

        final response = await workorderController.getReferralDrDetails(jsonData, token);

        if (response != null && response.statusCode == 200) {
          setState(() {
            referralDoctor = ReferralDoctor.fromJson(response.data);

            // Convert API data to ReferralDr list
            doctors = referralDoctor.data?.map((doc) => ReferralDr(
              iReferralID: doc.iReferralID ?? '',
              sReferralTitle: doc.sReferralTitle ?? '',
              sReferralName: doc.sReferralName ?? '',
            )).toList() ?? [];
          });
        } else {
          print('Error: ${response?.statusCode} ${response?.data}');
        }
      } catch (e) {
        print('Error fetching referral doctors: $e');
      }
    } else {
      try {
        List<Map<String, dynamic>> results = await WorkorderdropdownTable.fetchRecords(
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

    // Print the generated patient ID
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

  List<AddDocotrDetailsOfflineData> offlineDoctorDataList = [];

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
                        labelText: "First Name",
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

                            print("🔔 Final Result Message: $message");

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
                        labelText: 'Search Referral Doctor',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                        height: 200,
                        child: doctors.isNotEmpty
                            ?
                        ListView(
                          children: doctors
                              .where((doctor) => doctor.sReferralName
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase()))
                              .map((doctor) {
                            return ListTile(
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
    endDrawer: _buildEndDrawer();
  }

  void _showTestSelectionPopup() {
    final TextEditingController _searchController = TextEditingController();
    showMenu(
      color: Colors.white,
      context: context,
      position:
      RelativeRect.fromLTRB(100, 190, 0, 0), // Adjust position as needed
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
                  SizedBox(height: 10),
                  Container(
                      height: 200, // Set a height for the list
                      width: double.maxFinite,
                      child:testNames.isNotEmpty
                          ? ListView(
                        children: testNames
                            .where((test) => test.sServiceName
                            .toLowerCase()
                            .contains(_searchController.text.toLowerCase()))
                            .map((test) {
                          return ListTile(
                            title: Text(
                              test.sServiceName,
                              style: TextStyle(fontSize: 12.sp),
                            ),
                            onTap: () {
                              _addTest(test); // Add selected test
                              Navigator.pop(context); // Close the popup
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

  void _addTest(Test test) {
    selectedTests.add({
      'iServiceID': test.iServiceID,
      'sServiceName': test.sServiceName,
      'sServiceType': test.sServiceType,
      'iRate': test.iRate,
    });

    setState(() {
      totalAmount += test.iRate;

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
      totalAmount -= selectedTests[index]['iRate'];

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

    return WillPopScope(
      onWillPop: () async {

        if(widget.abhaflag){
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => MainHomeScreen(currentIndex: 0,)));
        }
        else {
          Navigator.of(context).pop(1);
        }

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

                  if(widget.abhaflag){
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => MainHomeScreen(currentIndex: 0,)));
                  }
                  else {
                    Navigator.of(context).pop(1);
                  }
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
                  Text('Patient ID: ${widget.patientNumber}',
                      style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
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

                  // Select Test Dropdown
                  _buildRow(
                      'Select Test',
                      GestureDetector(
                        onTap: _showTestSelectionPopup,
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
                        bottom: BorderSide(color: Color(0xffececec), width: 1.5.w),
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
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(test['sServiceName'],
                                      style: TextStyle(fontSize: 11.sp)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(test['sServiceType'],
                                      style: TextStyle(fontSize: 11.sp)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(test['iRate'].toString(),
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
                  /*
                  _buildRow(
                    'Select Payment Mode',
                    GestureDetector(
                      onTap: _showPaymentSelectionPopup,
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          selectedPaymentMode != null
                              ? selectedPaymentMode!.paymentMode
                              : 'Select Payment Mode',
                          style: TextStyle(fontSize: 12.sp),
                        ),
                      ),
                    ),
                    45.h, // Set the height of the row
                  ),

                 */
                  _buildRow(
                    'Payment Mode',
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
                          child: Text(
                            paymentMode.paymentMode,
                            style: TextStyle(fontSize: 12.sp),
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
                  /*
                  _buildRow(
                    'Amount',

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            style: TextStyle(fontSize: 12.sp),
                            controller: _amountController, // Use the existing controller
                            keyboardType: TextInputType.number, // Show numeric keyboard
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(vertical: 12.0.sp, horizontal: 16.0),
                            ),
                          ),
                        ),

                      ],
                    ),
                    45.h
                  ),

                   */

                  _buildRow('Amount', StatefulBuilder(
                    builder: (context, setState) {
                      return Row(
                        children: [
                          Expanded(
                            child: TextField(
                              style: TextStyle(fontSize: 12.sp),
                              controller:
                              _amountController, // Use the existing controller
                              keyboardType:
                              TextInputType.number, // Show numeric keyboard
                              onChanged: (value) {
                                setState(() {
                                  double enteredAmount =
                                      double.tryParse(value) ?? 0.0;
                                  double discountAmount = double.tryParse(
                                      _discountAmountController.text) ??
                                      0.0;
                                  if (totalAmount == 0.0) {
                                    if (discountAmount == 0.0) {
                                      _pendingController.text =
                                      '${(enteredAmount).toStringAsFixed(2)}';
                                    } else {
                                      _pendingController.text =
                                      '${(enteredAmount - discountAmount).toStringAsFixed(2)}';
                                    }
                                  } else {
                                    if (discountAmount == 0.0) {
                                      _pendingController.text =
                                      '${(totalAmount - enteredAmount).toStringAsFixed(2)}';
                                    } else {
                                      _pendingController.text =
                                      '${(totalAmount - enteredAmount - discountAmount).toStringAsFixed(2)}';
                                    }
                                  }
                                });
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderSide:
                                  BorderSide(color: Colors.grey, width: 1.0),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 12.0.sp, horizontal: 16.0),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ), 45.h),

                  SizedBox(height: 10.sp),
                  /*
                  _buildRow(
                    'Discount',
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _discountController, // Use the existing controller
                           // readOnly: true, // Set to true if you want to prevent editing
                            keyboardType: TextInputType.number, // Show numeric keyboard

                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 12.0.sp, horizontal: 16.0),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.0), // Add some space between the TextField and the %
                        Text('%', style: TextStyle(fontSize: 12.sp)), // Display the % symbol
                      ],
                    ),
                    45.h
                  ),


                  */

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

                  /*
                  _buildRow(
                    '',
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            style: TextStyle(fontSize: 12.sp),
                            controller: _discountAmountController, // Use the existing controller
                            readOnly: true, // Set to true to prevent editing
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 12.0.sp, horizontal: 16.0),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.0), // Add some space between the TextField and the ₹ sign
                        Text('₹', style: TextStyle(fontSize: 12.sp)), // Display the ₹ symbol
                      ],
                    ),
                    45.h
                  ),

                 */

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
                        validation();
                        // Handle save logic here
                        /*_savePatientDetails().then((_) {
                          // Navigate to the Search Patient screen after saving

                         */ /* Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SearchPatientScreen()),
                          );*/ /*

                        });*/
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
    /*
    if(selectedDoctor?.iReferralID==null){
      Utils.showToastMessage('Select Referral Doctor');
    }
    else

     */
    if (selectedTests.length == 0) {
      Utils.showToastMessage('Select Test');
    } else if (dobController.text.isEmpty) {
      Utils.showToastMessage('Select Date');
    }
    else if (_amountController.text.isNotEmpty && selectedPaymentMode?.paymentModeID==null) {
      Utils.showToastMessage('Select Payment Mode');
    }
    /*
    else if (selectedPaymentMode?.paymentModeID==null) {
      Utils.showToastMessage('Select Payment Mode');
    }

     */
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

    Map<String, dynamic> requestBody = {
      "iPatientID": widget.iPatientID,
      "iReferralID": selectedDoctor?.iReferralID ?? '0',
      "iSamplesToBeCollectedAt": selectedsampleCollectionType?.id ?? 0,
      "iSamplesToBeCollectedBy": selectedPhlebotomistList?.iStaffID ?? 0,
      "schedule_date": date2 /*dobController.text*/,
      "schedule_time": "00:00:00",
      "sScheduleNotes": "",
      "aServices": selectedTests,
      "aPaymentDetails": {
        "iPaymentMode": selectedPaymentMode?.paymentModeID ?? 0,
        "sPaymentNote": selectedPaymentMode?.paymentMode ?? '',
        "iPaymentDiscount": double.parse(_discountAmountController.text) ?? 0.0,
        "iAmountPaid": double.parse(_amountController.text) ?? 0.0
      },
      "schedule_ndhb_token": widget.accessToken??'',
      "schedule_ndhb_health_id": widget.sHealthID??''
    };

    String patient = jsonEncode(widget.patient);
    Map<String, dynamic> data = {
      "iPatientID": widget.iPatientID,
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

    String patientNumber = jsonEncode(widget.patientNumber);
    String iPatientID = jsonEncode(widget.iPatientID);

    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url = 'https://api.medixcel.in/api/v6/app/addWorkorder';

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken', // Replace with your token
          },
          body: jsonRequestBody,
        );

        // Handle the response
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          WorkorderResponse workorderResponse =
          WorkorderResponse.fromJson(jsonResponse);
          Navigator.pop(context);
          refresh = true;
          Utils.showToastMessage(workorderResponse.sMessage ?? '');
          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        if (refresh) {

          if(widget.abhaflag){
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => MainHomeScreen(currentIndex: 0,)));
          }
          else {
            Navigator.of(context).pop(1);
          }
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
}

class SamplecollectionType {
  final String type;
  final int id;

  SamplecollectionType({required this.type, required this.id});
}
class AddDocotrDetailsOfflineData {
  final String id;
  final String userId;
  final String doctorId;
  final String doctorNo;
  final String request;

  AddDocotrDetailsOfflineData({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorNo,
    required this.request,
  });

  factory AddDocotrDetailsOfflineData.fromJson(Map<String, dynamic> json) {
    return AddDocotrDetailsOfflineData(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      doctorId: json['doctor_id'] ?? '',
      doctorNo: json['doctor_no'] ?? '',
      request: json['request'] ?? '',
    );
  }
}
