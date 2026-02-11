import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/patient_history_controller.dart';
import '../../model/search_patient/patient_history_details.dart';
import '../notification/notification_screen.dart';

class PatientHistoryScreen extends StatefulWidget {
  final String iPatientID;

  const PatientHistoryScreen({Key? key, required this.iPatientID}) : super(key: key);

  @override
  _PatientHistoryScreenState createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  final PatientHistoryController _controller = PatientHistoryController();
  PatientHistoryDetails? _patientHistoryDetails;
  bool _isLoading = true;

  String? _expandedTestIndex; // Use a String to uniquely identify each test

  @override
  void initState() {
    super.initState();
    _fetchPatientHistory();
  }

  String dateConvert(String selectedDate){
    var convertedDate = 'N/A';
    if(selectedDate.isNotEmpty){
      DateTime tempDate = new DateFormat("yyyy-MM-dd").parse(selectedDate);
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      convertedDate = formatter.format(tempDate);
    }
    return convertedDate;
  }

  Future<void> _fetchPatientHistory() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Map<String, String> jsonData = {'patientID': widget.iPatientID};
      Response? response = await _controller.getpatientHistoryDetails(jsonData, token);

      if (response?.data != null) {
        setState(() {
          _patientHistoryDetails = PatientHistoryDetails.fromJson(response!.data);
          _isLoading = false; // Stop loading when data is fetched
        });
      } else {
        setState(() {
          _isLoading = false; // Stop loading if no data
        });
      }
    }
    catch (e) {
      print('Error fetching patient history: $e');
      setState(() {
        _isLoading = false; // Stop loading on error
      });
    }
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
                Navigator.of(context).pop();
              },
              child: Container(
                margin: EdgeInsets.only(right: 10.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child: Icon(
                  Icons.arrow_left,
                  color: Colors.blue,
                  size: 28.sp,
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
                    Icons.search,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Patient History',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Row(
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
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _patientHistoryDetails != null && _patientHistoryDetails!.data != null&& _patientHistoryDetails!.data!.length>0
          ? SafeArea(
            child: ListView.builder(
                    itemCount: _patientHistoryDetails!.data!.length,
                    itemBuilder: (context, index) {
            final historyItem = _patientHistoryDetails!.data![index];
            return  Card(
              elevation: 2,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              shadowColor: Color(0xFFD3D3D3),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: new BorderSide(
                    color: Color(0xFFD3D3D3), width: 0.5),
                borderRadius: BorderRadius.circular(10.0),
              ),
              margin: const EdgeInsets.all(8.0),
            
              child: Padding(
                padding: const EdgeInsets.all(9.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'WO ID: ${historyItem.scheduleId}',
                          style: TextStyle(fontSize: 11.sp),
                        ),
                        Spacer(),
                        Text(
                          'Date: ${historyItem.scheduleDate != null
                              ? DateFormat('dd-MM-yyyy').format(DateTime.parse(historyItem.scheduleDate!))
                              : 'N/A'}',  // Display 'N/A' if the date is null
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ],
                    ),
                    Divider(),
                    ...historyItem.oTestData?.map((test) {
                      int testIndex = historyItem.oTestData!.indexOf(test);
                      String uniqueTestId = '$index-$testIndex';
                      bool isExpanded = _expandedTestIndex == uniqueTestId;
            
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
            
                              Text(
                                '•',
                                style: TextStyle(fontSize: 20.sp),
                              ),
                              SizedBox(width: 4.sp),
            
                              Expanded(child: Text(
                                '${test.sTestName}',
                                style: TextStyle(fontSize: 11.sp),
                              ),),
            
            
                              SizedBox(width: 20.sp),
                              Expanded(child: Text(
                                '${test.sStatus}',
                                style: TextStyle(fontSize: 11.sp),
                              ),),
            
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _expandedTestIndex = isExpanded ? null : uniqueTestId;
                                  });
                                },
                                child: Icon(
                                  isExpanded ? Icons.keyboard_arrow_down : Icons.play_arrow,
                                  color: Colors.green,
                                  size: 20.sp,
                                ),
                              ),
                            ],
                          ),
            
            
                          if (isExpanded)
                            Container(
                              padding: EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(color: Colors.green, width: 1.w),
                              ),
                              margin: const EdgeInsets.only(top: 10.0, bottom: 10),
                              child: Padding(
                                padding:const EdgeInsets.only(top: 5, bottom: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Sample No',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          '${test.oSampleData?.first.iSampleNo ?? 'N/A'}',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
            
                                    SizedBox(height: 10.sp),
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Sample Type',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          '${test.oSampleData?.first.sSampleType ?? 'N/A'}',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
            
                                    SizedBox(height: 10.sp),
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Collected At',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          dateConvert(test.oSampleData?.first.dCollectionDatetime??''),
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
                                    SizedBox(height: 10.sp),
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Collected By',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          test.oSampleData!.first.sCollectedByName??'N/A',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
            
                                    SizedBox(height: 10.sp),
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'External Sample Number',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          test.oSampleData!.first.sExternalSampleNo??'N/A',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
            
                                    SizedBox(height: 10.sp),
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Attachments',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                          child: Row(children: [ if (test.oSampleData?.isNotEmpty ?? false)
                                            if (test.oSampleData!.first.aSamplesImages?.isNotEmpty ?? false)
                                              ...test.oSampleData!.first.aSamplesImages!.asMap().entries.map((image) {
                                                int index = image.key;
                                                return buildImageItem(image.value, index);
                                              }).toList()
                                            else
                                              Text(
                                                'No attachments available',
                                                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                                              ),],)
                                      ),
                                    ],),
                                    SizedBox(height: 10.sp),
            
                                    Row(children: [
                                      Expanded(flex:1,
                                        child:
                                        Text(
                                          'Notes',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),),
            
                                      Padding(padding: EdgeInsets.only(left: 5,right: 10),
                                        child: Text(
                                          ':',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                      Expanded(flex:2,
                                        child: Text(
                                          'N/A',
                                          style: TextStyle(fontSize: 11.sp),
                                        ),
                                      ),
                                    ],),
            
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    }).toList() ?? [],
                  ],
                ),
              ),
            );
                    },
                  ),
          )
          : Center(child: Text('No record found')),
    );
  }


  void _viewImageNetwork(ASamplesImages image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(children: [
          Container(
            width: MediaQuery.of(context).size.width * 0.8, // Set dialog width
            child: ClipRect(
              child: Image.network(
                image.url ?? '',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.broken_image, size: 50.sp, color: Colors.grey);
                },
              ),
            ),
          )
        ],),
      ),
    );
  }

  Widget buildImageItem(ASamplesImages image, int imgIndex) {
    return InkWell(
      onTap: () {
        _viewImageNetwork(image);
      },
      child: Container(
        //height: 100,
        /*   width: 10.sp,
        height: 10.sp,
        decoration: BoxDecoration(
          color: Colors.lightBlue[50],
          borderRadius: BorderRadius.circular(50),*/
        // ),
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: 55.w,
                  height: 65.h,
                  decoration: BoxDecoration(
                    color: Colors.lightBlue[50],
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                Positioned(
                  top: 0.h,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    child: Text(
                      '${imgIndex + 1}',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                ),
                Positioned(
                  top: 20.h,
                  child: Container(
                    width: 40.w,
                    height: 30.h,
                    child: Image.network(
                      image.url ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.broken_image, size: 50.sp, color: Colors.grey);
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 35.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.visibility, color: Colors.blue, size: 15.sp),
                        onPressed: () {
                          _viewImageNetwork(image);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )

        /* Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 70.w,
              height: 60.h,
              child: Image.network(
                image.url ?? '',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.broken_image, size: 50.sp, color: Colors.grey);
                },
              ),
            ),
            Positioned(
              top: 10.h,
              child: Container(
                padding: EdgeInsets.all(4),
                child: Text(
                  '${imgIndex + 1}',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
            ),
            Positioned(
              bottom: 0.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.visibility, color: Colors.blue, size: 20.sp),
                    onPressed: () {
                      _viewImageNetwork(image);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),*/
      ),
    );
  }
}
