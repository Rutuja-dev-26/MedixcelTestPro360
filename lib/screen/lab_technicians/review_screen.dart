import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_test_pro360/controller/VerificationLevelTwoController.dart';
import 'package:medixcel_test_pro360/home_screen.dart';
import 'package:medixcel_test_pro360/screen/pathologist/pdf_viewer_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Database/AllUser/SaveLabParameterDB.dart';
import '../../Database/LabTechnician/LevelOneRequestSaveData.dart';
import '../../Database/LabTechnician/WorkflowStagesDropdown.dart';
import '../../common/constant.dart';
import '../../common/utils.dart';
import '../../controller/workflow_stages_controller.dart';
import '../../controller/workorder_controller.dart';
import '../../model/allUserHomeScreenDashboard/BulkTestVerification.dart' as calc_rule hide Data;
import '../../model/allUserHomeScreenDashboard/CalculationRuleResponce.dart' as calc_rule;
import '../../model/labTechnician/submit_test_verification.dart';
import '../../model/labTechnician/verification_leveltwo_details.dart';
import '../../model/workflowStatgeDropdown/workflow_stage_dropdown.dart';
import '../notification/notification_screen.dart';

// import 'package:flutter_full_pdf_viewer/flutter_full_pdf_viewer.dart'; // Uncomment if you're using a PDF viewer package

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

class ReviewScreen extends StatefulWidget {
  /*final String name;
  final int id;
  final double sliderValue;

  ReviewScreen({required this.name, required this.id,required this.sliderValue});


   */
  final DataVrificationTwo dataVrificationTwo;
  final List<DataVrificationTwo> lstDataVrificationTwo;

  ReviewScreen(
      {required this.dataVrificationTwo, required this.lstDataVrificationTwo});

  @override
  _ReviewScreenState createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, bool> _editState = {};
  List<DataVrificationTwo>? dataverificationlist = [];
  bool _isButtonClicked = false; // State variable to track button click
  List<AServiceAttachedParameters>?
  lstServiceAttachedParameters; //List<WorkflowOptions> workflowOptions=[];
  String? verificationStatus; // To hold the selected verification status
  TextEditingController verificationNoteController = TextEditingController();
  String? workflowStatus; // To hold the selected workflow status
  WorkflowStageDropdown workflowStageDropdown = new WorkflowStageDropdown();
  String? selectedWorkflowOptions;
  WorkflowOptions? selectedWorkflowOption;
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

  String _selectedButton = 'No Growth';

  // Dynamic lists for verification and workflow statuses
  final List<Map<String, String>> verificationOptions = [
    {'key': '1', 'value': 'Accepted'},
    {'key': '0', 'value': 'Rejected'},
  ];
  List<WorkflowOptions> workflowOptions = [];

/*
  final List<Map<String, String>> workflowOptions = [
    {'key': '4', 'value': 'Test Completed in Machine'},
    {'key': '12', 'value': 'Test Cancelled'},
    {'key': '13', 'value': 'Test Rejected'},
    {'key': '14', 'value': 'Test Code Updated'},
  ];


  // Sample data for the table
  final List<TestParameter> testParameters = [
    TestParameter(
        name: "HDL Cholesterol",
        result: "55",
        referenceRange: "30-70",
        unit: "Mg/dl"),
    TestParameter(
        name: "Triglycerides",
        result: "100",
        referenceRange: "0-170",
        unit: "Mg/dl"),
  ];
  final List<TestStage> testStages = [
    TestStage(
        stage: "Workorder Registration",
        date: "13/05/2024",
        time: "04:36 PM",
        status: "Dr.Prabal Majumder",
        note: 'Note message'),
    TestStage(
        stage: "Sample Verified",
        date: "13/05/2024",
        time: "05:00 PM",
        status: "Dr.Amit Shukla",
        note: 'Note message'),
    TestStage(
        stage: "Loaded into Machine",
        date: "13/05/2024",
        time: "06:06 PM",
        status: "Dr.Amit Shukla",
        note: 'Note message'),
    TestStage(
        stage: "Test Completed in Machine",
        date: "14/05/2024",
        time: "08:07 AM",
        status: "Dr.Amit Shukla",
        note: 'Note message'),
    TestStage(
        stage: "Level-1 Completed",
        date: "14/05/2024",
        time: "10:10 AM",
        status: "Dr.Amit Shukla",
        note: 'Note message'),
    // Add more stages as needed
  ];
*/


  // -------------------- Calculation rules (formula) support --------------------
  final Map<String, calc_rule.CalculationRuleResponce> _calcRulesByServiceId = {};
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

    final params = widget.dataVrificationTwo.aServiceAttachedParameters ?? [];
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
        formatted = ""; // Show empty field instead of "0"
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

  Future<calc_rule.CalculationRuleResponce?> fetchCalculationRules(String serviceId) async {
    final String token = box.read('token') ?? '';
    try {
      print("Service ID: $serviceId");
      print("Token: $token");
      final Response? response = await controller.getCalculationRules(serviceId, token);
      print("📥 RESPONSE");
      print("Status Code: ${response?.statusCode}");
      print("Datat: ${response?.data}");
      if (response?.statusCode == 200 && response?.data != null) {
        return calc_rule.CalculationRuleResponce.fromJson(response!.data);
      }
      return null;
    } catch (e) {
      print("Error fetching calculation rules: $e");
      return null;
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _ensureCalcRulesLoadedForService(
        widget.dataVrificationTwo.iTestID ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recalculateOutputsForService(widget.dataVrificationTwo.iTestID ?? '');
    });
    if (widget.dataVrificationTwo.isCultureTest == "1") {
      if (widget.dataVrificationTwo.iGrowthNoGrowth == "1") {
        _selectedButton = 'Growth';
      } else if (widget.dataVrificationTwo.iGrowthNoGrowth == "0") {
        _selectedButton = 'No Growth';
      }
    }
    _fetchWorkflowStagesDetails();
    print('Single data: ${widget.dataVrificationTwo.toJson()}');

    print('List data:');
    widget.lstDataVrificationTwo.forEach((item) {
      print(item.toJson());
    });

    dataverificationlist = widget.lstDataVrificationTwo;
    //lstServiceAttachedParameters =
    // widget.lstDataVrificationTwo.first.aServiceAttachedParameters;
    // Check if lstDataVrificationTwo is not empty before accessing the first element
    if (widget.lstDataVrificationTwo.isNotEmpty) {
      lstServiceAttachedParameters =
          widget.lstDataVrificationTwo.first.aServiceAttachedParameters;
    } else {
      // Handle the case when the list is empty
      lstServiceAttachedParameters = []; // or assign a default value as needed
    }
    final test = widget.dataVrificationTwo;

    setState(() {
      String safe(dynamic v) => (v == null || v.toString().trim().isEmpty)
          ? ''
          : v.toString().trim();

      _interpretationController.text =
          safe(test.aInterpretation?.sInterpretationCotent);
      _notesController.text = safe(test.aNotes?.sNotesCotent);
      _commentsController.text = safe(test.aComments?.sCommentsContent);
      _methodsController.text = safe(test.aCultureTestExtras?.sMethods);
      _technologyController.text =
          safe(test.aCultureTestExtras?.sTechnologyContent);
      _principleController.text = safe(test.aCultureTestExtras?.sPincipleContent);
      _culturalFindingsController.text =
          safe(test.aCultureTestExtras?.sCulturalFindingsContent);
    });
  }
  void printFullJson(dynamic data) {
    const int chunkSize = 1000; // Max chars per print
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    for (var i = 0; i < jsonString.length; i += chunkSize) {
      final end = (i + chunkSize < jsonString.length) ? i + chunkSize : jsonString.length;
      print(jsonString.substring(i, end));
    }
  }
  Future<void> _addLabParameters() async {
    final box = GetStorage();
    String token = box.read('token') ?? '';
    String userId = (box.read('iUserTypeId') ?? '');

    List<Map<String, dynamic>> labParameters =
    widget.dataVrificationTwo.aServiceAttachedParameters!.map((parameter) {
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
      widget.dataVrificationTwo.aServiceAttachedParameters!;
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

    final apiInterpretation = widget.dataVrificationTwo.aInterpretation;
    final apiNotes = widget.dataVrificationTwo.aNotes;
    final apiComments = widget.dataVrificationTwo.aComments;
    final apiCultureExtras = widget.dataVrificationTwo.aCultureTestExtras;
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
      "iPatientID": widget.dataVrificationTwo.iPatientID ?? '',
      "schedule_id": widget.dataVrificationTwo.scheduleId ?? '',
      "iTestID": widget.dataVrificationTwo.iTestID ?? '',
      "iGrowth": iGrowthValue,
      "iIsCultureTest": widget.dataVrificationTwo.isCultureTest?.toString() ?? "",
      "aLabParameters": labParameters,
      "aExtras": aExtras,
    };

    if (await Utils.isConnected()) {
      try {
        VerificationLevelTwoController controller =
        VerificationLevelTwoController();
        dio.Response? response =
        await controller.getLabParameters(requestData, token);
        print("lab parameter request: $requestData");
        printFullJson(requestData);
        if (response != null && response.data['success'] == true) {
          print("lab parameter response: $response");
          Utils.showToastMessage('Lab Parameters added successfully!');
        } else {
          Utils.showToastMessage(response?.data['message'] ?? 'Error occurred');
        }
      } catch (e) {
        Utils.showToastMessage('Error: $e');
      }
    } else {
      //Utils.showToastMessage(Constant.internetConMsg);
      try {
        await SavelabparameterTable.initializeDatabase();

        String jsonRequestBody = jsonEncode(requestData);

        Map<String, dynamic> data = {
          'user_id': userId,
          "iPatientID": widget.dataVrificationTwo.iPatientID ?? "",
          'schedule_id': widget.dataVrificationTwo.scheduleId ?? "",
          'request': jsonRequestBody,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        bool recordExists = await SavelabparameterTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.dataVrificationTwo.scheduleId ?? '', userId, 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          Map<String, dynamic> updatedData = {
            'request': jsonRequestBody,
          };

          int result = await SavelabparameterTable.update(
              updatedData,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [widget.dataVrificationTwo.scheduleId ?? '', userId, 1]);
          print("Updated record, rows affected: $result");
        } else {
          int result = await SavelabparameterTable.insert(data);
          print("Inserted new record, rows affected: $result");
        }

        Utils.showToastMessage('Data Uploaded to offline.');
      } catch (e) {
        print('Error ::: $e');
      } finally {}
      // Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  void _clearFormFields() {
    // Reset each controller for the parameter value text fields
    for (var parameter in lstServiceAttachedParameters ?? []) {
      parameter.sParameterValue = ''; // Reset the parameter value
    }
    _formKey.currentState?.reset();
  }

  Future<void> _fetchWorkflowStagesDetails() async {
    if (await Utils.isConnected()) {
      final box = GetStorage();
      String token = box.read('token') ?? '';

      WorkflowStagesController controller = WorkflowStagesController();
      try {
        final jsonData = {
          /*
        "schedule_id": "252",
        "iTestID": "8"
         */
          "schedule_id": widget.dataVrificationTwo.scheduleId ?? '',
          "iTestID": widget.dataVrificationTwo.iTestID ?? '',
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
  // Future<void> checkPermissions() async {
  //   final status = await Permission.manageExternalStorage.request();
  //   if (status.isGranted) {
  //     print("Manage External Storage permission granted!");
  //     _downloadFile(widget.dataVrificationTwo.oReport?.sUrl ?? '');
  //   } else {
  //     print("Manage External Storage permission denied.");
  //     if (status.isPermanentlyDenied) {
  //       print("Permissions are permanently denied. Please enable them from app settings.");
  //       openAppSettings();
  //     } else {
  //       // Handle the case where permission request was denied temporarily
  //       print("Temporary permission denial. Requesting again might work.");
  //     }
  //   }
  // }
  //
  // Future<void> _downloadFile(String url) async {
  //   try {
  //     final directory = await getExternalStorageDirectory();
  //     final downloadDirectory = directory?.path ?? '/storage/emulated/0/Download';
  //
  //     // Extract file name without query string
  //     final uri = Uri.parse(url);
  //     final fileName = uri.pathSegments.last;
  //
  //     // Ensure the file name is safe and doesn't contain special characters
  //     final safeFileName = fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');
  //
  //     final savePath = '$downloadDirectory/$safeFileName';
  //     print("File will be downloaded to: $savePath");
  //
  //     final dir = Directory(downloadDirectory);
  //     if (!await dir.exists()) {
  //       print("Creating directory: $downloadDirectory");
  //       await dir.create(recursive: true);
  //     }
  //
  //     Dio dio = Dio();
  //     await dio.download(url, savePath);
  //     print("Download completed successfully!");
  //   } catch (e) {
  //     print("Error during download: $e");
  //   }
  // }

  void _viewPdf(String url) {
    if (url != '') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PDFViewerScreen(filePath: url), // Update with your PDF path
        ),
      );
    } else {
      Utils.showToastMessage('Report not found');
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
                              widget.dataVrificationTwo.sPatientNo ?? 'N/A',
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
                            'Test Name :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.sTestName ?? 'N/A',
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
                            'Sample No :',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                              widget.dataVrificationTwo.oSampleData?.first
                                  .iSampleNo ??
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
                              widget.dataVrificationTwo.oSampleData?.first
                                  .dCollectionDatetime !=
                                  null
                                  ? Utils.format_yyyymmdd_ddmmyyyy(widget
                                  .dataVrificationTwo
                                  .oSampleData!
                                  .first
                                  .dCollectionDatetime!)
                                  : 'N/A',
                              style: TextStyle(fontSize: 11.sp)), // The value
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

/*
  void _viewPdf() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PDFViewerScreen(filePath: 'assets/files/lab_reports.pdf'), // Update with your PDF path
      ),
    );
  }

 */

  void _saveDetails() {
    if (verificationStatus == null) {
      Utils.showToastMessage('Select Verification Status');
    } else if (verificationStatus == 'Rejected' &&
        selectedWorkflowOption?.value == null) {
      Utils.showToastMessage('Select Workflow Status');
    }
    /*else if (verificationNoteController.text == null ||
        verificationNoteController.text == '') {
      Utils.showToastMessage('Enter Note On Report');
    }

     */
    else {
      _saveDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Level-1 Verifications',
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
        /* appBar: AppBar(
          title: Text('Pathologist Reviews'),
        ),*/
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
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: Container(
                      //height: 162.h,
                      /* decoration: BoxDecoration(
                        border: Border.all(color: Colors.blue, width: 1.5.w),
                        borderRadius: BorderRadius.circular(4.0),
                        color: Colors.white,
                      ),*/
                      child: Padding(
                        padding: EdgeInsets.only(left: 8.w, right: 8.w),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 120.w,
                                  child: Text(
                                    widget.dataVrificationTwo.sPatientName ??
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
                                    widget.dataVrificationTwo.sPatientNo ?? '',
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 100.w,
                                  child: Text(
                                    widget.dataVrificationTwo.sTestNo ?? '',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ),
                                Container(
                                    width: 30.w,
                                    child: Icon(Icons.linear_scale_sharp,
                                        color: Colors.lightBlue, size: 22.sp)),
                                Container(
                                  width: 75.w,
                                  child: Text(
                                    (widget.dataVrificationTwo.scheduleDate !=
                                        null &&
                                        widget.dataVrificationTwo
                                            .scheduleDate!.isNotEmpty)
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
                            SizedBox(height: 0.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  width: 130.w,
                                  child: Text(
                                    'View Report',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 30.h,
                                  alignment: Alignment.center,
                                  child: IconButton(
                                      onPressed: () {
                                        _viewPdf(widget.dataVrificationTwo.oReport
                                            ?.sUrl ??
                                            '');
                                      },
                                      icon: const Icon(
                                        Icons.file_copy,
                                        color: Colors.blue,
                                      )),
                                ),
                                Container(
                                  height: 30.h,
                                  alignment: Alignment.center,
                                  child: IconButton(
                                    onPressed: () async {
                                      String reportUrl = widget
                                          .dataVrificationTwo.oReport?.sUrl ??
                                          '';
                                      if (reportUrl.isNotEmpty) {
                                        Utils.downloadFile(
                                            reportUrl, 'downloaded_report.pdf');
                                      } else {
                                        Fluttertoast.showToast(
                                            msg: 'Report not found');
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.download,
                                      color: Colors.blue,
                                    ),
                                  ),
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
                      // Play icon
                      Expanded(
                        child: Container(
                          width: 370.w, // Set the desired width here
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              // Custom track using a Container
                              Container(
                                height: 20.h, // Height for track size
                                width: 350.w,
                                decoration: BoxDecoration(
                                  color: Colors.lightBlue[50],
                                  // Inactive track color
                                  borderRadius:
                                  BorderRadius.circular(3), // Rounded edges
                                ),
                              ),
                              // Active track overlay
                              Positioned(
                                left: 0,
                                child: Container(
                                  height: 6,
                                  width: (1 / 6) * 350.w,
                                  // Width based on slider value
                                  decoration: BoxDecoration(
                                    color: Colors.blue, // Active track color
                                    borderRadius:
                                    BorderRadius.circular(3), // Rounded edges
                                  ),
                                ),
                              ),
                              // Custom thumb
                              Positioned(
                                left: (1 / 6) * 350.w - 16,
                                // Adjust to center the thumb
                                child: Container(
                                  width: 20.w, // Width of the thumb
                                  height: 20.h, // Height of the thumb
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    // Background color
                                    border:
                                    Border.all(color: Colors.red, width: 1.w),
                                    // Red border
                                    borderRadius: BorderRadius.circular(
                                        16), // Make it circular
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      'assets/images/icons_microscope.svg',
                                      // Path to your SVG image
                                      color: Colors.red, // SVG color
                                      width: 13.w, // Size of the SVG image
                                      height: 13.h,
                                    ),
                                  ),
                                ),
                              ),
                              // Vertical bars on the segments before and after the thumb
                              Positioned.fill(
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: List.generate(7, (index) {
                                    // Show bars only for segments before and after the current value
                                    if (index < 1 || index > 1) {
                                      return Container(
                                        width: 3.w, // Width of the vertical bar
                                        height:
                                        15.h, // Height of the vertical bar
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
                      side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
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
                            borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12)),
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
                        // Add more rows here
                        // ...testStages.asMap().entries.map((entry) {
                        ...widget.dataVrificationTwo.aResultApprovalActionHistory!
                            .asMap()
                            .entries
                            .map((entry) {
                          int index = entry.key;
                          var testStage = entry.value;

                          return TableRow(
                            decoration: BoxDecoration(
                              color: widget.dataVrificationTwo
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  // Align text to the left
                                  children: [
                                    Text(
                                      /* (entry.value.tActionOn != null && entry.value.tActionOn!.isNotEmpty)
                                          ? DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.parse(entry.value.tActionOn!))
                                          */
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

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'Test Under Review',
                          style: TextStyle(color: Colors.black, fontSize: 14.sp),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (widget.dataVrificationTwo.isCultureTest == "1")
                    Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Container(
                        width: 380.w,
                        child: Form(
                          key: _formKey1,
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Table(
                                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                  border: TableBorder.all(color: Colors.transparent, width: 1),
                                  columnWidths: {
                                    0: FixedColumnWidth(85.0.w),
                                    1: FixedColumnWidth(95.0.w),
                                    2: FixedColumnWidth(90.0.w),
                                    3: FixedColumnWidth(90.0.w),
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
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    child: Text(
                                      //'Test Parameters',
                                      'Test Under Review',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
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
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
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
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Reference\nRange',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                        /* Text(
                                        'Reference Range',
                                        style: TextStyle(
                                            color: Colors.black, fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),*/
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // Data Rows with alternating colors
                              //...List.generate(testParameters.length, (index) {
                              // ...List.generate(lstServiceAttachedParameters!.length,
                              ...List.generate(
                                  widget.dataVrificationTwo.aServiceAttachedParameters!.length,
                                      (index) {
                                    AServiceAttachedParameters? aServiceAttachedParameter =
                                    widget.dataVrificationTwo.aServiceAttachedParameters?[index];

                                    if (aServiceAttachedParameter?.iIsPrimary != "1") {
                                      return TableRow(children: [
                                        SizedBox.shrink(),
                                        SizedBox.shrink(),
                                        SizedBox.shrink(),
                                        SizedBox.shrink(),
                                      ]);// skip rendering this row
                                    }
                                    String parameterValue =
                                        aServiceAttachedParameter?.sParameterValue ??
                                            '';
                                    String referenceValue =
                                        aServiceAttachedParameter?.sReference ?? '';

                                    bool isInRange =
                                    isResultInRange(parameterValue, referenceValue);
                                    String name =
                                        aServiceAttachedParameter?.sFieldLabel ?? '';
                                    String unit =
                                        aServiceAttachedParameter?.sParameterUnit ?? '';

                                    String? dropdownvalueUnit;
                                    if (aServiceAttachedParameter != null) {
                                      if (aServiceAttachedParameter.sParameterUnit != null &&
                                          aServiceAttachedParameter.sParameterUnit!.isNotEmpty) {
                                        dropdownvalueUnit = aServiceAttachedParameter.sParameterUnit;
                                      } else if (aServiceAttachedParameter.aAllUnits != null &&
                                          aServiceAttachedParameter.aAllUnits!.isNotEmpty) {
                                        dropdownvalueUnit = aServiceAttachedParameter.aAllUnits!.first;
                                        aServiceAttachedParameter.sParameterUnit = dropdownvalueUnit;
                                      }
                                    }
                                    String? dropdownvalue;
                                    if (aServiceAttachedParameter?.sParameterValue !=
                                        null &&
                                        aServiceAttachedParameter!
                                            .sParameterValue!.isNotEmpty) {
                                      dropdownvalue =
                                          aServiceAttachedParameter?.sParameterValue;
                                    }

                                    print('Row $index:');
                                    print('  Test Parameter: $name');
                                    print('  Reference Range: $referenceValue');
                                    print('  Value: $parameterValue');
                                    print('  Unit: $unit');

                                    // Controller for Reference Range Editing
                                    TextEditingController parameterValueController =
                                    TextEditingController(text: parameterValue);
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
                                              vertical: 10.h, horizontal: 5.w),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(name,
                                                style: TextStyle(fontSize: 10.sp)),
                                          ),
                                        ),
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
                                                      FontWeight.normal,
                                                      fontSize: 10.sp,
                                                    ),
                                                  ),
                                                  value: dropdownvalue,
                                                  icon: const Icon(
                                                      Icons.keyboard_arrow_down),
                                                  underline: Container(),
                                                  // Removes the default underline
                                                  items: aServiceAttachedParameter
                                                      ?.aFieldOptions
                                                      ?.map((String items) {
                                                    return DropdownMenuItem(
                                                      value: items,
                                                      child: Text(
                                                        textAlign:
                                                        TextAlign.center,
                                                        items,
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          //fontWeight: FontWeight.bold,
                                                          fontSize: 10.sp,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                  onChanged: _isButtonClicked
                                                      ? null
                                                      : (String? newValue) {
                                                    setState(() {
                                                      dropdownvalue =
                                                      newValue!;
                                                    });
                                                    aServiceAttachedParameter
                                                        ?.sParameterValue =
                                                        newValue;
                                                  },
                                                )
                                                    :
                                                // Editable TextField for parameter value
                                                TextFormField(
                                                  controller:
                                                  parameterValueController,
                                                  style: TextStyle(
                                                      fontSize: 10.sp,
                                                      fontWeight: isInRange
                                                          ? FontWeight.normal
                                                          : FontWeight.bold),
                                                  readOnly: _isButtonClicked
                                                      ? true
                                                      : false,
                                                  textAlign: TextAlign.center,
                                                  decoration: InputDecoration(
                                                    contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: 8.h,
                                                        horizontal: 12.w),
                                                    isDense: true,
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .green), // Default border color
                                                    ),
                                                    // Focused border color
                                                    focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .green), // Green border on focus
                                                    ),
                                                    // Border color when the field is enabled but not focused
                                                    enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .green), // Green border when not focused
                                                    ),
                                                    // Error border color
                                                    errorBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .red), // Red border for errors
                                                    ),
                                                    // Border color when the field is focused with an error
                                                    focusedErrorBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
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
                                                    isInRange = isResultInRange(
                                                        value, referenceValue);
                                                    aServiceAttachedParameter
                                                        ?.sParameterValue = value;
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
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 0.w),
                                          child: Align(
                                            //alignment: Alignment.centerLeft,
                                            child: aServiceAttachedParameter!
                                                .aAllUnits!.isNotEmpty
                                                ? DropdownButton(
                                              isDense: true,
                                              hint: Text(
                                                "Select",
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: 10.sp,
                                                ),
                                              ),
                                              value: dropdownvalueUnit,
                                              icon: const Icon(
                                                  Icons.keyboard_arrow_down),
                                              underline: Container(),
                                              // Removes the default underline
                                              items: aServiceAttachedParameter
                                                  ?.aAllUnits
                                                  ?.map((String items) {
                                                return DropdownMenuItem(
                                                  value: items,
                                                  child: SizedBox(
                                                    width: 40.w,
                                                    child: Text(
                                                      items,
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        //fontWeight: FontWeight.bold,
                                                        fontSize: 10.sp,
                                                      ),
                                                      softWrap: true,
                                                      overflow:
                                                      TextOverflow.visible,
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
                                            )
                                                : Text(unit,
                                                style: TextStyle(fontSize: 10.sp)),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h, horizontal: 2.w),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                /*Text(
                                            parameterValue,
                                            style: TextStyle(
                                              fontWeight: isInRange ?FontWeight.normal:FontWeight.bold,
                                              fontSize: 10.sp,
                                              color:Colors.black ,
                                            ),
                                          ),

                                           */
                                                Text(referenceValue,
                                                    style: TextStyle(fontSize: 10.sp)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                            ],

                          ),
                        )
                        ),
                      ),
                    ),
                    ),
                  if (widget.dataVrificationTwo.isCultureTest == "1")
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
                          key: _formKey2,
                          child: SingleChildScrollView(
                            controller: _horizontalScrollController,
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: MediaQuery.of(context).size.width,
                              ),
                              child: Table(
                                border: TableBorder(
                                  left: BorderSide(color: Colors.grey.shade200, width: 1),
                                  right: BorderSide(color: Colors.grey.shade200, width: 1),
                                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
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
                                    final allParams = widget.dataVrificationTwo.aServiceAttachedParameters!;
                                    final isCulture = widget.dataVrificationTwo.isCultureTest == "1";
                                    List<AServiceAttachedParameters> filteredParams = [];

                                    if (isCulture) {
                                      if (_selectedButton == 'Growth') {
                                        filteredParams.addAll(
                                          allParams.where((param) => param.iIsPrimary == "0"),
                                        );
                                      }
                                    }

                                    return List.generate(filteredParams.length, (index) {
                                      final aServiceAttachedParameter = filteredParams[index];

                                      String parameterValue = aServiceAttachedParameter.sParameterValue ?? '';
                                      String referenceValue = aServiceAttachedParameter.sReference ?? '';
                                      bool isInRange = isResultInRange(parameterValue, referenceValue);
                                      String name = aServiceAttachedParameter.sFieldLabel ?? '';
                                      String unit = aServiceAttachedParameter.sParameterUnit ?? '';

                                      String? dropdownvalueUnit;
                                      if (aServiceAttachedParameter != null) {
                                        if (aServiceAttachedParameter.sParameterUnit != null &&
                                            aServiceAttachedParameter.sParameterUnit!.isNotEmpty) {
                                          dropdownvalueUnit = aServiceAttachedParameter.sParameterUnit;
                                        } else if (aServiceAttachedParameter.aAllUnits != null &&
                                            aServiceAttachedParameter.aAllUnits!.isNotEmpty) {
                                          dropdownvalueUnit = aServiceAttachedParameter.aAllUnits!.first;
                                          aServiceAttachedParameter.sParameterUnit = dropdownvalueUnit;
                                        }
                                      }

                                      String? dropdownvalue = aServiceAttachedParameter.sParameterValue?.isNotEmpty == true
                                          ? aServiceAttachedParameter.sParameterValue
                                          : null;
                                      String? dropdownSecondaryValue = aServiceAttachedParameter.sParameterSecondaryValue;


                                      TextEditingController parameterValueController =
                                      TextEditingController(text: parameterValue);

                                      return TableRow(
                                        decoration: BoxDecoration(
                                          color: index % 2 == 0 ? Colors.white : Colors.pink[50],
                                        ),
                                        children: [
                                          // Test Name
                                          Padding(
                                            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(name, style: TextStyle(fontSize: 10.sp)),
                                            ),
                                          ),

                                          // Result
                                          Padding(
                                            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 0.w),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  aServiceAttachedParameter?.iFieldTypeID=='5'?
                                                  Align(
                                                    alignment: Alignment.center,
                                                    child: DropdownButton(
                                                      isDense: true,
                                                      hint: Text(
                                                        "Select",
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontWeight: FontWeight.normal,
                                                          fontSize: 9.sp,
                                                        ),
                                                      ),
                                                      value: dropdownvalue,
                                                      icon: const Icon(Icons.keyboard_arrow_down),
                                                      underline: Container(),
                                                      // Removes the default underline
                                                      items: aServiceAttachedParameter?.aFieldOptions?.map((String items) {
                                                        return DropdownMenuItem(
                                                          value: items,
                                                          child: SizedBox(
                                                            width: 40.w,
                                                            child: Text(
                                                              textAlign: TextAlign.center,
                                                              items,
                                                              style: TextStyle(
                                                                color: Colors.black,
                                                                //fontWeight: FontWeight.bold,
                                                                fontSize: 9.sp,
                                                              ),
                                                              softWrap: true,
                                                              overflow: TextOverflow.visible,
                                                            ),
                                                          ),
                                                        );
                                                      }).toList(),
                                                      onChanged: _isButtonClicked?null:(String? newValue) {
                                                        setState(() {
                                                          dropdownvalue = newValue!;
                                                        });
                                                        aServiceAttachedParameter?.sParameterValue = newValue;
                                                      },
                                                    ),
                                                  ):
                                                  // Editable TextField for parameter value
                                                  TextFormField(
                                                    controller: parameterValueController,
                                                    style: TextStyle(fontSize: 10.sp,fontWeight:isInRange?FontWeight.normal: FontWeight.bold
                                                    ),
                                                    readOnly:_isButtonClicked?true:false,
                                                    textAlign: TextAlign.center,
                                                    decoration: InputDecoration(
                                                      contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                                                      isDense: true,
                                                      border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Colors.green), // Default border color
                                                      ),
                                                      // Focused border color
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Colors.green), // Green border on focus
                                                      ),
                                                      // Border color when the field is enabled but not focused
                                                      enabledBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Colors.green), // Green border when not focused
                                                      ),
                                                      // Error border color
                                                      errorBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Colors.red), // Red border for errors
                                                      ),
                                                      // Border color when the field is focused with an error
                                                      focusedErrorBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Colors.red), // Red border on error
                                                      ),
                                                    ),
                                                    onChanged: (value) {
                                                      isInRange =
                                                          isResultInRange(value, referenceValue);
                                                      aServiceAttachedParameter?.sParameterValue = value;
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          // Unit
                                          Padding(
                                            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 0.w),
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: aServiceAttachedParameter.aAllUnits!.isNotEmpty
                                                  ? DropdownButton(
                                                isDense: true,
                                                value: dropdownvalueUnit,
                                                icon: const Icon(Icons.keyboard_arrow_down),
                                                underline: Container(),
                                                items: aServiceAttachedParameter.aAllUnits!.map((String items) {
                                                  return DropdownMenuItem(
                                                    value: items,
                                                    child: SizedBox(
                                                      width: 40.w,
                                                      child: Text(items,
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(fontSize: 10.sp)),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: _isButtonClicked
                                                    ? null
                                                    : (String? newValue) {
                                                  setState(() {
                                                    dropdownvalueUnit = newValue!;
                                                  });
                                                  aServiceAttachedParameter.sParameterUnit = newValue;
                                                },
                                              )
                                                  : Text(unit, style: TextStyle(fontSize: 10.sp)),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 1.w),
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: (aServiceAttachedParameter.iHasSecondaryValue == "1" &&
                                                  aServiceAttachedParameter.sSecondaryFieldTypeName == "Select Box")
                                                  ? DropdownButton<String>(
                                                isDense: true,
                                                value: (dropdownSecondaryValue != null && dropdownSecondaryValue!.isNotEmpty)
                                                    ? dropdownSecondaryValue
                                                    : null,
                                                icon: const Icon(Icons.keyboard_arrow_down),
                                                underline: Container(), // removes default underline like the unit dropdown
                                                items: aServiceAttachedParameter.aSecondaryParamFieldOptions!
                                                    .map((String option) {
                                                  return DropdownMenuItem<String>(
                                                    value: option,
                                                    child: SizedBox(
                                                      width: 50.w, // match width feel with other dropdowns
                                                      child: Text(
                                                        option,
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(fontSize: 9.sp),
                                                        softWrap: true,
                                                        overflow: TextOverflow.visible,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: _isButtonClicked
                                                    ? null
                                                    : (String? newValue) {
                                                  setState(() {
                                                    dropdownSecondaryValue = newValue;
                                                  });
                                                  aServiceAttachedParameter.sParameterSecondaryValue = newValue;
                                                },
                                              )
                                                  : const SizedBox.shrink(),
                                            ),
                                          ),
                                          // Reference
                                          Padding(
                                            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 5.w),
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(referenceValue, style: TextStyle(fontSize: 10.sp)),
                                            ),
                                          ),

                                        ],
                                      );
                                    });
                                  }(),
                                ],
                              ),
                            ),
                          )
                      ),
                    ),
                  ),
                  if (widget.dataVrificationTwo.isCultureTest == "0")
                    Card(
                      elevation: 2,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      shadowColor: Color(0xFFD3D3D3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: new BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Container(
                        width: 380.w,
                        child: Form(
                          key: _formKey,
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
                              0: FixedColumnWidth(85.0.w),
                              1: FixedColumnWidth(96.0.w),
                              2: FixedColumnWidth(90.0.w),
                              3: FixedColumnWidth(94.0.w),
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
                                    padding: EdgeInsets.symmetric(vertical: 12.h),
                                    child: Text(
                                      //'Test Parameters',
                                      'Test Under Review',
                                      style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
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
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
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
                                    padding: EdgeInsets.symmetric(vertical: 10.h),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Reference\nRange',
                                          style: TextStyle(
                                              color: Colors.blue.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                        /* Text(
                                        'Reference Range',
                                        style: TextStyle(
                                            color: Colors.black, fontSize: 10.sp),
                                        textAlign: TextAlign.center,
                                      ),*/
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // Data Rows with alternating colors
                              //...List.generate(testParameters.length, (index) {
                              // ...List.generate(lstServiceAttachedParameters!.length,
                              ...List.generate(
                                  widget.dataVrificationTwo
                                      .aServiceAttachedParameters!.length, (index) {
                                final String currentServiceId = widget.dataVrificationTwo.iTestID ?? '';
                                AServiceAttachedParameters?
                                aServiceAttachedParameter = widget
                                    .dataVrificationTwo
                                    .aServiceAttachedParameters?[index];
                                final bool isFormulaOutput =
                                _isFormulaOutputParam(currentServiceId, aServiceAttachedParameter!);

                                // Use cached controller (this is the key change)
                                final TextEditingController parameterValueController =
                                _getParamValueController(aServiceAttachedParameter!);
                                String parameterValue =
                                    aServiceAttachedParameter?.sParameterValue ??
                                        '';
                                String referenceValue =
                                    aServiceAttachedParameter?.sReference ?? '';
                                bool isInRange =
                                isResultInRange(parameterValue, referenceValue);
                                String name =
                                    aServiceAttachedParameter?.sFieldLabel ?? '';
                                String unit =
                                    aServiceAttachedParameter?.sParameterUnit ?? '';
                                String? dropdownvalueUnit;
                                if (aServiceAttachedParameter != null) {
                                  if (aServiceAttachedParameter.sParameterUnit != null &&
                                      aServiceAttachedParameter.sParameterUnit!.isNotEmpty) {
                                    dropdownvalueUnit = aServiceAttachedParameter.sParameterUnit;
                                  } else if (aServiceAttachedParameter.aAllUnits != null &&
                                      aServiceAttachedParameter.aAllUnits!.isNotEmpty) {
                                    dropdownvalueUnit = aServiceAttachedParameter.aAllUnits!.first;
                                    aServiceAttachedParameter.sParameterUnit = dropdownvalueUnit;
                                  }
                                }
                                String? dropdownvalue;
                                if (aServiceAttachedParameter?.sParameterValue !=
                                    null &&
                                    aServiceAttachedParameter!
                                        .sParameterValue!.isNotEmpty) {
                                  dropdownvalue =
                                      aServiceAttachedParameter?.sParameterValue;
                                }

                                print('Row $index:');
                                print('  Test Parameter: $name');
                                print('  Reference Range: $referenceValue');
                                print('  Value: $parameterValue');
                                print('  Unit: $unit');

                                // Controller for Reference Range Editing
                                // TextEditingController parameterValueController =
                                // TextEditingController(text: parameterValue);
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
                                          vertical: 10.h, horizontal: 5.w),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(name,
                                            style: TextStyle(fontSize: 10.sp)),
                                      ),
                                    ),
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
                                                  FontWeight.normal,
                                                  fontSize: 10.sp,
                                                ),
                                              ),
                                              value: dropdownvalue,
                                              icon: const Icon(
                                                  Icons.keyboard_arrow_down),
                                              underline: Container(),
                                              // Removes the default underline
                                              items: aServiceAttachedParameter
                                                  ?.aFieldOptions
                                                  ?.map((String items) {
                                                return DropdownMenuItem(
                                                  value: items,
                                                  child: Text(
                                                    textAlign:
                                                    TextAlign.center,
                                                    items,
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      //fontWeight: FontWeight.bold,
                                                      fontSize: 10.sp,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _isButtonClicked
                                                  ? null
                                                  : (String? newValue) {
                                                setState(() {
                                                  dropdownvalue =
                                                  newValue!;
                                                });
                                                aServiceAttachedParameter
                                                    ?.sParameterValue =
                                                    newValue;
                                                _recalculateOutputsForService(currentServiceId);

                                              },
                                            )
                                                :
                                            // Editable TextField for parameter value
                                            TextFormField(
                                              controller:
                                              parameterValueController,
                                              style: TextStyle(
                                                  fontSize: 10.sp,
                                                  fontWeight: isInRange
                                                      ? FontWeight.normal
                                                      : FontWeight.bold),
                                              readOnly: _isButtonClicked || isFormulaOutput,
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                filled: isFormulaOutput,
                                                fillColor: isFormulaOutput ? Colors.grey[200] : null,
                                                contentPadding:
                                                EdgeInsets.symmetric(
                                                    vertical: 8.h,
                                                    horizontal: 12.w),
                                                isDense: true,
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      8.0),
                                                  borderSide: BorderSide(
                                                      color: isFormulaOutput ? Colors.grey.shade600 : Colors
                                                          .green), // Default border color
                                                ),
                                                // Focused border color
                                                focusedBorder:
                                                OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      8.0),
                                                  borderSide: BorderSide(
                                                      color: isFormulaOutput ? Colors.grey.shade600 : Colors
                                                          .green), // Green border on focus
                                                ),
                                                // Border color when the field is enabled but not focused
                                                enabledBorder:
                                                OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      8.0),
                                                  borderSide: BorderSide(
                                                      color: isFormulaOutput ? Colors.grey.shade400 : Colors
                                                          .green), // Green border when not focused
                                                ),
                                                // Error border color
                                                errorBorder:
                                                OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      8.0),
                                                  borderSide: BorderSide(
                                                      color: Colors
                                                          .red), // Red border for errors
                                                ),
                                                // Border color when the field is focused with an error
                                                focusedErrorBorder:
                                                OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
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
                                              onChanged: isFormulaOutput
                                                  ? null
                                                  : (value) {
                                                isInRange = isResultInRange(
                                                    value, referenceValue);
                                                aServiceAttachedParameter
                                                    ?.sParameterValue = value;
                                                _recalculateOutputsForService(currentServiceId);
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
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 0.w),
                                      child: Align(
                                        //alignment: Alignment.centerLeft,
                                        child: aServiceAttachedParameter!
                                            .aAllUnits!.isNotEmpty
                                            ? DropdownButton(
                                          isDense: true,
                                          hint: Text(
                                            "Select",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.normal,
                                              fontSize: 10.sp,
                                            ),
                                          ),
                                          value: dropdownvalueUnit,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          underline: Container(),
                                          // Removes the default underline
                                          items: aServiceAttachedParameter
                                              ?.aAllUnits
                                              ?.map((String items) {
                                            return DropdownMenuItem(
                                              value: items,
                                              child: SizedBox(
                                                width: 40.w,
                                                child: Text(
                                                  items,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    //fontWeight: FontWeight.bold,
                                                    fontSize: 10.sp,
                                                  ),
                                                  softWrap: true,
                                                  overflow:
                                                  TextOverflow.visible,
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
                                            _recalculateOutputsForService(currentServiceId);
                                          },
                                        )
                                            : Text(unit,
                                            style: TextStyle(fontSize: 10.sp)),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10.h, horizontal: 2.w),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            /*Text(
                                            parameterValue,
                                            style: TextStyle(
                                              fontWeight: isInRange ?FontWeight.normal:FontWeight.bold,
                                              fontSize: 10.sp,
                                              color:Colors.black ,
                                            ),
                                          ),

                                           */
                                            Text(referenceValue,
                                                style: TextStyle(fontSize: 10.sp)),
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
                  if (widget.dataVrificationTwo.isCultureTest == "0") ...[
                    editableContainer(label: "Interpretation", controller: _interpretationController),
                    editableContainer(label: "Notes", controller: _notesController),
                  ] else if (_selectedButton == 'Growth') ...[
                    editableContainer(label: "Interpretation", controller: _interpretationController),
                    editableContainer(label: "Notes", controller: _notesController),
                    editableContainer(label: "Comments", controller: _commentsController),
                    editableContainer(label: "Method", controller: _methodsController),
                    editableContainer(label: "Technology", controller: _technologyController),
                    editableContainer(label: "Principle", controller: _principleController),
                    editableContainer(label: "Cultural Findings", controller: _culturalFindingsController),
                  ] else if (_selectedButton == 'No Growth') ...[
                    editableContainer(label: "Cultural Findings", controller: _culturalFindingsController),
                  ],
                  SizedBox(height: 10.h),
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
                            _addLabParameters();
                          },
                          child: Center(
                            child: Text(
                              'Save Data',
                              style:
                              TextStyle(color: Colors.white, fontSize: 10.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 10.h), // Space below the table

                  if (!_isButtonClicked)
                    Container(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Row for the Verify label and Dropdown
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Verify:',
                                style: TextStyle(
                                    fontSize: 11.sp, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 10.w),
                              // Space between label and dropdown
                              DropdownButton<String>(
                                value: verificationStatus,
                                hint: Text('Select Verification Status',
                                    style: TextStyle(fontSize: 11.sp)),
                                onChanged: (String? newValue) {
                                  setState(() {
                                    verificationStatus =
                                        newValue; // Update verificationStatus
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
                                // Space between label and dropdown

                                DropdownButton<WorkflowOptions>(
                                  value: selectedWorkflowOption,
                                  /*hint: Text('Select Workflow Status:',
                                      style: TextStyle(fontSize: 11.sp)),*/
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
                              // Space between image and text field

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
                                      borderRadius: BorderRadius.circular(20.0),
                                      borderSide: BorderSide(
                                          width: 1, color: Colors.pink),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20.0),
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
                              // Space between text field and button
                              // Elevated Button for approving result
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
                                  // Make the container material transparent
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    // Ensure the ripple effect is also rounded
                                    onTap: _saveDetails,
                                    // Action when tapped
                                    child: Center(
                                      child: Text(
                                        'Save Review Result',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 10.sp),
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

                  if (_isButtonClicked)
                    Column(
                      children: [
                        SvgPicture.asset(
                          'assets/images/icons_microscope.svg',
                          // Replace with your SVG asset path
                          width: 30.w, // Adjust the width as needed
                          height: 30.h, // Adjust the height as needed
                          color: Colors.green, // Optional: change color
                        ),
                        SizedBox(height: 8.h), // Space between the image and text
                        Text(
                          'Sample Test Review Completed',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.0), // Space between text and back icon
                        /*
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.blue),
                          // Back icon
                          onPressed: () {
                            Navigator.of(context).pop(1);
                          },
                        ),

                         */
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(1);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue, // Button color
                            padding: EdgeInsets.symmetric(
                                horizontal: 16.w, vertical: 8.h),
                          ),
                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min, // Size to fit the content
                            children: [
                              Icon(
                                Icons.arrow_back, // Arrow icon
                                color: Colors.white,
                                size: 16.sp, // Adjust icon size as needed
                              ),
                              SizedBox(width: 4.w), // Space between text and icon
                              Text(
                                'Go Back',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveDetail() async {
    bool hasGrowthParameters = false;
    if (_selectedButton == 'Growth') {
      final allParams =
      widget.dataVrificationTwo.aServiceAttachedParameters!;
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

    final apiInterpretation = widget.dataVrificationTwo.aInterpretation;
    final apiNotes = widget.dataVrificationTwo.aNotes;
    final apiComments = widget.dataVrificationTwo.aComments;
    final apiCultureExtras = widget.dataVrificationTwo.aCultureTestExtras;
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
    List<Map<String, dynamic>> labParameters =
    widget.dataVrificationTwo.aServiceAttachedParameters!.map((parameter) {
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
      "iPatientID": widget.dataVrificationTwo.iPatientID ?? '',
      "schedule_id": widget.dataVrificationTwo.scheduleId ?? '',
      "iGrowth": iGrowthValue,
      "iIsCultureTest": widget.dataVrificationTwo.isCultureTest?.toString() ?? "",
      "iTestID": widget.dataVrificationTwo.iTestID ?? '',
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
    String jsonRequestBody = jsonEncode(requestBody);
    print("🔸REQUEST DATA 🔸");
    printFullJson(requestBody);
    print('reque:$requestBody');

    if (await Utils.isConnected()) {
      _onLoading();
      try {
        final url = 'https://api.medixcel.in/api/v6/app/test-verification';

        // Create the request body

        // Make the POST request
        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken', // Replace with your token
          },
          body: jsonRequestBody,
        );

        // Handle the response
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          SubmitTestVerification Response =
          SubmitTestVerification.fromJson(jsonResponse);

          Utils.showToastMessage(Response.message ?? '');

          if (Response.success == true) {
            setState(() {
              _isButtonClicked = true; // Update state to show the Column
            });
            // _clearFormFields();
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
        _onLoading();

        await LevelOneSaveRequestTable.initializeDatabase();

        String details = jsonEncode(widget.dataVrificationTwo);

        Map<String, dynamic> data = {
          'schedule_id': widget.dataVrificationTwo.scheduleId,
          'user_id': userId,
          'data': details,
          'request': jsonRequestBody,
          'isactive': '1',
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        // Check if a record with the same user_id, from_date, and to_date already exists
        bool recordExists = await LevelOneSaveRequestTable.checkExistence(
            "schedule_id= ? AND user_id = ? AND isactive=?",
            [widget.dataVrificationTwo.scheduleId, data['user_id'], 1]);

        print('recordExists $recordExists');

        if (recordExists) {
          /* // If record exists, update the isactive field to 0
          Map<String, dynamic> updatedData = {
            'isactive': '0', // Set isactive to 0 for existing records
          };

          */

          int result = await LevelOneSaveRequestTable.update(
              data,
              "schedule_id= ? AND user_id = ? AND isactive=?",
              [widget.dataVrificationTwo.scheduleId, data['user_id'], 1]);

          // int resultInsert = await LevelOneSaveRequestTable.insert(data);

          print("Updated record, rows affected: $result");
          // print("Insert record, rows affected: $resultInsert");

          if (result > 0) {
            setState(() {
              _isButtonClicked = true; // Update state to show the Column
            });
          }
        } else {
          // If record doesn't exist, insert the new record
          int result = await LevelOneSaveRequestTable.insert(data);
          print("Inserted new record, rows affected: $result");

          if (result > 0) {
            setState(() {
              _isButtonClicked = true; // Update state to show the Column
            });
          }
        }

        List<Map<String, dynamic>> results =
        await LevelOneSaveRequestTable.fetchRecords(
          'isactive = ?',
          ['1'],
        );

        if (results.isNotEmpty) {
          // Loop through the results and print to the console
          for (var row in results) {
            print('Data LevelOneSaveRequestTable');
            print('User: ${row['user_id']}, '
                'Schedule:${row['schedule_id']}, '
                'Request:${row['request']}');
            print('Data: ${row['data']}, '
                'IsActive: ${row['isactive']}, '
                'CreatedBy: ${row['created_by']},'
                'CreatedDt: ${row['created_dt']}');
          }
        } else {
          print('No active requests found.');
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
