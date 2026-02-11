import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/model/sample_collection/sample_collection_data.dart';
import 'package:medixcel_test_pro360/screen/notification/notification_screen.dart';

import '../Database/Phlebotomist/TestDetailsRequestDB.dart';
import '../common/constant.dart';
import '../common/utils.dart';
import '../controller/sample_collection_controller.dart';
// Make sure you have the correct import for fetching data

class TestDetailsOfflineData {
  final String id;
  final String user_id;
  final String schedule_id;
  final String request;
  final Data_Sample details;
  final String isactive;

  TestDetailsOfflineData({
    required this.id,
    required this.user_id,
    required this.schedule_id,
    required this.request,
    required this.details,
    required this.isactive,

  });
}

class RequestData {
  final String iSampleRequestID;
  final List<SampleData> sample_data;

  RequestData({
    required this.iSampleRequestID,
    required this.sample_data,
  });

  factory RequestData.fromJson(Map<String, dynamic> json) {
    var sampleDataJson = json['sample_data'] as List;
    List<SampleData> sampleDataList = sampleDataJson
        .map((dataJson) => SampleData.fromJson(dataJson))
        .toList();

    return RequestData(
      iSampleRequestID: json['iSampleRequestID'] as String,
      sample_data: sampleDataList,
    );
  }
}

class SampleData {
  final String iSampleTypeID;
  final String sSampleLabel;
  final String sSampleCollectionDate;
  final String sSampleCollectionTime;
  final List<SampleImage> sample_image;

  SampleData({
    required this.iSampleTypeID,
    required this.sSampleLabel,
    required this.sSampleCollectionDate,
    required this.sSampleCollectionTime,
    required this.sample_image,
  });

  factory SampleData.fromJson(Map<String, dynamic> json) {
    var imagesJson = json['sample_image'] as List;
    List<SampleImage> sampleImages =
    imagesJson.map((imageJson) => SampleImage.fromJson(imageJson)).toList();

    return SampleData(
      iSampleTypeID: json['iSampleTypeID'] as String,
      sSampleLabel: json['sSampleLabel'] as String,
      sSampleCollectionDate: json['sSampleCollectionDate'] as String,
      sSampleCollectionTime: json['sSampleCollectionTime'] as String,
      sample_image: sampleImages,
    );
  }
}

class SampleImage {
  final String uploadType;
  final List<Photo> photo;

  SampleImage({
    required this.uploadType,
    required this.photo,
  });

  factory SampleImage.fromJson(Map<String, dynamic> json) {
    var photosJson = json['photo'] as List;
    List<Photo> photos =
    photosJson.map((photoJson) => Photo.fromJson(photoJson)).toList();

    return SampleImage(
      uploadType: json['uploadType'] as String,
      photo: photos,
    );
  }
}

class Photo {
  final String content_type;
  final String data;

  Photo({
    required this.content_type,
    required this.data,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      content_type: json['contentType'] as String,
      data: json['data'] as String,
    );
  }
}

class OfflinePhlebotomistRequestTestData extends StatefulWidget {
  @override
  _OfflinePhlebotomistRequestTestDataState createState() =>
      _OfflinePhlebotomistRequestTestDataState();
}

class _OfflinePhlebotomistRequestTestDataState
    extends State<OfflinePhlebotomistRequestTestData> {
  // The offlineData list will hold your TestDetailsOfflineData objects
  List<TestDetailsOfflineData> offlineDataList = [];
  List<RequestData> testsamples = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() async {
    final box = GetStorage();
    String userId = (box.read('iUserTypeId') ?? '');

    /*
    List<Map<String, dynamic>> results =
    await TestDetailsRequestTable.fetchRecords(
      /*'isactive = ?',
      ['1'],
       */
      'user_id = ?',
      [userId],
    );

     */

    List<Map<String, dynamic>> results =
    await TestDetailsRequestTable.fetchRecordsByOrder(
        'user_id = ?',
        [userId],
        'isactive Desc'
    );


    for (var row in results) {

      var decodeDetails = jsonDecode(row['data']);
      Data_Sample data = Data_Sample.fromJson(decodeDetails);

      offlineDataList.add(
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

    // Update the state with the fetched data
    setState(() {
      offlineDataList;
    });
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

  Future<void> saveOfflineData() async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');

    for (var offlineData in offlineDataList) {
      try {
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
              bool recordExists = await TestDetailsRequestTable.checkExistence(
                  "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

              print('recordExists $recordExists');

              if (recordExists) {
                Map<String, dynamic> updatedData = {
                  'isactive': '0',
                };

                int result = await TestDetailsRequestTable.update(updatedData,
                    "schedule_id= ?  AND isactive=?", [schedule_id, 1]);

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
      } catch (e) {
        print('ERROR TTT $e');
      }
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
                    'Sample Collection',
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
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child:
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                /*
                ElevatedButton(
                  onPressed: () {
                    saveOfflineData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, // Button color
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Size to fit the content
                    children: [
                      Text(
                        'Sync',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(width: 4.w), // Space between text and icon
                      Icon(
                        Icons.sync, // Arrow icon
                        color: Colors.white,
                        size: 16.sp, // Adjust icon size as needed
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
        
                 */
                // Check if offlineData is empty and show a message
                if (offlineDataList.isEmpty)
                  Container(
                    child: Center(
                      child: Text(
                        'No data available.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: new BorderSide(
                            color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Table(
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
                            0: FixedColumnWidth(
                                70.0.w), // Set width for the Name column
                            1: FixedColumnWidth(
                                80.0.w), // Set width for the Test Name column
                            2: FixedColumnWidth(
                                70.0.w), // Set width for the Status column
                            3: FixedColumnWidth(
                                60.0.w),
                            4: FixedColumnWidth(
                                60.0.w),
                          },
                          children: [
                            // Header Row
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
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Name',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Sample\nType',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Sample\nCollected',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
                                ),
                                Center(
        
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Status',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp),
                                    ),
                                  ),
        
                                ),
                                Center(
                                  child: Container(
                                    height: 60.h,
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Sync\nStatus',
                                      style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Data Rows
                            ...offlineDataList!.map<TableRow>((record) {
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: offlineDataList!
                                      .indexOf(
                                      record) %
                                      2 ==
                                      0
                                      ? Colors.white
                                      : Colors.blue.shade50,
                                ),
                                children: [
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        /*
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record.details,
                                                  ),
                                                ),
                                              );
        
                                               */
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 4.h),
                                        child: Text(
                                          record.details.oPatient?.sPatientName ?? '',
                                          style: TextStyle(
                                              color: Colors.black, fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.w, vertical: 4.h),
                                      child: GridView(
                                        physics: const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 10,
                                          // mainAxisExtent: 170,
                                        ),
                                        children: [
                                          for (var data in record.details.oSampleData!)
                                            SvgPicture.asset(
                                              imageSetSampleType(data),
                                              height: 21,
                                              width: 21,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.w, vertical: 4.h),
                                      child: record.details.iSampleToBeCollectedAt ==
                                          '2'
                                          ? SvgPicture.asset(
                                        'assets/images/icons_home.svg',
                                        height: 24,
                                        width: 24,
                                      )
                                          : record.details.iSampleToBeCollectedAt == '1'
                                          ? SvgPicture.asset(
                                        'assets/images/icons_microscope.svg',
                                        height: 24,
                                        width: 24,
                                      )
                                          : record.details.iSampleToBeCollectedAt ==
                                          '3'
                                          ? SvgPicture.asset(
                                        'assets/images/icons_centralized_network.svg',
                                        height: 24,
                                        width: 24,
                                      )
                                          : Container(),
                                    ),
                                  ),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        /*
                                             Navigator.of(context).push(
        
                                                MaterialPageRoute(
                                                  builder: (context) => PatientDetailScreen(
                                                    data: record.details,
                                                  ),
                                                ),
                                              );
        
                                                */
                                      },
                                      child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8.w, vertical: 4.h),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: SvgPicture.asset(
                                                imageSet(record.details.oTestData!),
                                                width: 24,
                                                height: 24),
                                          )),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      width: 110.w,
                                      alignment: Alignment.center,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(top: 5),
                                            child: Icon(
                                              int.parse(record.isactive) == 1 ? Icons.sync_disabled : Icons.check_circle,
                                              color: int.parse(record.isactive) == 1 ? Colors.red : Colors.green,
                                              size: 20.sp, // Adjust size as needed
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
        
        
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String imageSet(List<OTestData> otTestValue) {
    String imageName = 'assets/images/icons_check.svg';
    for (var value in otTestValue) {
      if (value.iStatusID == '1') {
        imageName = 'assets/images/icons_play.svg';
        break;
      }
    }
    return imageName;
  }

  String imageSetSampleType(OSampleData sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';

    if (sSampleType == 'Whole Blood' || sSampleType == 'Blood') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' || sSampleType == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' || sSampleType == 'Serum') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }
}
