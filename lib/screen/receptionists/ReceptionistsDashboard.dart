

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/receptionists/receptionists_home.dart';
import 'package:medixcel_test_pro360/screen/receptionists/receptionists_test_screen.dart';

import '../../controller/lab_technitian_controller.dart';
import '../../model/abha/link/abha_profile.dart';
import '../../model/labTechnician/lab_technitian_class.dart';
import '../patient/add_patient_screen.dart';
import 'add_workorder.dart';



class ReceptionistsDashboardScreen extends StatefulWidget {
  @override
  _ReceptionistsDashboardScreenState createState() => _ReceptionistsDashboardScreenState();
}

class _ReceptionistsDashboardScreenState extends State<ReceptionistsDashboardScreen> {
  final LabTechnicianHomeController _controller = LabTechnicianHomeController();
  LabTechnicianDetails? _labTechnicianDetails;
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchLabTechnicianDetails();
  }
  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchLabTechnicianDetails();
  }
  String _getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd').format(now);
  }

  Future<void> _fetchLabTechnicianDetails() async {
    setState(() {
      _isLoading = true;
    });

    final box = GetStorage();
    String token = (box.read('token') ?? '');

    try {
      String currentDate = _getCurrentDate();
      var jsonData = {
        'fromdate': currentDate,
        'todate': currentDate,
      };

      print('Request Data: fromdate: ${jsonData['fromdate']}, todate: ${jsonData['todate']}');
      print('Token: $token');

      Response? response = await _controller.getlabTechnicianDetails(jsonData, token);
      if (response != null) {
        print('Response Status Code: ${response.statusCode}');
        print('Response Data: ${response.data}');

        if (response.statusCode == 200) {
          setState(() {
            _labTechnicianDetails = new LabTechnicianDetails();
            _labTechnicianDetails = LabTechnicianDetails.fromJson(response.data);
            _errorMessage = '';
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
  }
  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      /* appBar: AppBar(
        title: Text('ReceptionistsDashboardScreen'),
      ),*/
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 5.h), // Spacing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPatientContainer(
                            mainTitle: 'Patients',
                            subTitles: ['New', 'Old'], // Dynamic titles
                            counts: [
                              (_labTechnicianDetails?.patients?.newp?.toInt() ?? 0),
                              (_labTechnicianDetails?.patients?.old?.toInt() ?? 0)
                            ],                         width: 170.w,
                            height: 120.h,
                            colorCount:[Colors.green,Colors.orange], context: context
                        ),
                        _buildPatientContainer(
                            mainTitle: 'Workorder',
                            subTitles: ['New', 'Referral'], // Dynamic titles
                            counts: [ (_labTechnicianDetails?.workorder?.neww?.toInt() ?? 0), (_labTechnicianDetails?.workorder?.referred?.toInt() ?? 0), (_labTechnicianDetails?.workorder?.updated?.toInt() ?? 0)], // Dynamic counts
                            width: 170.w,
                            height: 120.h,
                            colorCount:[Colors.green,Colors.yellow], context: context
        
                        ),
                      ],
                    ),
                    SizedBox(height: 5.h), // Spacing
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
        
                        _buildPatientContainer(
                            mainTitle: 'Billed ₹',
                            subTitles: ['Total', 'Paid','Pending'], // Dynamic titles
                            counts: [
                              (_labTechnicianDetails?.billed?.total?.toInt() ?? 0),
                              (_labTechnicianDetails?.billed?.paid?.toInt() ?? 0),
                              (_labTechnicianDetails?.billed?.pending?.toInt() ?? 0),
                            ],                        width: 210.w,
                            height: 120.h,
                            colorCount:[Colors.brown,Colors.green,Colors.orange], context: context
        
                        ),
                        _buildPatientContainer(
                            mainTitle: 'Referral Billed',
                            subTitles: ['Total', 'Paid'], // Dynamic titles
                            counts: [120, 20], // Dynamic counts
                            width: 130.w,
                            height: 120.h,
                            colorCount:[Colors.purple,Colors.green], context: context
        
                        ),
                      ],
                    ),
                    SizedBox(height: 5.h), // Spacing
                    Row(
        
                      children: [
                        SizedBox(width: 5.w), // Spacing
        
                        _buildPatientContainer(
                            mainTitle: 'Test',
                            subTitles: ['Total', 'Completed','delay'], // Dynamic titles
                            counts: [
                              (_labTechnicianDetails?.tests?.newt?.toInt() ?? 0),
                              (_labTechnicianDetails?.tests?.completed?.toInt() ?? 0),
                              (_labTechnicianDetails?.tests?.delayed?.toInt() ?? 0), // New count
                            ],                        width: 200.w,
                            height: 120.h,
                            colorCount:[Colors.deepOrange,Colors.green,Colors.purple], context: context
        
                        ),
        
        
                      ],
                    ),
        
        
                    SizedBox(height: 50.h), // Spacing
        
        
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
        
                        SizedBox(width: 10.w), // Space between the container and the button
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => ReceptionistsTestsScreen()));
                            // Add your onPressed logic here
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue, // Button color
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min, // Size to fit the content
                            children: [
                              Text(
                                'Search Test',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(width: 4.w), // Space between text and icon
                              Icon(
                                Icons.arrow_forward, // Arrow icon
                                color: Colors.white,
                                size: 16.sp, // Adjust icon size as needed
                              ),
                            ],
                          ),
                        ),
        
                        Spacer(),// Space between the container and the button
                        ElevatedButton(
                          onPressed: () {
                            openWorkorder(context);
                            // Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddWorkorderScreen()));
                            // Add your onPressed logic here
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue, // Button color
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min, // Size to fit the content
                            children: [
                              Text(
                                'Add Workorder',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(width: 4.w), // Space between text and icon
                              Icon(
                                Icons.arrow_forward, // Arrow icon
                                color: Colors.white,
                                size: 16.sp, // Adjust icon size as needed
                              ),
        
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                      ],
                    ),
        
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 10, top: 25),
                        child: ElevatedButton(
                          onPressed: () {
                            AbhaProfile abhaProfile = new AbhaProfile();
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddPatientScreen(abhaflag: false, abhaProfile: abhaProfile, accessToken: '',emailId: '')));
                            // Add your onPressed logic here
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue, // Button color
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min, // Size to fit the content
                            children: [
                              Text(
                                '+ Add Patient',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(width: 4.w), // Space between text and icon
                              Icon(
                                Icons.arrow_forward, // Arrow icon
                                color: Colors.white,
                                size: 16.sp, // Adjust icon size as needed
                              ),
                            ],
                          ),
                        ),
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

  // Function to create bullet points
  Widget bulletPoint(String text) {
    return Row(
      children: [
        Icon(Icons.brightness_1, size: 8.w, color: Colors.blue),
        SizedBox(width: 4.w),
        Text(text, style: TextStyle(fontSize: 12.sp)),
      ],
    );
  }

  // Method to build the patient count container
  Widget _buildPatientContainer({
    required String mainTitle,
    required List<String> subTitles,
    required List<int> counts,
    required double width,
    required double height,
    required List<Color> colorCount, required BuildContext context
  }) {
    // Define padding values based on the number of subTitles
    double leftPadding;
    double rightPadding;

    switch (subTitles.length) {
      case 2:
        leftPadding = 4.0;
        rightPadding = 18.0; // Padding for 2 subtitles
        break;
      case 3:
        leftPadding = 4.0;
        rightPadding = 10.0; // Padding for 3 subtitles
        break;
      case 4:
        leftPadding = 4.0;
        rightPadding = 6.0; // Padding for 4 subtitles
        break;
      default:
        leftPadding = 4.0;
        rightPadding = 16.0; // Default padding for other lengths
        break;
    }

    return InkWell(
      onTap: (){
        if(mainTitle=='Patients'||mainTitle=='Workorder'||mainTitle=='Test')
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ReceptionistsScreen(isHomeScreen: false,
              ),
            ),
          );
      },
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.lightBlue[50],
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(color: Colors.blue, width: 1.5.w),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 20.w),
              Text(
                mainTitle,
                style: TextStyle(
                  fontSize: 14.sp,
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
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(subTitles.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // Keep subtitle aligned to the start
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
                        SizedBox(height: 2.h), // Space between underline and count
                        Center( // Center the count text
                          child: Text(
                            counts[index].toString(),
                            style: TextStyle(
                              fontSize: 15.sp,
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
            ],
          ),
        ),
      ),
    );
  }



  void openWorkorder(BuildContext context) async {
    final result = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (context) => AddWorkorderScreen(  sHealthID: '',
      accessToken: '',)));
    print('MyHomePage openLogin result: $result');
    if(result==1){
      _fetchLabTechnicianDetails();
    }

  }

}


