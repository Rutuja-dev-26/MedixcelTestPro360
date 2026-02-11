import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../controller/daily_report_controller.dart';
import '../../model/dailyReport/AbhaLinkageReport.dart';
import '../../model/dailyReport/AccessionStatisticsReport.dart';
import '../../model/dailyReport/AccessionTrendsReport.dart';
import '../../model/dailyReport/BillingReport.dart';
import '../../model/dailyReport/TestDetailsReport.dart';
import '../../model/dailyReport/WorkflowStages.dart';
import '../notification/notification_screen.dart';

class DailyReportsScreen extends StatefulWidget {
  @override
  _DailyReportsScreenState createState() => _DailyReportsScreenState();
}

class _DailyReportsScreenState extends State<DailyReportsScreen> {
  final DailyReportController _reportController = DailyReportController();
  bool isLoading = false;
  bool isStatisticLoading = false;
  bool isTrendsLoading = false;
  bool isPieChartLoading = false;
  bool isABHALoading = false;
  bool isBillLoading = false;
  List<Datum> workflowStages = [];
  Datum? selectedStage;
  DateTime? testFromDate;
  DateTime? testToDate;
  DateTime? statisticsFromDate;
  DateTime? statisticsToDate;
  DateTime? trendsFromDate;
  DateTime? trendsToDate;
  DateTime? abhaLinkageReportFromDate;
  DateTime? abhaLinkageReportToDate;
  DateTime? billingReportFromDate;
  DateTime? billingReportToDate;

  List<Datatrends>? reportDataTrendsReport;
  Future<void> fetchAccessionTrends() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    DateTime now = DateTime.now();
    String formattedFromDate = DateFormat('dd-MM-yyyy').format(trendsFromDate!);
    String formattedToDate = DateFormat('dd-MM-yyyy').format(trendsToDate!);
    print("Fetching data from $formattedFromDate to $formattedToDate");
    var response = await _reportController.getAccessionTrendsReport(
        formattedFromDate, formattedToDate, token);
    if (response != null && response.data != null) {
      print("Raw API Response: ${response.data}");
      AccessionTrendsReport trendsReport = AccessionTrendsReport.fromJson({
        "success": response.data["success"],
        "datatrends": response.data["data"],
      });
      setState(() {
        reportDataTrendsReport = trendsReport.datatrends ?? [];
        if (reportDataTrendsReport!.isEmpty) {
          print("Parsed data is empty after conversion!");
        } else {
          print("Parsed data count: ${reportDataTrendsReport!.length}");
        }
        reportDataTrendsReport!.sort((a, b) {
          return DateFormat("MMMM-yyyy").parse(a.sMonth ?? "").compareTo(
            DateFormat("MMMM-yyyy").parse(b.sMonth ?? ""),
          );
        });
        isTrendsLoading = false;
      });
      reportDataTrendsReport!.forEach((item) {
        print(
            "Month: ${item.sMonth}, Accession: ${item.iAccessionCount}, Sample: ${item.iSampleCount}");
      });
    } else {
      setState(() {
        isTrendsLoading = false;
      });
      print("Failed to load data.");
    }
  }
  List<ChartData> _getChartData() {
    if (reportDataTrendsReport == null || reportDataTrendsReport!.isEmpty) {
      print("No data available for chart.");
      return [];
    }
    return reportDataTrendsReport!.map((trend) {
      return ChartData(
        trend.sMonth ?? "N/A",
        int.tryParse(trend.iAccessionCount ?? '0') ?? 0,
        int.tryParse(trend.iSampleCount ?? '0') ?? 0,
      );
    }).toList();
  }
  void _showDateRangePickerTrendsReport() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: trendsFromDate ?? DateTime.now().subtract(Duration(days: 30)),
        end: trendsToDate ?? DateTime.now(),
      ),
    );

    if (picked != null) {
      setState(() {
        trendsFromDate = picked.start;
        trendsToDate = picked.end;
      });
      fetchAccessionTrends();
    }
  }

  List<DataStatistics>? reportAccessionStatisticsReport;
  Future<void> fetchAccessionStatisticsReport() async {
    setState(() {
      isStatisticLoading = true;
    });

    final box = GetStorage();
    String token = box.read('token') ?? '';
    String formattedFromDate = DateFormat('dd-MM-yyyy').format(statisticsFromDate!);
    String formattedToDate = DateFormat('dd-MM-yyyy').format(statisticsToDate!);

    // Get status from selected stage
    String? status = selectedStage?.stageId;

    print("Fetching Accession Statistics Data from $formattedFromDate to $formattedToDate");

    try {
      // Pass null for status if it's not selected, otherwise pass the selected stage's ID
      var response = await _reportController.getAccessionStatisticsReport(
        formattedFromDate,
        formattedToDate,
        (status == null || status.isEmpty) ? null : status, // Only pass the status if it's not null or empty
        token,
      );

      if (response != null && response.data != null) {
        print("Raw API Response AccessionStatisticsReport: ${response.data}");
        AccessionStatisticsReport trendsReport = AccessionStatisticsReport.fromJson({
          "success": response.data["success"],
          "dataStatistics": response.data["data"],
        });
        setState(() {
          reportAccessionStatisticsReport = trendsReport.dataStatistics ?? [];
          isStatisticLoading = false;
        });
      } else {
        print("Failed to fetch data.");
        setState(() {
          isStatisticLoading = false;
        });
      }
    } catch (error) {
      print("Error: $error");
      setState(() {
        isStatisticLoading = false;
      });
    }
  }

  List<ChartStaticData> _getStatisticsChartData() {
    if (reportAccessionStatisticsReport == null ||
        reportAccessionStatisticsReport!.isEmpty) {
      print("No data available for Accession Statistics Report.");
      return [];
    }
    List<Color> colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.red,
      Colors.purple,
      Colors.brown,
      Colors.pink,
      Colors.yellow,
      Colors.grey,
    ];
    return reportAccessionStatisticsReport!.asMap().entries.map((entry) {
      int index = entry.key;
      var item = entry.value;

      return ChartStaticData(
        item.sTestStatus ?? "N/A",
        int.tryParse(item.iTestCount ?? '0') ?? 0,
        colors[index % colors.length], // Ensure color is provided
      );
    }).toList();
  }
  void _showDateAndStageSelectionDialog() {
    DateTime? tempStartDate = statisticsFromDate ?? DateTime.now();
    DateTime? tempEndDate = statisticsToDate ?? DateTime.now();
    Datum? tempSelectedStage = selectedStage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              title: Text("Select Date & Stage", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// **Calendar Container**
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text("Select Date Range", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),

                        /// **Start Date Selection**
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Start Date:", style: TextStyle(fontSize: 16)),
                            TextButton(
                              onPressed: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: tempStartDate!,
                                  firstDate: DateTime(2020, 1, 1),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    tempStartDate = picked;
                                  });
                                }
                              },
                              child: Text(DateFormat('dd-MM-yyyy').format(tempStartDate!)),
                            ),
                          ],
                        ),

                        /// **End Date Selection**
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("End Date:", style: TextStyle(fontSize: 16)),
                            TextButton(
                              onPressed: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: tempEndDate!,
                                  firstDate: tempStartDate!,
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    tempEndDate = picked;
                                  });
                                }
                              },
                              child: Text(DateFormat('dd-MM-yyyy').format(tempEndDate!)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),

                  /// **Stage Dropdown**
                  Text("Select Stage", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Datum>(
                        value: tempSelectedStage,
                        isExpanded: true,
                        hint: Text("Select a Stage"),
                        items: workflowStages.map((Datum stage) {
                          return DropdownMenuItem<Datum>(
                            value: stage,
                            child: Text(stage.stageName ?? "Unknown Stage"),
                          );
                        }).toList(),
                        onChanged: (Datum? newValue) {
                          setState(() {
                            tempSelectedStage = newValue;
                          });
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempStartDate != null && tempEndDate != null) {
                      setState(() {
                        statisticsFromDate = tempStartDate;
                        statisticsToDate = tempEndDate;
                        selectedStage = tempSelectedStage;
                      });
                      Navigator.pop(context);

                      // If no stage is selected (i.e., tempSelectedStage is null), pass null or an empty string to the API
                      fetchAccessionStatisticsReport();
                    } else {
                      // Optionally, show an error if the dates are not selected
                      print("Please select both start and end dates.");
                    }
                  },
                  child: Text("Apply"),
                ),
              ],
            );
          },
        );
      },
    );
  }


  List<DataReport>? reportTestDetails;
  Future<void> fetchTestDetails() async {
    setState(() {
      isPieChartLoading = true;
    });

    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      String formattedFromDate = DateFormat('dd-MM-yyyy').format(testFromDate!);
      String formattedToDate = DateFormat('dd-MM-yyyy').format(testToDate!);

      var response = await _reportController.getTestDetailsReport(
          formattedFromDate, formattedToDate, token);
      if (response != null && response.data != null) {
        print("Raw API Response: ${response.data}");
        TestDetailsReport detailsReport =
        TestDetailsReport.fromJson(response.data);
        setState(() {
          reportTestDetails = detailsReport.data ?? [];
          isPieChartLoading = false;
        });
      } else {
        setState(() {
          isPieChartLoading = false;
        });
        print("Failed to load test details.");
      }
    } catch (error) {
      print("Error fetching test details: $error");
      setState(() {
        isPieChartLoading = false;
      });
    }
  }
  List<PieChartData> _getPieChartData() {
    if (reportTestDetails == null || reportTestDetails!.isEmpty) {
      return [];
    }

    return reportTestDetails!.map((test) {
      // Choose label based on conditions
      String label;
      if ((int.tryParse(test?.iTestID ?? '0') == 0) &&
          (test.iTestName == null || test.iTestName!.trim().isEmpty)) {
        label = test.sProfileName ?? "Unknown Profile";
      } else if (test.iTestName == null || test.iTestName!.trim().isEmpty) {
        label = test.sProfileName ?? "Unknown Test";
      } else {
        label = test.iTestName!;
      }

      return PieChartData(
        label,
        int.tryParse(test.iTotalCount ?? '0') ?? 0,
        double.tryParse(test.iTotalAmount?.toString() ?? '0') ?? 0.0,
      );
    }).toList();
  }
  void _showDateRangePickerTestDetails() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: testFromDate!,
        end: testToDate!,
      ),
    );

    if (picked != null) {
      setState(() {
        testFromDate = picked.start;
        testToDate = picked.end;
      });
      fetchTestDetails();
    }
  }

  DataAbhaLinkageReport? abhaLinkageReportDetails;
  Future<void> fetchAbhaLinkageReportDetails() async {
    setState(() {
      isABHALoading = true;
    });

    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      String formattedFromDate =
      DateFormat('dd-MM-yyyy').format(abhaLinkageReportFromDate!);
      String formattedToDate =
      DateFormat('dd-MM-yyyy').format(abhaLinkageReportToDate!);

      var response = await _reportController.getAbhaLinkageReport(
          formattedFromDate, formattedToDate, token);
      if (response != null && response.data != null) {
        print("Raw API Response: ${response.data}");
        AbhaLinkageReport abhaLinkageReport =
        AbhaLinkageReport.fromJson(response.data);
        setState(() {
          abhaLinkageReportDetails = abhaLinkageReport.data;
          isABHALoading = false;
        });
      } else {
        setState(() {
          isABHALoading = false;
        });
        print("Failed to load abhaLinkageReport details.");
      }
    } catch (error) {
      print("Error fetching abhaLinkageReport details: $error");
      setState(() {
        isABHALoading = false;
      });
    }
  }
  List<PieChartData> _getAbhaLinkageReportData() {
    if (abhaLinkageReportDetails == null) {
      return [];
    }

    return [
      PieChartData(
        "Total Patients created",
        (abhaLinkageReportDetails!.totalPatientsRegistered ?? 0).toInt(),
        0.0, // Assuming amount is not needed
      ),
      PieChartData(
        "ABHA linked",
        (abhaLinkageReportDetails!.totalRecordsLinked ?? 0).toInt(),
        0.0,
      ),
    ];
  }
  void _showDateRangePickerDataAbhaLinkageReportDetails() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: abhaLinkageReportFromDate!,
        end: abhaLinkageReportToDate!,
      ),
    );

    if (picked != null) {
      setState(() {
        abhaLinkageReportFromDate = picked.start;
        abhaLinkageReportToDate = picked.end;
      });
      fetchAbhaLinkageReportDetails();
    }
  }

  OBillingStats? billingReportDetails;
  APaidUnpaidWorkorderCount? workOrderReportDetails;
  Future<void> fetchBillingReportDetails() async {
    setState(() {
      isBillLoading = true;
    });

    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      String formattedFromDate = DateFormat('yyyy-MM-dd').format(billingReportFromDate!);
      String formattedToDate = DateFormat('yyyy-MM-dd').format(billingReportToDate!);
      print("Request Parameters:");
      print("From Date: $formattedFromDate");
      print("To Date: $formattedToDate");
      var response = await _reportController.getBillingReportReport(
          formattedFromDate, formattedToDate, token);
      if (response != null ) {
        print("Raw API Response billingReport: ${response.data}");

        BillingReport dataBillReport = BillingReport.fromJson(response.data);
        if (dataBillReport.data != null) {
          setState(() {
            billingReportDetails = dataBillReport.data?.oBillingStats;
            workOrderReportDetails = dataBillReport.data?.aPaidUnpaidWorkorderCount;

            print('qq');
          });

        } else {
          print("dataBillReport.dataBillReport is null");
        }
      } else {
        print("Failed to load BillingReport details.");
      }
    } catch (error) {
      print("Error fetching BillingReport details: $error");
    }
    finally{
      setState(() {
        isBillLoading = false;
      });
    }
  }

  int convertStringToInt(var convertingVal){
    int value =0;
    try{
      double converteddouble = double.tryParse(convertingVal?? "0") ?? 0;
      value = converteddouble.round();
    }
    catch(e){
    }
    return value;
  }
  List<PieChartData> _getBillReportData() {
    // if (billingReportDetails == null) {
    //   return [];
    // }

    return [
      PieChartData(
        "Paid",
        convertStringToInt(billingReportDetails?.paid?.toString()),
        0.0,
      ),
      PieChartData(
        "Unpaid",
        convertStringToInt(billingReportDetails?.unpaid?.toString()),
        0.0,
      ),
    ];
  }

  List<PieChartData> _getWorkorderCountData() {
    // if (workOrderReportDetails == null) {
    //   return [];
    // }

    return [
      PieChartData(
        "Paid",
        workOrderReportDetails?.totalPaid ?? 0,
        0.0,
      ),
      PieChartData(
        "Unpaid",
        (workOrderReportDetails?.totalUnpaid is int)
            ? workOrderReportDetails?.totalUnpaid as int
            : int.tryParse(workOrderReportDetails?.totalUnpaid?.toString() ?? "0") ?? 0,
        0.0,
      ),
    ];
  }

  void _showDateRangePickerDataBillingReportDetails() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: billingReportFromDate!,
        end: billingReportToDate!,
      ),
    );

    if (picked != null) {
      setState(() {
        billingReportFromDate = picked.start;
        billingReportToDate = picked.end;
      });
      fetchBillingReportDetails();
    }
  }

  Future<void> fetchWorkflowStages() async {
    setState(() {
      isLoading = true;
    });

    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';

      var response = await _reportController.getWorkflowStages(token);
      if (response != null ) {
        WorkflowStages workflowStagesData = workflowStagesFromJson(jsonEncode(response.data));

        setState(() {
          workflowStages = workflowStagesData.data ?? [];
        });
        print("workflowStages:$response");
      } else {
        print("Failed to load BillingReport details.");
      }
    } catch (error) {
      print("Error fetching BillingReport details: $error");
    }
    finally{
      setState(() {
        isLoading = false;
      });
    }
  }
  @override
  void initState() {
    super.initState();
    testFromDate = DateTime.now().subtract(Duration(days: 7));
    testToDate = DateTime.now();
    statisticsFromDate = DateTime.now().subtract(Duration(days: 7));
    statisticsToDate = DateTime.now();
    trendsFromDate = DateTime.now().subtract(Duration(days: 7));
    trendsToDate = DateTime.now();
    abhaLinkageReportFromDate = DateTime.now().subtract(Duration(days: 7));
    abhaLinkageReportToDate = DateTime.now();
    billingReportFromDate = DateTime.now().subtract(Duration(days: 1));
    billingReportToDate = DateTime.now();
    fetchAccessionStatisticsReport();
    fetchTestDetails();
    fetchAccessionTrends();
    fetchAbhaLinkageReportDetails();
    fetchBillingReportDetails();
    fetchWorkflowStages();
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
                    Icons.bar_chart,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Daily Reports',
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
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                isLoading
                    ? Center(child: CircularProgressIndicator())
                    :
                //Test Details Report
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Test Details Report',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.filter_alt_rounded, size: 18),
                          onPressed: _showDateRangePickerTestDetails,
                        ),
                      ],
                    ),
                    Text(
                      "From: ${DateFormat('dd-MM-yyyy').format(testFromDate!)}  To: ${DateFormat('dd-MM-yyyy').format(testToDate!)}",
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    if (isPieChartLoading)
                      Center(child: CircularProgressIndicator())
                    else
                      Container(
                        margin: EdgeInsets.zero,
                        child: SfCircularChart(
                          margin: EdgeInsets.zero,
                          legend: Legend(
                            isVisible: true,
                            position: LegendPosition.right,
                            textStyle: TextStyle(
                                fontSize: 6, fontWeight: FontWeight.bold),
                          ),
                          tooltipBehavior: TooltipBehavior(
                            enable: true,
                            textStyle: TextStyle(fontSize: 10),
                          ),
                          onTooltipRender: (TooltipArgs args) {
                            int index = args.pointIndex!.toInt();
                            final data = _getPieChartData()[index];
                            args.text =
                            'Count: ${data.testCount} / Amount: ${data.testAmount}';
                          },
                          annotations: <CircularChartAnnotation>[
                            CircularChartAnnotation(
                              widget: Container(
                                padding: EdgeInsets.only(top: 200),
                                child: Text(
                                  'Test Count',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              radius: '5%',
                            ),
                          ],
                          series: <CircularSeries>[
                            PieSeries<PieChartData, String>(
                              dataSource: _getPieChartData(),
                              xValueMapper: (PieChartData data, _) =>
                              data.testName,
                              yValueMapper: (PieChartData data, _) =>
                              data.testCount,
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                textStyle: TextStyle(fontSize: 8),
                              ),
                              dataLabelMapper: (PieChartData data, _) =>
                              '${data.testCount}\n${data.testAmount}',
                              enableTooltip: true,
                            ),
                          ],
                        ),
                      )
                  ],
                ),
                //Accession Statistics Report
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Accession Statistics Report',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.filter_alt_rounded, size: 18),
                          onPressed: _showDateAndStageSelectionDialog,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "From: ${DateFormat('dd-MM-yyyy').format(statisticsFromDate!)}  To: ${DateFormat('dd-MM-yyyy').format(statisticsToDate!)}",
                        style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (isStatisticLoading)
                      Center(child: CircularProgressIndicator())
                    else
                      Container(
                        child: SfCartesianChart(
                          primaryXAxis: CategoryAxis(
                            labelStyle: TextStyle(
                                fontSize: 8, fontWeight: FontWeight.bold),
                            // labelRotation: 45,
                            majorGridLines: MajorGridLines(width: 0),
                          ),
                          primaryYAxis: NumericAxis(
                            majorGridLines: MajorGridLines(width: 1),
                            minimum: 0,
                            maximum: 1000,
                            interval: 50,
                          ),
                          legend: Legend(
                              isVisible: true, position: LegendPosition.bottom),
                          tooltipBehavior: TooltipBehavior(enable: true),
                          series: <CartesianSeries<ChartStaticData, String>>[
                            ColumnSeries<ChartStaticData, String>(
                              dataSource: _getStatisticsChartData(),
                              xValueMapper: (ChartStaticData data, _) =>
                              data.sTestStatus,
                              yValueMapper: (ChartStaticData data, _) =>
                              data.iTestCount,
                              pointColorMapper: (ChartStaticData data, _) =>
                              data.color,
                              dataLabelSettings:
                              DataLabelSettings(isVisible: true),
                              isVisibleInLegend: false,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                //Accession & Sample Trends Report
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Accession & Sample Trends Report',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.filter_alt_rounded, size: 18),
                          onPressed: _showDateRangePickerTrendsReport,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "From: ${DateFormat('dd-MM-yyyy').format(trendsFromDate!)}  To: ${DateFormat('dd-MM-yyyy').format(trendsToDate!)}",
                        style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (isTrendsLoading)
                      Center(child: CircularProgressIndicator())
                    else
                      Container(
                        child: SfCartesianChart(
                          primaryXAxis: CategoryAxis(
                            labelStyle: TextStyle(
                                fontSize: 5, fontWeight: FontWeight.bold),
                            majorGridLines: MajorGridLines(width: 0),
                          ),
                          primaryYAxis: NumericAxis(
                            majorGridLines: MajorGridLines(width: 1),
                          ),
                          legend: Legend(
                            isVisible: true,
                            position: LegendPosition.bottom,
                          ),
                          tooltipBehavior: TooltipBehavior(enable: true),
                          series: <CartesianSeries<ChartData, String>>[
                            ColumnSeries<ChartData, String>(
                              name: 'Accession Trends',
                              dataSource: _getChartData(),
                              xValueMapper: (ChartData data, _) => data.month,
                              yValueMapper: (ChartData data, _) =>
                              data.accessionCount,
                              color: Colors.blue,
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                textStyle: TextStyle(fontSize: 10),
                              ),
                            ),
                            ColumnSeries<ChartData, String>(
                              name: 'Sample Trends',
                              dataSource: _getChartData(),
                              xValueMapper: (ChartData data, _) => data.month,
                              yValueMapper: (ChartData data, _) =>
                              data.sampleCount,
                              color: Colors.orange,
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                textStyle: TextStyle(fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                //AbhaLinkageReport
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ABHA Linkage',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.filter_alt_rounded, size: 18),
                          onPressed:
                          _showDateRangePickerDataAbhaLinkageReportDetails,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "From: ${DateFormat('dd-MM-yyyy').format(abhaLinkageReportFromDate!)}  To: ${DateFormat('dd-MM-yyyy').format(abhaLinkageReportToDate!)}",
                        style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(height: 10),
                    if (isABHALoading)
                      Center(child: CircularProgressIndicator())
                    else
                      SfCircularChart(
                        legend: Legend(
                          isVisible: true,
                          position: LegendPosition.right,
                          textStyle: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        tooltipBehavior: TooltipBehavior(
                          enable: true,
                          tooltipPosition: TooltipPosition.pointer,
                          builder: (dynamic data, dynamic point, dynamic series, int pointIndex, int seriesIndex) {
                            String text = '${data.testName}: ${data.testCount}';
                            return Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                text,
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          },
                        ),
                        series: <CircularSeries>[
                          PieSeries<PieChartData, String>(
                            dataSource: _getAbhaLinkageReportData(),
                            xValueMapper: (PieChartData data, _) => data.testName,
                            yValueMapper: (PieChartData data, _) => data.testCount,
                            pointColorMapper: (PieChartData data, index) {
                              return index == 0 ? Colors.blue : Colors.amber;
                            },
                            dataLabelSettings: DataLabelSettings(isVisible: true),
                            enableTooltip: true,
                          ),
                        ],
                      ),
        
                  ],
                ),
                //billingReport
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Billing Report',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.filter_alt_rounded, size: 18),
                          onPressed: _showDateRangePickerDataBillingReportDetails,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "From: ${DateFormat('dd-MM-yyyy').format(billingReportFromDate!)}  To: ${DateFormat('dd-MM-yyyy').format(billingReportToDate!)}",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(height: 10),
                    if (isBillLoading)
                      Center(child: CircularProgressIndicator())
                    else
                      Column(
                        children: [
                          Container(
                            width: 300,
                            height: 300,
                            child: SfCircularChart(
                              legend: Legend(
                                isVisible: true,
                                position: LegendPosition.right,
                                textStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              tooltipBehavior: TooltipBehavior(enable: true),
                              annotations: <CircularChartAnnotation>[
                                CircularChartAnnotation(
                                  widget: Container(
                                    padding: EdgeInsets.only(top: 200),
                                    child: Text(
                                      'Paid vs Unpaid Amount',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  radius: '5%',
                                ),
                              ],
                              series: <CircularSeries>[
                                PieSeries<PieChartData, String>(
                                  dataSource: _getBillReportData(),
                                  xValueMapper: (PieChartData data, _) => data.testName,
                                  yValueMapper: (PieChartData data, _) => data.testCount,
                                  pointColorMapper: (PieChartData data, index) {
                                    return index == 0 ? Colors.green : Colors.blue;
                                  },
                                  dataLabelSettings: DataLabelSettings(isVisible: true),
                                  enableTooltip: true,
                                )
                              ],
                            ),
                          ),
                          Container(
                            width: 300,
                            height: 300,
                            child: SfCircularChart(
                              legend: Legend(
                                isVisible: true,
                                position: LegendPosition.right,
                                textStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              tooltipBehavior: TooltipBehavior(enable: true),
                              annotations: <CircularChartAnnotation>[
                                CircularChartAnnotation(
                                  widget: Container(
                                    padding: EdgeInsets.only(top: 240),
                                    child: Text(
                                      'Paid vs Unpaid Work Order Count',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  radius: '5%',
                                ),
                              ],
                              series: <CircularSeries>[
                                PieSeries<PieChartData, String>(
                                  dataSource: _getWorkorderCountData(),
                                  xValueMapper: (PieChartData data, _) => data.testName,
                                  yValueMapper: (PieChartData data, _) => data.testCount,
                                  pointColorMapper: (PieChartData data, index) {
                                    return index == 0 ? Colors.green : Colors.blue;
                                  },
                                  dataLabelSettings: DataLabelSettings(isVisible: true),
                                  enableTooltip: true,
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: 30),
                  ],
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChartData {
  final String month;
  final int accessionCount;
  final int sampleCount;

  ChartData(this.month, this.accessionCount, this.sampleCount);
}

class ChartStaticData {
  final String sTestStatus;
  final int iTestCount;
  final Color color;

  ChartStaticData(this.sTestStatus, this.iTestCount, this.color);
}

class PieChartData {
  final String testName;
  final int testCount;
  final double testAmount;

  PieChartData(this.testName, this.testCount, this.testAmount);
}

class PieChartBillData {
  final String label;
  final int value;
  final Color color;

  PieChartBillData(this.label, this.value, this.color);
}