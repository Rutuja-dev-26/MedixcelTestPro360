import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/model/bill/bill_master_responce.dart';

class ViewBillDetails extends StatefulWidget {
  final BillData bill;

  const ViewBillDetails({super.key, required this.bill});

  @override
  State<ViewBillDetails> createState() => _ViewBillDetailsState();
}

class _ViewBillDetailsState extends State<ViewBillDetails> {

  String? selectedMode;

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
                    Icons.receipt_long,
                    color: Colors.red,
                    size: 22.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'View Payment',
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
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),
              Text('Billing Info',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              widget.bill.oBillItems == null || widget.bill.oBillItems!.isEmpty
                  ? const Center(
                child: Text(
                  'No Data Found',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  :SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: const Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Table(
                    border: TableBorder.all(color: Colors.grey.shade200, width: 1),
                    columnWidths: const {
                      0: FixedColumnWidth(120),
                      1: FixedColumnWidth(150),
                      2: FixedColumnWidth(130),
                      3: FixedColumnWidth(130),
                      4: FixedColumnWidth(130),
                      5: FixedColumnWidth(100),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.blue.shade50),
                        children: const [
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('Accession ID'),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('Test Name'),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('Patient'),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('LIMS Bill No.'),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('LIMS Bill Date'),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Text('Amount'),
                          ),
                        ],
                      ),
                      ...?widget.bill.oBillItems?.map(
                            (bill) => TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(bill.sAccessionNo ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(bill.sTestName ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(widget.bill.sPatientName ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(widget.bill.sBillNo ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(widget.bill.dBillDate ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text((bill.iAmount ?? 0).toString()),
                            ),
                          ],
                        ),
                      ) ?? [],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8),
              Divider(),
              const SizedBox(height: 24),
              const Text(
                'Payment Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              widget.bill.oPayment == null || widget.bill.oPayment!.isEmpty
                  ? const Center(
                child: Text(
                  'No Data Found',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: const Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Table(
                    border: TableBorder.all(color: Colors.grey.shade200, width: 1),
                    columnWidths: const {
                      0: FixedColumnWidth(120),
                      1: FixedColumnWidth(150),
                      2: FixedColumnWidth(130),
                      3: FixedColumnWidth(130),
                      4: FixedColumnWidth(130),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.blue.shade50),
                        children: const [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Payment Received Date', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Receipt No.', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Amount Paid', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Payment Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Notes', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      ...?widget.bill.oPayment?.map(
                            (payment) => TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(payment.dPaymentDate ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(payment.iPaymentID.toString() ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(payment.iPaidAmount.toString() ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(payment.sPaymentMode ?? ''),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text((payment.sPaymentNotes ?? '').toString()),
                            ),
                          ],
                        ),
                      ) ?? [],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 130.w,
                  height: 30.h,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Center(
                        child: Text(
                          'Close',
                          style: TextStyle(color: Colors.white, fontSize: 13.sp),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
