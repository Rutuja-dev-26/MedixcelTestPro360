/// success : true
/// data : [{"schedule_id":"65","schedule_date":"2024-09-14","iSampleToBeCollectedAt":"1","iPatientID":"49","sPatientName":"Sneha Rohan Zagade","sPatientNo":"P10000002","iTestID":"26","sTestCode":"PT0026","sTestName":"Lipid profile","sTestNo":"TP2409100001","sStatus":"Report Created","iStatusID":"10","aStatusDetails":{"bLabResultApproved":true,"bHasPendingRequest":false,"iLastLevelVerified":2,"iActiveVerificationRequestID":79},"iVerificationLevels":"2","bAllowDirectLevel2Verification":true,"aServiceAttachedParameters":[{"iParameterID":"32","iFieldTypeID":"1","sFieldLabel":"Serum Cholesterol","sFieldName":"FD-00032","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"100 - 220"},{"iParameterID":"33","iFieldTypeID":"1","sFieldLabel":"SerumTriglycerides","sFieldName":"FD-00033","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"80 - 200"},{"iParameterID":"3","iFieldTypeID":"1","sFieldLabel":"HDL Cholesterol","sFieldName":"FD-00003","sParameterValue":"8","sParameterUnit":"mg/dL","iAddedBy":"Neha LabTechnician","sReference":"30-70"},{"iParameterID":"35","iFieldTypeID":"1","sFieldLabel":"LDL Cholesterol","sFieldName":"FD-00035","sParameterValue":"5","sParameterUnit":"mg/dl","iAddedBy":"Neha LabTechnician","sReference":"100 - 140"},{"iParameterID":"36","iFieldTypeID":"1","sFieldLabel":"VLDL Cholesterol","sFieldName":"FD-00036","sParameterValue":"5","sParameterUnit":"mg/dl","iAddedBy":"Neha LabTechnician","sReference":"20 - 40"},{"iParameterID":"37","iFieldTypeID":"1","sFieldLabel":"LDLC/HDLC RATIO","sFieldName":"FD-00037","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"2.5 - 3.5"},{"iParameterID":"142","iFieldTypeID":"1","sFieldLabel":"Total Cholesterol / HDL RATIO","sFieldName":"FD-00142","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":""}],"aResultApprovalActionHistory":[{"iVerificationRequestId":"79","action":true,"tActionOn":"2024-09-14 09:15:59","iUserID":"6","sName":"Neha LabTechnician","sVerificationRemarks":"","iVerificationLevelLabel":"Level 1","sActionText":"Accepted","bIsFulfilled":true,"bIsSuccessful":true,"dRequestedDate":"2024-09-14"},{"iVerificationRequestId":"79","action":true,"tActionOn":"2024-09-14 09:17:20","iUserID":"8","sName":"Saina LabManager","sVerificationRemarks":"","iVerificationLevelLabel":"Level 2","sActionText":"Accepted","bIsFulfilled":true,"bIsSuccessful":true,"dRequestedDate":"2024-09-14"}],"oSampleData":[{"iSampleTypeID":"1","iTestID":"26","sTestName":"Lipid profile","sSampleType":"Serum","iSampleCollectionInstanceID":"40","iSampleRequestID":"171","iSampleNo":"24091410001","dCollectionDatetime":"2024-09-14 09:11:00","iSampleToBeCollectedAt":"1","aSamplesImages":[],"bIsCollected":"1"}]},null]
/// recordsTotal : 1

class VerificationLeveltwoDetails {
  VerificationLeveltwoDetails({
      bool? success, 
      List<DataVerificationTwo>? data,
      num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
}

  VerificationLeveltwoDetails.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataVerificationTwo.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<DataVerificationTwo>? _data;
  num? _recordsTotal;
VerificationLeveltwoDetails copyWith({  bool? success,
  List<DataVerificationTwo>? data,
  num? recordsTotal,
}) => VerificationLeveltwoDetails(  success: success ?? _success,
  data: data ?? _data,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  bool? get success => _success;
  List<DataVerificationTwo>? get data => _data;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }

}

/// schedule_id : "65"
/// schedule_date : "2024-09-14"
/// iSampleToBeCollectedAt : "1"
/// iPatientID : "49"
/// sPatientName : "Sneha Rohan Zagade"
/// sPatientNo : "P10000002"
/// iTestID : "26"
/// sTestCode : "PT0026"
/// sTestName : "Lipid profile"
/// sTestNo : "TP2409100001"
/// sStatus : "Report Created"
/// iStatusID : "10"
/// aStatusDetails : {"bLabResultApproved":true,"bHasPendingRequest":false,"iLastLevelVerified":2,"iActiveVerificationRequestID":79}
/// iVerificationLevels : "2"
/// bAllowDirectLevel2Verification : true
/// aServiceAttachedParameters : [{"iParameterID":"32","iFieldTypeID":"1","sFieldLabel":"Serum Cholesterol","sFieldName":"FD-00032","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"100 - 220"},{"iParameterID":"33","iFieldTypeID":"1","sFieldLabel":"SerumTriglycerides","sFieldName":"FD-00033","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"80 - 200"},{"iParameterID":"3","iFieldTypeID":"1","sFieldLabel":"HDL Cholesterol","sFieldName":"FD-00003","sParameterValue":"8","sParameterUnit":"mg/dL","iAddedBy":"Neha LabTechnician","sReference":"30-70"},{"iParameterID":"35","iFieldTypeID":"1","sFieldLabel":"LDL Cholesterol","sFieldName":"FD-00035","sParameterValue":"5","sParameterUnit":"mg/dl","iAddedBy":"Neha LabTechnician","sReference":"100 - 140"},{"iParameterID":"36","iFieldTypeID":"1","sFieldLabel":"VLDL Cholesterol","sFieldName":"FD-00036","sParameterValue":"5","sParameterUnit":"mg/dl","iAddedBy":"Neha LabTechnician","sReference":"20 - 40"},{"iParameterID":"37","iFieldTypeID":"1","sFieldLabel":"LDLC/HDLC RATIO","sFieldName":"FD-00037","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":"2.5 - 3.5"},{"iParameterID":"142","iFieldTypeID":"1","sFieldLabel":"Total Cholesterol / HDL RATIO","sFieldName":"FD-00142","sParameterValue":"","sParameterUnit":"","iAddedBy":"","sReference":""}]
/// aResultApprovalActionHistory : [{"iVerificationRequestId":"79","action":true,"tActionOn":"2024-09-14 09:15:59","iUserID":"6","sName":"Neha LabTechnician","sVerificationRemarks":"","iVerificationLevelLabel":"Level 1","sActionText":"Accepted","bIsFulfilled":true,"bIsSuccessful":true,"dRequestedDate":"2024-09-14"},{"iVerificationRequestId":"79","action":true,"tActionOn":"2024-09-14 09:17:20","iUserID":"8","sName":"Saina LabManager","sVerificationRemarks":"","iVerificationLevelLabel":"Level 2","sActionText":"Accepted","bIsFulfilled":true,"bIsSuccessful":true,"dRequestedDate":"2024-09-14"}]
/// oSampleData : [{"iSampleTypeID":"1","iTestID":"26","sTestName":"Lipid profile","sSampleType":"Serum","iSampleCollectionInstanceID":"40","iSampleRequestID":"171","iSampleNo":"24091410001","dCollectionDatetime":"2024-09-14 09:11:00","iSampleToBeCollectedAt":"1","aSamplesImages":[],"bIsCollected":"1"}]

class DataVerificationTwo {
  DataVerificationTwo({
      String? scheduleId, 
      String? scheduleDate, 
      String? iSampleToBeCollectedAt, 
      String? iPatientID, 
      String? sPatientName, 
      String? sPatientNo, 
      String? iTestID, 
      String? sTestCode, 
      String? sTestName, 
      String? sTestNo, 
      String? sStatus, 
      String? iStatusID, 
      AStatusDetails? aStatusDetails,
    OReport? oReport,
    String? iVerificationLevels,
      bool? bAllowDirectLevel2Verification, 
      List<AServiceAttachedParameters>? aServiceAttachedParameters, 
      List<AResultApprovalActionHistory>? aResultApprovalActionHistory, 
      List<OSampleData>? oSampleData,}){
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
    _iSampleToBeCollectedAt = iSampleToBeCollectedAt;
    _iPatientID = iPatientID;
    _sPatientName = sPatientName;
    _sPatientNo = sPatientNo;
    _iTestID = iTestID;
    _sTestCode = sTestCode;
    _oReport = oReport;
    _sTestName = sTestName;
    _sTestNo = sTestNo;
    _sStatus = sStatus;
    _iStatusID = iStatusID;
    _aStatusDetails = aStatusDetails;
    _iVerificationLevels = iVerificationLevels;
    _bAllowDirectLevel2Verification = bAllowDirectLevel2Verification;
    _aServiceAttachedParameters = aServiceAttachedParameters;
    _aResultApprovalActionHistory = aResultApprovalActionHistory;
    _oSampleData = oSampleData;
}

  DataVerificationTwo.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _iSampleToBeCollectedAt = json['iSampleToBeCollectedAt'];
    _iPatientID = json['iPatientID'];
    _sPatientName = json['sPatientName'];
    _sPatientNo = json['sPatientNo'];
    _iTestID = json['iTestID'];
    _sTestCode = json['sTestCode'];
    _sTestName = json['sTestName'];
    _sTestNo = json['sTestNo'];
    _sStatus = json['sStatus'];
    _iStatusID = json['iStatusID'];
    _aStatusDetails = json['aStatusDetails'] != null ? AStatusDetails.fromJson(json['aStatusDetails']) : null;
    _iVerificationLevels = json['iVerificationLevels'];
    _bAllowDirectLevel2Verification = json['bAllowDirectLevel2Verification'];
    if (json['aServiceAttachedParameters'] != null) {
      _aServiceAttachedParameters = [];
      json['aServiceAttachedParameters'].forEach((v) {
        _aServiceAttachedParameters?.add(AServiceAttachedParameters.fromJson(v));
      });
    }
    if (json['aResultApprovalActionHistory'] != null) {
      _aResultApprovalActionHistory = [];
      json['aResultApprovalActionHistory'].forEach((v) {
        _aResultApprovalActionHistory?.add(AResultApprovalActionHistory.fromJson(v));
      });
    }
    if (json['oSampleData'] != null) {
      _oSampleData = [];
      json['oSampleData'].forEach((v) {
        _oSampleData?.add(OSampleData.fromJson(v));
      });
    }

    _oReport = json['oReport'] != null ? OReport.fromJson(json['oReport']) : null;
  }
  String? _scheduleId;
  String? _scheduleDate;
  String? _iSampleToBeCollectedAt;
  String? _iPatientID;
  String? _sPatientName;
  String? _sPatientNo;
  String? _iTestID;
  String? _sTestCode;
  String? _sTestName;
  String? _sTestNo;
  String? _sStatus;
  OReport? _oReport;
  String? _iStatusID;
  AStatusDetails? _aStatusDetails;
  String? _iVerificationLevels;
  bool? _bAllowDirectLevel2Verification;
  List<AServiceAttachedParameters>? _aServiceAttachedParameters;
  List<AResultApprovalActionHistory>? _aResultApprovalActionHistory;
  List<OSampleData>? _oSampleData;
  DataVerificationTwo copyWith({  String? scheduleId,
  String? scheduleDate,
  String? iSampleToBeCollectedAt,
  String? iPatientID,
  String? sPatientName,
  String? sPatientNo,
  String? iTestID,
  String? sTestCode,
  String? sTestName,
  String? sTestNo,
  String? sStatus,
    OReport? oReport,
  String? iStatusID,
  AStatusDetails? aStatusDetails,
  String? iVerificationLevels,
  bool? bAllowDirectLevel2Verification,
  List<AServiceAttachedParameters>? aServiceAttachedParameters,
  List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
  List<OSampleData>? oSampleData,
}) => DataVerificationTwo(  scheduleId: scheduleId ?? _scheduleId,
  scheduleDate: scheduleDate ?? _scheduleDate,
  iSampleToBeCollectedAt: iSampleToBeCollectedAt ?? _iSampleToBeCollectedAt,
  iPatientID: iPatientID ?? _iPatientID,
  sPatientName: sPatientName ?? _sPatientName,
  sPatientNo: sPatientNo ?? _sPatientNo,
  iTestID: iTestID ?? _iTestID,
  sTestCode: sTestCode ?? _sTestCode,
  sTestName: sTestName ?? _sTestName,
  sTestNo: sTestNo ?? _sTestNo,
  sStatus: sStatus ?? _sStatus,
  iStatusID: iStatusID ?? _iStatusID,
    oReport: oReport ?? _oReport,
  aStatusDetails: aStatusDetails ?? _aStatusDetails,
  iVerificationLevels: iVerificationLevels ?? _iVerificationLevels,
  bAllowDirectLevel2Verification: bAllowDirectLevel2Verification ?? _bAllowDirectLevel2Verification,
  aServiceAttachedParameters: aServiceAttachedParameters ?? _aServiceAttachedParameters,
  aResultApprovalActionHistory: aResultApprovalActionHistory ?? _aResultApprovalActionHistory,
  oSampleData: oSampleData ?? _oSampleData,
);
  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
  String? get iSampleToBeCollectedAt => _iSampleToBeCollectedAt;
  String? get iPatientID => _iPatientID;
  String? get sPatientName => _sPatientName;
  String? get sPatientNo => _sPatientNo;
  String? get iTestID => _iTestID;
  String? get sTestCode => _sTestCode;
  String? get sTestName => _sTestName;
  String? get sTestNo => _sTestNo;
  String? get sStatus => _sStatus;
  String? get iStatusID => _iStatusID;
  OReport? get oReport => _oReport;
  AStatusDetails? get aStatusDetails => _aStatusDetails;
  String? get iVerificationLevels => _iVerificationLevels;
  bool? get bAllowDirectLevel2Verification => _bAllowDirectLevel2Verification;
  List<AServiceAttachedParameters>? get aServiceAttachedParameters => _aServiceAttachedParameters;
  List<AResultApprovalActionHistory>? get aResultApprovalActionHistory => _aResultApprovalActionHistory;
  List<OSampleData>? get oSampleData => _oSampleData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
    map['iSampleToBeCollectedAt'] = _iSampleToBeCollectedAt;
    map['iPatientID'] = _iPatientID;
    map['sPatientName'] = _sPatientName;
    map['sPatientNo'] = _sPatientNo;
    map['iTestID'] = _iTestID;
    map['sTestCode'] = _sTestCode;
    map['sTestName'] = _sTestName;
    map['sTestNo'] = _sTestNo;
    map['sStatus'] = _sStatus;
    map['iStatusID'] = _iStatusID;
    if (_oReport != null) {
      map['oReport'] = _oReport?.toJson();
    }
    if (_aStatusDetails != null) {
      map['aStatusDetails'] = _aStatusDetails?.toJson();
    }
    map['iVerificationLevels'] = _iVerificationLevels;
    map['bAllowDirectLevel2Verification'] = _bAllowDirectLevel2Verification;
    if (_aServiceAttachedParameters != null) {
      map['aServiceAttachedParameters'] = _aServiceAttachedParameters?.map((v) => v.toJson()).toList();
    }
    if (_aResultApprovalActionHistory != null) {
      map['aResultApprovalActionHistory'] = _aResultApprovalActionHistory?.map((v) => v.toJson()).toList();
    }
    if (_oSampleData != null) {
      map['oSampleData'] = _oSampleData?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iSampleTypeID : "1"
/// iTestID : "26"
/// sTestName : "Lipid profile"
/// sSampleType : "Serum"
/// iSampleCollectionInstanceID : "40"
/// iSampleRequestID : "171"
/// iSampleNo : "24091410001"
/// dCollectionDatetime : "2024-09-14 09:11:00"
/// iSampleToBeCollectedAt : "1"
/// aSamplesImages : []
/// bIsCollected : "1"

class OSampleData {
  OSampleData({
      String? iSampleTypeID, 
      String? iTestID, 
      String? sTestName, 
      String? sSampleType, 
      String? iSampleCollectionInstanceID, 
      String? iSampleRequestID, 
      String? iSampleNo, 
      String? dCollectionDatetime, 
      String? iSampleToBeCollectedAt, 
      List<dynamic>? aSamplesImages, 
      String? bIsCollected,}){
    _iSampleTypeID = iSampleTypeID;
    _iTestID = iTestID;
    _sTestName = sTestName;
    _sSampleType = sSampleType;
    _iSampleCollectionInstanceID = iSampleCollectionInstanceID;
    _iSampleRequestID = iSampleRequestID;
    _iSampleNo = iSampleNo;
    _dCollectionDatetime = dCollectionDatetime;
    _iSampleToBeCollectedAt = iSampleToBeCollectedAt;
    _aSamplesImages = aSamplesImages;
    _bIsCollected = bIsCollected;
}

  OSampleData.fromJson(dynamic json) {
    _iSampleTypeID = json['iSampleTypeID'];
    _iTestID = json['iTestID'];
    _sTestName = json['sTestName'];
    _sSampleType = json['sSampleType'];
    _iSampleCollectionInstanceID = json['iSampleCollectionInstanceID'];
    _iSampleRequestID = json['iSampleRequestID'];
    _iSampleNo = json['iSampleNo'];
    _dCollectionDatetime = json['dCollectionDatetime'];
    _iSampleToBeCollectedAt = json['iSampleToBeCollectedAt'];
    if (json['aSamplesImages'] != null) {
      _aSamplesImages = [];
      json['aSamplesImages'].forEach((v) {
       // _aSamplesImages?.add(Dynamic.fromJson(v));
      });
    }
    _bIsCollected = json['bIsCollected'];
  }
  String? _iSampleTypeID;
  String? _iTestID;
  String? _sTestName;
  String? _sSampleType;
  String? _iSampleCollectionInstanceID;
  String? _iSampleRequestID;
  String? _iSampleNo;
  String? _dCollectionDatetime;
  String? _iSampleToBeCollectedAt;
  List<dynamic>? _aSamplesImages;
  String? _bIsCollected;
OSampleData copyWith({  String? iSampleTypeID,
  String? iTestID,
  String? sTestName,
  String? sSampleType,
  String? iSampleCollectionInstanceID,
  String? iSampleRequestID,
  String? iSampleNo,
  String? dCollectionDatetime,
  String? iSampleToBeCollectedAt,
  List<dynamic>? aSamplesImages,
  String? bIsCollected,
}) => OSampleData(  iSampleTypeID: iSampleTypeID ?? _iSampleTypeID,
  iTestID: iTestID ?? _iTestID,
  sTestName: sTestName ?? _sTestName,
  sSampleType: sSampleType ?? _sSampleType,
  iSampleCollectionInstanceID: iSampleCollectionInstanceID ?? _iSampleCollectionInstanceID,
  iSampleRequestID: iSampleRequestID ?? _iSampleRequestID,
  iSampleNo: iSampleNo ?? _iSampleNo,
  dCollectionDatetime: dCollectionDatetime ?? _dCollectionDatetime,
  iSampleToBeCollectedAt: iSampleToBeCollectedAt ?? _iSampleToBeCollectedAt,
  aSamplesImages: aSamplesImages ?? _aSamplesImages,
  bIsCollected: bIsCollected ?? _bIsCollected,
);
  String? get iSampleTypeID => _iSampleTypeID;
  String? get iTestID => _iTestID;
  String? get sTestName => _sTestName;
  String? get sSampleType => _sSampleType;
  String? get iSampleCollectionInstanceID => _iSampleCollectionInstanceID;
  String? get iSampleRequestID => _iSampleRequestID;
  String? get iSampleNo => _iSampleNo;
  String? get dCollectionDatetime => _dCollectionDatetime;
  String? get iSampleToBeCollectedAt => _iSampleToBeCollectedAt;
  List<dynamic>? get aSamplesImages => _aSamplesImages;
  String? get bIsCollected => _bIsCollected;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iSampleTypeID'] = _iSampleTypeID;
    map['iTestID'] = _iTestID;
    map['sTestName'] = _sTestName;
    map['sSampleType'] = _sSampleType;
    map['iSampleCollectionInstanceID'] = _iSampleCollectionInstanceID;
    map['iSampleRequestID'] = _iSampleRequestID;
    map['iSampleNo'] = _iSampleNo;
    map['dCollectionDatetime'] = _dCollectionDatetime;
    map['iSampleToBeCollectedAt'] = _iSampleToBeCollectedAt;
    if (_aSamplesImages != null) {
      map['aSamplesImages'] = _aSamplesImages?.map((v) => v.toJson()).toList();
    }
    map['bIsCollected'] = _bIsCollected;
    return map;
  }

}

/// iVerificationRequestId : "79"
/// action : true
/// tActionOn : "2024-09-14 09:15:59"
/// iUserID : "6"
/// sName : "Neha LabTechnician"
/// sVerificationRemarks : ""
/// iVerificationLevelLabel : "Level 1"
/// sActionText : "Accepted"
/// bIsFulfilled : true
/// bIsSuccessful : true
/// dRequestedDate : "2024-09-14"

class AResultApprovalActionHistory {
  AResultApprovalActionHistory({
      String? iVerificationRequestId, 
      bool? action, 
      String? tActionOn, 
      String? iUserID, 
      String? sName, 
      String? sVerificationRemarks, 
      String? iVerificationLevelLabel, 
      String? sActionText, 
      bool? bIsFulfilled, 
      bool? bIsSuccessful, 
      String? dRequestedDate,}){
    _iVerificationRequestId = iVerificationRequestId;
    _action = action;
    _tActionOn = tActionOn;
    _iUserID = iUserID;
    _sName = sName;
    _sVerificationRemarks = sVerificationRemarks;
    _iVerificationLevelLabel = iVerificationLevelLabel;
    _sActionText = sActionText;
    _bIsFulfilled = bIsFulfilled;
    _bIsSuccessful = bIsSuccessful;
    _dRequestedDate = dRequestedDate;
}

  AResultApprovalActionHistory.fromJson(dynamic json) {
    _iVerificationRequestId = json['iVerificationRequestId'];
    _action = json['action'];
    _tActionOn = json['tActionOn'];
    _iUserID = json['iUserID'];
    _sName = json['sName'];
    _sVerificationRemarks = json['sVerificationRemarks'];
    _iVerificationLevelLabel = json['iVerificationLevelLabel'];
    _sActionText = json['sActionText'];
    _bIsFulfilled = json['bIsFulfilled'];
    _bIsSuccessful = json['bIsSuccessful'];
    _dRequestedDate = json['dRequestedDate'];
  }
  String? _iVerificationRequestId;
  bool? _action;
  String? _tActionOn;
  String? _iUserID;
  String? _sName;
  String? _sVerificationRemarks;
  String? _iVerificationLevelLabel;
  String? _sActionText;
  bool? _bIsFulfilled;
  bool? _bIsSuccessful;
  String? _dRequestedDate;
AResultApprovalActionHistory copyWith({  String? iVerificationRequestId,
  bool? action,
  String? tActionOn,
  String? iUserID,
  String? sName,
  String? sVerificationRemarks,
  String? iVerificationLevelLabel,
  String? sActionText,
  bool? bIsFulfilled,
  bool? bIsSuccessful,
  String? dRequestedDate,
}) => AResultApprovalActionHistory(  iVerificationRequestId: iVerificationRequestId ?? _iVerificationRequestId,
  action: action ?? _action,
  tActionOn: tActionOn ?? _tActionOn,
  iUserID: iUserID ?? _iUserID,
  sName: sName ?? _sName,
  sVerificationRemarks: sVerificationRemarks ?? _sVerificationRemarks,
  iVerificationLevelLabel: iVerificationLevelLabel ?? _iVerificationLevelLabel,
  sActionText: sActionText ?? _sActionText,
  bIsFulfilled: bIsFulfilled ?? _bIsFulfilled,
  bIsSuccessful: bIsSuccessful ?? _bIsSuccessful,
  dRequestedDate: dRequestedDate ?? _dRequestedDate,
);
  String? get iVerificationRequestId => _iVerificationRequestId;
  bool? get action => _action;
  String? get tActionOn => _tActionOn;
  String? get iUserID => _iUserID;
  String? get sName => _sName;
  String? get sVerificationRemarks => _sVerificationRemarks;
  String? get iVerificationLevelLabel => _iVerificationLevelLabel;
  String? get sActionText => _sActionText;
  bool? get bIsFulfilled => _bIsFulfilled;
  bool? get bIsSuccessful => _bIsSuccessful;
  String? get dRequestedDate => _dRequestedDate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iVerificationRequestId'] = _iVerificationRequestId;
    map['action'] = _action;
    map['tActionOn'] = _tActionOn;
    map['iUserID'] = _iUserID;
    map['sName'] = _sName;
    map['sVerificationRemarks'] = _sVerificationRemarks;
    map['iVerificationLevelLabel'] = _iVerificationLevelLabel;
    map['sActionText'] = _sActionText;
    map['bIsFulfilled'] = _bIsFulfilled;
    map['bIsSuccessful'] = _bIsSuccessful;
    map['dRequestedDate'] = _dRequestedDate;
    return map;
  }

}

/// iParameterID : "32"
/// iFieldTypeID : "1"
/// sFieldLabel : "Serum Cholesterol"
/// sFieldName : "FD-00032"
/// sParameterValue : ""
/// sParameterUnit : ""
/// iAddedBy : ""
/// sReference : "100 - 220"

class AServiceAttachedParameters {
  AServiceAttachedParameters({
      String? iParameterID, 
      String? iFieldTypeID, 
      String? sFieldLabel, 
      String? sFieldName, 
      String? sParameterValue, 
      String? sParameterUnit, 
      String? iAddedBy, 
      String? sReference,}){
    _iParameterID = iParameterID;
    _iFieldTypeID = iFieldTypeID;
    _sFieldLabel = sFieldLabel;
    _sFieldName = sFieldName;
    _sParameterValue = sParameterValue;
    _sParameterUnit = sParameterUnit;
    _iAddedBy = iAddedBy;
    _sReference = sReference;
}

  AServiceAttachedParameters.fromJson(dynamic json) {
    _iParameterID = json['iParameterID'];
    _iFieldTypeID = json['iFieldTypeID'];
    _sFieldLabel = json['sFieldLabel'];
    _sFieldName = json['sFieldName'];
    _sParameterValue = json['sParameterValue'];
    _sParameterUnit = json['sParameterUnit'];
    _iAddedBy = json['iAddedBy'];
    _sReference = json['sReference'];
  }
  String? _iParameterID;
  String? _iFieldTypeID;
  String? _sFieldLabel;
  String? _sFieldName;
  String? _sParameterValue;
  String? _sParameterUnit;
  String? _iAddedBy;
  String? _sReference;
AServiceAttachedParameters copyWith({  String? iParameterID,
  String? iFieldTypeID,
  String? sFieldLabel,
  String? sFieldName,
  String? sParameterValue,
  String? sParameterUnit,
  String? iAddedBy,
  String? sReference,
}) => AServiceAttachedParameters(  iParameterID: iParameterID ?? _iParameterID,
  iFieldTypeID: iFieldTypeID ?? _iFieldTypeID,
  sFieldLabel: sFieldLabel ?? _sFieldLabel,
  sFieldName: sFieldName ?? _sFieldName,
  sParameterValue: sParameterValue ?? _sParameterValue,
  sParameterUnit: sParameterUnit ?? _sParameterUnit,
  iAddedBy: iAddedBy ?? _iAddedBy,
  sReference: sReference ?? _sReference,
);
  String? get iParameterID => _iParameterID;
  String? get iFieldTypeID => _iFieldTypeID;
  String? get sFieldLabel => _sFieldLabel;
  String? get sFieldName => _sFieldName;
  String? get sParameterValue => _sParameterValue;
  String? get sParameterUnit => _sParameterUnit;
  String? get iAddedBy => _iAddedBy;
  String? get sReference => _sReference;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iParameterID'] = _iParameterID;
    map['iFieldTypeID'] = _iFieldTypeID;
    map['sFieldLabel'] = _sFieldLabel;
    map['sFieldName'] = _sFieldName;
    map['sParameterValue'] = _sParameterValue;
    map['sParameterUnit'] = _sParameterUnit;
    map['iAddedBy'] = _iAddedBy;
    map['sReference'] = _sReference;
    return map;
  }

}


class OReport {
  OReport({
    String? sName,
    String? sUrl,
    String? sUrl2,
    String? sNotes,
    String? sAddedBy,
    String? dDateTime,}){
    _sName = sName;
    _sUrl = sUrl;
    _sUrl2 = sUrl2;
    _sNotes = sNotes;
    _sAddedBy = sAddedBy;
    _dDateTime = dDateTime;
  }

  OReport.fromJson(dynamic json) {
    _sName = json['sName'];
    _sUrl = json['sUrl'];
    _sUrl2 = json['sUrl_2'];
    _sNotes = json['sNotes'];
    _sAddedBy = json['sAddedBy'];
    _dDateTime = json['dDateTime'];
  }
  String? _sName;
  String? _sUrl;
  String? _sUrl2;
  String? _sNotes;
  String? _sAddedBy;
  String? _dDateTime;
  OReport copyWith({  String? sName,
    String? sUrl,
    String? sUrl2,
    String? sNotes,
    String? sAddedBy,
    String? dDateTime,
  }) => OReport(  sName: sName ?? _sName,
    sUrl: sUrl ?? _sUrl,
    sUrl2: sUrl2 ?? _sUrl2,
    sNotes: sNotes ?? _sNotes,
    sAddedBy: sAddedBy ?? _sAddedBy,
    dDateTime: dDateTime ?? _dDateTime,
  );
  String? get sName => _sName;
  String? get sUrl => _sUrl;
  String? get sUrl2 => _sUrl2;
  String? get sNotes => _sNotes;
  String? get sAddedBy => _sAddedBy;
  String? get dDateTime => _dDateTime;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sName'] = _sName;
    map['sUrl'] = _sUrl;
    map['sUrl_2'] = _sUrl2;
    map['sNotes'] = _sNotes;
    map['sAddedBy'] = _sAddedBy;
    map['dDateTime'] = _dDateTime;
    return map;
  }

}

/// bLabResultApproved : true
/// bHasPendingRequest : false
/// iLastLevelVerified : 2
/// iActiveVerificationRequestID : 79

class AStatusDetails {
  AStatusDetails({
      bool? bLabResultApproved, 
      bool? bHasPendingRequest, 
      num? iLastLevelVerified, 
      num? iActiveVerificationRequestID,}){
    _bLabResultApproved = bLabResultApproved;
    _bHasPendingRequest = bHasPendingRequest;
    _iLastLevelVerified = iLastLevelVerified;
    _iActiveVerificationRequestID = iActiveVerificationRequestID;
}

  AStatusDetails.fromJson(dynamic json) {
    _bLabResultApproved = json['bLabResultApproved'];
    _bHasPendingRequest = json['bHasPendingRequest'];
    _iLastLevelVerified = json['iLastLevelVerified'];
    _iActiveVerificationRequestID = json['iActiveVerificationRequestID'];
  }
  bool? _bLabResultApproved;
  bool? _bHasPendingRequest;
  num? _iLastLevelVerified;
  num? _iActiveVerificationRequestID;
AStatusDetails copyWith({  bool? bLabResultApproved,
  bool? bHasPendingRequest,
  num? iLastLevelVerified,
  num? iActiveVerificationRequestID,
}) => AStatusDetails(  bLabResultApproved: bLabResultApproved ?? _bLabResultApproved,
  bHasPendingRequest: bHasPendingRequest ?? _bHasPendingRequest,
  iLastLevelVerified: iLastLevelVerified ?? _iLastLevelVerified,
  iActiveVerificationRequestID: iActiveVerificationRequestID ?? _iActiveVerificationRequestID,
);
  bool? get bLabResultApproved => _bLabResultApproved;
  bool? get bHasPendingRequest => _bHasPendingRequest;
  num? get iLastLevelVerified => _iLastLevelVerified;
  num? get iActiveVerificationRequestID => _iActiveVerificationRequestID;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['bLabResultApproved'] = _bLabResultApproved;
    map['bHasPendingRequest'] = _bHasPendingRequest;
    map['iLastLevelVerified'] = _iLastLevelVerified;
    map['iActiveVerificationRequestID'] = _iActiveVerificationRequestID;
    return map;
  }

}