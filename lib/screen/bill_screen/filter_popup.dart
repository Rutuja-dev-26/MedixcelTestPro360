import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/search_patient_controller.dart';
import 'package:medixcel_test_pro360/model/search_patient/search_patient.dart';

import '../../Database/Workorder/WorkorderDropdown.dart';
import '../../common/utils.dart';
import '../../controller/home_controller.dart';
import '../../model/bill/bill_no_responce.dart';

class FilterPopup extends StatefulWidget {
  const FilterPopup({super.key});

  @override
  State<FilterPopup> createState() => _FilterPopupState();
}

class _FilterPopupState extends State<FilterPopup> {
  List<String> statuses = ['All', 'Pending', 'Paid','Partial paid'];
  final Map<String, String> statusMap = {
    'Paid': "1",
    'Partial paid':" 2",
    'Pending': "0",
  };
  PatientData? selectedPatient;
  DateTimeRange? selectedDateRange;
  String? selectedBillNo;
  String? selectedStatusId;
  int? selectedPatientId;
  TextEditingController accessionIdController = TextEditingController();
  List<PatientData> patientList = [];
  bool isLoading = false;
  TextEditingController billNoController = TextEditingController();
  List<BillNoData> billNoOptions = [];
  BillNoResponce? billNoResponce;
  Future<void> _searchBillNo(String input) async {
    if (input.length < 3) return;

    final box = GetStorage();
    String token = (box.read('token') ?? '');
    final jsonData = {
      "sBillNo": input,
    };

    try {
      final response = await HomeScreenController().getBillNo(jsonData, token);
      if (response != null && response.statusCode == 200) {
        final result = BillNoResponce.fromJson(response.data);
        print('P:$response');

        setState(() {
          billNoOptions = result.data ?? [];
        });
      } else {
        print("Search API failed: ${response?.statusMessage}");
      }
    } catch (e) {
      print("Error searching Bill No: $e");
    }
  }
  void _searchPatient(String searchText, var patientSetState) async {
    int pageNumber = 1;
    if (await Utils.isConnected()) {
      setState(() {
        isLoading = true; // Start loading
      });

      Map<String, dynamic> data = {
        "sKeyword": searchText,
        "page": pageNumber,
        "token": "QOZYCbpzFf"
      };

      final box = GetStorage();
      String token = (box.read('token') ?? '');

      SearchPatientController searchPatientController =
      SearchPatientController();

      try {
        final response =
        await searchPatientController.getSearchPatient(data, token);
        if (response != null && response.statusCode == 200) {
          SearchPatient searchPatientData =
          SearchPatient.fromJson(response.data);

          patientSetState(() {
            patientList = searchPatientData.data ?? [];
          });

          print('P:$response');
        } else {
          String errorMessage = response?.data['message'] ?? 'Invalid search';
          Utils.showToastMessage(errorMessage);
        }
      } catch (e) {
        Utils.showToastMessage('Please try again');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = true; // Start loading
      });

      try {
        List<Map<String, dynamic>> results =
        await WorkorderdropdownTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );
        print('results $results');
        for (var result in results) {
          if (result.containsKey('patient_response')) {
            List<dynamic> response = jsonDecode(result['patient_response']);
            List<PatientData> patientResponse =
            response.map((item) => PatientData.fromJson(item)).toList();
            patientList = patientResponse;
          }
        }
        patientSetState(() {
          patientList = patientList ?? [];
        });

        print('P:$patientList');
      } catch (e) {
        print('Error in Patient list $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  Future<void> showSearchableBillDialog() async {
    final TextEditingController searchController = TextEditingController();
    List<BillNoData> filteredBillList = [];

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, billSetState) {
            return AlertDialog(
              actionsPadding: EdgeInsets.all(9),
              backgroundColor: Colors.white,
              title: const Text('Select Bill No'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search Bill No',
                        suffixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) async {
                        if (value.length >= 3) {
                          await _searchBillNo(value);
                          billSetState(() {
                            filteredBillList = billNoOptions;
                          });
                        } else {
                          billSetState(() => filteredBillList = []);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    billNoOptions.isEmpty
                        ? const Text('No results')
                        : SizedBox(
                      height: 190,
                      child: ListView.builder(
                        itemCount: filteredBillList.length,
                        itemBuilder: (context, index) {
                          final bill = filteredBillList[index];
                          return ListTile(
                            title: Text(bill.value ?? ''),
                            onTap: () {
                              setState(() {
                                selectedBillNo = bill.value;
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close', style: TextStyle(color: Colors.black)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> showSearchablePatientDialog() async {
    final TextEditingController searchController = TextEditingController();
    List<PatientData> filteredPatients = [];
    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, patientSetState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('Select Patient'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search Patient Name',
                        suffixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          _searchPatient(value, patientSetState);
                        } else {
                          patientSetState(() {
                            patientList.clear();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    isLoading
                        ? const CircularProgressIndicator(strokeWidth: 1)
                        : Expanded(
                      child: patientList.isEmpty
                          ? const Center(child: Text('No record found'))
                          : ListView.builder(
                        itemCount: patientList.length,
                        itemBuilder: (context, index) {
                          final patient = patientList[index];
                          return ListTile(
                            title: Text(
                                '${patient.sPatientName} (${patient.sPatientNo})'),
                            onTap: () {
                              setState(() {
                                selectedPatient = patient;
                                selectedPatientId = int.tryParse(patient.iPatientID ?? '');
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child:
                  const Text('Close', style: TextStyle(color: Colors.black)),
                ),
              ],
            );
          },
        );
      },
    );
  }
  Future<void> showSearchableDropdownDialog({
    required List<String> items,
    required String title,
    required Function(String) onItemSelected,
  }) async {
    final TextEditingController searchController = TextEditingController();
    List<String> filteredItems = List.from(items);
    await showDialog(
      context: context,
      builder: (_) {
        List<String> filteredItems = List.from(items);
        final TextEditingController searchController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(title),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        labelText: 'Search $title',
                        suffixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setState(() {
                          filteredItems = items
                              .where((item) => item
                              .toLowerCase()
                              .contains(value.toLowerCase()))
                              .toList();
                        });
                      },
                    ),
                    SizedBox(height: 10),
                    SizedBox(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredItems.length,
                        itemBuilder: (_, index) {
                          return ListTile(
                            title: Text(filteredItems[index]),
                            onTap: () {
                              onItemSelected(filteredItems[index]);
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Close', style:  TextStyle(color:Colors.black)),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _applyFilters() {
    String? formattedStartDate;
    String? formattedEndDate;

    if (selectedDateRange != null) {
      formattedStartDate = DateFormat('yyyy-MM-dd').format(selectedDateRange!.start);
      formattedEndDate = DateFormat('yyyy-MM-dd').format(selectedDateRange!.end);
    }

    print('Formatted Start Date: $formattedStartDate');
    print('Formatted End Date: $formattedEndDate');
    print('Selected Bill No: $selectedBillNo');
    print('Selected Patient ID: $selectedPatientId');
    print('Accession ID: ${accessionIdController.text}');
    print('Selected Status ID: $selectedStatusId');

    Navigator.pop(context, {
      'dateRange': selectedDateRange, // 👈 RETURN raw DateTimeRange here
      'billNo': selectedBillNo,
      'patientId': selectedPatientId,
      'accessionId': accessionIdController.text,
      'status': selectedStatusId,
    });
  }
  @override
  void initState() {
    super.initState();
  }
  @override
  void dispose() {
    billNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
              child:Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Search',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
      
                  _buildDropdownRow(
                    label: 'Billing Date',
                    child: _buildSearchableField(
                      value: selectedDateRange == null
                          ? null
                          : "${DateFormat('dd-MM-yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd-MM-yyyy').format(selectedDateRange!.end)}",
                      hint: 'Select Date Range',
                      onTap: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDateRange = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today, color: Colors.black, size: 20), // <-- Custom icon
                    ),
                  ),
                  _buildDropdownRow(
                    label: 'Bill No',
                    child: _buildSearchableField(
                      value: selectedBillNo,
                      hint: 'Select Bill No',
                      onTap: showSearchableBillDialog,
                      icon: selectedBillNo != null
                          ? GestureDetector(
                        onTap: () => setState(() => selectedBillNo = null),
                        child: Icon(Icons.close, size: 16.sp, color: Colors.grey),
                      )
                          : const Icon(Icons.arrow_drop_down),
                    ),
                  ),
                  _buildDropdownRow(
                    label: 'Patient Name',
                    child: _buildSearchableField(
                      value: selectedPatient?.sPatientName,
                      hint: 'Select Patient Name',
                      onTap: showSearchablePatientDialog,
                      icon: selectedPatient != null
                          ? GestureDetector(
                        onTap: () {
                          setState(() => selectedPatient = null);
                          selectedPatientId = null;
                        },
                        child: Icon(Icons.close, size: 16.sp, color: Colors.grey),
                      )
                          : const Icon(Icons.arrow_drop_down),
                    ),
                  ),
      
      
                  _buildDropdownRow(
                    label: 'Accession ID',
                    child: TextField(
                      controller: accessionIdController,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
      
                  _buildDropdownRow(
                    label: 'Status',
                    child: _buildSearchableField(
                      value: selectedStatusId != null
                          ? statusMap.entries.firstWhere((e) => e.value == selectedStatusId).key
                          : null,
                      hint: 'Select Status',
                      onTap: () => showSearchableDropdownDialog(
                        items: statusMap.keys.toList(),
                        title: 'Status',
                        onItemSelected: (val) {
                          setState(() {
                            selectedStatusId = statusMap[val];
                          });
                        },
                      ),
                      icon: selectedStatusId != null
                          ? GestureDetector(
                        onTap: () => setState(() => selectedStatusId = null),
                        child: Icon(Icons.close, size: 16.sp, color: Colors.grey),
                      )
                          : const Icon(Icons.arrow_drop_down),
                    ),
                  ),
      
                  Spacer(),
                  Center(
                    child: Container(
                      width: 130.w,
                      height: 30.h,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _applyFilters,
                          child: Center(
                            child: Text(
                              'Search',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 13.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
      
                ],
              )
      
        ),
      ),
    );


  }
  Widget _buildSearchableField({
    required String? value,
    required String hint,
    required VoidCallback onTap,
    Widget? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value ?? hint,
                style: TextStyle(
                  color: value == null ? Colors.grey : Colors.black,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            icon ?? const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
  Widget _buildDropdownRow({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.sp),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

}
