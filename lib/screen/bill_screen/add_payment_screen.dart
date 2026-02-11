import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/model/bill/bill_master_responce.dart';
import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/sample_collection_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../model/sample_collection/payment_collection_response.dart';
import '../../model/workorder/PaymentModel.dart';
import '../receptionists/add_workorder.dart';

class AddPaymentScreen extends StatefulWidget {
  final BillData bill;
  const AddPaymentScreen({super.key, required this.bill});

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController =
  TextEditingController(text: DateFormat('dd-MM-yyyy').format(DateTime.now()));
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _wantToPayController = TextEditingController();
  final TextEditingController _discountPercentController = TextEditingController();
  final TextEditingController _discountAmountController = TextEditingController();
  String? selectedMode;
  PaymentModel paymentModel = PaymentModel();
  List<PaymentMode> paymentModes = [];
  bool isSaving = false;

  /// Calculates the discount amount in rupees based on the percentage and due amount,
  /// and updates _discountAmountController. Ensures the discount does not exceed the due amount.
  void updateDiscountAmount() {
    setState(() {
      final dueAmount = double.tryParse(widget.bill.sPendingAmount?.toString() ?? '0') ?? 0.0;
      final discountPercent = double.tryParse(_discountPercentController.text) ?? 0.0;
      final discountAmount = dueAmount * (discountPercent / 100.0);
      // Ensure discount amount does not exceed due amount
      _discountAmountController.text =
      discountAmount > dueAmount ? dueAmount.toStringAsFixed(2) : discountAmount.toStringAsFixed(2);
    });
  }

  Future<void> _savePaymentCollection() async {
    setState(() {
      isSaving = true;
    });
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = box.read('iUserTypeId') ?? '';

    final wantToPay = double.tryParse(_wantToPayController.text) ?? 0.0;
    final discountPercent = double.tryParse(_discountPercentController.text) ?? 0.0;
    final discountAmount = double.tryParse(_discountAmountController.text) ?? 0.0;
    final String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    Map<String, dynamic> requestBody = {
      "schedule_id": widget.bill.iScheduleID ?? '',
      "aPaymentDetails": {
        "iPaymentModeID": selectedMode ?? "0",
        "iPayAmount": wantToPay,
        "iDiscountPercentage": discountPercent.toString(),
        "iDiscountAmount": discountAmount.toString(),
        "dPaymentDate": currentDate,
        "sPaymentNotes": _notesController.text.trim(),
      }
    };

    String jsonRequestBody = jsonEncode(requestBody);
    print("request: $requestBody");

    if (await Utils.isConnected()) {
      sampleCollectionController sampleCollection = sampleCollectionController();
      try {
        final response = await sampleCollection.insertPaymentCollection(jsonRequestBody, token);
        if (response != null && response.statusCode == 200) {
          print("response: $response");
          PaymentCollectionResponse paymentCollectionResponse =
          PaymentCollectionResponse.fromJson(response.data);
          if (paymentCollectionResponse.success != null && paymentCollectionResponse.success!) {
            Utils.showToastMessage('Amount saved Successfully');
            setState(() {});
          } else {
            Utils.showToastMessage(paymentCollectionResponse.message ?? Constant.tryAgainMsg);
          }
        }
      } catch (e) {
        print("Error: $e");
      } finally {
        if (!mounted) return;
        setState(() {
          isSaving = false;
        });
        Navigator.pop(context, true);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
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
          print("mode: $response");
          setState(() {
            paymentModel = PaymentModel.fromJson(response.data);
            paymentModes = paymentModel.aPaymentModes
                ?.map((mode) => PaymentMode(
              paymentMode: mode.sPaymentMode ?? '',
              paymentModeID: mode.iPaymentModeID ?? '',
            ))
                .toList() ??
                [];
          });
        }
      } catch (e) {
        print("Error: $e");
      }
    } else {
      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results: $results');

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
        print('Catch error: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchPaymentDetails();
    // Initialize discount amount based on due amount
    updateDiscountAmount();
  }

  @override
  Widget build(BuildContext context) {
    final grandAmount = double.tryParse(widget.bill.sBillAmount?.toString() ?? '0') ?? 0.0;
    final discountAmount = double.tryParse(widget.bill.sDiscountAmount?.toString() ?? '0') ?? 0.0;
    final netAmount = double.tryParse(widget.bill.sNetAmount?.toString() ?? '0') ?? 0.0;
    final dueAmount = double.tryParse(widget.bill.sPendingAmount?.toString() ?? '0') ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context, true);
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
                    'Add Payment',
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(flex: 2, child: Text('Payment Date')),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _dateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(flex: 2, child: Text('Payment Notes')),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _notesController,
                        maxLines: 2,
                        minLines: 2,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
                        ),
                        scrollPhysics: const BouncingScrollPhysics(),
                        scrollPadding: const EdgeInsets.all(8.0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Row(
                        children: [
                          Text('Payment Mode'),
                          Text(
                            '*',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11.sp,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: DropdownButtonFormField<String>(
                        value: selectedMode,
                        items: paymentModes
                            .map((mode) => DropdownMenuItem<String>(
                          value: mode.paymentModeID,
                          child: Text(mode.paymentMode ?? '', style: TextStyle(fontSize: 12.sp)),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedMode = value;
                          });
                        },
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(flex: 2, child: Text('Want To Pay')),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _wantToPayController,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          suffixText: '₹',
                        ),
                        onChanged: (value) {
                          setState(() {
                            // Validate wantToPay does not exceed dueAmount
                            final wantToPay = double.tryParse(value) ?? 0.0;
                            if (wantToPay > dueAmount) {
                              _wantToPayController.text = dueAmount.toStringAsFixed(2);
                              _wantToPayController.selection = TextSelection.fromPosition(
                                TextPosition(offset: _wantToPayController.text.length),
                              );
                            }
                            updateDiscountAmount();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(flex: 2, child: Text('Discount Percentage')),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: _discountPercentController,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          suffixText: '%',
                        ),
                        onChanged: (value) {
                          setState(() {
                            // Cap discount percentage at 100%
                            final discountPercent = double.tryParse(value) ?? 0.0;
                            if (discountPercent > 100.0) {
                              _discountPercentController.text = '100.00';
                              _discountPercentController.selection = TextSelection.fromPosition(
                                TextPosition(offset: _discountPercentController.text.length),
                              );
                            }
                            updateDiscountAmount();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(flex: 2, child: Text('Discount Amount')),
                    Expanded(
                      flex: 4,
                      child: TextFormField(
                        controller: _discountAmountController,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          suffixText: '₹',
                          errorStyle: TextStyle(fontSize: 11),
                        ),
                        validator: (value) {
                          final entered = double.tryParse(value ?? '') ?? 0.0;
                          if (entered > dueAmount) {
                            return 'Discount cannot exceed due amount';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            final entered = double.tryParse(value) ?? 0.0;
                            if (entered > dueAmount) {
                              _discountAmountController.text = dueAmount.toStringAsFixed(2);
                              _discountAmountController.selection = TextSelection.fromPosition(
                                TextPosition(offset: _discountAmountController.text.length),
                              );
                            }
                            // Update discount percentage based on discount amount
                            final discountPercent = dueAmount > 0 ? (entered / dueAmount) * 100 : 0.0;
                            _discountPercentController.text = discountPercent.toStringAsFixed(2);
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 130.w,
                    height: 30.h,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: isSaving
                            ? null
                            : () {
                          if (!_formKey.currentState!.validate()) return;
        
                          final wantToPay = double.tryParse(_wantToPayController.text) ?? 0.0;
                          if(wantToPay!=0.0){
                            if (selectedMode == null) {
                              Utils.showToastMessage('Please select a payment mode.');
                              return;
                            }
                            else if (wantToPay <= 0) {
                              Utils.showToastMessage('Enter a valid amount to pay.');
                              return;
                            }
                            else if (wantToPay > dueAmount) {
                              Utils.showToastMessage('Entered amount is greater than pending amount.');
                              return;
                            }
                          }
        
                          final discountAmount = double.tryParse(_discountAmountController.text) ?? 0.0;
                          if (discountAmount!=0.0)
                            {
                              if (discountAmount > dueAmount) {
                                Utils.showToastMessage('Entered discount amount is greater than pending amount.');
                                return;
                              }
                            }
        
                          if((wantToPay!=0.0)&&(discountAmount!=0.0)){
                            final totalAmt = wantToPay+discountAmount;
                            if (totalAmt > dueAmount) {
                              Utils.showToastMessage('The total of the entered amount and discount exceeds the pending amount.');
                              return;
                            }
                          }
        
                          _savePaymentCollection();
                        },
                        child: Center(
                          child: isSaving
                              ? SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                              : Text(
                            'Add',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Divider(),
                Text('Billing Info', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                widget.bill.oBillItems == null || widget.bill.oBillItems!.isEmpty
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
                        ) ??
                            [],
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Grand Amount: ₹$grandAmount', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Discount: ₹$discountAmount', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Net Amount: ₹$netAmount', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Due Amount: ₹$dueAmount', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Divider(),
                Text('Payments', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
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
                                child: Text(payment.sPaymentNotes ?? ''),
                              ),
                            ],
                          ),
                        ) ??
                            [],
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
      ),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _notesController.dispose();
    _wantToPayController.dispose();
    _discountPercentController.dispose();
    _discountAmountController.dispose();
    super.dispose();
  }
}