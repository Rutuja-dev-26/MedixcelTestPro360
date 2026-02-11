
class ReceptionistTest {
  ReceptionistTest({
      bool? success, 
      List<Data>? data, 
      num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
}

  ReceptionistTest.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Data.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<Data>? _data;
  num? _recordsTotal;
ReceptionistTest copyWith({  bool? success,
  List<Data>? data,
  num? recordsTotal,
}) => ReceptionistTest(  success: success ?? _success,
  data: data ?? _data,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  bool? get success => _success;
  List<Data>? get data => _data;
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

class Data {
  Data({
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

  Data.fromJson(dynamic json) {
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
  String? _iStatusID;
  AStatusDetails? _aStatusDetails;
  String? _iVerificationLevels;
  bool? _bAllowDirectLevel2Verification;
  List<AServiceAttachedParameters>? _aServiceAttachedParameters;
  List<AResultApprovalActionHistory>? _aResultApprovalActionHistory;
  List<OSampleData>? _oSampleData;
Data copyWith({  String? scheduleId,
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
  String? iVerificationLevels,
  bool? bAllowDirectLevel2Verification,
  List<AServiceAttachedParameters>? aServiceAttachedParameters,
  List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
  List<OSampleData>? oSampleData,
}) => Data(  scheduleId: scheduleId ?? _scheduleId,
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
    map['bIsCollected'] = _bIsCollected;
    return map;
  }

}


class AResultApprovalActionHistory {
  AResultApprovalActionHistory({
      String? verificationRequestId, 
      String? action, 
      String? actionOn, 
      String? userId, 
      String? name, 
      String? verificationRemarks, 
      String? verificationLevelLabel, 
      String? actionText, 
      String? fulfilled, 
      String? successful, 
      String? dRequestedDate,}){
    _verificationRequestId = verificationRequestId;
    _action = action;
    _actionOn = actionOn;
    _userId = userId;
    _name = name;
    _verificationRemarks = verificationRemarks;
    _verificationLevelLabel = verificationLevelLabel;
    _actionText = actionText;
    _fulfilled = fulfilled;
    _successful = successful;
    _dRequestedDate = dRequestedDate;
}

  AResultApprovalActionHistory.fromJson(dynamic json) {
    _verificationRequestId = json['verification_request_id'];
    _action = json['action'];
    _actionOn = json['action_on'];
    _userId = json['user_id'];
    _name = json['name'];
    _verificationRemarks = json['verification_remarks'];
    _verificationLevelLabel = json['verification_level_label'];
    _actionText = json['action_text'];
    _fulfilled = json['fulfilled'];
    _successful = json['successful'];
    _dRequestedDate = json['dRequestedDate'];
  }
  String? _verificationRequestId;
  String? _action;
  String? _actionOn;
  String? _userId;
  String? _name;
  String? _verificationRemarks;
  String? _verificationLevelLabel;
  String? _actionText;
  String? _fulfilled;
  String? _successful;
  String? _dRequestedDate;
AResultApprovalActionHistory copyWith({  String? verificationRequestId,
  String? action,
  String? actionOn,
  String? userId,
  String? name,
  String? verificationRemarks,
  String? verificationLevelLabel,
  String? actionText,
  String? fulfilled,
  String? successful,
  String? dRequestedDate,
}) => AResultApprovalActionHistory(  verificationRequestId: verificationRequestId ?? _verificationRequestId,
  action: action ?? _action,
  actionOn: actionOn ?? _actionOn,
  userId: userId ?? _userId,
  name: name ?? _name,
  verificationRemarks: verificationRemarks ?? _verificationRemarks,
  verificationLevelLabel: verificationLevelLabel ?? _verificationLevelLabel,
  actionText: actionText ?? _actionText,
  fulfilled: fulfilled ?? _fulfilled,
  successful: successful ?? _successful,
  dRequestedDate: dRequestedDate ?? _dRequestedDate,
);
  String? get verificationRequestId => _verificationRequestId;
  String? get action => _action;
  String? get actionOn => _actionOn;
  String? get userId => _userId;
  String? get name => _name;
  String? get verificationRemarks => _verificationRemarks;
  String? get verificationLevelLabel => _verificationLevelLabel;
  String? get actionText => _actionText;
  String? get fulfilled => _fulfilled;
  String? get successful => _successful;
  String? get dRequestedDate => _dRequestedDate;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['verification_request_id'] = _verificationRequestId;
    map['action'] = _action;
    map['action_on'] = _actionOn;
    map['user_id'] = _userId;
    map['name'] = _name;
    map['verification_remarks'] = _verificationRemarks;
    map['verification_level_label'] = _verificationLevelLabel;
    map['action_text'] = _actionText;
    map['fulfilled'] = _fulfilled;
    map['successful'] = _successful;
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

/// bLabResultApproved : false
/// bHasPendingRequest : true
/// iLastLevelVerified : "0"
/// iActiveRequestID : "28"

class AStatusDetails {
  AStatusDetails({
      bool? bLabResultApproved, 
      bool? bHasPendingRequest, 
      String? iLastLevelVerified, 
      String? iActiveRequestID,}){
    _bLabResultApproved = bLabResultApproved;
    _bHasPendingRequest = bHasPendingRequest;
    _iLastLevelVerified = iLastLevelVerified;
    _iActiveRequestID = iActiveRequestID;
}

  AStatusDetails.fromJson(dynamic json) {
    _bLabResultApproved = json['bLabResultApproved'];
    _bHasPendingRequest = json['bHasPendingRequest'];
    _iLastLevelVerified = json['iLastLevelVerified'];
    _iActiveRequestID = json['iActiveRequestID'];
  }
  bool? _bLabResultApproved;
  bool? _bHasPendingRequest;
  String? _iLastLevelVerified;
  String? _iActiveRequestID;
AStatusDetails copyWith({  bool? bLabResultApproved,
  bool? bHasPendingRequest,
  String? iLastLevelVerified,
  String? iActiveRequestID,
}) => AStatusDetails(  bLabResultApproved: bLabResultApproved ?? _bLabResultApproved,
  bHasPendingRequest: bHasPendingRequest ?? _bHasPendingRequest,
  iLastLevelVerified: iLastLevelVerified ?? _iLastLevelVerified,
  iActiveRequestID: iActiveRequestID ?? _iActiveRequestID,
);
  bool? get bLabResultApproved => _bLabResultApproved;
  bool? get bHasPendingRequest => _bHasPendingRequest;
  String? get iLastLevelVerified => _iLastLevelVerified;
  String? get iActiveRequestID => _iActiveRequestID;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['bLabResultApproved'] = _bLabResultApproved;
    map['bHasPendingRequest'] = _bHasPendingRequest;
    map['iLastLevelVerified'] = _iLastLevelVerified;
    map['iActiveRequestID'] = _iActiveRequestID;
    return map;
  }

}