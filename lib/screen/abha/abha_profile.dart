import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_test_pro360/controller/abha_controller.dart';
import 'package:medixcel_test_pro360/model/abha/abha_show_profile.dart';

import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../model/abha/abha_patient_suggestions.dart';
import '../../model/abha/abha_profile_response.dart';
import '../../model/abha/link/abha_profile.dart';
import '../notification/notification_screen.dart';
import '../patient/add_patient_screen.dart';

class AbhaProfileScreen extends StatefulWidget {
  const AbhaProfileScreen({super.key});

  @override
  State<AbhaProfileScreen> createState() => _AbhaProfileScreenState();
}
class _AbhaProfileScreenState extends State<AbhaProfileScreen> {
  List<dynamic> abhaProfiles = [];
  TextEditingController _searchController = TextEditingController();
  List<dynamic> filteredProfiles = [];
  DateTime? _startDate;
  DateTime? _endDate;
  int? _lengthFilter;

  void _showFilterPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Added StatefulBuilder to ensure proper refresh within dialog
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Apply Filters',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Length Input
                    Row(
                      children: [
                        Text('Length',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                        SizedBox(width: 20),
                        Expanded(
                          child: TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            onChanged: (value) {
                              _lengthFilter = int.tryParse(value);
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Start Date Input
                    Row(
                      children: [
                        Text('Start Date',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                        SizedBox(width: 20),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final pickedDate = await _selectDate(context, true);
                              if (pickedDate != null) {
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  hintText: _startDate != null
                                      ? '${_startDate!.day}-${_startDate!.month}-${_startDate!.year}'
                                      : 'Select Start Date',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // End Date Input
                    Row(
                      children: [
                        Text('End Date',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                        SizedBox(width: 20),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final pickedDate = await _selectDate(context, false);
                              if (pickedDate != null) {
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  hintText: _endDate != null
                                      ? '${_endDate!.day}-${_endDate!.month}-${_endDate!.year}'
                                      : 'Select End Date',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Apply',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<DateTime?> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
    return picked;
  }

  void _applyFilters() {
    String? formattedStartDate = _startDate != null ? _startDate!.toIso8601String() : null;
    String? formattedEndDate = _endDate != null ? _endDate!.toIso8601String() : null;

    fetchAbhaProfiles(
      length: _lengthFilter ?? 200,
      startDate: formattedStartDate,
      endDate: formattedEndDate,
    );
  }

// Fetch Profiles and Initialize Filtered List
  Future<void> fetchAbhaProfiles({
    int start = 0,
    int length = 200,
    String? startDate,
    String? endDate,
  }) async {

    if (await Utils.isConnected()) {

      ABHAController _abhaShowProfile = ABHAController();
      final box = GetStorage();
      String token = box.read('token') ?? '';
      Map<String, dynamic> params = {
        'start': start,
        'length': length,
        'startDate': startDate ?? 0,
        'endDate': endDate ?? 0,
        'searchValue': 0,
        'searchRegex': 0,
        'keyword': 0,
        'defaultTime': 0,
      };

      try {
        _onLoading();
        var response = await _abhaShowProfile.abhaShowProfile(params, token);

        if (response != null && response.data != null) {
          try {
            setState(() {
              abhaProfiles = response.data['data'] ?? [];
              filteredProfiles = List.from(abhaProfiles); // Initialize with all profiles
            });
          } catch (e) {
            print("Error while parsing data: $e");
          }
        } else {
          print("Failed to fetch profiles or data is null.");
        }
      }
      catch (e) {
        print("Error while parsing data: $e");
      }
      finally {
        Navigator.pop(context);
      }
    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }

  Future<void> fetchPatientSuggestions(AbhaProfileListData abhaProfileRes) async {

    if (await Utils.isConnected()) {

      ABHAController _abhaShowProfile = ABHAController();
      final box = GetStorage();
      String token = box.read('token') ?? '';
      Map<String, dynamic> params = {
        'request_id': abhaProfileRes.requestId,
      };
      bool isLoadingFlag = false;
      try {

        _onLoading();
        var response = await _abhaShowProfile.abhaPatientSuggestions(
            params, token);

        if (response != null) {
          print('Response Status Code: ${response.statusCode}');
          print('Response Data: ${response.data}');

          if (response.statusCode == 200) {
            List<AbhaPatientSuggestions> abhaPatientSuggestions = (response.data as List)
                .map((item) => AbhaPatientSuggestions.fromJson(item))
                .toList();

            if(abhaPatientSuggestions.length>0){
              isLoadingFlag = true;
              Navigator.pop(context);
              showUserDialog(abhaProfileRes, abhaPatientSuggestions);
            }


            print(abhaPatientSuggestions.length);
            try {
              setState(() {
                abhaProfiles = response.data['data'] ?? [];
                filteredProfiles =
                    List.from(abhaProfiles); // Initialize with all profiles
              });
            } catch (e) {
              print("Error while parsing data: $e");
            }
          } else {
            print("Failed to fetch profiles or data is null.");
          }
        }
      }
      catch (e) {
        print("Error while parsing data: $e");
      }
      finally {
        if(!isLoadingFlag){
          Navigator.pop(context);
        }

      }
    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }

// Search Functionality
  void _searchProfiles(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredProfiles = List.from(abhaProfiles); // Show all profiles when search is empty
      } else {
        filteredProfiles = abhaProfiles.where((profile) {
          final patient = profile['patient'] ?? {};
          final name = patient['name']?.toLowerCase() ?? '';
          final mobile = _getMobile(patient['identifiers']).toLowerCase();
          final email = patient['email']?.toLowerCase() ?? '';
          final lowerQuery = query.toLowerCase();

          return name.contains(lowerQuery) ||
              mobile.contains(lowerQuery) ||
              email.contains(lowerQuery);
        }).toList();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    fetchAbhaProfiles();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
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
                    Icons.person_add_alt_1,
                    color: Colors.blue,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'ABHA Profile',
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
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NotificationScreen()),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.only(right: 5),
                      child: Stack(
                        children: <Widget>[
                          new Icon(
                            Icons.notifications_outlined,
                            color: Colors.blue,
                            size: 28.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                  /* IconButton(
                    icon: Icon(
                      Icons.notifications,
                      color: Colors.blue,
                      size: 28.sp,
                    ),
                    onPressed: () {},
                  ),*/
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children:  [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Container(
                        height: 40,
                        child: TextField(
                          controller: _searchController,
                          onChanged: _searchProfiles,
                          decoration: InputDecoration(
                            hintText: 'Search by Name, Mobile, or Email',
                            hintStyle: TextStyle(color: Colors.blue, fontSize: 12),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                              icon: Icon(Icons.close, color: Colors.blue),
                              onPressed: () {
                                _searchController.clear();
                                _searchProfiles('');
                              },
                            )
                                : null,
                          ),
                          cursorColor: Colors.blue,
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _showFilterPopup,
                    icon: Icon(Icons.filter_list, size: 18, color: Colors.white),
                    label: Text('Filter', style: TextStyle(color: Colors.white, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filteredProfiles.isEmpty
                  ? Center(child: Text('No profiles found', style: TextStyle(color: Colors.grey, fontSize: 14)))
                  : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: filteredProfiles.length,
                itemBuilder: (context, index) {
                  final profile = filteredProfiles[index];
                  final patient = profile['patient'] ?? {};
                  AbhaProfileListData abhaProfileRes = AbhaProfileListData.fromJson(filteredProfiles[index]);
                  String  medixcel_patient_name= (profile['medixcel_patient']?['sPatientName']!=null)?(profile['medixcel_patient']?['sPatientName']):'';
                  String  medixcel_patient_no= (profile['medixcel_patient']?['sPatientNo']!=null)?(profile['medixcel_patient']?['sPatientNo']):'';

                  medixcel_patient_no =  (medixcel_patient_no.isNotEmpty)?'($medixcel_patient_no)':'';
                  return _buildProfileContainer(
                    srNo: '${index + 1}',
                    name: patient['name'] ?? 'N/A',
                    gender: _getGender(patient['gender']),
                    dob: _getFormattedDOB(
                      patient['dayOfBirth'],
                      patient['monthOfBirth'],
                      patient['yearOfBirth'],
                    ),
                    mobileNo: _getMobile(patient['identifiers']),
                    abhaAddress: patient['healthId'] ?? 'N/A',
                    abhaId: patient['healthIdNumber'] ?? 'N/A',
                    scannedTime: profile['created_at'] ?? 'N/A',
                    counterNo: profile['counter_no'] ?? 'N/A',
                    matchInSystem: (medixcel_patient_name.isEmpty&&medixcel_patient_no.isEmpty)?'N/A':'$medixcel_patient_name $medixcel_patient_no',
                    abhaProfileResponse: abhaProfileRes
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGender(String? gender) {
    if (gender == null) return 'N/A';
    return gender.toLowerCase() == 'm' ? 'Male' : 'Female';
  }

  String _getFormattedDOB(int? day, int? month, int? year) {
    if (day != null && month != null && year != null) {
      return '$day-${month.toString().padLeft(2, '0')}-$year';
    }
    return 'N/A';
  }

  String _getMobile(List<dynamic>? identifiers) {
    if (identifiers == null) return 'N/A';
    final mobile = identifiers.firstWhere(
          (id) => id['type'] == 'MOBILE',
      orElse: () => null,
    );
    return mobile != null ? mobile['value'] : 'N/A';
  }

  Widget _buildProfileContainer({
    required String srNo,
    required String name,
    required String gender,
    required String abhaAddress,
    required String abhaId,
    required String dob,
    required String mobileNo,
    required String scannedTime,
    required String counterNo,
    required String matchInSystem,
    required AbhaProfileListData abhaProfileResponse
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Sr No:', srNo),
          _buildInfoRow('Name:', name),
          _buildInfoRow('Gender:', gender),
          _buildInfoRow('DOB:', dob),
          _buildInfoRow('Mobile No:', mobileNo),
          _buildInfoRow('ABHA Address:', abhaAddress),
          _buildInfoRow('ABHA ID:', abhaId),
          _buildInfoRow('Scanned Time:', scannedTime),
          _buildInfoRow('Counter No:', counterNo),
          _buildInfoRowMatch('Match in System:', matchInSystem, abhaProfileResponse),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [


              SizedBox(width: 10),
              Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      AbhaProfile abhaProfile = new AbhaProfile();
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) =>
                          AddPatientScreen(abhaflag: false, abhaProfile: abhaProfile, accessToken: '',emailId: '',abhaProfileFlag: true,abhaProfileRes: abhaProfileResponse,)));
                      // Handle Add action
                    },
                    child: Icon(
                      Icons.add,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMatchProfileContainer({
    required AbhaProfileListData abhaProfileResponse
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Name:', abhaProfileResponse.name??'N/A'),
          _buildInfoRow('Gender:', abhaProfileResponse.patient?.gender??'N/A'),
          _buildInfoRow('DOB:', _getFormattedDOB(
            abhaProfileResponse.patient?.dayOfBirth,
            abhaProfileResponse.patient?.monthOfBirth,
            abhaProfileResponse.patient?.yearOfBirth,
          )),
          _buildInfoRow('Mobile No:', (abhaProfileResponse.patient?.identifiers!=null&&abhaProfileResponse.patient?.identifiers?[0].type=='MOBILE')?(abhaProfileResponse.patient!.identifiers![0].value!):'N/A'),
          _buildInfoRow('Address:', abhaProfileResponse.patient?.address?.line??''),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMatchSuggestionProfileContainer({
    required AbhaPatientSuggestions abhaProfileResponse
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Name:', abhaProfileResponse.patientName??'N/A'),
          _buildInfoRow('Patient No:', abhaProfileResponse.patientNo??'N/A'),
          _buildInfoRow('Gender:', abhaProfileResponse.gender??'N/A'),
          _buildInfoRow('DOB:', abhaProfileResponse.dateOfBirth??'N/A'),
          _buildInfoRow('Mobile No:', abhaProfileResponse.mobile??'N/A'),
          _buildInfoRow('Address:', abhaProfileResponse.address??'N/A'),
          SizedBox(height: 16),
        ],
      ),
    );
  }

// Info Row with Both Columns Aligned to Right
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: TextStyle(fontSize: 12.sp),
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRowMatch(String label, String value, AbhaProfileListData abhaProfileResponse) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(width: 6),

        (value=='N/A')?
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              fetchPatientSuggestions(abhaProfileResponse);
              // Handle Match action
            },
            child: Text(
              'Possible Matches',
              style: TextStyle(color: Colors.white),
            ),
          ):Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: TextStyle(fontSize: 12.sp),
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
      ],
    );
  }

  void showUserDialog(AbhaProfileListData abhaProfileRes, List<AbhaPatientSuggestions> abhaPatientSuggestions) {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.white, // Background color
      barrierDismissible: false,
      barrierLabel: 'Dialog',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, se, ___) {
        return StatefulBuilder( // You need this, notice the parameters below:
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 25, bottom: 20),
                          child: Row(
                            children: [
                              Text("",
                                  style: TextStyle(color: Colors.black, fontSize: 18)),
                              Spacer(),
                              InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Icon(Icons.close))
                            ],
                          ),
                        ),
                        Text("Shared Profile Details :",
                            style: TextStyle(color: Colors.black, fontSize: 18)),
                        SizedBox(height: 10,),
                        _buildMatchProfileContainer(abhaProfileResponse: abhaProfileRes),
                        SizedBox(height: 10,),
                        Text("Suggestions :",
                            style: TextStyle(color: Colors.black, fontSize: 18)),
                        SizedBox(height: 10,),
                        // Here I used Expanded to give ListView a defined height.
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(0.0),
                            itemCount: abhaPatientSuggestions.length,
                            itemBuilder: (context, index) {
                              return _buildMatchSuggestionProfileContainer(abhaProfileResponse: abhaPatientSuggestions[index]);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            });
      },
    );
  }

}

