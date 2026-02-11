import 'dart:convert';
import 'dart:io';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/VerificationLevelTwoController.dart';
import 'package:medixcel_test_pro360/controller/workorder_controller.dart';
import 'package:medixcel_test_pro360/home_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pdf_viewer_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Database/AllUser/VerificationDataSaveDB.dart';
import '../../Database/AllUser/VerificationListDB.dart';
import '../../Database/AllUser/WorkflowStagesDB.dart';
import '../../Database/LabTechnician/LevelOneRequestSaveData.dart';
import '../../Database/LabTechnician/WorkflowStagesDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/daily_report_controller.dart';
import '../../controller/ready_for_verification_controller.dart';
import '../../controller/workflow_stages_controller.dart';
import '../../model/allUserHomeScreenDashboard/BulkTestVerification.dart';
import '../../model/allUserHomeScreenDashboard/CalculationRuleResponce.dart'
    as calc_rule;
import '../../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../../model/dailyReport/WorkflowStages.dart';
import '../../model/labTechnician/LevelVerificationResponse.dart';
import '../../model/labTechnician/ready_for_verification_class.dart';
import '../../model/labTechnician/submit_test_verification.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../../widget/html_editor_widget.dart';
import '../../widget/offline_popup.dart';
import '../notification/notification_screen.dart';
import 'VerificationList.dart';

// import 'package:flutter_full_pdf_viewer/flutter_full_pdf_viewer.dart'; // Uncomment if you're using a PDF viewer package
class IsCheckedItem {
  bool isChecked;
  IsCheckedItem({required this.isChecked});
}

class TestParameter {
  final String name;
  final String result;
  final String referenceRange;
  final String unit;

  TestParameter({
    required this.name,
    required this.result,
    required this.referenceRange,
    required this.unit,
  });
}

class TestStage {
  final String stage;
  final String date;
  final String time;
  final String status;
  final String note;

  TestStage({
    required this.stage,
    required this.date,
    required this.time,
    required this.status,
    required this.note,
  });
}

class WorkflowOptions {
  final String key;
  final String value;

  WorkflowOptions({
    required this.key,
    required this.value,
  });
}

class Verificationscreen extends StatefulWidget {
  final VerificationData dataVrificationTwo;
  final List<VerificationData> lstDataVrificationTwo;
  final String bypass_verification;
  final String no_of_levels;
  List<VerificationData> oneScheduleTestList;

  Verificationscreen(
      {required this.dataVrificationTwo,
      required this.lstDataVrificationTwo,
      required this.bypass_verification,
      required this.no_of_levels,
      required this.oneScheduleTestList});

  @override
  _VerificationscreenState createState() => _VerificationscreenState();
}

class _VerificationscreenState extends State<Verificationscreen>
    with SingleTickerProviderStateMixin {
  String _selectedButton = 'No Growth';

  // -------------------- Calculation rules (formula) support --------------------
  final Map<String, calc_rule.CalculationRuleResponce> _calcRulesByServiceId = {};
  final Map<String, TextEditingController> _paramValueControllersByFieldName = {};
  bool _isLoadingCalcRules = false;

  TextEditingController _getParamValueController(AServiceAttachedParameters param) {
    final String key = (param.sFieldName ?? '').trim();
    if (key.isEmpty) {
      return TextEditingController(text: param.sParameterValue ?? '');
    }
    final existing = _paramValueControllersByFieldName[key];
    if (existing != null) return existing;
    final c = TextEditingController(text: param.sParameterValue ?? '');
    _paramValueControllersByFieldName[key] = c;
    return c;
  }

  String? _extractFdCode(String? tokenOrCode) {
    if (tokenOrCode == null) return null;
    final s = tokenOrCode.trim();
    if (s.isEmpty) return null;
    final m = RegExp(r'FD-\d+').firstMatch(s);
    return m?.group(0);
  }

  bool _isFormulaOutputParam(String serviceId, AServiceAttachedParameters param) {
    final rules = _calcRulesByServiceId[serviceId];
    final String? paramCode = _extractFdCode(param.sFieldName);
    if (rules == null || paramCode == null) return false;
    for (final r in (rules.data ?? <calc_rule.Data>[])) {
      final out = _extractFdCode(r.outputLabParameter);
      if (out != null && out == paramCode) return true;
    }
    return false;
  }

  double? _evaluateFormulaExpression(String expr) {
    final tokens = <String>[];
    final s = expr.replaceAll(' ', '');

    int i = 0;
    while (i < s.length) {
      final ch = s[i];
      if ('+-*/()'.contains(ch)) {
        tokens.add(ch);
        i++;
        continue;
      }
      if (ch == '{') {
        final end = s.indexOf('}', i);
        if (end == -1) return null;
        final inside = s.substring(i + 1, end);
        final code = _extractFdCode(inside);
        if (code == null) return null;
        final controller = _paramValueControllersByFieldName[code];
        final raw = controller?.text ?? '';
        final v = double.tryParse(raw.trim());
        tokens.add((v ?? 0).toString());
        i = end + 1;
        continue;
      }
      final m = RegExp(r'^\d+(\.\d+)?').firstMatch(s.substring(i));
      if (m != null) {
        tokens.add(m.group(0)!);
        i += m.group(0)!.length;
        continue;
      }
      return null;
    }

    int prec(String op) => (op == '+' || op == '-') ? 1 : 2;
    final output = <String>[];
    final ops = <String>[];

    for (int t = 0; t < tokens.length; t++) {
      final tok = tokens[t];
      final isNumber = double.tryParse(tok) != null;
      if (isNumber) {
        output.add(tok);
        continue;
      }
      if (tok == '(') {
        ops.add(tok);
        continue;
      }
      if (tok == ')') {
        while (ops.isNotEmpty && ops.last != '(') {
          output.add(ops.removeLast());
        }
        if (ops.isEmpty) return null;
        ops.removeLast();
        continue;
      }
      if ('+-*/'.contains(tok)) {
        if (tok == '-' && (t == 0 || '()+-*/'.contains(tokens[t - 1]))) {
          output.add('0');
        }
        while (ops.isNotEmpty && ops.last != '(' && prec(ops.last) >= prec(tok)) {
          output.add(ops.removeLast());
        }
        ops.add(tok);
        continue;
      }
      return null;
    }

    while (ops.isNotEmpty) {
      final op = ops.removeLast();
      if (op == '(' || op == ')') return null;
      output.add(op);
    }

    final stack = <double>[];
    for (final tok in output) {
      final n = double.tryParse(tok);
      if (n != null) {
        stack.add(n);
        continue;
      }
      if (stack.length < 2) return null;
      final b = stack.removeLast();
      final a = stack.removeLast();
      switch (tok) {
        case '+':
          stack.add(a + b);
          break;
        case '-':
          stack.add(a - b);
          break;
        case '*':
          stack.add(a * b);
          break;
        case '/':
          stack.add(b == 0 ? 0 : a / b);
          break;
        default:
          return null;
      }
    }
    if (stack.length != 1) return null;
    return stack.single;
  }

  void _recalculateOutputsForService(String serviceId) {
    final rules = _calcRulesByServiceId[serviceId];
    if (rules == null) return;

    final params = widget.oneScheduleTestList[currentIndex].aServiceAttachedParameters ?? [];
    final paramByCode = <String, AServiceAttachedParameters>{};
    for (final p in params) {
      final code = _extractFdCode(p.sFieldName);
      if (code != null) paramByCode[code] = p;
    }

    for (final r in (rules.data ?? <calc_rule.Data>[])) {
      final formula = (r.serverSideFormula ?? r.clientSideFormula ?? '').trim();
      if (formula.isEmpty) continue;
      final normalized = formula.replaceAll(' ', '');
      final parts = normalized.split('=');
      if (parts.length < 2) continue;
      final lhs = _extractFdCode(parts.first);
      final rhs = parts.sublist(1).join('=');
      if (lhs == null || rhs.trim().isEmpty) continue;

      final value = _evaluateFormulaExpression(rhs);
      if (value == null) continue;

      final outParam = paramByCode[lhs];
      if (outParam == null) continue;
      String formatted;
      if (value == 0 || value == 0.0) {
        formatted = "";  // ← Show empty field instead of "0"
      } else {
        formatted = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
      }

      outParam.sParameterValue = formatted;
      // final formatted = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
      outParam.sParameterValue = formatted;
      final c = _paramValueControllersByFieldName[lhs];
      if (c != null && c.text != formatted) {
        c.value = c.value.copyWith(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
          composing: TextRange.empty,
        );
      }
    }
  }

  Future<void> _ensureCalcRulesLoadedForService(String serviceId) async {
    if (serviceId.trim().isEmpty) return;
    if (_calcRulesByServiceId.containsKey(serviceId)) {
      _recalculateOutputsForService(serviceId);
      return;
    }
    if (_isLoadingCalcRules) return;
    _isLoadingCalcRules = true;
    try {
      final res = await fetchCalculationRules(serviceId);
      if (res != null) _calcRulesByServiceId[serviceId] = res;
    } finally {
      _isLoadingCalcRules = false;
    }
    _recalculateOutputsForService(serviceId);
  }
  // ----------------------------------------------------------------------------

  List<VerificationData>? dataverificationlist = [];
  bool _isButtonClicked = false;
  List<AServiceAttachedParameters>? lstServiceAttachedParameters;
  String? verificationStatus;
  TextEditingController verificationNoteController = TextEditingController();
  String? workflowStatus;
  WorkflowStageDropdown workflowStageDropdown = new WorkflowStageDropdown();
  String? selectedWorkflowOptions;
  WorkflowOptions? selectedWorkflowOption;
  late TabController _tabController;
  final HtmlEditorController notesController = HtmlEditorController();
  final HtmlEditorController interpretationController = HtmlEditorController();
  final _interpretationController = TextEditingController();
  final _notesController = TextEditingController();
  final _commentsController = TextEditingController();
  final _culturalFindingsController = TextEditingController();
  final _methodsController = TextEditingController();
  final _technologyController = TextEditingController();
  final _principleController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey1 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey2 = GlobalKey<FormState>();
  final ScrollController _horizontalScrollController = ScrollController();
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, bool> _editState = {};
  TextEditingController _noteController = TextEditingController();
  List<Datum> workflowStages = [];
  String buttonVisibility = "0";
  bool isLabParameterEmpty = false;
  int currentIndex = 0;
  String? selectedOption;
  List<CheckableItem> isCheckedList = [];
  final List<Map<String, String>> verificationOptions = [
    {'key': '1', 'value': 'Accepted'},
    {'key': '0', 'value': 'Rejected'},
  ];
  List<WorkflowOptions> workflowOptions = [];
  String imageSetSampleType(String sSampleType) {
    String imageName = 'assets/images/icons_measuring_cup.svg';
    if (sSampleType == 'Whole Blood' || sSampleType == 'Blood' || sSampleType == 'Red blood cell (RBC)') {
      imageName = 'assets/images/icons_drop_blood.svg';
    } else if (sSampleType == 'Urine' || sSampleType == 'urine') {
      imageName = 'assets/images/icons_measuring_cup.svg';
    } else if (sSampleType == 'serum' || sSampleType == 'Serum' || sSampleType == 'Serum Lipase' || sSampleType == 'Hemoglobin') {
      imageName = 'assets/images/icons_blood_type2.svg';
    }
    return imageName;
  }

  Widget _tableHeader(String title) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 10.h),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.blue.shade900,
            fontWeight: FontWeight.bold,
            fontSize: 10.sp,
          ),
        ),
      ),
    );
  }

  final ReadyForVerificationController _controller =
      ReadyForVerificationController();
  Future<void> bulkTestVerification() async {
    _onLoading();
    print("data bulkTestVerification");
    List<ScheduleService> jsonData = [];
    for (int i = 0; i < isCheckedList.length; i++) {
      print("scheduleId ${isCheckedList[i].scheduleId ?? ""}");
      print("testId ${isCheckedList[i].testId ?? ""}");
      if (isCheckedList[i].isChecked) {
        jsonData.add(new ScheduleService(
          iScheduleID: int.parse(isCheckedList[i].scheduleId ?? ""),
          iServiceID: int.parse(isCheckedList[i].testId ?? ""),
          iIsCultureTest: widget.oneScheduleTestList[currentIndex].isCultureTest
                  ?.toString() ??
              "",
        ));
      }
    }
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Response? response =
          await _controller.bulkTestVerification(jsonData, token);
      if (response != null && response.statusCode == 200) {
        BulkTestVerification result =
            BulkTestVerification.fromJson(response.data);
        try {
          for (int i = 0; i < result.data!.length; i++) {
            String serviceId = (result.data?[i].iServiceID ?? 0).toString();
            var currentStatusId = result.data?[i].currentStatusId ?? '';
            for (int j = 0; j < widget.oneScheduleTestList!.length; j++) {
              if (serviceId == widget.oneScheduleTestList[j].iTestID) {
                widget.oneScheduleTestList[j].iStatusID = currentStatusId;
                widget.oneScheduleTestList[j].sStatus =
                    result.data?[i].currentStatus ?? '';
                print("updatedddddddddd $serviceId");
              }
            }
          }
          setState(() {
            widget.oneScheduleTestList;
          });
        } catch (e) {
          print(e);
        }
        Utils.showToastMessage(result.data!.first.message ?? " ");
      }
    } catch (e) {
      print(e);
    } finally {
      Navigator.pop(context);
    }
  }
  final WorkorderController controller = WorkorderController();
  final box = GetStorage();
  String  trueCountString = "0";
  Future<calc_rule.CalculationRuleResponce?> fetchCalculationRules(
      String serviceId) async {
    final String token = box.read('token') ?? '';
    try {
      print("Service IDDD: $serviceId");
      print("Token: $token");
      final Response? response = await controller.getCalculationRules(serviceId, token);
      print("📥 RESPONSE");
      print("Status Code: ${response?.statusCode}");
      print("Data: ${response?.data}");
      if (response?.statusCode == 200 && response?.data != null) {
        return calc_rule.CalculationRuleResponce.fromJson(response!.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> bulkAutoTestVerification() async {
    _onLoading();
    print("data bulkAutoTestVerification");
    List<ScheduleService> jsonData = [];
    for (int i = 0; i < isCheckedList.length; i++) {
      print("scheduleId ${isCheckedList[i].scheduleId ?? ""}");
      print("testId ${isCheckedList[i].testId ?? ""}");
      if (isCheckedList[i].isChecked) {
        jsonData.add(new ScheduleService(
          iScheduleID: int.parse(isCheckedList[i].scheduleId ?? ""),
          iServiceID: int.parse(isCheckedList[i].testId ?? ""),
          iIsCultureTest: widget.oneScheduleTestList[currentIndex].isCultureTest
                  ?.toString() ??
              "",
        ));
      }
    }
    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    try {
      Response? response =
          await _controller.bulkAutoTestVerification(jsonData, token);
      if (response != null && response.statusCode == 200) {
        BulkTestVerification result =
            BulkTestVerification.fromJson(response.data);
        try {
          for (int i = 0; i < result.data!.length; i++) {
            String serviceId = (result.data?[i].iServiceID ?? 0).toString();
            var currentStatusId = result.data?[i].currentStatusId ?? '';
            for (int j = 0; j < widget.oneScheduleTestList!.length; j++) {
              if (serviceId == widget.oneScheduleTestList[j].iTestID) {
                widget.oneScheduleTestList[j].iStatusID = currentStatusId;
                widget.oneScheduleTestList[j].sStatus =
                    result.data?[i].currentStatus ?? '';
                print("updatedddddddddd $serviceId");
              }
            }
          }
          setState(() {
            widget.oneScheduleTestList;
          });
        } catch (e) {
          print(e);
        }
        Utils.showToastMessage(result.data!.first.message ?? "");
      }
    } catch (e) {
      print(e);
    } finally {
      Navigator.pop(context);
    }
  }

  void bulkVerificationPopup() {
    bool _isInitialized = false;

    String tempSelectedOption = selectedOption ?? "4"; // default to Level 1
    bool isAllChecked = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            // Function to update checkbox visibility based on level
            void updateCheckboxVisibility() {
              for (int i = 0; i < widget.oneScheduleTestList.length; i++) {
                final status = widget.oneScheduleTestList[i].iStatusID;

                bool visible = false;
                if (widget.bypass_verification == "0") {
                  if ((status == "4" && tempSelectedOption == "4") ||
                      (status == "7" && tempSelectedOption == "7")) {
                    visible = true;
                  }
                } else {
                  bool hasValidSParameterValue = widget.oneScheduleTestList[i]
                              .aServiceAttachedParameters !=
                          null &&
                      widget.oneScheduleTestList[i].aServiceAttachedParameters!
                          .any((param) =>
                              param.sParameterValue != null &&
                              param.sParameterValue!.trim().isNotEmpty);

                  if (hasValidSParameterValue &&
                      ["4", "7", "17"].contains(status)) {
                    visible = true;
                  }
                }

                isCheckedList[i].isNeedCheckBox = visible;
                isCheckedList[i].isChecked = false;
              }
            }

            if (!_isInitialized) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setStateDialog(() {
                  updateCheckboxVisibility();
                  _isInitialized = true;
                });
              });
            }
            // Initialize or update isCheckedList
            if (isCheckedList.length != widget.oneScheduleTestList.length) {
              isCheckedList = widget.oneScheduleTestList.map((record) {
                final status = record.iStatusID;
                bool visible = false;

                if (widget.bypass_verification == "0") {
                  if ((status == "4" && tempSelectedOption == "4") ||
                      (status == "7" && tempSelectedOption == "7")) {
                    visible = true;
                  }
                } else {
                  if (["4", "7"].contains(status)) {
                    visible = true;
                  }
                }

                return CheckableItem(
                  scheduleId: record.scheduleId ?? '',
                  testId: record.iTestID ?? '',
                  isNeedCheckBox: visible,
                  isChecked: false,
                );
              }).toList();
            }

            return Dialog(
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              child: Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  backgroundColor: Colors.white,
                  title: Text('Bulk Verification',
                      style: TextStyle(fontSize: 14.sp)),
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),

                      /// Radio Buttons
                      if (widget.bypass_verification == "0")
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: RadioListTile<String>(
                                  title: Text('Level 1'),
                                  value: "4",
                                  groupValue: tempSelectedOption,
                                  onChanged: (value) {
                                    setStateDialog(() {
                                      tempSelectedOption = value!;
                                      isAllChecked = false;
                                      updateCheckboxVisibility();
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<String>(
                                  title: Text('Level 2'),
                                  value: "7",
                                  groupValue: tempSelectedOption,
                                  onChanged: (value) {
                                    setStateDialog(() {
                                      tempSelectedOption = value!;
                                      isAllChecked = false;
                                      updateCheckboxVisibility();
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                      /// Select All Checkbox
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isAllChecked,
                              activeColor: Colors.blue,
                              onChanged: (value) {
                                setStateDialog(() {
                                  isAllChecked = value ?? false;
                                  for (var item in isCheckedList) {
                                    if (item.isNeedCheckBox) {
                                      item.isChecked = isAllChecked;
                                    }
                                  }
                                });
                              },
                            ),
                            Text(
                              isAllChecked ? 'Uncheck All' : 'Check All',
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ),

                      /// Table
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: widget.oneScheduleTestList.isEmpty
                              ? Center(child: Text('No data available.'))
                              : Card(
                                  color: Colors.white,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Table(
                                      defaultVerticalAlignment:
                                          TableCellVerticalAlignment.middle,
                                      border: TableBorder.all(
                                          color: Colors.grey.shade300,
                                          width: 1),
                                      columnWidths: {
                                        0: FixedColumnWidth(80),
                                        1: FixedColumnWidth(150),
                                        2: FixedColumnWidth(100),
                                      },
                                      children: [
                                        /// Header
                                        TableRow(
                                          decoration: BoxDecoration(
                                              color: Colors.blue.shade50),
                                          children: [
                                            _tableHeader(''),
                                            _tableHeader('Test Name'),
                                            _tableHeader('Status'),
                                          ],
                                        ),

                                        /// Rows
                                        ...widget.oneScheduleTestList
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          int index = entry.key;
                                          var record = entry.value;
                                          var item = isCheckedList[index];

                                          return TableRow(
                                            decoration: BoxDecoration(
                                              color: index % 2 == 0
                                                  ? Colors.white
                                                  : Colors.blue.shade50,
                                            ),
                                            children: [
                                              Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: item.isNeedCheckBox
                                                      ? Checkbox(
                                                          activeColor:
                                                              Colors.blue,
                                                          value: item.isChecked,
                                                          onChanged: (value) {
                                                            setStateDialog(() {
                                                              item.isChecked =
                                                                  value ??
                                                                      false;

                                                              // Recalculate isAllChecked
                                                              isAllChecked = isCheckedList
                                                                  .where((e) => e
                                                                      .isNeedCheckBox)
                                                                  .every((e) =>
                                                                      e.isChecked);
                                                            });
                                                          },
                                                        )
                                                      : Text("${index + 1}",
                                                          style: TextStyle(
                                                              fontSize: 12)),
                                                ),
                                              ),
                                              Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    record.sTestName ??
                                                        record.sProfileName ??
                                                        'N/A',
                                                    style: TextStyle(
                                                        fontSize: 10.sp),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                              Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    record.sStatus ?? 'N/A',
                                                    style: TextStyle(
                                                        fontSize: 10.sp),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      ),

                      /// Action Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11.sp),
                              ),
                            ),
                            SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () {
                                selectedOption = tempSelectedOption;
                                Navigator.of(context).pop();

                                trueCountString = trueCountString =
                                    isCheckedList
                                        .where((e) => e.isChecked)
                                        .length
                                        .toString();

                                if (int.parse(trueCountString) > 0) {
                                  if (widget.bypass_verification == "0") {
                                    bulkTestVerification();
                                  } else {
                                    bulkAutoTestVerification();
                                  }

                                  isCheckedList.clear();

                                  updateCheckboxVisibility();
                                } else {
                                  Utils.showToastMessage(
                                      "Please select at least one test.");
                                }

                                // Utils.showToastMessage("Bulk Verification Successfully Done.");
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue),
                              child: Text(
                                'Verify',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11.sp),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _ensureCalcRulesLoadedForService(
        widget.oneScheduleTestList[currentIndex].iTestID ?? '');
    // Add this in initState(), after currentIndex = 0
    final initialTest = widget.oneScheduleTestList[0];
    if (initialTest.iStatusID == "10") {
      buttonVisibility = "3";
      _isButtonClicked = true;
    } else if (initialTest.iStatusID == "4") {
      buttonVisibility = "1";
    } else if (initialTest.iStatusID == "7") {
      buttonVisibility = "2";
    } else {
      buttonVisibility = "0";
    }
    currentIndex = 0;
    _selectedButton =
        widget.oneScheduleTestList[0].isCultureTest == "0" ? '' : 'No Growth';

    _fetchWorkflowStagesDetails();
    _tabController = TabController(length: 2, vsync: this);

    if (widget.oneScheduleTestList.isNotEmpty) {
      _loadVerificationData(widget.oneScheduleTestList[0]);
    }

    fetchWorkflowStages();

    final test = widget.oneScheduleTestList[currentIndex];
    final String interpHtml = test.aInterpretation?.sInterpretationCotent ?? '';
    final String notesHtml = test.aNotes?.sNotesCotent ?? '';
    if (widget.dataVrificationTwo.isCultureTest == "1") {
      if (widget.dataVrificationTwo.iGrowthNoGrowth == "1") {
        _selectedButton = 'Growth';
      } else if (widget.dataVrificationTwo.iGrowthNoGrowth == "0") {
        _selectedButton = 'No Growth';
      }
    }
    setState(() {
      _interpretationController.text =
          test.aInterpretation?.sInterpretationCotent ?? '';
      _notesController.text = test.aNotes?.sNotesCotent ?? '';
      _commentsController.text = test.aComments?.sCommentsContent ?? '';
      _methodsController.text = test.aCultureTestExtras?.sMethods ?? '';
      _technologyController.text =
          test.aCultureTestExtras?.sTechnologyContent ?? '';
      _principleController.text =
          test.aCultureTestExtras?.sPincipleContent ?? '';
      _culturalFindingsController.text =
          test.aCultureTestExtras?.sCulturalFindingsContent ?? '';
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final test = widget.oneScheduleTestList[currentIndex];
      interpretationController.setText(
        test.aInterpretation?.sInterpretationCotent ?? '',
      );
      notesController.setText(
        test.aNotes?.sNotesCotent ?? '',
      );
    });
  }

  void _loadVerificationData(VerificationData data) {
    lstServiceAttachedParameters = data.aServiceAttachedParameters ?? [];

    // Sync cached controllers with model values for this test.
    for (final p in (lstServiceAttachedParameters ?? <AServiceAttachedParameters>[])) {
      final code = _extractFdCode(p.sFieldName);
      if (code == null) continue;
      final c = _paramValueControllersByFieldName[code];
      if (c != null) {
        final newText = p.sParameterValue ?? '';
        if (c.text != newText) c.text = newText;
      }
    }

    bool hasParameterValue = data.aServiceAttachedParameters != null &&
        data.aServiceAttachedParameters!
            .any((param) => param.sParameterValue?.trim().isNotEmpty ?? false);

    setState(() {
      isLabParameterEmpty = !hasParameterValue;
      if (data.isCultureTest == "0") {
        _selectedButton = '';
      } else {
        _selectedButton =
            _selectedButton.isEmpty ? 'No Growth' : _selectedButton;
      }
    });
  }

  void _onNext() {
    if (currentIndex < widget.oneScheduleTestList.length - 1) {
      setState(() {
        currentIndex++;
      });

      _loadVerificationData(widget.oneScheduleTestList[currentIndex]!);
      _ensureCalcRulesLoadedForService(
          widget.oneScheduleTestList[currentIndex].iTestID ?? '');
      fetchWorkflowStages();
      _fetchWorkflowStagesDetails();
    }

    print(
        "currrent Statuss :::: ${widget.oneScheduleTestList[currentIndex].iStatusID}");
    setState(() {
      if (widget.oneScheduleTestList[currentIndex].iStatusID == "10") {
        _isButtonClicked = true;
      } else {
        _isButtonClicked = false;
      }
      if (widget.oneScheduleTestList[currentIndex].iStatusID == "10") {
        buttonVisibility = "3";
      } else if (widget.oneScheduleTestList[currentIndex].iStatusID == "4") {
        buttonVisibility = "1";
      } else if (widget.oneScheduleTestList[currentIndex].iStatusID == "7") {
        buttonVisibility = "2";
      } else {
        buttonVisibility = "0";
      }
    });

    print('Respose - 4   ${buttonVisibility}');
  }

  void _onPrevious() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });

      _loadVerificationData(widget.oneScheduleTestList[currentIndex]!);
      _ensureCalcRulesLoadedForService(
          widget.oneScheduleTestList[currentIndex].iTestID ?? '');
      fetchWorkflowStages();
      _fetchWorkflowStagesDetails();
    }
    print(
        "currrent Statuss :::: ${widget.oneScheduleTestList[currentIndex].iStatusID}");
    setState(() {
      if (widget.oneScheduleTestList[currentIndex].iStatusID == "10") {
        _isButtonClicked = true;
      } else {
        _isButtonClicked = false;
      }
      if (widget.oneScheduleTestList[currentIndex].iStatusID == "10") {
        buttonVisibility = "3";
      } else if (widget.oneScheduleTestList[currentIndex].iStatusID == "4") {
        buttonVisibility = "1";
      } else if (widget.oneScheduleTestList[currentIndex].iStatusID == "7") {
        buttonVisibility = "2";
      } else {
        buttonVisibility = "0";
      }
    });

    print('Respose - 4   ${buttonVisibility}');
  }

  void printFullJson(dynamic data) {
    const int chunkSize = 1000; // Max chars per print
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    for (var i = 0; i < jsonString.length; i += chunkSize) {
      final end = (i + chunkSize < jsonString.length)
          ? i + chunkSize
          : jsonString.length;
      print(jsonString.substring(i, end));
    }
  }

  Future<void> _addLabParameters() async {
    _onLoading();
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    List<Map<String, dynamic>> labParameters = widget
        .oneScheduleTestList[currentIndex].aServiceAttachedParameters!
        .map((parameter) {
      return {
        "iParameterID": parameter.iParameterID ?? "",
        "iFieldTypeID": parameter.iFieldTypeID ?? "",
        "sFieldLabel": parameter.sFieldLabel ?? "",
        "sFieldName": parameter.sFieldName ?? "",
        "sParameterValue": parameter.sParameterValue ?? "",
        "sParameterUnit": parameter.sParameterUnit ?? "",
        "sParameterSecondValue": parameter.sParameterSecondaryValue ?? "",
      };
    }).toList();
    bool hasGrowthParameters = false;

    if (_selectedButton == 'Growth') {
      final allParams =
          widget.oneScheduleTestList[currentIndex].aServiceAttachedParameters!;
      final growthParams =
          allParams.where((param) => param.iIsPrimary == "0").toList();

      for (var param in growthParams) {
        if (param.sParameterValue != null &&
            param.sParameterValue!.trim().isNotEmpty) {
          hasGrowthParameters = true;
          break;
        }
      }
    }
    String iGrowthValue =
        (_selectedButton == 'Growth' && hasGrowthParameters) ? '1' : '0';

    final apiInterpretation =
        widget.oneScheduleTestList[currentIndex].aInterpretation;
    final apiNotes = widget.oneScheduleTestList[currentIndex].aNotes;
    final apiComments = widget.oneScheduleTestList[currentIndex].aComments;
    final apiCultureExtras =
        widget.oneScheduleTestList[currentIndex].aCultureTestExtras;
    Map<String, dynamic> aExtras = {
      "interpretation": _interpretationController.text.isNotEmpty
          ? _interpretationController.text
          : (apiInterpretation?.sInterpretationCotent ?? ""),
      "notes": _notesController.text.isNotEmpty
          ? _notesController.text
          : (apiNotes?.sNotesCotent ?? ""),
      "comments": _commentsController.text.isNotEmpty
          ? _commentsController.text
          : (apiComments?.sCommentsContent ?? ""),
      "methods": _methodsController.text.isNotEmpty
          ? _methodsController.text
          : (apiCultureExtras?.sMethods ?? ""),
      "technology": _technologyController.text.isNotEmpty
          ? _technologyController.text
          : (apiCultureExtras?.sTechnologyContent ?? ""),
      "principle": _principleController.text.isNotEmpty
          ? _principleController.text
          : (apiCultureExtras?.sPincipleContent ?? ""),
      "cultural_findings": _culturalFindingsController.text.isNotEmpty
          ? _culturalFindingsController.text
          : (apiCultureExtras?.sCulturalFindingsContent ?? ""),
    };
    var requestData = {
      "iPatientID": widget.oneScheduleTestList[currentIndex].iPatientID ?? '',
      "schedule_id": widget.oneScheduleTestList[currentIndex].scheduleId ?? '',
      "iTestID": widget.oneScheduleTestList[currentIndex].iTestID ?? '',
      "iGrowth": iGrowthValue,
      "iIsCultureTest":
          widget.oneScheduleTestList[currentIndex].isCultureTest?.toString() ??
              "",
      "aLabParameters": labParameters,
      "aExtras": aExtras,
    };
    try {
      if (await Utils.isConnected()) {
        try {
          print("🔸 LAB PARAMETER REQUEST DATA 🔸");
          printFullJson(requestData);
          VerificationLevelTwoController controller =
              VerificationLevelTwoController();

          dio.Response? response =
              await controller.getLabParameters(requestData, token);
          print("lab parameter request: $requestData");
          if (response != null && response.data['success'] == true) {
            print("lab parameter response: $response");
            setState(() {
              isLabParameterEmpty = false;
            });
            Utils.showToastMessage('Lab Parameters added successfully!');
          } else {
            Utils.showToastMessage(
                response?.data['message'] ?? 'Error occurred');
          }
        } catch (e) {
          Utils.showToastMessage('Error: $e');
        }
      } else {
        try {
          await VerificationdatasaveTable.initializeDatabase();

          String jsonRequestBody = jsonEncode(requestData);

          String encodeData =
              jsonEncode(widget.oneScheduleTestList[currentIndex]);

          Map<String, dynamic> data = {
            'user_id': userId,
            'schedule_id': widget.oneScheduleTestList[currentIndex].scheduleId,
            'requestLabParameter': jsonRequestBody,
            'requestRFV': "",
            'requestLevelOne': "",
            'requestLevelTwo': "",
            'data': encodeData,
            'isactive': '1',
            'created_by': userId,
            'created_dt': DateTime.now().toIso8601String(),
          };

          bool recordExists = await VerificationdatasaveTable.checkExistence(
              "schedule_id= ? AND user_id = ? AND isactive=?", [
            widget.oneScheduleTestList[currentIndex].scheduleId ?? '',
            userId,
            1
          ]);

          print('recordExists $recordExists');

          if (recordExists) {
            Map<String, dynamic> updatedData = {
              'requestLabParameter': jsonRequestBody,
            };

            int result = await VerificationdatasaveTable.update(
                updatedData, "schedule_id= ? AND user_id = ? AND isactive=?", [
              widget.oneScheduleTestList[currentIndex].scheduleId ?? '',
              userId,
              1
            ]);
            print("Updated record, rows affected: $result");
          } else {
            int result = await VerificationdatasaveTable.insert(data);
            print("Inserted new record, rows affected: $result");
          }

          Utils.showToastMessage('Data Uploaded to offline.');
        } catch (e) {
          print('Error ::: $e');
          Utils.showToastMessage('Error: $e');
        } finally {}
        // Utils.showToastMessage(Constant.internetConMsg);
      }
    } catch (e) {
    } finally {
      Navigator.pop(context);
    }
  }

  Future<void> fetchWorkflowStages() async {
    final DailyReportController _reportController = DailyReportController();
    bool isLoading = false;

    setState(() {
      isLoading = true;
    });

    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        var response = await _reportController.getWorkflowStages(token);
        if (response != null) {
          WorkflowStages workflowStagesData =
              workflowStagesFromJson(jsonEncode(response.data));

          try {
            await WorkflowstagesTable.initializeDatabase();

            String response = jsonEncode(workflowStagesData);

            Map<String, dynamic> data = {
              'user_id': userId,
              'response': response,
              'isactive': '1',
              'created_by': userId,
              'created_dt': DateTime.now().toIso8601String(),
            };

            bool recordExists = await WorkflowstagesTable.checkExistence(
                "user_id = ? AND isactive = ?", [userId, 1]);

            print('recordExists $recordExists');

            if (recordExists) {
              Map<String, dynamic> updatedData = {
                'isactive': '0',
              };

              int result = await WorkflowstagesTable.update(
                  updatedData, "user_id = ? AND isactive = ?", [userId, 1]);

              int resultInsert = await WorkflowstagesTable.insert(data);

              print("Updated record, rows affected: $result");
              print("Insert record, rows affected: $resultInsert");
            } else {
              int result = await WorkflowstagesTable.insert(data);
              print("Inserted new record, rows affected: $result");
            }

            List<Map<String, dynamic>> allData =
                await WorkflowstagesTable.selectAll();

            for (var record in allData) {
              print("Full record  WorkflowstagesTable:");
              record.forEach((key, value) {
                print('$key: $value');
              });

              print('ttt\n');
            }
          } catch (e) {
            print(e);
          }

          setState(() {
            workflowStages = workflowStagesData.data ?? [];
          });
          print("workflowStages:$response");
        } else {
          print("Failed to load BillingReport details.");
        }
      } catch (error) {
        print("Error fetching BillingReport details: $error");
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      try {
        showOfflinePopup(context);
        bool recordExists = await WorkflowstagesTable.checkExistence(
            "user_id = ? AND isactive = ?", [userId, '1']);

        print('Record exists: $recordExists');

        if (recordExists) {
          String whereClause = "user_id = ? AND isactive = ?";
          List<dynamic> whereArgs = [userId, '1'];

          Map<String, dynamic>? record =
              await WorkflowstagesTable.getRecord(whereClause, whereArgs);

          if (record != null) {
            print("Record found workflowStages:");
            record.forEach((key, value) {
              print('$key: $value');
            });

            String jsonString = record['response'];

            var decodedJson = jsonDecode(jsonString);

            Response response = Response(
              requestOptions: RequestOptions(path: 'https://example.com'),
              data: decodedJson,
            );

            WorkflowStages verificationLeveltwoDetails =
                WorkflowStages.fromJson(decodedJson);

            setState(() {
              workflowStages = verificationLeveltwoDetails.data!;
            });

            print('Data found .');
          } else {
            print("No matching active record found.");
          }
        } else {
          print("No data found with the specified criteria.");
        }
      } catch (e) {
        print(e);
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchWorkflowStagesDetails() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      String token = box.read('token') ?? '';

      WorkflowStagesController controller = WorkflowStagesController();
      try {
        final jsonData = {
          "schedule_id":
              widget.oneScheduleTestList[currentIndex].scheduleId ?? '',
          "iTestID": widget.oneScheduleTestList[currentIndex].iTestID ?? '',
        };

        print("Request Parameters: $jsonData");

        final response = await controller.getWorkFlowDropDown(jsonData, token);
        if (response != null && response.statusCode == 200) {
          setState(() {
            workflowStageDropdown =
                WorkflowStageDropdown.fromJson(response.data);

            workflowOptions = workflowStageDropdown.data
                    ?.map((mode) => WorkflowOptions(
                          key: mode.iStageID ?? '',
                          value: mode.sStageName ??
                              '', // Use a default value or handle null
                        ))
                    .toList() ??
                [];
            selectedWorkflowOption = workflowOptions[0];
          });
        }
      } catch (e) {
        // Handle error
        print(e); // For debugging
      }
    } else {
      try {
        setState(() {
          workflowOptions = [
            WorkflowOptions(key: '4', value: 'Test Completed in Machine'),
            WorkflowOptions(key: '12', value: 'Test Cancelled'),
            WorkflowOptions(key: '13', value: 'Test Rejected'),
            WorkflowOptions(key: '14', value: 'Test Code Updated')
          ];
          selectedWorkflowOption = workflowOptions[0];
        });
      } catch (e) {
        print(e);
      }
    }
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Patient Information',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          content: Padding(
            padding: const EdgeInsets.all(8.0),
            // Padding around the dialog content
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                // Make the dialog wrap its content
                crossAxisAlignment: CrossAxisAlignment.start,
                // Align text to the start
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Patient Number :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.oneScheduleTestList[currentIndex]
                                      .sPatientNo ??
                                  'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 120.w,
                          child: Text(
                            'Test Name :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.oneScheduleTestList[currentIndex]
                                      .sTestName ??
                                  'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Sample No :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.oneScheduleTestList[currentIndex]
                                      .oSampleData?.first.iSampleNo ??
                                  'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    // Vertical padding
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // Space between label and value
                      children: [
                        Container(
                          width: 120.w, // Fixed width for the label
                          child: Text(
                            'Sample Accession Date :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget
                                          .oneScheduleTestList[currentIndex]
                                          .oSampleData
                                          ?.first
                                          .dCollectionDatetime !=
                                      null
                                  ? Utils.format_yyyymmdd_ddmmyyyy(widget
                                      .dataVrificationTwo
                                      .oSampleData!
                                      .first
                                      .dCollectionDatetime!)
                                  : 'N/A',
                              style: TextStyle(fontSize: 11.sp)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            // Close button in the dialog
            TextButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  bool isResultInRange(String result, String referenceRange) {
    List<String> range = referenceRange.split('-');
    if (range.length == 2) {
      double lowerLimit = _parseValue(range[0]);
      double upperLimit = _parseValue(range[1]);

      double resultValue = _parseValue(result);
      return resultValue >= lowerLimit && resultValue <= upperLimit;
    }
    return true; // If the reference range is invalid, consider it in range
  }

  double _parseValue(String value) {
    final sanitizedValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(sanitizedValue) ?? double.nan;
  }

  void _showAddNoteDialog(BuildContext context) {
    TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Note'),
          content: Container(
            width: double.maxFinite,
            child: TextField(
              controller: noteController,
              maxLines: 5,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter your note here',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            Container(
              height: 40.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8), // Rounded corners
              ),
              child: TextButton(
                onPressed: () {
                  // You can handle the note saving action here
                  print(noteController.text); // Example action
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('OK',
                    style: TextStyle(color: Colors.white)), // Set text color
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveDetails() {
    bool hasValidSParameterValue =
        widget.oneScheduleTestList[currentIndex].aServiceAttachedParameters !=
                null &&
            widget.oneScheduleTestList[currentIndex].aServiceAttachedParameters!
                .any((param) =>
                    param.sParameterValue != null &&
                    param.sParameterValue!.trim().isNotEmpty);

    if (!hasValidSParameterValue && widget.bypass_verification == "0") {
      Utils.showToastMessage('Please add lab Parameter.');
    } else if (verificationStatus == null) {
      Utils.showToastMessage(buttonVisibility == "2"
          ? 'Select L2 Verification Status'
          : (buttonVisibility == "1"
              ? 'Select L1 Verification Status'
              : 'Select Verification Status'));
    } else if (verificationStatus == 'Rejected' &&
        selectedWorkflowOption?.value == null) {
      Utils.showToastMessage('Select Workflow Status');
    } else {
      _saveDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
    final test = widget.oneScheduleTestList[currentIndex];
    final String interpHtml = test.aInterpretation?.sInterpretationCotent ?? '';
    final String notesHtml = test.aNotes?.sNotesCotent ?? '';

    ScreenUtil.init(
      context,
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(1);
        return true;
      },
      child: SafeArea(
        child: Scaffold(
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
                    margin: EdgeInsets.only(right: 8.w),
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
                  width: 200.w,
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
                        Icons.menu,
                        color: Colors.red,
                        size: 22.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Verification',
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
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.all(8.w),
              child: SingleChildScrollView(
                child: Column(
                  children: [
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
                      child: Container(
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.w, right: 8.w),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 120.w,
                                    child: Text(
                                      widget.oneScheduleTestList[currentIndex]
                                              .sPatientName ??
                                          'N/A',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 70.w,
                                    child: Text(
                                      widget.oneScheduleTestList[currentIndex]
                                              .sPatientNo ??
                                          '',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 80.w,
                                    child: Text(
                                      //'Sample info',
                                      'Patient info',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
                                  //Icon(Icons.info_outlined, color: Colors.lightBlue, size: 22.sp),
                                  IconButton(
                                    icon: Icon(Icons.info_outlined,
                                        color: Colors.lightBlue,
                                        size: 22.sp), // Info icon
                                    onPressed: () => _showInfoDialog(
                                        context), // Show dialog on click
                                  ),
                                ],
                              ),
                              SizedBox(height: 0.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 100.w,
                                    child: Text(
                                      widget.oneScheduleTestList[currentIndex]
                                              .sTestNo ??
                                          '',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
                                  Container(
                                      width: 30.w,
                                      child: Icon(Icons.linear_scale_sharp,
                                          color: Colors.lightBlue,
                                          size: 22.sp)),
                                  Container(
                                    width: 75.w,
                                    child: Text(
                                      (widget.oneScheduleTestList[currentIndex]
                                                      .scheduleDate !=
                                                  null &&
                                              widget
                                                  .oneScheduleTestList[
                                                      currentIndex]
                                                  .scheduleDate!
                                                  .isNotEmpty)
                                          ? DateFormat('dd-MM-yyyy').format(
                                              DateTime.parse(widget
                                                  .dataVrificationTwo
                                                  .scheduleDate!))
                                          : '',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 10.0),
                                    child: Icon(Icons.calendar_today_outlined,
                                        color: Colors.blue, size: 22.sp),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h), // Space before the new row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.play_arrow, size: 24.sp, color: Colors.blue),
                        Expanded(
                          child: Container(
                            width: 370.w, // Set the desired width here
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                Container(
                                  height: 20.h, // Height for track size
                                  width: 350.w,
                                  decoration: BoxDecoration(
                                    color: Colors.lightBlue[50],
                                    borderRadius: BorderRadius.circular(
                                        3), // Rounded edges
                                  ),
                                ),
                                // Active track overlay
                                Positioned(
                                  left: 0,
                                  child: Container(
                                    height: 6,
                                    width: (1 / 6) * 350.w,
                                    decoration: BoxDecoration(
                                      color: Colors.blue, // Active track color
                                      borderRadius: BorderRadius.circular(
                                          3), // Rounded edges
                                    ),
                                  ),
                                ),
                                // Custom thumb
                                Positioned(
                                  left: (1 / 6) * 350.w - 16,
                                  child: Container(
                                    width: 20.w, // Width of the thumb
                                    height: 20.h, // Height of the thumb
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                          color: Colors.red, width: 1.w),
                                      borderRadius: BorderRadius.circular(
                                          16), // Make it circular
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                        'assets/images/icons_microscope.svg',
                                        color: Colors.red, // SVG color
                                        width: 13.w, // Size of the SVG image
                                        height: 13.h,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: List.generate(7, (index) {
                                      if (index < 1 || index > 1) {
                                        return Container(
                                          width:
                                              3.w, // Width of the vertical bar
                                          height: 15
                                              .h, // Height of the vertical bar
                                          color: Colors
                                              .blue, // Color for unselected segments
                                        );
                                      }
                                      return SizedBox
                                          .shrink(); // Empty space for the selected segment
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h), // Space before the new row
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
                      //width: 380.w,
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
                          0: FixedColumnWidth(25.0.w),
                          1: FixedColumnWidth(65.0.w),
                          2: FixedColumnWidth(80.0.w),
                          3: FixedColumnWidth(70.0.w),
                          4: FixedColumnWidth(80.0.w),
                          5: FixedColumnWidth(30.0.w),
                        },
                        children: [
                          // Header Row
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12)),
                            ),
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 8.w),
                                child: Text(
                                  '#',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Test\nStages',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 5.w),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Date',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.left,
                                        ),

                                        SizedBox(width: 20.w),
                                        // Space between icon and text
                                        Icon(
                                          Icons.calendar_today, // Calendar icon
                                          size: 16.sp,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          'Time',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.left,
                                        ),
                                        SizedBox(width: 20.w),
                                        // Space between icon and text

                                        Icon(
                                          Icons.access_time, // Clock icon
                                          size: 16.sp,
                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Status',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 12.w),
                                child: Text(
                                  'Verified By',
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.h),
                                child: SvgPicture.asset(
                                  'assets/images/addNote.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          ...widget.oneScheduleTestList[currentIndex]
                              .aResultApprovalActionHistory!
                              .asMap()
                              .entries
                              .map((entry) {
                            int index = entry.key;
                            var testStage = entry.value;

                            return TableRow(
                              decoration: BoxDecoration(
                                color: widget.oneScheduleTestList[currentIndex]
                                                .aResultApprovalActionHistory!
                                                .indexOf(testStage) %
                                            2 ==
                                        0
                                    ? Colors.white
                                    : Colors.blue.shade50,
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    '${index + 1}', // Dynamic index
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    // entry.value.iVerificationLevelLabel ?? 'N/A',
                                    entry.value.sStageName ?? 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    // Align text to the left
                                    children: [
                                      Text(
                                        (entry.value.dDate != null &&
                                                entry.value.dDate!.isNotEmpty)
                                            ? (entry.value.dDate).toString()
                                            : 'N/A',
                                        style: TextStyle(fontSize: 10.sp),
                                        textAlign: TextAlign.left,
                                      ),
                                      Text(
                                        (entry.value.tTime != null &&
                                                entry.value.tTime!.isNotEmpty)
                                            ? (entry.value.tTime!).toString()
                                            : 'N/A',
                                        style: TextStyle(fontSize: 10.sp),
                                        textAlign: TextAlign.left,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    // entry.value.sActionText ?? 'N/A',
                                    entry.value.sStageName ?? 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 10.h, horizontal: 12.w),
                                  child: Text(
                                    //entry.value.sName ?? 'N/A',
                                    entry.value.sUser ?? 'N/A',
                                    style: TextStyle(fontSize: 10.sp),
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 15.h),
                                  child: GestureDetector(
                                    onTap: () {
                                      // Show the note in a popup
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: Text('Note'),
                                            content: Text(
                                                //entry.value.sVerificationRemarks ??
                                                (entry.value.sNote != null &&
                                                        entry.value.sNote!
                                                            .isNotEmpty)
                                                    ? entry.value.sNote!
                                                    : 'N/A'),
                                            // Assuming `note` is a field in your testStage
                                            actions: [
                                              TextButton(
                                                child: Text('Close'),
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: Icon(
                                      Icons.visibility, // Eye icon
                                      size: 20.sp,
                                      color: Colors.pink, // Pink color
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h), // Space before the new row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          icon: Icon(Icons.check, color: Colors.white),
                          label: Text(
                            'Bulk Verification',
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            bulkVerificationPopup();
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h), // Space before the new row

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Test Under Review',
                            style:
                                TextStyle(color: Colors.black, fontSize: 14.sp),
                          ),
                        ],
                      ),
                    ),
                    if (widget
                            .oneScheduleTestList[currentIndex].isCultureTest ==
                        "1")
                      Card(
                        elevation: 2,
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        shadowColor: Color(0xFFD3D3D3),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side:
                              BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Container(
                          child: Form(
                            key: _formKey1,
                            child: Table(
                              border: TableBorder(
                                left: BorderSide(
                                    color: Colors.grey.shade200, width: 1),
                                right: BorderSide(
                                    color: Colors.grey.shade200, width: 1),
                                top: BorderSide(
                                    color: Colors.grey.shade200, width: 1),
                                bottom: BorderSide(
                                    color: Colors.grey.shade200, width: 1),
                              ),
                              columnWidths: {
                                0: FixedColumnWidth(60.0.w),
                                1: FixedColumnWidth(110.0.w),
                                2: FixedColumnWidth(100.0.w),
                                3: FixedColumnWidth(80.0.w),
                              },
                              children: [
                                // Header Row
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12)),
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 10.w),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Test Under Review',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.left,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Result',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Unit',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Reference\nRange',
                                            style: TextStyle(
                                                color: Colors.blue.shade900,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 10.sp),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                ...() {
                                  final allParams = widget
                                      .oneScheduleTestList[currentIndex]
                                      .aServiceAttachedParameters!;
                                  final filteredParams = allParams
                                      .where((param) => param.iIsPrimary == "1")
                                      .toList();

                                  return List.generate(filteredParams.length,
                                      (index) {
                                    final AServiceAttachedParameters
                                        aServiceAttachedParameter =
                                        filteredParams[index];

                                    String parameterValue =
                                        aServiceAttachedParameter
                                                ?.sParameterValue ??
                                            '';
                                    String referenceValue =
                                        aServiceAttachedParameter?.sReference ??
                                            '';
                                    bool isInRange = isResultInRange(
                                        parameterValue, referenceValue);
                                    String name = aServiceAttachedParameter
                                            ?.sFieldLabel ??
                                        '';
                                    String unit = aServiceAttachedParameter
                                            ?.sParameterUnit ??
                                        '';

                                    String? dropdownvalueUnit;

                                    if (aServiceAttachedParameter != null) {
                                      if (aServiceAttachedParameter
                                                  .sParameterUnit !=
                                              null &&
                                          aServiceAttachedParameter
                                              .sParameterUnit!.isNotEmpty) {
                                        dropdownvalueUnit =
                                            aServiceAttachedParameter
                                                .sParameterUnit;
                                      } else if (aServiceAttachedParameter
                                                  .aAllUnits !=
                                              null &&
                                          aServiceAttachedParameter
                                              .aAllUnits!.isNotEmpty) {
                                        dropdownvalueUnit =
                                            aServiceAttachedParameter
                                                .aAllUnits!.first;
                                        aServiceAttachedParameter
                                            .sParameterUnit = dropdownvalueUnit;
                                      }
                                    }

                                    String? dropdownvalue;
                                    if (aServiceAttachedParameter
                                                ?.sParameterValue !=
                                            null &&
                                        aServiceAttachedParameter!
                                            .sParameterValue!.isNotEmpty) {
                                      dropdownvalue = aServiceAttachedParameter
                                          ?.sParameterValue;
                                    }

                                    final String currentServiceId = widget
                                            .oneScheduleTestList[currentIndex]
                                            .iTestID ??
                                        '';
                                    final bool isFormulaOutput =
                                        _isFormulaOutputParam(
                                            currentServiceId,
                                            aServiceAttachedParameter);

                                    // Use cached controller per FD-code so formula outputs can update live.
                                    final TextEditingController
                                        parameterValueController =
                                        _getParamValueController(
                                            aServiceAttachedParameter);

                                    return TableRow(
                                      decoration: BoxDecoration(
                                        color: index % 2 == 0
                                            ? Colors.white
                                            : Colors.pink[50],
                                      ),
                                      children: [
                                        // Test name
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 10.w),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(name,
                                                style:
                                                    TextStyle(fontSize: 10.sp)),
                                          ),
                                        ),
                                        // Result
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 5.w),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                aServiceAttachedParameter
                                                            ?.iFieldTypeID ==
                                                        '5'
                                                    ? SizedBox(
                                                        child: DropdownButton(
                                                          isDense: true,
                                                          hint: SizedBox(
                                                            width: 40.w,
                                                            child: Text(
                                                              "Select",
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                fontSize: 10.sp,
                                                              ),
                                                              softWrap: true,
                                                              overflow:
                                                                  TextOverflow
                                                                      .visible,
                                                            ),
                                                          ),
                                                          value: dropdownvalue,
                                                          icon: const Icon(Icons
                                                              .keyboard_arrow_down),
                                                          underline:
                                                              Container(),
                                                          items:
                                                              aServiceAttachedParameter
                                                                  ?.aFieldOptions
                                                                  ?.map((String
                                                                      items) {
                                                            return DropdownMenuItem(
                                                              value: items,
                                                              child: SizedBox(
                                                                width: 40.w,
                                                                child: Text(
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  items,
                                                                  style:
                                                                      TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        10.sp,
                                                                  ),
                                                                  softWrap:
                                                                      true,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .visible,
                                                                ),
                                                              ),
                                                            );
                                                          }).toList(),
                                                          onChanged:
                                                              _isButtonClicked
                                                                  ? null
                                                                  : (String?
                                                                      newValue) {
                                                                      setState(
                                                                          () {
                                                                        dropdownvalue =
                                                                            newValue!;
                                                                      });
                                                                      aServiceAttachedParameter
                                                                              ?.sParameterValue =
                                                                          newValue;
                                                                      _recalculateOutputsForService(
                                                                          currentServiceId);
                                                                    },
                                                        ),
                                                      )
                                                    : SizedBox(
                                                        width: 80.w,
                                                        child: TextFormField(
                                                          controller:
                                                              parameterValueController,
                                                          style: TextStyle(
                                                              fontSize: 10.sp,
                                                              fontWeight: isInRange
                                                                  ? FontWeight
                                                                      .normal
                                                                  : FontWeight
                                                                      .bold),
                                                          readOnly: _isButtonClicked
                                                              ? true
                                                              : isFormulaOutput,
                                                          textAlign:
                                                              TextAlign.center,
                                                          decoration:
                                                              InputDecoration(
                                                            contentPadding:
                                                                EdgeInsets.symmetric(
                                                                    vertical:
                                                                        8.h,
                                                                    horizontal:
                                                                        12.w),
                                                            isDense: true,
                                                            border:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                              borderSide: BorderSide(
                                                                  color: Colors
                                                                      .green),
                                                            ),
                                                            focusedBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                              borderSide: BorderSide(
                                                                  color: Colors
                                                                      .green),
                                                            ),
                                                            enabledBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                              borderSide: BorderSide(
                                                                  color: Colors
                                                                      .green),
                                                            ),
                                                            errorBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                              borderSide:
                                                                  BorderSide(
                                                                      color: Colors
                                                                          .red),
                                                            ),
                                                            focusedErrorBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                              borderSide:
                                                                  BorderSide(
                                                                      color: Colors
                                                                          .red),
                                                            ),
                                                          ),
                                                          onChanged: (value) {
                                                            isInRange =
                                                                isResultInRange(
                                                                    value,
                                                                    referenceValue);
                                                            aServiceAttachedParameter
                                                                    ?.sParameterValue =
                                                                value;
                                                            _recalculateOutputsForService(
                                                                currentServiceId);
                                                          },
                                                        ),
                                                      ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Unit
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 5.w),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: aServiceAttachedParameter!
                                                    .aAllUnits!.isNotEmpty
                                                ? SizedBox(
                                                    child: DropdownButton(
                                                      isDense: true,
                                                      value: dropdownvalueUnit,
                                                      icon: const Icon(Icons
                                                          .keyboard_arrow_down),
                                                      underline: Container(),
                                                      items:
                                                          aServiceAttachedParameter
                                                              ?.aAllUnits
                                                              ?.map((String
                                                                  items) {
                                                        return DropdownMenuItem(
                                                          value: items,
                                                          child: SizedBox(
                                                            width: 40.w,
                                                            child: Text(
                                                              items,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 10.sp,
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      }).toList(),
                                                      onChanged:
                                                          _isButtonClicked
                                                              ? null
                                                              : (String?
                                                                  newValue) {
                                                                  setState(() {
                                                                    dropdownvalueUnit =
                                                                        newValue!;
                                                                  });
                                                                  aServiceAttachedParameter
                                                                          ?.sParameterUnit =
                                                                      newValue;
                                                                },
                                                    ),
                                                  )
                                                : Text(unit,
                                                    style: TextStyle(
                                                        fontSize: 10.sp)),
                                          ),
                                        ),
                                        // Reference
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 5.w),
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(referenceValue,
                                                    style: TextStyle(
                                                        fontSize: 10.sp)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  });
                                }(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (widget
                            .oneScheduleTestList[currentIndex].isCultureTest ==
                        "1")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            child: const Text(
                              'Growth',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedButton == 'Growth'
                                  ? Colors.blue.shade200
                                  : Colors.blue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (_selectedButton != 'Growth') {
                                setState(() {
                                  _selectedButton = 'Growth';
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            child: const Text(
                              'No Growth',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedButton == 'No Growth'
                                  ? Colors.blue.shade200
                                  : Colors.blue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (_selectedButton != 'No Growth') {
                                setState(() {
                                  _selectedButton = 'No Growth';
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    SizedBox(height: 10.h),
                    if (_selectedButton == 'Growth')
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back_ios, size: 18),
                              onPressed: () {
                                _horizontalScrollController.animateTo(
                                  _horizontalScrollController.offset - 150,
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.ease,
                                );
                              },
                            ),
                            Spacer(),
                            IconButton(
                              icon: Icon(Icons.arrow_forward_ios, size: 18),
                              onPressed: () {
                                _horizontalScrollController.animateTo(
                                  _horizontalScrollController.offset + 150,
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.ease,
                                );
                              },
                            ),
                          ]),
                    Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Container(
                        child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              controller: _horizontalScrollController,
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: MediaQuery.of(context).size.width,
                                ),
                                child: Table(
                                  border: TableBorder(
                                    left: BorderSide(
                                        color: Colors.grey.shade200, width: 1),
                                    right: BorderSide(
                                        color: Colors.grey.shade200, width: 1),
                                    top: BorderSide(
                                        color: Colors.grey.shade200, width: 1),
                                    bottom: BorderSide(
                                        color: Colors.grey.shade200, width: 1),
                                  ),
                                  columnWidths: {
                                    0: FixedColumnWidth(90.0.w),
                                    1: FixedColumnWidth(80.0.w),
                                    2: FixedColumnWidth(65.0.w),
                                    3: FixedColumnWidth(90.0.w),
                                    4: FixedColumnWidth(90.0.w),
                                  },
                                  children: [
                                    ...() {
                                      final allParams = widget
                                          .oneScheduleTestList[currentIndex]
                                          .aServiceAttachedParameters!;
                                      final isCulture = widget
                                              .oneScheduleTestList[currentIndex]
                                              .isCultureTest ==
                                          "1";
                                      List<AServiceAttachedParameters>
                                          filteredParams = [];

                                      if (isCulture) {
                                        if (_selectedButton == 'Growth') {
                                          filteredParams.addAll(
                                            allParams.where(
                                                (param) => param.iIsPrimary == "0"),
                                          );
                                        }
                                      }

                                      return List.generate(filteredParams.length,
                                          (index) {
                                        final aServiceAttachedParameter =
                                            filteredParams[index];

                                        String parameterValue =
                                            aServiceAttachedParameter
                                                    .sParameterValue ??
                                                '';
                                        String referenceValue =
                                            aServiceAttachedParameter.sReference ??
                                                '';
                                        bool isInRange = isResultInRange(
                                            parameterValue, referenceValue);
                                        String name =
                                            aServiceAttachedParameter.sFieldLabel ??
                                                '';
                                        String unit = aServiceAttachedParameter
                                                .sParameterUnit ??
                                            '';

                                        String? dropdownvalueUnit;

                                        if (aServiceAttachedParameter != null) {
                                          if (aServiceAttachedParameter
                                                      .sParameterUnit !=
                                                  null &&
                                              aServiceAttachedParameter
                                                  .sParameterUnit!.isNotEmpty) {
                                            dropdownvalueUnit =
                                                aServiceAttachedParameter
                                                    .sParameterUnit;
                                          } else if (aServiceAttachedParameter
                                                      .aAllUnits !=
                                                  null &&
                                              aServiceAttachedParameter
                                                  .aAllUnits!.isNotEmpty) {
                                            dropdownvalueUnit =
                                                aServiceAttachedParameter
                                                    .aAllUnits!.first;
                                            aServiceAttachedParameter
                                                .sParameterUnit = dropdownvalueUnit;
                                          }
                                        }

                                        String? dropdownvalue =
                                            aServiceAttachedParameter
                                                        .sParameterValue
                                                        ?.isNotEmpty ==
                                                    true
                                                ? aServiceAttachedParameter
                                                    .sParameterValue
                                                : null;
                                        String? dropdownSecondaryValue =
                                            aServiceAttachedParameter
                                                .sParameterSecondaryValue;

                                        final String currentServiceId = widget
                                                .oneScheduleTestList[currentIndex]
                                                .iTestID ??
                                            '';
                                        final bool isFormulaOutput =
                                            _isFormulaOutputParam(
                                                currentServiceId,
                                                aServiceAttachedParameter);

                                        final TextEditingController
                                            parameterValueController =
                                            _getParamValueController(
                                                aServiceAttachedParameter);

                                        return TableRow(
                                          decoration: BoxDecoration(
                                            color: index % 2 == 0
                                                ? Colors.white
                                                : Colors.pink[50],
                                          ),
                                          children: [
                                            // Test Name
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.h, horizontal: 10.w),
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(name,
                                                    style:
                                                        TextStyle(fontSize: 10.sp)),
                                              ),
                                            ),

                                            // Result
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.h, horizontal: 0.w),
                                              child: Align(
                                                //alignment: Alignment.centerLeft,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    aServiceAttachedParameter
                                                                ?.iFieldTypeID ==
                                                            '5'
                                                        ? DropdownButton(
                                                            isDense: true,
                                                            hint: Text(
                                                              "Select",
                                                              style: TextStyle(
                                                                color: Colors.black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                fontSize: 10.sp,
                                                              ),
                                                            ),
                                                            value: dropdownvalue,
                                                            icon: const Icon(Icons
                                                                .keyboard_arrow_down),
                                                            underline: Container(),
                                                            // Removes the default underline
                                                            items:
                                                                aServiceAttachedParameter
                                                                    ?.aFieldOptions
                                                                    ?.map((String
                                                                        items) {
                                                              return DropdownMenuItem(
                                                                value: items,
                                                                child: Text(
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  items,
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    //fontWeight: FontWeight.bold,
                                                                    fontSize: 10.sp,
                                                                  ),
                                                                ),
                                                              );
                                                            }).toList(),
                                                            onChanged:
                                                                _isButtonClicked
                                                                    ? null
                                                                    : (String?
                                                                        newValue) {
                                                                        setState(
                                                                            () {
                                                                          dropdownvalue =
                                                                              newValue!;
                                                                        });
                                                                        aServiceAttachedParameter
                                                                                ?.sParameterValue =
                                                                            newValue;
                                                                        _recalculateOutputsForService(
                                                                            currentServiceId);
                                                                      },
                                                          )
                                                        :
                                                        // Editable TextField for parameter value
                                                        TextFormField(
                                                            controller:
                                                                parameterValueController,
                                                            style: TextStyle(
                                                                fontSize: 10.sp,
                                                                fontWeight:
                                                                    isInRange
                                                                        ? FontWeight
                                                                            .normal
                                                                        : FontWeight
                                                                            .bold),
                                                            readOnly: _isButtonClicked
                                                                ? true
                                                                : isFormulaOutput,
                                                            textAlign:
                                                                TextAlign.center,
                                                            decoration:
                                                                InputDecoration(
                                                              contentPadding:
                                                                  EdgeInsets
                                                                      .symmetric(
                                                                          vertical:
                                                                              8.h,
                                                                          horizontal:
                                                                              12.w),
                                                              isDense: true,
                                                              border:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                                borderSide: BorderSide(
                                                                    color: Colors
                                                                        .green), // Default border color
                                                              ),
                                                              // Focused border color
                                                              focusedBorder:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                                borderSide: BorderSide(
                                                                    color: Colors
                                                                        .green), // Green border on focus
                                                              ),
                                                              // Border color when the field is enabled but not focused
                                                              enabledBorder:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                                borderSide: BorderSide(
                                                                    color: Colors
                                                                        .green), // Green border when not focused
                                                              ),
                                                              // Error border color
                                                              errorBorder:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                                borderSide: BorderSide(
                                                                    color: Colors
                                                                        .red), // Red border for errors
                                                              ),
                                                              // Border color when the field is focused with an error
                                                              focusedErrorBorder:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8.0),
                                                                borderSide: BorderSide(
                                                                    color: Colors
                                                                        .red), // Red border on error
                                                              ),
                                                            ),
                                                            // validator: (value) {
                                                            //   if (value == null || value.isEmpty) {
                                                            //     return ''; // No error message, just change the border to red on error
                                                            //   }
                                                            //   return null;
                                                            // },
                                                            onChanged: (value) {
                                                              isInRange =
                                                                  isResultInRange(
                                                                      value,
                                                                      referenceValue);
                                                              aServiceAttachedParameter
                                                                      ?.sParameterValue =
                                                                  value;
                                                              _recalculateOutputsForService(
                                                                  currentServiceId);
                                                              // setState(() {
                                                              //   // isInRange =
                                                              //   //     isResultInRange(value, referenceValue);
                                                              //   aServiceAttachedParameter?.sParameterValue = value;
                                                              //
                                                              // });
                                                            },
                                                          ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            // Unit
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.h, horizontal: 0.w),
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: aServiceAttachedParameter
                                                        .aAllUnits!.isNotEmpty
                                                    ? DropdownButton(
                                                        isDense: true,
                                                        value: dropdownvalueUnit,
                                                        icon: const Icon(Icons
                                                            .keyboard_arrow_down),
                                                        underline: Container(),
                                                        items:
                                                            aServiceAttachedParameter
                                                                .aAllUnits!
                                                                .map(
                                                                    (String items) {
                                                          return DropdownMenuItem(
                                                            value: items,
                                                            child: SizedBox(
                                                              width: 40.w,
                                                              child: Text(items,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          10.sp)),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: _isButtonClicked
                                                            ? null
                                                            : (String? newValue) {
                                                                setState(() {
                                                                  dropdownvalueUnit =
                                                                      newValue!;
                                                                });
                                                                aServiceAttachedParameter
                                                                        .sParameterUnit =
                                                                    newValue;
                                                                _recalculateOutputsForService(
                                                                    currentServiceId);
                                                              },
                                                      )
                                                    : Text(unit,
                                                        style: TextStyle(
                                                            fontSize: 10.sp)),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 5.h, horizontal: 1.w),
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: (aServiceAttachedParameter
                                                                .iHasSecondaryValue ==
                                                            "1" &&
                                                        aServiceAttachedParameter
                                                                .sSecondaryFieldTypeName ==
                                                            "Select Box")
                                                    ? DropdownButton<String>(
                                                        isDense: true,
                                                        value: (dropdownSecondaryValue !=
                                                                    null &&
                                                                dropdownSecondaryValue!
                                                                    .isNotEmpty)
                                                            ? dropdownSecondaryValue
                                                            : null,
                                                        icon: const Icon(Icons
                                                            .keyboard_arrow_down),
                                                        underline:
                                                            Container(), // removes default underline like the unit dropdown
                                                        items: aServiceAttachedParameter
                                                            .aSecondaryParamFieldOptions!
                                                            .map((String option) {
                                                          return DropdownMenuItem<
                                                              String>(
                                                            value: option,
                                                            child: SizedBox(
                                                              width: 50
                                                                  .w, // match width feel with other dropdowns
                                                              child: Text(
                                                                option,
                                                                textAlign: TextAlign
                                                                    .center,
                                                                style: TextStyle(
                                                                    fontSize: 9.sp),
                                                                softWrap: true,
                                                                overflow:
                                                                    TextOverflow
                                                                        .visible,
                                                              ),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged: _isButtonClicked
                                                            ? null
                                                            : (String? newValue) {
                                                                setState(() {
                                                                  dropdownSecondaryValue =
                                                                      newValue;
                                                                });
                                                                aServiceAttachedParameter
                                                                        .sParameterSecondaryValue =
                                                                    newValue;
                                                                _recalculateOutputsForService(
                                                                    currentServiceId);
                                                              },
                                                      )
                                                    : const SizedBox.shrink(),
                                              ),
                                            ),
                                            // Reference
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.h, horizontal: 5.w),
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(referenceValue,
                                                    style:
                                                        TextStyle(fontSize: 10.sp)),
                                              ),
                                            ),
                                          ],
                                        );
                                      });
                                    }(),
                                  ],
                                ),
                              ),
                            )),
                      ),
                    ),
                    if (widget
                            .oneScheduleTestList[currentIndex].isCultureTest ==
                        "0")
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
                        child: Container(
                          // width: 380.w,
                          child: Form(
                            key: _formKey2,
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
                                0: FixedColumnWidth(60.0.w),
                                1: FixedColumnWidth(110.0.w),
                                2: FixedColumnWidth(100.0.w),
                                3: FixedColumnWidth(80.0.w),
                              },
                              children: [
                                // Header Row
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12)),
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 10.w),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          //'Test Parameters',
                                          'Test Under Review',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.left,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Result',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Unit',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Reference\nRange',
                                            style: TextStyle(
                                                color: Colors.blue.shade900,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 10.sp),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                ...List.generate(
                                    widget
                                        .oneScheduleTestList[currentIndex]
                                        .aServiceAttachedParameters!
                                        .length, (index) {
                                  final AServiceAttachedParameters
                                      aServiceAttachedParameter = widget
                                          .oneScheduleTestList[currentIndex]
                                          .aServiceAttachedParameters![index];
                                  String parameterValue =
                                      aServiceAttachedParameter
                                              ?.sParameterValue ??
                                          '';
                                  String referenceValue =
                                      aServiceAttachedParameter?.sReference ??
                                          '';
                                  bool isInRange = isResultInRange(
                                      parameterValue, referenceValue);
                                  String name =
                                      aServiceAttachedParameter?.sFieldLabel ??
                                          '';
                                  String unit = aServiceAttachedParameter
                                          ?.sParameterUnit ??
                                      '';
                                  String? dropdownvalueUnit;

                                  if (aServiceAttachedParameter != null) {
                                    if (aServiceAttachedParameter
                                                .sParameterUnit !=
                                            null &&
                                        aServiceAttachedParameter
                                            .sParameterUnit!.isNotEmpty) {
                                      dropdownvalueUnit =
                                          aServiceAttachedParameter
                                              .sParameterUnit;
                                    } else if (aServiceAttachedParameter
                                                .aAllUnits !=
                                            null &&
                                        aServiceAttachedParameter
                                            .aAllUnits!.isNotEmpty) {
                                      dropdownvalueUnit =
                                          aServiceAttachedParameter
                                              .aAllUnits!.first;
                                      aServiceAttachedParameter.sParameterUnit =
                                          dropdownvalueUnit;
                                    }
                                  }

                                  String? dropdownvalue;
                                  if (aServiceAttachedParameter
                                              ?.sParameterValue !=
                                          null &&
                                      aServiceAttachedParameter!
                                          .sParameterValue!.isNotEmpty) {
                                    dropdownvalue = aServiceAttachedParameter
                                        ?.sParameterValue;
                                  }

                                  print('Row $index:');
                                  print('  Test Parameter: $name');
                                  print('  Reference Range: $referenceValue');
                                  print('  Value: $parameterValue');
                                  print('  Unit: $unit');

                                  final String currentServiceId = widget
                                          .oneScheduleTestList[currentIndex]
                                          .iTestID ??
                                      '';
                                  final bool isFormulaOutput =
                                      _isFormulaOutputParam(
                                          currentServiceId,
                                          aServiceAttachedParameter);

                                  final TextEditingController
                                      parameterValueController =
                                      _getParamValueController(
                                          aServiceAttachedParameter);
                                  //parameterValueController.clear();
                                  return TableRow(
                                    decoration: BoxDecoration(
                                      color: index % 2 == 0
                                          ? Colors.white
                                          : Colors.pink[50],
                                    ),
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 10.h, horizontal: 10.w),
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(name,
                                              style:
                                                  TextStyle(fontSize: 10.sp)),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 10.h, horizontal: 5.w),
                                        child: Align(
                                          alignment: Alignment.center,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              aServiceAttachedParameter
                                                          ?.iFieldTypeID ==
                                                      '5'
                                                  ? SizedBox(
                                                      //width: 80.w,
                                                      child: DropdownButton(
                                                        isDense: true,
                                                        hint: SizedBox(
                                                          width: 40.w,
                                                          child: Text(
                                                            "Select",
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .normal,
                                                              fontSize: 10.sp,
                                                            ),
                                                            softWrap: true,
                                                            overflow:
                                                                TextOverflow
                                                                    .visible,
                                                          ),
                                                        ),
                                                        value: dropdownvalue,
                                                        icon: const Icon(Icons
                                                            .keyboard_arrow_down),
                                                        underline: Container(),
                                                        // Removes the default underline
                                                        items:
                                                            aServiceAttachedParameter
                                                                ?.aFieldOptions
                                                                ?.map((String
                                                                    items) {
                                                          return DropdownMenuItem(
                                                            value: items,
                                                            child: SizedBox(
                                                              width: 40.w,
                                                              child: Text(
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                items,
                                                                style:
                                                                    TextStyle(
                                                                  color: Colors
                                                                      .black,
                                                                  //fontWeight: FontWeight.bold,
                                                                  fontSize:
                                                                      10.sp,
                                                                ),
                                                                softWrap: true,
                                                                overflow:
                                                                    TextOverflow
                                                                        .visible,
                                                              ),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        onChanged:
                                                            _isButtonClicked
                                                                ? null
                                                                : (String?
                                                                    newValue) {
                                                                    setState(
                                                                        () {
                                                                      dropdownvalue =
                                                                          newValue!;
                                                                    });
                                                                    aServiceAttachedParameter
                                                                            ?.sParameterValue =
                                                                        newValue;
                                                                  },
                                                      ),
                                                    )
                                                  : SizedBox(
                                                      width: 80.w,
                                                      child: TextFormField(
                                                        controller: parameterValueController,
                                                        style: TextStyle(
                                                            fontSize: 10.sp,
                                                            fontWeight: isInRange ? FontWeight.normal : FontWeight.bold),
                                                        readOnly: _isButtonClicked ? true : isFormulaOutput,
                                                        enabled: true,
                                                        textAlign: TextAlign.center,
                                                        decoration: InputDecoration(
                                                          filled: isFormulaOutput,
                                                          fillColor: isFormulaOutput ? Colors.grey[200] : null,
                                                          contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                                                          isDense: true,

                                                          // ── Border when not focused / normal state ──
                                                          border: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(
                                                              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
                                                            ),
                                                          ),

                                                          // ── When field is focused ──
                                                          focusedBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(
                                                              color: isFormulaOutput ? Colors.grey.shade600 : Colors.green,
                                                              width: 1.5, // slightly thicker when focused (optional, matches your style)
                                                            ),
                                                          ),

                                                          // ── When field is enabled but not focused ──
                                                          enabledBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(
                                                              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
                                                            ),
                                                          ),

                                                          // ── When field is disabled (read-only calculated fields) ──
                                                          disabledBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(
                                                              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
                                                            ),
                                                          ),

                                                          // ── Error states (kept red as before) ──
                                                          errorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(color: Colors.red),
                                                          ),
                                                          focusedErrorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(8.0),
                                                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                                                          ),
                                                        ),                                                        onChanged: (value) {
                                                          isInRange =
                                                              isResultInRange(
                                                                  value,
                                                                  referenceValue);
                                                          aServiceAttachedParameter
                                                                  ?.sParameterValue =
                                                              value;
                                                          _recalculateOutputsForService(
                                                              currentServiceId);
                                                        },
                                                      ),
                                                    ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 10.h, horizontal: 5.w),
                                        child: Align(
                                          alignment: Alignment.center,
                                          child: aServiceAttachedParameter!
                                                  .aAllUnits!.isNotEmpty
                                              ? SizedBox(
                                                  // width: 80.w,
                                                  child: DropdownButton(
                                                    isDense: true,
                                                    value: dropdownvalueUnit,
                                                    icon: const Icon(Icons
                                                        .keyboard_arrow_down),
                                                    underline: Container(),
                                                    // Removes the default underline
                                                    items:
                                                        aServiceAttachedParameter
                                                            ?.aAllUnits
                                                            ?.map(
                                                                (String items) {
                                                      return DropdownMenuItem(
                                                        value: items,
                                                        child: SizedBox(
                                                          width: 40.w,
                                                          child: Text(
                                                            items,
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              //fontWeight: FontWeight.bold,
                                                              fontSize: 10.sp,
                                                            ),
                                                            softWrap: true,
                                                            overflow:
                                                                TextOverflow
                                                                    .visible,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                    onChanged: _isButtonClicked
                                                        ? null
                                                        : (String? newValue) {
                                                            setState(() {
                                                              dropdownvalueUnit =
                                                                  newValue!;
                                                            });
                                                            aServiceAttachedParameter
                                                                    ?.sParameterUnit =
                                                                newValue;
                                                          },
                                                  ),
                                                )
                                              : Text(unit,
                                                  style: TextStyle(
                                                      fontSize: 10.sp)),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 10.h, horizontal: 5.w),
                                        child: Align(
                                          alignment: Alignment.center,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(referenceValue,
                                                  style: TextStyle(
                                                      fontSize: 10.sp)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (widget
                            .oneScheduleTestList[currentIndex].isCultureTest ==
                        "0") ...[
                      editableContainer(
                          label: "Interpretation",
                          controller: _interpretationController),
                      editableContainer(
                          label: "Notes", controller: _notesController),
                      // HtmlEditorWidget(
                      //   title1: "Interpretation",
                      //   title2: "Notes",
                      //   controller1: interpretationController,
                      //   controller2: notesController,
                      //   initialText1: interpHtml,
                      //   initialText2: notesHtml,
                      // ),
                    ] else if (_selectedButton == 'Growth') ...[
                      editableContainer(
                          label: "Interpretation",
                          controller: _interpretationController),
                      editableContainer(
                          label: "Notes", controller: _notesController),
                      editableContainer(
                          label: "Comments", controller: _commentsController),
                      editableContainer(
                          label: "Method", controller: _methodsController),
                      editableContainer(
                          label: "Technology",
                          controller: _technologyController),
                      editableContainer(
                          label: "Principle", controller: _principleController),
                      editableContainer(
                          label: "Cultural Findings",
                          controller: _culturalFindingsController),
                    ] else if (_selectedButton == 'No Growth') ...[
                      editableContainer(
                          label: "Cultural Findings",
                          controller: _culturalFindingsController),
                    ],

                    if (!_isButtonClicked) SizedBox(height: 10.h),
                    if (!_isButtonClicked)
                      Container(
                        width: 110.w,
                        height: 30.h,
                        decoration: BoxDecoration(
                          color: Colors.green, // Background color
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              final params = widget
                                  .oneScheduleTestList[currentIndex]
                                  .aServiceAttachedParameters;

                              if (params == null || params.isEmpty) {
                                Utils.showToastMessage(
                                    "No parameters available.");
                                return;
                              }

                              bool hasValidParameters = false;

                              for (var param in params) {
                                bool hasValue = param.sParameterValue != null &&
                                    param.sParameterValue!.trim().isNotEmpty;
                                bool hasUnitOptions = param.aAllUnits != null &&
                                    param.aAllUnits!.isNotEmpty;
                                bool hasUnit = hasUnitOptions &&
                                    param.sParameterUnit != null &&
                                    param.sParameterUnit!.trim().isNotEmpty;

                                // ✅ Rule 1: If value exists, unit must be selected
                                if (hasValue) {
                                  if (hasUnitOptions && !hasUnit) {
                                    Utils.showToastMessage(
                                        "Please fill in the unit for ${param.sFieldLabel}.");
                                    return;
                                  }
                                  hasValidParameters = true;
                                }

                                // ✅ Rule 2: If value is blank, allow both value & unit to remain blank
                                if (!hasValue) {
                                  // Clear unit if it exists (optional)
                                  if (hasUnitOptions) {
                                    param.sParameterUnit = '';
                                  }
                                }
                              }

                              // ✅ Proceed only if at least one value is entered
                              if (hasValidParameters) {
                                _addLabParameters();
                              } else {
                                Utils.showToastMessage(
                                    "Please fill at least one parameter value before saving.");
                              }
                            },
                            child: Center(
                              child: Text(
                                'Save Data',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10.sp),
                              ),
                            ),
                          ),
                        ),
                      ),
                    SizedBox(height: 10.h),

                    if (buttonVisibility == "1" || buttonVisibility == "2")
                      Container(
                        padding: EdgeInsets.only(left: 8.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  'Verify:',
                                  style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 10.w),
                                // Space between label and dropdown
                                DropdownButton<String>(
                                  value: verificationStatus,
                                  hint: Text(
                                      buttonVisibility == "2"
                                          ? 'Select L2 Verification Status'
                                          : (buttonVisibility == "1"
                                              ? 'Select L1 Verification Status'
                                              : 'Select Verification Status'),
                                      style: TextStyle(fontSize: 11.sp)),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      verificationStatus = newValue;
                                      verificationNoteController
                                          .clear(); // Clear note when status changes
                                    });
                                  },
                                  items: verificationOptions
                                      .map<DropdownMenuItem<String>>(
                                          (Map<String, String> option) {
                                    return DropdownMenuItem<String>(
                                      value: option['value'],
                                      // Use the key as value
                                      child: Text(option['value']!,
                                          style: TextStyle(fontSize: 11.sp)),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),

                            if (verificationStatus == 'Rejected' &&
                                workflowOptions.length != 0) ...[
                              // Show workflow status dropdown if Rejected
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Workflow Status:',
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(width: 10.w),
                                  DropdownButton<WorkflowOptions>(
                                    value: selectedWorkflowOption,
                                    onChanged: (WorkflowOptions? newOption) {
                                      setState(() {
                                        selectedWorkflowOption = newOption;
                                      });
                                    },
                                    items: workflowOptions
                                        .map<DropdownMenuItem<WorkflowOptions>>(
                                            (option) {
                                      return DropdownMenuItem<WorkflowOptions>(
                                        value: option,
                                        child: Text(option.value,
                                            style: TextStyle(fontSize: 11.sp)),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ],
                            SizedBox(height: 5.h), // Space below the dropdowns
                            Row(
                              children: [
                                // SVG Image
                                SvgPicture.asset(
                                  'assets/images/addNote.svg',
                                  width: 30.w,
                                  height: 30.h,
                                  color: Colors.pink,
                                ),
                                SizedBox(width: 10.w),
                                Container(
                                  width: 160.w,
                                  child: TextField(
                                    keyboardType: TextInputType.multiline,
                                    minLines: 1,
                                    maxLines: 10,
                                    controller: verificationNoteController,
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 10.sp),
                                    decoration: InputDecoration(
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.0),
                                        borderSide: BorderSide(
                                            width: 1, color: Colors.pink),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.0),
                                        borderSide: BorderSide(
                                            width: 1, color: Colors.pink),
                                      ),
                                      filled: true,
                                      hintStyle: TextStyle(
                                          color: Colors.pink, fontSize: 10.sp),
                                      hintText: "Add note on Report",
                                      fillColor: Colors.white70,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 20.w),
                                Container(
                                  width: 130.w, // Set your desired width
                                  height: 30.h, // Set your desired height
                                  decoration: BoxDecoration(
                                    color: Colors.green, // Background color
                                    borderRadius: BorderRadius.circular(
                                        20), // Rounded corners
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: _saveDetails,
                                      child: Center(
                                        child: Text(
                                          'Save Review Result',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.sp),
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
                    if (buttonVisibility == "0")
                      Container(
                        width: 210.w,
                        height: 30.h,
                        decoration: BoxDecoration(
                          color: Colors.green, // Background color
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              List<AServiceAttachedParameters> lst = widget
                                  .dataVrificationTwo
                                  .aServiceAttachedParameters!;

                              bool hasValidSParameterValue = widget
                                          .dataVrificationTwo
                                          .aServiceAttachedParameters !=
                                      null &&
                                  widget.oneScheduleTestList[currentIndex]
                                      .aServiceAttachedParameters!
                                      .any((param) =>
                                          param.sParameterValue != null &&
                                          param.sParameterValue!
                                              .trim()
                                              .isNotEmpty);

                              print("lst flag $isLabParameterEmpty");

                              if (hasValidSParameterValue) {
                                if (isLabParameterEmpty) {
                                  Utils.showToastMessage(
                                      'Please save lab Parameter.');
                                } else {
                                  _showVerificationDialog(
                                      widget.oneScheduleTestList[currentIndex]
                                              .scheduleId ??
                                          "",
                                      widget.oneScheduleTestList[currentIndex]
                                              .iTestID ??
                                          "");
                                }
                              } else {
                                Utils.showToastMessage(
                                    'Please add lab Parameter.');
                              }
                            },
                            child: Center(
                              child: Text(
                                'Ready For Verification',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10.sp),
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (buttonVisibility == "3")
                      Column(
                        children: [
                          SvgPicture.asset(
                            'assets/images/icons_microscope.svg',
                            width: 30.w, // Adjust the width as needed
                            height: 30.h, // Adjust the height as needed
                            color: Colors.green, // Optional: change color
                          ),
                          SizedBox(
                              height: 8.h), // Space between the image and text
                          Text(
                            'Report Created',
                            style: TextStyle(
                                color: Colors.green,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),

                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (currentIndex > 0)
                          ElevatedButton(
                            onPressed: _onPrevious,
                            child: const Text("Previous"),
                          ),
                        if (currentIndex > 0 &&
                            currentIndex <
                                widget.oneScheduleTestList.length - 1)
                          const SizedBox(width: 10), // spacing between buttons

                        if (currentIndex <
                            widget.oneScheduleTestList.length - 1)
                          ElevatedButton(
                            onPressed: _onNext,
                            child: const Text("Next"),
                          ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ////
  Future<void> _saveDetail() async {
    bool hasGrowthParameters = false;

    if (_selectedButton == 'Growth') {
      final allParams =
          widget.oneScheduleTestList[currentIndex].aServiceAttachedParameters!;
      final growthParams =
          allParams.where((param) => param.iIsPrimary == "0").toList();

      for (var param in growthParams) {
        if (param.sParameterValue != null &&
            param.sParameterValue!.trim().isNotEmpty) {
          hasGrowthParameters = true;
          break;
        }
      }
    }
    String iGrowthValue =
        (_selectedButton == 'Growth' && hasGrowthParameters) ? '1' : '0';

    final apiInterpretation =
        widget.oneScheduleTestList[currentIndex].aInterpretation;
    final apiNotes = widget.oneScheduleTestList[currentIndex].aNotes;
    final apiComments = widget.oneScheduleTestList[currentIndex].aComments;
    final apiCultureExtras =
        widget.oneScheduleTestList[currentIndex].aCultureTestExtras;
    Map<String, dynamic> aExtras = {
      "interpretation": _interpretationController.text.isNotEmpty
          ? _interpretationController.text
          : (apiInterpretation?.sInterpretationCotent ?? ""),
      "notes": _notesController.text.isNotEmpty
          ? _notesController.text
          : (apiNotes?.sNotesCotent ?? ""),
      "comments": _commentsController.text.isNotEmpty
          ? _commentsController.text
          : (apiComments?.sCommentsContent ?? ""),
      "methods": _methodsController.text.isNotEmpty
          ? _methodsController.text
          : (apiCultureExtras?.sMethods ?? ""),
      "technology": _technologyController.text.isNotEmpty
          ? _technologyController.text
          : (apiCultureExtras?.sTechnologyContent ?? ""),
      "principle": _principleController.text.isNotEmpty
          ? _principleController.text
          : (apiCultureExtras?.sPincipleContent ?? ""),
      "cultural_findings": _culturalFindingsController.text.isNotEmpty
          ? _culturalFindingsController.text
          : (apiCultureExtras?.sCulturalFindingsContent ?? ""),
    };
    List<Map<String, dynamic>> labParameters = widget
        .oneScheduleTestList[currentIndex].aServiceAttachedParameters!
        .map((parameter) {
      return {
        "iParameterID": parameter.iParameterID ?? "",
        "iFieldTypeID": parameter.iFieldTypeID ?? "",
        "sFieldLabel": parameter.sFieldLabel ?? "",
        "sFieldName": parameter.sFieldName ?? "",
        "sParameterValue": parameter.sParameterValue ?? "",
        "sParameterUnit": parameter.sParameterUnit ?? "",
        "sParameterSecondValue": parameter.sParameterSecondaryValue ?? "",
      };
    }).toList();

    Map<String, dynamic> requestBody = {
      "iPatientID": widget.oneScheduleTestList[currentIndex].iPatientID ?? '',
      "schedule_id": widget.oneScheduleTestList[currentIndex].scheduleId ?? '',
      "iGrowth": iGrowthValue,
      "iIsCultureTest":
          widget.oneScheduleTestList[currentIndex].isCultureTest?.toString() ??
              "",
      "iTestID": widget.oneScheduleTestList[currentIndex].iTestID ?? '',
      "sVerificationStatus": verificationStatus?.toLowerCase(),
      "iStageID": selectedWorkflowOption?.key ?? '',
      "sStageName": selectedWorkflowOption?.value ?? '',
      "sVerificationRemarks": verificationNoteController.text ?? '',
      "aLabParameters": labParameters,
      "aExtras": aExtras,
    };
    final box = GetStorage();
    String authToken = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');
    // Convert the Map to a JSON string
    String jsonRequestBody = jsonEncode(requestBody);
    print("🔸REQUEST DATA 🔸");
    printFullJson(requestBody);
    print('reque:$requestBody');
    _onLoading();

    if (await Utils.isConnected()) {
      try {
        final url = 'https://api.medixcel.in/api/v6/app/test-verification';

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken',
          },
          body: jsonRequestBody,
        );

        print(authToken);

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          LevelVerificationResponse ResponseTest =
              LevelVerificationResponse.fromJson(jsonResponse);
          if (ResponseTest.success == false &&
              (ResponseTest.currentStatus?.toLowerCase().contains("report created") ?? false)) {
            setState(() {
              buttonVisibility = "3";
              _isButtonClicked = true;
            });
            Utils.showToastMessage(ResponseTest.currentStatus ?? 'Report already created');
            return;
          }

          Utils.showToastMessage(ResponseTest.message ?? '');

          try {
            var currentStatusId = ResponseTest.currentStatusId ?? '';
            setState(() {
              widget.oneScheduleTestList[currentIndex].iStatusID =
                  currentStatusId;
              widget.oneScheduleTestList[currentIndex].sStatus =
                  ResponseTest.currentStatus ?? '';
            });
          } catch (e) {
            print(e);
          }

          if (ResponseTest.success == true) {
            if (widget.no_of_levels == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            }
            if (widget.no_of_levels == "2") {
              if (buttonVisibility == "1" &&
                  ResponseTest.message !=
                      "Level 1 and Level 2 verifications have been successfully accepted") {
                setState(() {
                  buttonVisibility = "2";
                });
              } else {
                setState(() {
                  buttonVisibility = "3";
                  _isButtonClicked = true;
                });
              }
            }
            _clearVerificationFields();
          }

          print('Request successful: ${response.body}');
        } else {
          print('Request failed: ${response.statusCode}, ${response.body}');
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else {
      try {
        await VerificationdatasaveTable.initializeDatabase();

        String details = jsonEncode(widget.oneScheduleTestList[currentIndex]);

        Map<String, dynamic> dataLevelOne = {
          'user_id': userId,
          'schedule_id': widget.oneScheduleTestList[currentIndex].scheduleId,
          'requestLabParameter': "",
          'requestRFV': "",
          'requestLevelOne': jsonRequestBody,
          'requestLevelTwo': "",
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        Map<String, dynamic> dataLevelTwo = {
          'user_id': userId,
          'schedule_id': widget.oneScheduleTestList[currentIndex].scheduleId,
          'requestLabParameter': "",
          'requestRFV': "",
          'requestLevelOne': "",
          'requestLevelTwo': jsonRequestBody,
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await VerificationdatasaveTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.oneScheduleTestList[currentIndex].scheduleId, userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          int result = 0;

          if (buttonVisibility == "1") {
            Map<String, dynamic> data = {
              'requestLevelOne': jsonRequestBody,
            };

            result = await VerificationdatasaveTable.update(
                data, "schedule_id= ? AND user_id = ? AND isactive=?", [
              widget.oneScheduleTestList[currentIndex].scheduleId,
              userId,
              1
            ]);
          }

          if (buttonVisibility == "2") {
            Map<String, dynamic> data = {
              'requestLevelTwo': jsonRequestBody,
            };

            result = await VerificationdatasaveTable.update(
                data, "schedule_id= ? AND user_id = ? AND isactive=?", [
              widget.oneScheduleTestList[currentIndex].scheduleId,
              userId,
              1
            ]);
          }

          print("Updated record, rows affected: $result");

          if (result > 0) {
            if (widget.no_of_levels == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
              //removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
            }
            if (widget.no_of_levels == "2") {
              if (buttonVisibility == "1") {
                setState(() {
                  buttonVisibility = "2";
                });
              } else {
                setState(() {
                  buttonVisibility = "3";
                  _isButtonClicked = true;
                });
                //removeCaseFromTheList(widget.dataVrificationTwo.scheduleId);
              }
            }
            _clearVerificationFields();
          }
        } else {
          int result = 0;
          if (buttonVisibility == "1") {
            result = await VerificationdatasaveTable.insert(dataLevelOne);
          }

          if (buttonVisibility == "2") {
            result = await VerificationdatasaveTable.insert(dataLevelTwo);
          }

          if (result > 0) {
            if (widget.no_of_levels == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            }
            if (widget.no_of_levels == "2") {
              if (buttonVisibility == "1") {
                setState(() {
                  buttonVisibility = "2";
                });
              } else {
                setState(() {
                  buttonVisibility = "3";
                  _isButtonClicked = true;
                });
              }
            }
            _clearVerificationFields();
          }
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
      Utils.showToastMessage('Data save to offline mode');
    }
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

  void _showVerificationDialog(String? scheduleId, String? serviceId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              Align(
                alignment: Alignment.center,
                child: Text(
                  "Are you ready to submit for verification?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                  hintText: "Add a note (optional)",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.black),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                verifyTest(scheduleId, serviceId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> verifyTest(String? scheduleId, String? serviceId) async {
    _onLoading();
    ReadyForVerificationController _controller =
        ReadyForVerificationController();
    final jsonData = {
      "schedule_id": scheduleId,
      "service_id": serviceId,
      "next_stage_id": 4,
      "note": _noteController.text,
      "iIsCultureTest":
          widget.oneScheduleTestList[currentIndex].isCultureTest?.toString() ??
              "",
    };
    String jsonRequestBody = jsonEncode(jsonData);

    print("responce verification:$jsonData");
    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String userId = (box.read('iUserTypeId') ?? '');

    if (await Utils.isConnected()) {
      try {
        Response? response =
            await _controller.getReadyForVerification(jsonData, token);

        if (response != null) {
          ReadyForVerificationClass result =
              ReadyForVerificationClass.fromJson(response.data);
          if (response.statusCode == 200) {
            print('Ready For verification result $result');

            try {
              var currentStatusId = result.currentStatusId ?? '';
              if (serviceId ==
                  widget.oneScheduleTestList[currentIndex].iTestID) {
                setState(() {
                  widget.oneScheduleTestList[currentIndex].iStatusID =
                      currentStatusId;
                  widget.oneScheduleTestList[currentIndex].sStatus =
                      result.currentStatus ?? '';
                });
              }
            } catch (e) {
              print(e);
            }

            if (result.currentStatusId == "10") {
              setState(() {
                print("Respose - 1");
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            } else {
              print("Respose - 2");
              if (result.currentStatusId == "4") {
                if (widget.no_of_levels == "1" || widget.no_of_levels == "2") {
                  setState(() {
                    buttonVisibility = "1";
                  });
                }
              }
            }
          }

          Utils.showToastMessage(result.message!);
        } else {}
      } catch (e) {
      } finally {
        Navigator.pop(context);
        setState(() {
          print("Respose - 3  ${buttonVisibility}");
          buttonVisibility;
        });
      }
    } else {
      try {
        await VerificationdatasaveTable.initializeDatabase();

        String details = jsonEncode(widget.oneScheduleTestList[currentIndex]);

        Map<String, dynamic> data = {
          'user_id': userId,
          'schedule_id': widget.oneScheduleTestList[currentIndex].scheduleId,
          'requestLabParameter': "",
          'requestRFV': jsonRequestBody,
          'requestLevelOne': "",
          'requestLevelTwo': "",
          'data': details,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };
        bool recordExists = await VerificationdatasaveTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.oneScheduleTestList[currentIndex].scheduleId, userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          Map<String, dynamic> updatedData = {
            'requestRFV': jsonRequestBody,
          };

          int result = await VerificationdatasaveTable.update(
              updatedData,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [widget.oneScheduleTestList[currentIndex].scheduleId, userId, 1]);

          print("Updated record, rows affected: $result");

          if (result > 0) {
            if (widget.bypass_verification == "1") {
              //Navigator.of(context).pop(1);
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            } else {
              if (widget.bypass_verification == "0") {
                if (widget.no_of_levels == "2") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else if (buttonVisibility == "1") {
                    setState(() {
                      buttonVisibility = "2";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                } else if (widget.no_of_levels == "1") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                  }
                }
              }
            }
          }
        } else {
          int result = await VerificationdatasaveTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            if (widget.bypass_verification == "1") {
              setState(() {
                buttonVisibility = "3";
                _isButtonClicked = true;
              });
            } else {
              if (widget.bypass_verification == "0") {
                if (widget.no_of_levels == "2") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else if (buttonVisibility == "1") {
                    setState(() {
                      buttonVisibility = "2";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                } else if (widget.no_of_levels == "1") {
                  if (buttonVisibility == "0") {
                    setState(() {
                      buttonVisibility = "1";
                    });
                  } else {
                    setState(() {
                      buttonVisibility = "3";
                      _isButtonClicked = true;
                    });
                    // removeCaseFromTheList(scheduleId);
                  }
                }
              }
            }
          }
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
      Utils.showToastMessage('Data save to offline mode');
    }
  }

  void _clearVerificationFields() {
    setState(() {
      verificationStatus = null; // Reset verification dropdown
      selectedWorkflowOption = null; // Reset workflow dropdown
      verificationNoteController.clear(); // Clear note text field
    });
  }

  Widget editableContainer({
    required String label,
    required TextEditingController controller,
  }) {
    _editState[label] ??= false;
    _focusNodes[label] ??= FocusNode();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 150.h),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  if (!_editState[label]!) {
                    setState(() {
                      _editState[label] = true;
                    });

                    // ✅ Ensure cursor goes to END
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: controller.text.length),
                      );
                      _focusNodes[label]!.requestFocus();
                    });
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _editState[label]!
                      ? TextFormField(
                    controller: controller,
                    focusNode: _focusNodes[label],
                    maxLines: null,
                    autofocus: false,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.black,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
                    onTap: () {
                      // ✅ Always move cursor to end on tap
                      controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: controller.text.length),
                      );
                    },
                    onTapOutside: (_) {
                      _focusNodes[label]!.unfocus();
                      setState(() {
                        _editState[label] = false;
                      });
                    },
                  )
                      : Text(
                    controller.text.isEmpty
                        ? "Tap to add $label"
                        : controller.text
                        .replaceAll(
                        RegExp(r'<[^>]*>|&[^;]+;'), '')
                        .trim(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: controller.text.isEmpty
                          ? Colors.grey
                          : Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

