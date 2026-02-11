import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import '../common/utils.dart';
import '../controller/VerificationLevelTwoController.dart';
import '../controller/workorder_controller.dart';
import '../model/allUserHomeScreenDashboard/CalculationRuleResponce.dart' as calc_rule;
import '../model/allUserHomeScreenDashboard/Labparameter_responce.dart';
import '../model/allUserHomeScreenDashboard/VerificationListResponse.dart';
import '../model/labTechnician/verification_leveltwo_details.dart';
import 'PerformVerificationWidget.dart';

late List<int> aServices = [];
late List<int> deptID = [];
late int iScheduleID = 0;
late int iProfileID = 0;

class DepartmentTabWidget extends StatefulWidget {
  final VerificationData dataVrificationTwo;
  final List<VerificationData> lstDataVrificationTwo;
  final String bypass_verification;
  final String no_of_levels;

  DepartmentTabWidget({
    required this.dataVrificationTwo,
    required this.lstDataVrificationTwo,
    required this.bypass_verification,
    required this.no_of_levels,
  });

  @override
  _DepartmentTabWidgetState createState() => _DepartmentTabWidgetState();
}

class _DepartmentTabWidgetState extends State<DepartmentTabWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> departments = [];
  final Map<String, bool> _testSaveStatus = {};
  @override
  void initState() {
    super.initState();
    if (widget.dataVrificationTwo.iVerificationMode == "3") {
      VerificationData data = widget.dataVrificationTwo;
      for (ATestDetais test in data.aTestDetais!) {
        if (!aServices.contains(test.iTestID)) {
          aServices.add(int.parse(test.iTestID!));
        }
        if (!aServices.contains(test.iDepartmentID)) {
          deptID.add(int.parse(test.iDepartmentID!));
        }
      }
      iProfileID = int.parse(data.iProfileID ?? "0");
      iScheduleID = int.parse(data.scheduleId ?? "0");
    }
    final aTestDetails = widget.dataVrificationTwo.aTestDetais ?? [];
    for (var test in aTestDetails) {
      if (test.sDepartmentName != null &&
          !departments.contains(test.sDepartmentName)) {
        departments.add(test.sDepartmentName!);
      }
      final parameters = test.aServiceAttachedParameters ?? [];

      bool hasAtLeastOneValue = parameters.any((param) =>
          param.sParameterValue != null &&
          param.sParameterValue!.trim().isNotEmpty);
      _testSaveStatus[test.iTestID?.toString() ?? ''] = hasAtLeastOneValue;
    }

    _tabController = TabController(length: departments.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void updateTestSaveStatus(String testId, bool isSaved) {
    setState(() {
      _testSaveStatus[testId] = isSaved;
      print('Updated save status for test $testId: $isSaved');
    });
  }

  bool areAllTestsFilledAndSaved() {
    if (departments.isEmpty || widget.dataVrificationTwo.aTestDetais == null) {
      print('No departments or tests available.');
      return false;
    }

    for (var dept in departments) {
      final departmentTests = widget.dataVrificationTwo.aTestDetais
              ?.where((test) => test.sDepartmentName == dept)
              .toList() ??
          [];
      print(
          'Checking department: $dept - Test count: ${departmentTests.length}');

      for (var test in departmentTests) {
        if (test.iStatusID == "12") {
          print('Skipping cancelled test: ${test.sTestName}');
          continue;
        }
        final parameters = test.aServiceAttachedParameters ?? [];

        bool hasAtLeastOneValue = parameters.any((param) =>
            param.sParameterValue != null &&
            param.sParameterValue!.trim().isNotEmpty);

        bool isSaved = _testSaveStatus[test.iTestID?.toString() ?? ''] ?? false;

        print(
            'Test: ${test.sTestName}, hasParam: $hasAtLeastOneValue, isSaved: $isSaved');

        if (!hasAtLeastOneValue || !isSaved  ) {
          print(' Failed check: ${test.sTestName}');
          return false;
        }
      }
    }

    print('✅ All tests are filled and saved.');
    return true;
  }

  void onSave() {
    final currentDept = departments[_tabController.index];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Save clicked for $currentDept')),
    );
  }

  void onNext() {
    if (_tabController.index < departments.length - 1) {
      _tabController.animateTo(_tabController.index + 1);
      setState(() {});
    }
  }

  void onPrevious() {
    if (_tabController.index > 0) {
      _tabController.animateTo(_tabController.index - 1);
      setState(() {});
    }
  }

  Widget buildDepartmentContent(String department) {
    final departmentTests = widget.dataVrificationTwo.aTestDetais
            ?.where((test) => test.sDepartmentName == department)
            .toList() ??
        [];
    return HematologyWidget(
      departmentName: department,
      departmentTests: departmentTests,
      dataVrificationTwo: widget.dataVrificationTwo,
      onParametersChanged: () {

      },
      onTestSaved: (testId) {
        updateTestSaveStatus(testId, true); // Update save status
      },
      lstDataVrificationTwo: widget.lstDataVrificationTwo,
      bypass_verification: widget.bypass_verification,
      no_of_levels: widget.no_of_levels,
    );
  }

  @override
  Widget build(BuildContext context) {
    int status = int.parse(
        widget.dataVrificationTwo?.aTestDetais?.first?.iStatusID ?? "0");

    if (departments.isEmpty) {
      return Center(child: Text('No Departments Available'));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.dataVrificationTwo.iVerificationMode == "3" &&
            areAllTestsFilledAndSaved())
          Align(
            alignment: Alignment.centerLeft,
            child: Performverificationwidget(
              buttonName: "Ready For Verification For All",
              lstDataVrificationTwo: widget.lstDataVrificationTwo,
              dataVrificationTwo: widget.dataVrificationTwo,
              bypass_verification: widget.bypass_verification,
              no_of_levels: widget.no_of_levels,
              aServices: aServices ?? [],
              deptID: deptID ?? [],
              iScheduleID: iScheduleID ?? 0,
              iProfileID: iProfileID ?? 0,
              status: status ?? 0,
              onStatusChanged: (aTestDetais) {
                setState(() {
                  widget.dataVrificationTwo?.aTestDetais = aTestDetais;
                });
              },
            ),
          ),
        SizedBox(height: 20.h),
        Container(
          color: Colors.lightBlue[50],
          child: Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              isScrollable: true,
              controller: _tabController,
              labelColor: Colors.white,
              labelPadding: EdgeInsets.symmetric(horizontal: 8.w),
              unselectedLabelColor: Colors.blue,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(0),
                color: Colors.blue,
              ),
              indicatorColor: Colors.blue,
              onTap: (index) {
                setState(() {});
              },
              tabs: departments
                  .map((dept) => Tab(
                child: Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Text(
                    dept,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ))
                  .toList(),
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: _tabController,
            children: departments
                .map((dept) => buildDepartmentContent(dept))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class HematologyWidget extends StatefulWidget {
  final String departmentName;
  final List<ATestDetais> departmentTests;
  final VerificationData dataVrificationTwo;
  final VoidCallback onParametersChanged;
  final Function(String) onTestSaved;
  final List<VerificationData> lstDataVrificationTwo;
  final String bypass_verification;
  final String no_of_levels;

  HematologyWidget({
    required this.departmentName,
    required this.departmentTests,
    required this.dataVrificationTwo,
    required this.onParametersChanged,
    required this.onTestSaved,
    required this.lstDataVrificationTwo,
    required this.bypass_verification,
    required this.no_of_levels,
  });

  @override
  _HematologyWidgetState createState() => _HematologyWidgetState();
}

class _HematologyWidgetState extends State<HematologyWidget>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isButtonClicked = false;
  bool _isButtonClicked = false;
  bool _isSaveLoading = false;
  bool _isLoading = false;
  String _errorMessage = '';
  LabparameterResponce? _labparameterResponce;
  late TabController _tabController;
  final List<String> departments = [];
  final Map<String, bool> _testSaveStatus = {};
  // ── Calculation Rules Support ────────────────────────────────────────
  final Map<String, calc_rule.CalculationRuleResponce> _calcRulesByTestId = {};
  final Map<String, TextEditingController> _paramValueControllersByFieldName = {};
  bool _isLoadingCalcRules = false;

  final WorkorderController controller = WorkorderController();
  final box = GetStorage();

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

  bool _isFormulaOutputParam(String testId, AServiceAttachedParameters param) {
    final rules = _calcRulesByTestId[testId];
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

  void _recalculateOutputsForTest(String testId) {
    final rules = _calcRulesByTestId[testId];
    if (rules == null) return;

    final currentTest = widget.departmentTests[currentIndex];
    final params = currentTest.aServiceAttachedParameters ?? [];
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
        formatted = "";
      } else {
        formatted = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
      }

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
    setState(() {}); // Refresh UI
  }

  Future<calc_rule.CalculationRuleResponce?> fetchCalculationRules(String testId) async {
    final String token = box.read('token') ?? '';
    try {
      print("Fetching rules for Test ID: $testId");
      print("Token: $token");
      final Response? response = await controller.getCalculationRules(testId, token);
      print("📥 RESPONSE for $testId");
      print("Status Code: ${response?.statusCode}");
      print("Data: ${response?.data}");
      if (response?.statusCode == 200 && response?.data != null) {
        return calc_rule.CalculationRuleResponce.fromJson(response!.data);
      }
      return null;
    } catch (e) {
      print("Error fetching calculation rules for $testId: $e");
      return null;
    }
  }

  Future<void> _ensureCalcRulesLoadedForTest(String testId) async {
    if (testId.trim().isEmpty) return;
    if (_calcRulesByTestId.containsKey(testId)) {
      _recalculateOutputsForTest(testId);
      return;
    }
    if (_isLoadingCalcRules) return;
    _isLoadingCalcRules = true;
    try {
      final res = await fetchCalculationRules(testId);
      if (res != null) _calcRulesByTestId[testId] = res;
    } finally {
      _isLoadingCalcRules = false;
    }
    _recalculateOutputsForTest(testId);
  }

  @override
  void initState() {
    super.initState();
    currentIndex = 0;

    // Load rules for the first test
    if (widget.departmentTests.isNotEmpty) {
      final initialTestId = widget.departmentTests[0].iTestID ?? '';
      _ensureCalcRulesLoadedForTest(initialTestId);
    }

    final aTestDetails = widget.dataVrificationTwo.aTestDetais ?? [];
    for (var test in aTestDetails) {
      if (test.sDepartmentName != null && !departments.contains(test.sDepartmentName)) {
        departments.add(test.sDepartmentName!);
      }
      final parameters = test.aServiceAttachedParameters ?? [];
      bool hasAtLeastOneValue = parameters.any((param) =>
      param.sParameterValue != null && param.sParameterValue!.trim().isNotEmpty);
      _testSaveStatus[test.iTestID?.toString() ?? ''] = hasAtLeastOneValue;
    }

    _tabController = TabController(length: departments.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  void next() {
    if (currentIndex < widget.departmentTests.length - 1) {
      setState(() {
        currentIndex++;
      });
      final newTestId = widget.departmentTests[currentIndex].iTestID ?? '';
      _ensureCalcRulesLoadedForTest(newTestId);
    }
  }

  void prev() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
      final newTestId = widget.departmentTests[currentIndex].iTestID ?? '';
      _ensureCalcRulesLoadedForTest(newTestId);
    }
  }
  Future<bool> saveLabParameter(
      Map<ATestDetais, List<AServiceAttachedParameters>> testParamsMap) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final box = GetStorage();
      String token = box.read('token') ?? '';
      List<Map<String, dynamic>> aTestParams =
          testParamsMap.entries.map((entry) {
        final test = entry.key;
        final params = entry.value;

        return {
          "iTestID": test.iTestID?.toString() ?? '',
          "aLabParameters": params
              .map((param) => {
                    "iParameterID": param.iParameterID?.toString() ?? '',
                    "iFieldTypeID": param.iFieldTypeID?.toString() ?? '',
                    "sFieldLabel": param.sFieldLabel ?? '',
                    "sFieldName": param.sFieldName ?? '',
                    "sParameterValue": param.sParameterValue ?? '',
                    "sParameterUnit": param.sParameterUnit ?? ''
                  })
              .toList()
        };
      }).toList();

      var requestData = {
        "iPatientID": widget.dataVrificationTwo.iPatientID?.toString() ?? '',
        "schedule_id": widget.dataVrificationTwo.scheduleId?.toString() ?? '',
        "iProfileID": widget.dataVrificationTwo.iProfileID ?? 0,
        "aTestParams": aTestParams,
      };
      String jsonRequestBody = jsonEncode(requestData);
      VerificationLevelTwoController controller =
          VerificationLevelTwoController();
      final response =
          await controller.saveProfileLabParameters(requestData, token);

      print('API Response data: ${response?.data}');

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        setState(() {
          _labparameterResponce = LabparameterResponce.fromJson(response.data);
          _errorMessage = '';
        });
        if (_labparameterResponce?.success == true &&
            _labparameterResponce?.message != null) {
          Utils.showToastMessage(_labparameterResponce!.message!);
          return true;
        } else {
          setState(() {
            _errorMessage = 'Failed to save parameters: Invalid response data.';
          });
          Utils.showToastMessage(_errorMessage);
          return false;
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to save parameters. Please try again.';
        });
        Utils.showToastMessage(_errorMessage);
        return false;
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error saving parameters: $e';
      });
      Utils.showToastMessage(_errorMessage);
      return false;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> saveAndNext() async {
    final currentTest = widget.departmentTests[currentIndex];
    final parameters = currentTest.aServiceAttachedParameters ?? [];

    bool allValid = true;
    bool hasAtLeastOneValue = false;

    for (var param in parameters) {
      bool hasValue = param.sParameterValue != null &&
          param.sParameterValue!.trim().isNotEmpty;
      bool hasUnit = param.sParameterUnit != null &&
          param.sParameterUnit!.trim().isNotEmpty;
      bool hasUnitOptions =
          param.aAllUnits != null && param.aAllUnits!.isNotEmpty;

      if (hasValue) {
        hasAtLeastOneValue = true;
        if (!hasUnit && hasUnitOptions) {
          Utils.showToastMessage(
              'Please select a unit for ${param.sFieldLabel}.');
          allValid = false;
          break;
        }
      }
    }

    if (!hasAtLeastOneValue) {
      Utils.showToastMessage(
          'Please fill in at least one parameter value for ${currentTest.sTestName}.');
      allValid = false;
    }

    if (allValid) {
      final savedParameters = parameters
          .where((p) =>
              p.sParameterValue != null && p.sParameterValue!.trim().isNotEmpty)
          .toList();

      print('Saving for test: ${currentTest.sTestName}');
      print(
          'Parameters: ${savedParameters.map((p) => "${p.sFieldLabel}: ${p.sParameterValue} ${p.sParameterUnit}").toList()}');

      setState(() {
        _isSaveLoading = true;
      });
      bool apiSuccess = await saveLabParameter({currentTest: savedParameters});
      setState(() {
        _isSaveLoading = false;
      });

      if (apiSuccess) {
        _testSaveStatus[currentTest.iTestID?.toString() ?? ''] = true;
        widget.onTestSaved(currentTest.iTestID?.toString() ?? '');
        Utils.showToastMessage(
            'Parameters saved successfully for ${currentTest.sTestName}.');
        if (widget.dataVrificationTwo.iVerificationMode != "2" &&
            currentIndex < widget.departmentTests.length - 1) {
          setState(() {
            currentIndex++;
          });
        }
      } else {
        Utils.showToastMessage(_errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.departmentTests.isEmpty) {
      return Center(child: Text('No Data Available'));
    }

    final currentTest = widget.departmentTests[currentIndex];
    final bool isCancelled = currentTest.iStatusID == "12" ? true : false;
    final parameters = currentTest.aServiceAttachedParameters ?? [];
    final currentTestId = currentTest.iTestID ?? '';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.note_alt_outlined,
                color: Colors.black,
                size: 14,
              ),
              SizedBox(width: 8),
              Text(
                currentTest.sTestName ?? "",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (isCancelled)
            Container(
              width: double.infinity,
              color: Colors.red.shade200,
              padding: EdgeInsets.all(8),
              margin: EdgeInsets.symmetric(vertical: 5),
              child: Text('Note: This test is Cancelled.'),
            ),
          SizedBox(height: 10),
          if (parameters.isNotEmpty)
            buildParametersTable(parameters, isCancelled, currentTestId)
          else
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('No Parameters Available.',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
            ),
          SizedBox(height: 10),
          if (currentTest.aInterpretation?.iIsEnabledInterpretation == "1")
            buildExpansionTile(
              "Interpretation",
              currentTest.aInterpretation?.sInterpretationCotent ?? "",
            ),
          if (currentTest.aNotes?.iIsEnabledNotes == "1")
            buildExpansionTile(
              "Notes",
              currentTest.aNotes?.sNotesCotent ?? "",
            ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (!isCancelled &&
                  widget.dataVrificationTwo.iVerificationMode == "2")
                Builder(builder: (context) {
                  final currentTest = widget.departmentTests[currentIndex];
                  final hasValue = currentTest.aServiceAttachedParameters?.any(
                          (param) =>
                              param.sParameterValue != null &&
                              param.sParameterValue!.trim().isNotEmpty) ??
                      false;
                  final isSaved =
                      _testSaveStatus[currentTest.iTestID?.toString() ?? ''] ??
                          false;

                  deptID = [];
                  aServices = [];
                  int status = 0;

                  deptID.add(int.parse(
                      widget.departmentTests[currentIndex].iDepartmentID ??
                          "0"));
                  aServices.add(int.parse(
                      widget.departmentTests[currentIndex].iTestID ?? "0"));
                  status = int.parse(
                      widget.departmentTests[currentIndex].iStatusID ?? "0");
                  iProfileID =
                      int.parse(widget.dataVrificationTwo.iProfileID ?? "0");
                  iScheduleID =
                      int.parse(widget.dataVrificationTwo.scheduleId ?? "0");

                  if (hasValue && isSaved) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 0),
                      child: Performverificationwidget(
                        buttonName:
                            "${currentTest.sTestName ?? 'Test'} Ready For Verification",
                        lstDataVrificationTwo: widget.lstDataVrificationTwo,
                        dataVrificationTwo: widget.dataVrificationTwo,
                        bypass_verification: widget.bypass_verification,
                        no_of_levels: widget.no_of_levels,
                        aServices: aServices ?? [],
                        deptID: deptID ?? [],
                        iScheduleID: iScheduleID ?? 0,
                        iProfileID: iProfileID ?? 0,
                        status: status ?? 0,
                        onStatusChanged: (aTestDetais){
                          setState(() {
                            widget.dataVrificationTwo?.aTestDetais = aTestDetais;
                          });
                        },
                      ),
                    );
                  }
                  return SizedBox.shrink();
                })
              else if (!isCancelled &&
                  widget.dataVrificationTwo.iVerificationMode == "1")
                Builder(builder: (context) {
                  final currentDept = widget.departmentName;

                  final departmentTests = widget.dataVrificationTwo.aTestDetais
                          ?.where((test) => test.sDepartmentName == currentDept)
                          .toList() ??
                      [];

                  deptID = [];
                  aServices = [];

                  int status = 0;

                  iProfileID =
                      int.parse(widget.dataVrificationTwo.iProfileID ?? "0");
                  iScheduleID =
                      int.parse(widget.dataVrificationTwo.scheduleId ?? "0");

                  bool allTestsFilledAndSaved = departmentTests.every((test) {
                    final hasAtLeastOneValue = test.aServiceAttachedParameters
                            ?.any((param) =>
                                param.sParameterValue != null &&
                                param.sParameterValue!.trim().isNotEmpty) ??
                        false;

                    final isSaved =
                        _testSaveStatus[test.iTestID?.toString() ?? ''] ??
                            false;

                    deptID.add(int.parse(test.iDepartmentID ?? "0"));
                    aServices.add(int.parse(test.iTestID ?? "0"));
                    status = int.parse(test.iStatusID ?? "0");

                    return hasAtLeastOneValue && isSaved;
                  });

                  if (allTestsFilledAndSaved && departmentTests.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 0),
                      child: Performverificationwidget(
                        buttonName: "$currentDept Ready For Verification",
                        lstDataVrificationTwo: widget.lstDataVrificationTwo,
                        dataVrificationTwo: widget.dataVrificationTwo,
                        bypass_verification: widget.bypass_verification,
                        no_of_levels: widget.no_of_levels,
                        aServices: aServices ?? [],
                        deptID: deptID ?? [],
                        iScheduleID: iScheduleID ?? 0,
                        iProfileID: iProfileID ?? 0,
                        status: status ?? 0,
                        onStatusChanged: (aTestDetais){
                          setState(() {
                            widget.dataVrificationTwo?.aTestDetais = aTestDetais;
                          });
                        },
                      ),
                    );
                  }

                  return SizedBox.shrink();
                }),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _isSaveLoading
                  ? SizedBox(
                      height: 30,
                      width: 30,
                      child: CircularProgressIndicator(),
                    )
                  : Visibility(
                      visible: (!isCancelled && currentTest.iStatusID != "10"),
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.all(Colors.blue),
                        ),
                        onPressed: saveAndNext,
                        child: Text(
                          currentIndex == widget.departmentTests.length - 1 ||
                                  widget.dataVrificationTwo.iVerificationMode ==
                                      "2"
                              ? 'SAVE'
                              : 'SAVE & NEXT',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
              if (currentIndex > 0) ...[
                SizedBox(width: 5),
                ElevatedButton(
                  onPressed: prev,
                  child: Text(
                    'PREV',
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),
              ],
              if (currentIndex < widget.departmentTests.length - 1) ...[
                SizedBox(width: 5),
                ElevatedButton(
                  onPressed: next,
                  child: Text(
                    'NEXT',
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),
              ],
            ],
          )
        ],
      ),
    );
  }

  Widget buildExpansionTile(String title, String body) {
    return ExpansionTile(
      title: Text(
        title,
        style: TextStyle(fontSize: 14),
      ),
      collapsedShape: RoundedRectangleBorder(
        side: BorderSide.none,
      ),
      shape: RoundedRectangleBorder(
        side: BorderSide.none,
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: TextFormField(
            initialValue: body,
            readOnly: true,
            style: TextStyle(fontSize: 12),
            maxLines: null,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
        )
      ],
    );
  }

  Widget buildParametersTable(List<AServiceAttachedParameters> parameters, bool isCancelled, String currentTestId) {
    return Card(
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
          child: Table(
            columnWidths: {
              0: FixedColumnWidth(60.0.w),
              1: FixedColumnWidth(110.0.w),
              2: FixedColumnWidth(100.0.w),
              3: FixedColumnWidth(80.0.w),
            },
            children: [
              buildHeaderRow(),
              ...List.generate(parameters.length, (index) {
                return buildDataRow(parameters[index], index, isCancelled, currentTestId);
              }),
            ],
          ),
        ),
      ),
    );
  }

  TableRow buildDataRow(
      AServiceAttachedParameters param,
      int index,
      bool isCancelled,
      String currentTestId,
      ) {
    final bool isFormulaOutput = _isFormulaOutputParam(currentTestId, param);

    // Use cached controller
    final TextEditingController parameterValueController = _getParamValueController(param);

    String parameterValue = param.sParameterValue ?? '';
    String referenceValue = param.sReference ?? '';
    bool isInRange = isResultInRange(parameterValue, referenceValue);
    String name = param.sFieldLabel ?? '';
    String unit = param.sParameterUnit ?? '';

    String? dropdownValue = param.sParameterValue?.isNotEmpty == true ? param.sParameterValue : null;

    if ((param.sParameterUnit == null || param.sParameterUnit!.isEmpty) &&
        param.aAllUnits != null &&
        param.aAllUnits!.isNotEmpty) {
      param.sParameterUnit = param.aAllUnits!.first;
    }

    String? dropdownValueUnit = param.sParameterUnit;

    return TableRow(
      decoration: BoxDecoration(
        color: index % 2 == 0 ? Colors.white : Colors.pink[50],
      ),
      children: [
        buildCell(Text(name, style: TextStyle(fontSize: 10.sp))),
        buildCell(param.iFieldTypeID == '5'
            ? buildDropdown(param, dropdownValue, isCancelled, currentTestId)
            : buildEditableField(
          param,
          parameterValueController,
          referenceValue,
          isInRange,
          isCancelled,
          isFormulaOutput,
          currentTestId,
        )),
        buildCell(param.aAllUnits != null && param.aAllUnits!.isNotEmpty
            ? buildUnitDropdown(param, dropdownValueUnit, isCancelled, currentTestId)
            : Text(unit, style: TextStyle(fontSize: 10.sp))),
        buildCell(Text(referenceValue, style: TextStyle(fontSize: 10.sp))),
      ],
    );
  }

  Widget buildEditableField(
      AServiceAttachedParameters param,
      TextEditingController controller,
      String referenceValue,
      bool isInRange,
      bool isCancelled,
      bool isFormulaOutput,
      String currentTestId,
      ) {
    if (controller.text != param.sParameterValue) {
      controller.text = param.sParameterValue ?? '';
    }

    return SizedBox(
      width: 80.w,
      child: TextFormField(
        controller: controller,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: isInRange ? FontWeight.normal : FontWeight.bold,
        ),
        readOnly: isCancelled || _isButtonClicked || isFormulaOutput,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          filled: isFormulaOutput,
          fillColor: isFormulaOutput ? Colors.grey[200] : null,
          contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
          isDense: true,

          // Use grey only when it's a calculated field
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(
              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(
              color: isFormulaOutput ? Colors.grey.shade600 : Colors.green,
              width: 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(
              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(
              color: isFormulaOutput ? Colors.grey.shade400 : Colors.green,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
        onChanged: isFormulaOutput
            ? null
            : (value) {
          param.sParameterValue = value;
          widget.onParametersChanged();
          _recalculateOutputsForTest(currentTestId);
        },
      ),
    );
  }

  Widget buildDropdown(
      AServiceAttachedParameters param,
      String? dropdownValue,
      bool isCancelled,
      String currentTestId,
      ) {
    return SizedBox(
      width: 80.w,
      child: DropdownButton<String>(
        isExpanded: true,
        isDense: true,
        hint: Text("Select", style: TextStyle(fontSize: 10.sp)),
        value: dropdownValue,
        icon: Icon(Icons.keyboard_arrow_down),
        underline: Container(),
        items: param.aFieldOptions?.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: SizedBox(
              width: 70.w,
              child: Text(
                item,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.sp),
              ),
            ),
          );
        }).toList(),
        onChanged: (isCancelled || _isButtonClicked)
            ? null
            : (String? newValue) {
          setState(() {
            param.sParameterValue = newValue!;
            widget.onParametersChanged();
          });
          _recalculateOutputsForTest(currentTestId);
        },
      ),
    );
  }

  Widget buildUnitDropdown(
      AServiceAttachedParameters param,
      String? dropdownValueUnit,
      bool isCancelled,
      String currentTestId,
      ) {
    return SizedBox(
      width: 80.w,
      child: DropdownButton<String>(
        isExpanded: true,
        isDense: true,
        value: dropdownValueUnit,
        icon: Icon(Icons.keyboard_arrow_down),
        underline: Container(),
        items: param.aAllUnits?.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: SizedBox(
              width: 70.w,
              child: Text(
                item,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.sp),
              ),
            ),
          );
        }).toList(),
        onChanged: (isCancelled || _isButtonClicked)
            ? null
            : (String? newValue) {
          setState(() {
            param.sParameterUnit = newValue!;
            widget.onParametersChanged();
          });
          _recalculateOutputsForTest(currentTestId);
        },
      ),
    );
  }
  TableRow buildHeaderRow() {
    return TableRow(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      children: [
        buildHeaderCell('Test Under Review'),
        buildHeaderCell('Result'),
        buildHeaderCell('Unit'),
        buildHeaderCell('Reference\nRange'),
      ],
    );
  }

  Widget buildHeaderCell(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 5.w),
      child: Align(
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
              color: Colors.blue.shade900,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget buildCell(Widget child) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 5.w),
      child: Align(alignment: Alignment.center, child: child),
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
    return true;
  }

  double _parseValue(String value) {
    final sanitizedValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(sanitizedValue) ?? double.nan;
  }
}
