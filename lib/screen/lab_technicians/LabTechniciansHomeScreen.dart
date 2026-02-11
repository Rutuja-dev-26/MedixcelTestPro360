import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';



class LabTechniciansScreen extends StatelessWidget {

  final List<LabTechniciansEntry> entries = [
    LabTechniciansEntry('A23451', 'Blood', 'assets/images/icons_drop_blood.svg', 'assets/images/icons_home.svg', 'assets/images/icons_circled_play.svg','Under Review', 1, Colors.green,2.0),
    LabTechniciansEntry('A23452', 'Urine', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_play.svg','Under Review', 2, Colors.yellow,3.0),
    LabTechniciansEntry('A23453', 'HCV', 'assets/images/icons_drop_blood.svg', 'assets/images/icons_centralized_network.svg', 'assets/images/icons_play.svg','Under Review', 3, Colors.pink,4.0),
    LabTechniciansEntry('A23454', 'FTS', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_check.svg','Test Completed', 4, Colors.red,4.5),
    LabTechniciansEntry('A23455', 'WBC Count', 'assets/images/icons_drop_blood.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_check.svg', 'Test Completed', 5, Colors.green,5.0),
    LabTechniciansEntry('A23456', 'Hemoglobin', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_time_machine.svg','Under Review', 6, Colors.red,1.0),
    LabTechniciansEntry('A23457', 'Maleria', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_cancel.svg', 'Under Review', 7, Colors.blue,2.0),
    LabTechniciansEntry('A23458', 'ESR', 'assets/images/icons_measuring_cup.svg', 'assets/images/icons_microscope.svg', 'assets/images/icons_refresh.svg','Under Review', 8, Colors.purple,1.0),
  ];

  final List<String> collectionType = [
    "Today's test list",
    "Yesterday's test list"
  ];

  final List<DateTime> collectionDates = [
    DateTime.now(), // Today's date
    DateTime.now().subtract(Duration(days: 1)), // Yesterday's date
  ];

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    final ValueNotifier<List<LabTechniciansEntry>> filteredEntries = ValueNotifier<List<LabTechniciansEntry>>(entries);

    // Count variables
    int totalTestCount = entries.length;
    int underReviewCount = entries.where((entry) => entry.status == 'Under Review').length;
    int testCompletedCount = entries.where((entry) => entry.status == 'Test Completed').length;

    final ValueNotifier<int> currentIndex = ValueNotifier<int>(0);

    return Scaffold(
      backgroundColor: Colors.white,
      /*
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: (){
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
                    Icons.blind,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Test sample list',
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
                    onPressed: () {},
                  ),
                  InkWell(
                    onTap: (){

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
     appBar: AppBar(
        title: Text('Pathologist Home'),
      ),*/
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Existing Container for 'Test sample list'
              /*Container(
                width: 220.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.blue, width: 1.w),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 3.w),
                    Image.asset(
                      'assets/images/flask.png',
                      color: Colors.red,
                      width: 22.sp,
                      height: 22.sp,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      'Test sample list',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),*/

              SizedBox(height: 20.h), // Spacing

              // New Row with Count Containers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCountContainer(
                    title: 'Total Test',
                    count: totalTestCount,
                    icon: 'assets/images/icons_play.svg',
                    iconColor: Colors.blue,
                    countColor: Colors.red[900]!, // Background color
                    onTap: () {
                      filteredEntries.value = entries; // Show all entries
                    },
                  ),
                  _buildCountContainer(
                    title: 'Under Review',
                    count: underReviewCount,
                    icon: 'assets/images/icons_microscope.svg',
                    iconColor: Colors.red,
                    countColor: Colors.red, // Background color
                    onTap: () {
                      filteredEntries.value = entries.where((entry) => entry.status == 'Under Review').toList(); // Filter for Under Review
                    },
                  ),
                  _buildCountContainer(
                    title: 'Test Completed',
                    count: testCompletedCount,
                    icon: 'assets/images/check.svg',
                    iconColor: Colors.green,
                    countColor: Colors.green, // Background color
                    onTap: () {
                      filteredEntries.value = entries.where((entry) => entry.status == 'Test Completed').toList(); // Filter for Test Completed
                    },
                  ),
                ],
              ),

              SizedBox(height: 5.h), // Spacing

              // Scrollable Text Value with Navigation Icons
              ValueListenableBuilder<int>(
                valueListenable: currentIndex,
                builder: (context, index, child) {
                  DateTime date = collectionDates[index]; // Get the date from the array
                  String dateText = DateFormat('MMM d, yyyy').format(date); // Format date

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back_ios, color: Colors.blue, size: 17.sp),
                            onPressed: () {
                              if (index > 0) {
                                currentIndex.value--;
                              } else {
                                currentIndex.value = collectionType.length - 1; // Go to last item
                              }
                            },
                          ),
                          Text(
                            collectionType[index],
                            style: TextStyle(fontSize: 16.sp, color: Colors.black),
                          ),
                          IconButton(
                            icon: Icon(Icons.arrow_forward_ios, color: Colors.blue, size: 17.sp),
                            onPressed: () {
                              if (index < collectionType.length - 1) {
                                currentIndex.value++;
                              } else {
                                currentIndex.value = 0; // Go to first item
                              }
                            },
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_today, color: Colors.blue, size: 20.sp), // Calendar icon
                          SizedBox(width: 5.w), // Space between icon and date text
                          Text(
                            dateText,
                            style: TextStyle(fontSize: 14.sp, color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              // Header Row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w),
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: 360.h,
                      child: ValueListenableBuilder<List<LabTechniciansEntry>>(
                        valueListenable: filteredEntries,
                        builder: (context, filteredEntriesList, child) {
                          return Table(
                            border: TableBorder(
                              horizontalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                              verticalInside: BorderSide(color: Color(0xffececec), width: 1.5.w),
                              left: BorderSide(color: Color(0xffececec), width: 1.5.w),
                              right: BorderSide(color: Color(0xffececec), width: 1.5.w),
                              top: BorderSide(color: Color(0xffececec), width: 1.5.w),
                              bottom: BorderSide(color: Color(0xffececec), width: 1.5.w),
                            ),
                            columnWidths: {
                              0: FixedColumnWidth(80.0.w),
                              1: FixedColumnWidth(140.0.w),
                              2: FixedColumnWidth(80.0.w),
                              3: FixedColumnWidth(60.0.w),
                            },
                            children: [
                              // Header Row
                              TableRow(
                                decoration: BoxDecoration(color: Colors.lightBlue[50]),
                                children: [
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                                      height: 60.h,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Patient\nID',
                                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                                      height: 60.h,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Test\nName',
                                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Sample\nType',
                                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  /*
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Test Progress',
                                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),

                                   */
                                  Center(
                                    child: Container(
                                      height: 60.h,
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Action',
                                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Data Rows
                              ...filteredEntriesList.map<TableRow>((entry) {
                                return TableRow(
                                    decoration: BoxDecoration(
                                      color: filteredEntriesList!
                                          .indexOf(
                                          entry) %
                                          2 ==
                                          0
                                          ? Colors.white
                                          : Colors.blue.shade50,
                                    ),
                                    children: [
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                       /* Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => SampleAccessionScreen(
                                              name: entry.patientID,
                                              id: entry.id,
                                              sliderValue:entry.sliderValue,
                                            ),
                                          ),
                                        );

                                        */
                                      },
                                      child: Container(
                                        height: 50.h,
                                        alignment: Alignment.center,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                                          child: Text(entry.patientID, style: TextStyle(color: Colors.black, fontSize: 11.sp), textAlign: TextAlign.center),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        /*
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => SampleAccessionScreen(
                                              name: entry.name,
                                              id: entry.id,
                                              sliderValue: entry.sliderValue,
                                            ),
                                          ),
                                        );

                                         */
                                      },
                                      child: Container(
                                        height: 50.h,
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                                          child: Text(entry.name, style: TextStyle(color: Colors.black, fontSize: 11.sp), textAlign: TextAlign.center),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      height: 50.h,
                                      alignment: Alignment.center,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(entry.sampleTypeIcon,
                                            width: 20.w,
                                            height: 20.h,
                                          ),
                                          entry.id == 1 ? SvgPicture.asset('assets/images/icons_measuring_cup.svg', width: 20.w, height: 20.h,) : Container(),
                                        ],
                                      ),
                                    ),
                                  ),
                                   Center(
                                    child: Container(
                                      height: 50.h,
                                      alignment: Alignment.center,
                                      child:IconButton(
                                        icon: Icon(Icons.play_circle, size: 20.sp, color: Colors.blue), // Replace with your desired icon
                                        onPressed: () {

                                        },
                                      ),
                                    ),
                                  ),


                                  /*
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 10.0), // Adjust vertical padding as needed
                                      child: Container(
                                        width: 120.w, // Set the desired width here
                                        child: Stack(
                                          alignment: Alignment.centerLeft,
                                          children: [
                                            // Custom track using a Container
                                            Container(
                                              height: 20.h, // Height for track size
                                              width: 120.w,
                                              decoration: BoxDecoration(
                                                color: Colors.lightBlue[50], // Inactive track color
                                                borderRadius: BorderRadius.circular(3), // Rounded edges
                                              ),
                                            ),
                                            // Active track overlay
                                            Positioned(
                                              left: 0,
                                              child: Container(
                                                height: 6,
                                                width: (entry.sliderValue / 6) * 120.w, // Width based on slider value
                                                decoration: BoxDecoration(
                                                  color: Colors.blue, // Active track color
                                                  borderRadius: BorderRadius.circular(3), // Rounded edges
                                                ),
                                              ),
                                            ),
                                            // Custom thumb
                                            Positioned(
                                              left: (entry.sliderValue / 6) * 120.w - 16, // Adjust to center the thumb
                                              child: Container(
                                                width: 20.w, // Width of the thumb
                                                height: 20.h, // Height of the thumb
                                                decoration: BoxDecoration(
                                                  color: Colors.white, // Background color
                                                  border: Border.all(color: entry.colors, width: 1.w), // Border color
                                                  borderRadius: BorderRadius.circular(16), // Make it circular
                                                ),
                                                child: Center(
                                                  child: SvgPicture.asset(
                                                    entry.sampleCollectedIcon, // Path to your SVG image
                                                    color: entry.colors, // SVG color
                                                    width: 13.w, // Size of the SVG image
                                                    height: 13.h,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // Dots for unselected segments
                                            Positioned.fill(
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: List.generate(7, (index) {
                                                  // Show dot only if the index is greater than the current slider value
                                                  return index > entry.sliderValue
                                                      ? Container(
                                                    width: 4.w, // Width of the dot
                                                    height: 4.h, // Height of the dot
                                                    decoration: BoxDecoration(
                                                      color: Colors.blue, // Color for unselected segments
                                                      shape: BoxShape.circle, // Make it circular
                                                    ),
                                                  )
                                                      : SizedBox.shrink(); // Empty space for selected segments
                                                }),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),


                                   */





                                ]);
                              }).toList(),



                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method to build individual count containers
  Widget _buildCountContainer({
    required String title,
    required int count,
    required String icon,
    required Color iconColor,
    required Color countColor, // Parameter for count color
    required VoidCallback onTap, // Added onTap callback
  }) {
    return GestureDetector(
      onTap: onTap, // Trigger the onTap callback
      child: Container(
        width: 110.w,
        height: 70.h,
        decoration: BoxDecoration(
          color: Colors.lightBlue[50],
          borderRadius: BorderRadius.circular(2.0),
          border: Border.all(color: Colors.blue, width: 1.5.w),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center, // Center the row
              children: [
                SizedBox(width: 10.w), // Fixed space on the left
                Expanded(
                  child: Center(
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: countColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w), // Space between count and icon
                /*Icon(
                  icon,
                  color: iconColor,
                  size: 20.sp,
                ),*/
                Container(
                  //height: 50.h,
                  alignment: Alignment.center,
                  child: SvgPicture.asset(icon,
                    width: 20.w,
                    height: 20.h,
                    color: iconColor,
                  ),
                ),
                SizedBox(width: 10.w), // Fixed space on the right
              ],
            ),
          ],
        ),
      ),
    );
  }
}



class LabTechniciansEntry {
  final String patientID;
  final String name;
  final String sampleTypeIcon;
  final String sampleCollectedIcon;
  final String statusIcon;
  final String status;
  final int id;
  final Color colors;
  final double sliderValue;

  LabTechniciansEntry(this.patientID, this.name, this.sampleTypeIcon, this.sampleCollectedIcon, this.statusIcon, this.status, this.id, this.colors,this.sliderValue);
}
