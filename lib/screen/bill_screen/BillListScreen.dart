import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/screen/bill_screen/view_bill_details.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/utils.dart';
import '../../controller/home_controller.dart';
import '../../model/bill/PrintBillResponce.dart';
import '../../model/bill/bill_master_responce.dart';
import '../pathologist/pdf_viewer_screen.dart';
import 'add_payment_screen.dart';
import 'filter_popup.dart';

class Billlistscreen extends StatefulWidget {
  const Billlistscreen({super.key});

  @override
  State<Billlistscreen> createState() => _BilllistscreenState();
}

class _BilllistscreenState extends State<Billlistscreen> {
  bool isLoading = false;
  List<BillData> billList = [];
  DateTimeRange? selectedDateRange;
  String? selectedBillNo;
  String? selectedPatientId;
  String? selectedAccessionId;
  String? selectedStatus;
  BillMasterResponce? billMasterResponce;

  Future<void> _fetchBillMasterData({bool isFiltered = false}) async {
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    final formatter = DateFormat('yyyy-MM-dd');
    String fromDate;
    String toDate;

    if (isFiltered && selectedDateRange != null) {
      fromDate = formatter.format(selectedDateRange!.start);
      toDate = formatter.format(selectedDateRange!.end);
    } else {
      final today = DateTime.now();
      fromDate = formatter.format(today);
      toDate = formatter.format(today);
    }
    print("Formatted Start Date: $fromDate");
    print("Formatted End Date: $toDate");
    // Build only required parameters
    final Map<String, dynamic> jsonData = {
      "from_date": fromDate,
      "to_date": toDate,
    };

    // Only add filter parameters if filters are actually applied
    if (selectedBillNo != null && selectedBillNo!.isNotEmpty) {
      jsonData["bill_no"] = selectedBillNo;
    }
    if (selectedPatientId != null && selectedPatientId!.isNotEmpty) {
      final parsedId = int.tryParse(selectedPatientId!);
      if (parsedId != null) {
        jsonData["patient_id"] = parsedId;
      }
    }
    if (selectedAccessionId != null && selectedAccessionId!.isNotEmpty) {
      jsonData["accession_id"] = selectedAccessionId;
    }
    if (selectedStatus != null && selectedStatus!.isNotEmpty) {
      final parsedStatus = int.tryParse(selectedStatus!);
      if (parsedStatus != null) {
        jsonData["bill_status"] = parsedStatus;
      }
    }

    setState(() {
      isLoading = true;
    });
    // 1 = paid, 2 = partial-paid, 0 = pending
    try {
      final response = await HomeScreenController().getBillMaster(jsonData, token);
      if (response != null && response.statusCode == 200) {
        final result = BillMasterResponce.fromJson(response.data);
        print("Response JSON: ${jsonEncode(response.data)}");
        final fetchedData = result.billData ?? [];
        setState(() {
          billList = fetchedData;
        });
      } else {
        print("API call failed: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Error fetching bills: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  void _viewPdf(String url) {
    if (url != '') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PDFViewerScreen(filePath: url),
        ),
      );
    } else {
      Utils.showToastMessage('Report not found');
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBillMasterData();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _fetchBillMasterData(isFiltered: true);
    // });
  }

  @override
  Widget build(BuildContext context) {
    double totalCollection = billList.fold(0.0, (sum, bill) =>
    sum + (bill.sPaidAmount ?? 0).toDouble());

    double totalPending = billList.fold(0.0, (sum, bill) =>
    sum + (bill.sPendingAmount ?? 0).toDouble());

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
                    Icons.receipt_long,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Bill Details',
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
            IconButton(
              icon: Icon(Icons.search, color: Colors.blue),
              onPressed: () async {
                final result = await showModalBottomSheet<Map<String, dynamic>>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const FilterPopup(),
                );
    
                if (result != null) {
                  setState(() {
                    selectedDateRange = result['dateRange'];
                    selectedBillNo = result['billNo'];
                    selectedPatientId = result['patientId'].toString();
                    selectedAccessionId = result['accessionId'];
                    selectedStatus = result['status'];
                  });
                  print("Selected Date Range: ${selectedDateRange?.start} to ${selectedDateRange?.end}");
                  print("Selected Bill No: $selectedBillNo");
                  print("Selected Patient ID: $selectedPatientId");
                  print("Selected Accession ID: $selectedAccessionId");
                  print("Selected Status: $selectedStatus");
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _fetchBillMasterData(isFiltered: true);
                  });         }
              },
            ),
            Spacer(),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
       body: isLoading
    ? const Center(child: CircularProgressIndicator())
        : Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCurrencyContainer("TOTAL COLLECTION", totalCollection, Colors.black),
                        _buildCurrencyContainer("TOTAL PENDING", totalPending, Colors.black),
                      ],
                    )
                  ],
                ),
              ),
              SizedBox(height: 10,),
              // Bill List
              Expanded(
                child: ListView.builder(
                  itemCount: billList.length,
                  itemBuilder: (context, index) {
                    final bill = billList[index];
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.receipt, color: Colors.blue),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${bill.sBillNo}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text('${bill.dBillDate}'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${bill.sPatientName}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildAmountTile(
                                    title: 'Total',
                                    amount: double.tryParse(bill.sBillAmount ?? '0') ?? 0.0,
                                    icon: Icons.account_balance_wallet,
                                  ),
                                  _buildAmountTile(
                                    title: 'Paid',
                                    amount: (bill.sPaidAmount ?? 0).toDouble(),
                                    icon: Icons.check_circle,
                                  ),
                                  _buildAmountTile(
                                    title: 'Pending',
                                    amount: (bill.sPendingAmount ?? 0).toDouble(),
                                    icon: Icons.warning,
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    bill.sStatus ?? '',
                                    style: TextStyle(
                                      color: bill.sStatus?.toLowerCase() == 'pending'
                                          ? Colors.red
                                          : Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Spacer(),
                                  IconButton(
                                      icon: const Icon(Icons.remove_red_eye,
                                          color: Colors.blue),
                                      tooltip: 'View Bill',
                                    onPressed: () {
                                      if (bill != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ViewBillDetails(bill: bill),
                                          ),
                                        );
                                      } else {
                                        Utils.showToastMessage('Bill details not available');
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.payments_sharp, color: Colors.green),
                                    tooltip: 'Make Payment',
                                    onPressed: () {
                                      if (bill != null) {
                                        openbillList(context, bill);
                                      } else {
                                        Utils.showToastMessage('Bill details not available');
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.print, color: Colors.orange),
                                    tooltip: 'Print Bill',
                                    onPressed: () async {
                                      final box = GetStorage();
                                      String token = (box.read('token') ?? '');
                                      final iBillID = bill.iBillID?.toString();
              
                                      if (iBillID == null || iBillID.isEmpty) {
                                        Utils.showToastMessage('Invalid bill ID');
                                        return;
                                      }
              
                                      try {
                                        final response = await HomeScreenController().getPrintableBill(iBillID, token);
                                        if (response != null && response.statusCode == 200) {
                                          final result = PrintBillResponce.fromJson(response.data);
                                          final url = result.printBillFile;
                                          print("Response JSON: ${jsonEncode(response.data)}");
                                          if (url != null && url.isNotEmpty) {
                                            _viewPdf(url);
                                          } else {
                                            Utils.showToastMessage('No print file available');
                                          }
                                        } else {
                                          Utils.showToastMessage('Failed to fetch bill print info');
                                        }
                                      } catch (e) {
                                        print("Print error: $e");
                                        Utils.showToastMessage('Error printing bill');
                                      }
                                    },
                                  ),
              
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountTile({
    required String title,
    required double amount,
    required IconData icon,
  }) {
    final NumberFormat formatter = NumberFormat.currency(
      locale: 'en_IN', // Indian number format
      symbol: '₹',
      decimalDigits: 2,
    );

    return Column(
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 17,
            ),
            const SizedBox(width: 4),
            Text(
              title,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          formatter.format(amount),
        ),
      ],
    );
  }

  Widget _buildCurrencyContainer(String title, double amount, Color color) {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: const Color(0xFFD3D3D3),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
        borderRadius: BorderRadius.circular(10.r), // responsive radius
      ),
      child: Container(
        width: 145.w, // responsive width
        padding: EdgeInsets.all(8.w), // responsive padding
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            Container(
              height: 2.h,
              width: (title.length * 8.0).w, // scale underline width
              color: Colors.blue,
              margin: EdgeInsets.only(top: 4.h, bottom: 10.h),
            ),
            Text(
              NumberFormat.currency(
                locale: 'en_IN',
                symbol: '₹',
                decimalDigits: 0,
              ).format(amount),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void openbillList(BuildContext context, BillData bill) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddPaymentScreen(bill: bill),
      ),
    );

    if (result == true) {
      print("Received result: $result, refreshing data...");
      setState(() {
        _fetchBillMasterData();
      });
    } else {
      print("Returned with no result or false");
    }
  }
}
