/// success : true
/// message : "Lab configurations retrieved successfully"
/// data : {"id":970,"clinic_id":1,"no_of_levels":2,"allow_direct_l2_verification":"Yes","sample_collection_configuration":1,"email_on_workorder_creation":0,"email_on_report_creation":0,"enable_customised_dashboard":1,"enale_bulk_mode_lpw":1,"primary_staff_for_direct_l2":14,"signature_in_report":"Yes","hide_sign_or_only_sign_img":0,"report_entity_heading":2,"bypass_verification":1,"show_qr_in_report":1,"signature_on_each_page":"Yes","added_on":"2025-06-19 14:22:37","added_by":8,"status":1,"primary_user_id_for_direct_l2":14}

class LabparameterResponce {
  LabparameterResponce({
      bool? success, 
      String? message, 
      Data? data,}){
    _success = success;
    _message = message;
    _data = data;
}

  LabparameterResponce.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  bool? _success;
  String? _message;
  Data? _data;
LabparameterResponce copyWith({  bool? success,
  String? message,
  Data? data,
}) => LabparameterResponce(  success: success ?? _success,
  message: message ?? _message,
  data: data ?? _data,
);
  bool? get success => _success;
  String? get message => _message;
  Data? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }

}

/// id : 970
/// clinic_id : 1
/// no_of_levels : 2
/// allow_direct_l2_verification : "Yes"
/// sample_collection_configuration : 1
/// email_on_workorder_creation : 0
/// email_on_report_creation : 0
/// enable_customised_dashboard : 1
/// enale_bulk_mode_lpw : 1
/// primary_staff_for_direct_l2 : 14
/// signature_in_report : "Yes"
/// hide_sign_or_only_sign_img : 0
/// report_entity_heading : 2
/// bypass_verification : 1
/// show_qr_in_report : 1
/// signature_on_each_page : "Yes"
/// added_on : "2025-06-19 14:22:37"
/// added_by : 8
/// status : 1
/// primary_user_id_for_direct_l2 : 14

class Data {
  Data({
      num? id, 
      num? clinicId, 
      num? noOfLevels, 
      String? allowDirectL2Verification, 
      num? sampleCollectionConfiguration, 
      num? emailOnWorkorderCreation, 
      num? emailOnReportCreation, 
      num? enableCustomisedDashboard, 
      num? enaleBulkModeLpw, 
      num? primaryStaffForDirectL2, 
      String? signatureInReport, 
      num? hideSignOrOnlySignImg, 
      num? reportEntityHeading, 
      num? bypassVerification, 
      num? showQrInReport, 
      String? signatureOnEachPage, 
      String? addedOn, 
      num? addedBy, 
      num? status, 
      num? primaryUserIdForDirectL2,}){
    _id = id;
    _clinicId = clinicId;
    _noOfLevels = noOfLevels;
    _allowDirectL2Verification = allowDirectL2Verification;
    _sampleCollectionConfiguration = sampleCollectionConfiguration;
    _emailOnWorkorderCreation = emailOnWorkorderCreation;
    _emailOnReportCreation = emailOnReportCreation;
    _enableCustomisedDashboard = enableCustomisedDashboard;
    _enaleBulkModeLpw = enaleBulkModeLpw;
    _primaryStaffForDirectL2 = primaryStaffForDirectL2;
    _signatureInReport = signatureInReport;
    _hideSignOrOnlySignImg = hideSignOrOnlySignImg;
    _reportEntityHeading = reportEntityHeading;
    _bypassVerification = bypassVerification;
    _showQrInReport = showQrInReport;
    _signatureOnEachPage = signatureOnEachPage;
    _addedOn = addedOn;
    _addedBy = addedBy;
    _status = status;
    _primaryUserIdForDirectL2 = primaryUserIdForDirectL2;
}

  Data.fromJson(dynamic json) {
    _id = json['id'];
    _clinicId = json['clinic_id'];
    _noOfLevels = json['no_of_levels'];
    _allowDirectL2Verification = json['allow_direct_l2_verification'];
    _sampleCollectionConfiguration = json['sample_collection_configuration'];
    _emailOnWorkorderCreation = json['email_on_workorder_creation'];
    _emailOnReportCreation = json['email_on_report_creation'];
    _enableCustomisedDashboard = json['enable_customised_dashboard'];
    _enaleBulkModeLpw = json['enale_bulk_mode_lpw'];
    _primaryStaffForDirectL2 = json['primary_staff_for_direct_l2'];
    _signatureInReport = json['signature_in_report'];
    _hideSignOrOnlySignImg = json['hide_sign_or_only_sign_img'];
    _reportEntityHeading = json['report_entity_heading'];
    _bypassVerification = json['bypass_verification'];
    _showQrInReport = json['show_qr_in_report'];
    _signatureOnEachPage = json['signature_on_each_page'];
    _addedOn = json['added_on'];
    _addedBy = json['added_by'];
    _status = json['status'];
    _primaryUserIdForDirectL2 = json['primary_user_id_for_direct_l2'];
  }
  num? _id;
  num? _clinicId;
  num? _noOfLevels;
  String? _allowDirectL2Verification;
  num? _sampleCollectionConfiguration;
  num? _emailOnWorkorderCreation;
  num? _emailOnReportCreation;
  num? _enableCustomisedDashboard;
  num? _enaleBulkModeLpw;
  num? _primaryStaffForDirectL2;
  String? _signatureInReport;
  num? _hideSignOrOnlySignImg;
  num? _reportEntityHeading;
  num? _bypassVerification;
  num? _showQrInReport;
  String? _signatureOnEachPage;
  String? _addedOn;
  num? _addedBy;
  num? _status;
  num? _primaryUserIdForDirectL2;
Data copyWith({  num? id,
  num? clinicId,
  num? noOfLevels,
  String? allowDirectL2Verification,
  num? sampleCollectionConfiguration,
  num? emailOnWorkorderCreation,
  num? emailOnReportCreation,
  num? enableCustomisedDashboard,
  num? enaleBulkModeLpw,
  num? primaryStaffForDirectL2,
  String? signatureInReport,
  num? hideSignOrOnlySignImg,
  num? reportEntityHeading,
  num? bypassVerification,
  num? showQrInReport,
  String? signatureOnEachPage,
  String? addedOn,
  num? addedBy,
  num? status,
  num? primaryUserIdForDirectL2,
}) => Data(  id: id ?? _id,
  clinicId: clinicId ?? _clinicId,
  noOfLevels: noOfLevels ?? _noOfLevels,
  allowDirectL2Verification: allowDirectL2Verification ?? _allowDirectL2Verification,
  sampleCollectionConfiguration: sampleCollectionConfiguration ?? _sampleCollectionConfiguration,
  emailOnWorkorderCreation: emailOnWorkorderCreation ?? _emailOnWorkorderCreation,
  emailOnReportCreation: emailOnReportCreation ?? _emailOnReportCreation,
  enableCustomisedDashboard: enableCustomisedDashboard ?? _enableCustomisedDashboard,
  enaleBulkModeLpw: enaleBulkModeLpw ?? _enaleBulkModeLpw,
  primaryStaffForDirectL2: primaryStaffForDirectL2 ?? _primaryStaffForDirectL2,
  signatureInReport: signatureInReport ?? _signatureInReport,
  hideSignOrOnlySignImg: hideSignOrOnlySignImg ?? _hideSignOrOnlySignImg,
  reportEntityHeading: reportEntityHeading ?? _reportEntityHeading,
  bypassVerification: bypassVerification ?? _bypassVerification,
  showQrInReport: showQrInReport ?? _showQrInReport,
  signatureOnEachPage: signatureOnEachPage ?? _signatureOnEachPage,
  addedOn: addedOn ?? _addedOn,
  addedBy: addedBy ?? _addedBy,
  status: status ?? _status,
  primaryUserIdForDirectL2: primaryUserIdForDirectL2 ?? _primaryUserIdForDirectL2,
);
  num? get id => _id;
  num? get clinicId => _clinicId;
  num? get noOfLevels => _noOfLevels;
  String? get allowDirectL2Verification => _allowDirectL2Verification;
  num? get sampleCollectionConfiguration => _sampleCollectionConfiguration;
  num? get emailOnWorkorderCreation => _emailOnWorkorderCreation;
  num? get emailOnReportCreation => _emailOnReportCreation;
  num? get enableCustomisedDashboard => _enableCustomisedDashboard;
  num? get enaleBulkModeLpw => _enaleBulkModeLpw;
  num? get primaryStaffForDirectL2 => _primaryStaffForDirectL2;
  String? get signatureInReport => _signatureInReport;
  num? get hideSignOrOnlySignImg => _hideSignOrOnlySignImg;
  num? get reportEntityHeading => _reportEntityHeading;
  num? get bypassVerification => _bypassVerification;
  num? get showQrInReport => _showQrInReport;
  String? get signatureOnEachPage => _signatureOnEachPage;
  String? get addedOn => _addedOn;
  num? get addedBy => _addedBy;
  num? get status => _status;
  num? get primaryUserIdForDirectL2 => _primaryUserIdForDirectL2;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['clinic_id'] = _clinicId;
    map['no_of_levels'] = _noOfLevels;
    map['allow_direct_l2_verification'] = _allowDirectL2Verification;
    map['sample_collection_configuration'] = _sampleCollectionConfiguration;
    map['email_on_workorder_creation'] = _emailOnWorkorderCreation;
    map['email_on_report_creation'] = _emailOnReportCreation;
    map['enable_customised_dashboard'] = _enableCustomisedDashboard;
    map['enale_bulk_mode_lpw'] = _enaleBulkModeLpw;
    map['primary_staff_for_direct_l2'] = _primaryStaffForDirectL2;
    map['signature_in_report'] = _signatureInReport;
    map['hide_sign_or_only_sign_img'] = _hideSignOrOnlySignImg;
    map['report_entity_heading'] = _reportEntityHeading;
    map['bypass_verification'] = _bypassVerification;
    map['show_qr_in_report'] = _showQrInReport;
    map['signature_on_each_page'] = _signatureOnEachPage;
    map['added_on'] = _addedOn;
    map['added_by'] = _addedBy;
    map['status'] = _status;
    map['primary_user_id_for_direct_l2'] = _primaryUserIdForDirectL2;
    return map;
  }

}