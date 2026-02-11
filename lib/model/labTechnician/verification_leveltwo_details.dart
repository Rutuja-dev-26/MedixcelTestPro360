
import '../../common/utils.dart';

class VerificationLeveltwoDetails {
  VerificationLeveltwoDetails({
    bool? success,
    List<DataVrificationTwo>? data,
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
        _data?.add(DataVrificationTwo.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<DataVrificationTwo>? _data;
  num? _recordsTotal;
  VerificationLeveltwoDetails copyWith({  bool? success,
    List<DataVrificationTwo>? data,
    num? recordsTotal,
  }) => VerificationLeveltwoDetails(  success: success ?? _success,
    data: data ?? _data,
    recordsTotal: recordsTotal ?? _recordsTotal,
  );
  bool? get success => _success;
  List<DataVrificationTwo>? get data => _data;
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

class DataVrificationTwo {
  DataVrificationTwo({
    String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    String? iSampleToBeCollectedAt,
    String? iPatientID,
    String? sPatientName,
    String? sPatientNo,
    String? sAbhaID,
    String? iTestID,
    String? isCultureTest,
    String? iGrowthNoGrowth,
    String? iProfileID,
    String? sProfileName,
    String? sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    bool? isNeedCheckBox,
    String? iStatusID,
    String? fTestPrice,
    String? iVerificationMode,
    String? sVerificationModeName,
    AStatusDetails? aStatusDetails,
    OReport? oReport,
    String? iVerificationLevels,
    bool? bAllowDirectLevel2Verification,
    bool? bAllowVerification,
    AInterpretation? aInterpretation,
    ANotes? aNotes,
    AComments? aComments,
    ACultureTestExtras? aCultureTestExtras,
    List<AServiceAttachedParameters>? aServiceAttachedParameters,
    List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
    List<OSampleData>? oSampleData,
  }) {
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
    _scheduleTime = scheduleTime;
    _iSampleToBeCollectedAt = iSampleToBeCollectedAt;
    _iPatientID = iPatientID;
    _sPatientName = sPatientName;
    _sPatientNo = sPatientNo;
    _sAbhaID = sAbhaID;
    _iTestID = iTestID;
    _isCultureTest = isCultureTest;
    _iGrowthNoGrowth = iGrowthNoGrowth;
    _iProfileID = iProfileID;
    _sProfileName = sProfileName;
    _sTestCode = sTestCode;
    _oReport = oReport;
    _sTestName = sTestName;
    _sTestNo = sTestNo;
    _sStatus = sStatus;
    _isNeedCheckBox = isNeedCheckBox;
    _iStatusID = iStatusID;
    _fTestPrice = fTestPrice;
    _iVerificationMode = iVerificationMode;
    _sVerificationModeName = sVerificationModeName;
    _aStatusDetails = aStatusDetails;
    _iVerificationLevels = iVerificationLevels;
    _aInterpretation = aInterpretation;
    _aNotes = aNotes;
    _aComments = aComments;
    _aCultureTestExtras = aCultureTestExtras;
    _bAllowDirectLevel2Verification = bAllowDirectLevel2Verification;
    _bAllowVerification = bAllowVerification;
    _aServiceAttachedParameters = aServiceAttachedParameters;
    _aResultApprovalActionHistory = aResultApprovalActionHistory;
    _oSampleData = oSampleData;
  }

  set isNeedCheckBox(bool? value) {
    _isNeedCheckBox = value;
  }

  DataVrificationTwo.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _scheduleTime = json['schedule_time'];
    _iSampleToBeCollectedAt = json['iSampleToBeCollectedAt'];
    _iPatientID = json['iPatientID'];
    _sPatientName = json['sPatientName'];
    _sPatientNo = json['sPatientNo'];
    _sAbhaID = json['sAbhaID'];
    _iTestID = json['iTestID'];
    _isCultureTest = json['isCultureTest'];
    _iGrowthNoGrowth = json['iGrowthNoGrowth'].toString();
    _iProfileID = json['iProfileID'];
    _sProfileName = json['sProfileName'];
    _sTestCode = json['sTestCode'];
    _sTestName = json['sTestName'];
    _sTestNo = json['sTestNo'];
    _sStatus = json['sStatus'];
    _isNeedCheckBox = json['isNeedCheckBox'];
    _iStatusID = json['iStatusID'];
    _fTestPrice = json['fTestPrice'];
    _iVerificationMode = json['iVerificationMode'];
    _sVerificationModeName = json['sVerificationModeName'];
    _aStatusDetails = json['aStatusDetails'] != null
        ? AStatusDetails.fromJson(json['aStatusDetails'])
        : null;
    _iVerificationLevels = json['iVerificationLevels'];
    _bAllowDirectLevel2Verification = json['bAllowDirectLevel2Verification'];
    _bAllowVerification = json['bAllowVerification'];
    if (json['aServiceAttachedParameters'] != null) {
      _aServiceAttachedParameters = [];
      json['aServiceAttachedParameters'].forEach((v) {
        _aServiceAttachedParameters
            ?.add(AServiceAttachedParameters.fromJson(v));
      });
    }
    _aInterpretation = json['aInterpretation'] != null ? AInterpretation.fromJson(json['aInterpretation']) : null;
    _aNotes = json['aNotes'] != null ? ANotes.fromJson(json['aNotes']) : null;
    _aComments = json['aComments'] != null ? AComments.fromJson(json['aComments']) : null;
    _aCultureTestExtras = json['aCultureTestExtras'] != null ? ACultureTestExtras.fromJson(json['aCultureTestExtras']) : null;
    if (json['aResultApprovalActionHistory'] != null) {
      _aResultApprovalActionHistory = [];
      json['aResultApprovalActionHistory'].forEach((v) {
        _aResultApprovalActionHistory
            ?.add(AResultApprovalActionHistory.fromJson(v));
      });
    }
    if (json['oSampleData'] != null) {
      _oSampleData = [];
      json['oSampleData'].forEach((v) {
        _oSampleData?.add(OSampleData.fromJson(v));
      });
    }
    _oReport =
    json['oReport'] != null ? OReport.fromJson(json['oReport']) : null;
  }
  String? _scheduleId;
  String? _scheduleDate;
  String? _scheduleTime;
  String? _iSampleToBeCollectedAt;
  String? _iPatientID;
  String? _sPatientName;
  String? _sPatientNo;
  String? _sAbhaID;
  String? _iTestID;
  String? _isCultureTest;
  String? _iGrowthNoGrowth;
  String? _iProfileID;
  String? _sProfileName;
  String? _sTestCode;
  String? _sTestName;
  String? _sTestNo;
  String? _sStatus;
  bool? _isNeedCheckBox;
  OReport? _oReport;
  String? _iStatusID;
  String? _fTestPrice;
  String? _iVerificationMode;
  String? _sVerificationModeName;
  AStatusDetails? _aStatusDetails;
  String? _iVerificationLevels;
  bool? _bAllowDirectLevel2Verification;
  bool? _bAllowVerification;
  List<AServiceAttachedParameters>? _aServiceAttachedParameters;
  AInterpretation? _aInterpretation;
  ANotes? _aNotes;
  AComments? _aComments;
  ACultureTestExtras? _aCultureTestExtras;
  List<AResultApprovalActionHistory>? _aResultApprovalActionHistory;
  List<OSampleData>? _oSampleData;
  DataVrificationTwo copyWith({
    String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    String? iSampleToBeCollectedAt,
    String? iPatientID,
    String? sPatientName,
    String? sPatientNo,
    String? sAbhaID,
    String? iTestID,
    String? isCultureTest,
    String? iGrowthNoGrowth,
    String? iProfileID,
    String? sProfileName,
    String? sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    bool? isNeedCheckBox,
    OReport? oReport,
    String? iStatusID,
    String? fTestPrice,
    String? iVerificationMode,
    String? sVerificationModeName,
    AStatusDetails? aStatusDetails,
    String? iVerificationLevels,
    bool? bAllowDirectLevel2Verification,
    bool? bAllowVerification,
    List<AServiceAttachedParameters>? aServiceAttachedParameters,
    AInterpretation? aInterpretation,
    ANotes? aNotes,
    AComments? aComments,
    ACultureTestExtras? aCultureTestExtras,
    List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
    List<OSampleData>? oSampleData,
  }) =>
      DataVrificationTwo(
        scheduleId: scheduleId ?? _scheduleId,
        scheduleDate: scheduleDate ?? _scheduleDate,
        scheduleTime: scheduleTime ?? _scheduleTime,
        iSampleToBeCollectedAt:
        iSampleToBeCollectedAt ?? _iSampleToBeCollectedAt,
        iPatientID: iPatientID ?? _iPatientID,
        sPatientName: sPatientName ?? _sPatientName,
        sPatientNo: sPatientNo ?? _sPatientNo,
        sAbhaID: sAbhaID ?? _sAbhaID,
        iTestID: iTestID ?? _iTestID,
        isCultureTest: isCultureTest ?? _isCultureTest,
        iGrowthNoGrowth: iGrowthNoGrowth ?? _iGrowthNoGrowth,
        iProfileID: iProfileID ?? _iProfileID,
        sProfileName: sProfileName ?? _sProfileName,
        sTestCode: sTestCode ?? _sTestCode,
        sTestName: sTestName ?? _sTestName,
        sTestNo: sTestNo ?? _sTestNo,
        sStatus: sStatus ?? _sStatus,
        isNeedCheckBox: isNeedCheckBox ?? _isNeedCheckBox,
        iStatusID: iStatusID ?? _iStatusID,
        fTestPrice: fTestPrice ?? _fTestPrice,
        iVerificationMode: iVerificationMode ?? _iVerificationMode,
        sVerificationModeName: sVerificationModeName ?? _sVerificationModeName,
        oReport: oReport ?? _oReport,
        aStatusDetails: aStatusDetails ?? _aStatusDetails,
        iVerificationLevels: iVerificationLevels ?? _iVerificationLevels,
        bAllowDirectLevel2Verification:
        bAllowDirectLevel2Verification ?? _bAllowDirectLevel2Verification,
        bAllowVerification: bAllowVerification ?? _bAllowVerification,
        aInterpretation: aInterpretation ?? _aInterpretation,
        aNotes: aNotes ?? _aNotes,
        aComments: aComments ?? _aComments,
        aCultureTestExtras: aCultureTestExtras ?? _aCultureTestExtras,
        aServiceAttachedParameters:
        aServiceAttachedParameters ?? _aServiceAttachedParameters,
        aResultApprovalActionHistory:
        aResultApprovalActionHistory ?? _aResultApprovalActionHistory,
        oSampleData: oSampleData ?? _oSampleData,
      );
  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
  String? get scheduleTime => _scheduleTime;
  String? get iSampleToBeCollectedAt => _iSampleToBeCollectedAt;
  String? get iPatientID => _iPatientID;
  String? get sPatientName => _sPatientName;
  String? get sPatientNo => _sPatientNo;
  String? get sAbhaID => _sAbhaID;
  String? get iTestID => _iTestID;
  String? get isCultureTest => _isCultureTest;
  String? get iGrowthNoGrowth => _iGrowthNoGrowth;
  String? get iProfileID => _iProfileID;
  String? get sProfileName => _sProfileName;
  String? get sTestCode => _sTestCode;
  String? get sTestName => _sTestName;
  String? get sTestNo => _sTestNo;
  String? get sStatus => _sStatus;

  set sStatus(String? value) {
    _sStatus = value;
  }

  bool? get isNeedCheckBox => _isNeedCheckBox;
  String? get iStatusID => _iStatusID;
  String? get fTestPrice => _fTestPrice;
  String? get iVerificationMode => _iVerificationMode;
  String? get sVerificationModeName => _sVerificationModeName;
  OReport? get oReport => _oReport;
  AStatusDetails? get aStatusDetails => _aStatusDetails;
  String? get iVerificationLevels => _iVerificationLevels;
  bool? get bAllowDirectLevel2Verification => _bAllowDirectLevel2Verification;
  bool? get bAllowVerification => _bAllowVerification;
  List<AServiceAttachedParameters>? get aServiceAttachedParameters =>
      _aServiceAttachedParameters;
  AInterpretation? get aInterpretation => _aInterpretation;
  ANotes? get aNotes => _aNotes;
  AComments? get aComments => _aComments;
  ACultureTestExtras? get aCultureTestExtras => _aCultureTestExtras;
  List<AResultApprovalActionHistory>? get aResultApprovalActionHistory =>
      _aResultApprovalActionHistory;
  List<OSampleData>? get oSampleData => _oSampleData;

  set iStatusID(String? value) {
    _iStatusID = value;
  }



  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
    map['schedule_time'] = _scheduleTime;
    map['iSampleToBeCollectedAt'] = _iSampleToBeCollectedAt;
    map['iPatientID'] = _iPatientID;
    map['sPatientName'] = _sPatientName;
    map['sPatientNo'] = _sPatientNo;
    map['sAbhaID'] = _sAbhaID;
    map['iTestID'] = _iTestID;
    map['isCultureTest'] = _isCultureTest;
    map['iGrowthNoGrowth'] = _iGrowthNoGrowth;
    map['iProfileID'] = _iProfileID;
    map['sProfileName'] = _sProfileName;
    map['sTestCode'] = _sTestCode;
    map['sTestName'] = _sTestName;
    map['sTestNo'] = _sTestNo;
    map['sStatus'] = _sStatus;
    map['isNeedCheckBox'] = _isNeedCheckBox;
    map['iStatusID'] = _iStatusID;
    map['iVerificationMode'] = _iVerificationMode;
    map['sVerificationModeName'] = _sVerificationModeName;
    if (_oReport != null) {
      map['oReport'] = _oReport?.toJson();
    }
    if (_aStatusDetails != null) {
      map['aStatusDetails'] = _aStatusDetails?.toJson();
    }

    map['iVerificationLevels'] = _iVerificationLevels;
    map['bAllowDirectLevel2Verification'] = _bAllowDirectLevel2Verification;
    map['bAllowVerification'] = _bAllowVerification;
    if (_aServiceAttachedParameters != null) {
      map['aServiceAttachedParameters'] =
          _aServiceAttachedParameters?.map((v) => v.toJson()).toList();
    }
    if (_aInterpretation != null) {
      map['aInterpretation'] = _aInterpretation?.toJson();
    }
    if (_aNotes != null) {
      map['aNotes'] = _aNotes?.toJson();
    }
    if (_aComments != null) {
      map['aComments'] = _aComments?.toJson();
    }
    if (_aCultureTestExtras != null) {
      map['aCultureTestExtras'] = _aCultureTestExtras?.toJson();
    }
    if (_aResultApprovalActionHistory != null) {
      map['aResultApprovalActionHistory'] =
          _aResultApprovalActionHistory?.map((v) => v.toJson()).toList();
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
    List<ASamplesImages>? aSamplesImages,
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
        _aSamplesImages?.add(ASamplesImages.fromJson(v));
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
  List<ASamplesImages>? _aSamplesImages;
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
    List<ASamplesImages>? aSamplesImages,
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
  List<ASamplesImages>? get aSamplesImages => _aSamplesImages;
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


class ASamplesImages {
  ASamplesImages({
    String? sFileName,
    String? url,}){
    _sFileName = sFileName;
    _url = url;
  }

  ASamplesImages.fromJson(dynamic json) {
    _sFileName = json['sFileName'];
    _url = json['url'];
  }
  String? _sFileName;
  String? _url;
  ASamplesImages copyWith({  String? sFileName,
    String? url,
  }) => ASamplesImages(  sFileName: sFileName ?? _sFileName,
    url: url ?? _url,
  );
  String? get sFileName => _sFileName;
  String? get url => _url;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sFileName'] = _sFileName;
    map['url'] = _url;
    return map;
  }

}

/// iVerificationRequestId : "276"
/// action : false
/// tActionOn : "2024-10-17 13:08:31"
/// iUserID : "23"
/// sName : "Vedant Lab Manager"
/// sVerificationRemarks : ""
/// iVerificationLevelLabel : "Level 1"
/// sActionText : "Rejected"
/// bIsFulfilled : true
/// bIsSuccessful : false
/// dRequestedDate : "2024-10-17"

class AResultApprovalActionHistory {
  AResultApprovalActionHistory({
    String? iVerificationRequestId,
    bool? action,
    String? tActionOn,
    String? iUserID,
    String? sName,
    String? sStageName,
    String? dDate,
    String? tTime,
    String? sNote,
    String? sUser,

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
    _sStageName=sStageName;
    _dDate=dDate;
    _tTime=tTime;
    _sNote=sNote;
    _sUser=sUser;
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
    _sStageName=json['sStageName'];
    _dDate=json['dDate'];
    _tTime=json['tTime'];
    _sNote=json['sNote'];
    _sUser=json['sUser'];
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
  String? _sStageName;
  String? _dDate;
  String? _tTime;
  String? _sNote;
  String? _sUser;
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
    String? sStageName,
    String? dDate,
    String? tTime,
    String? sNote,
    String? sUser,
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
    sStageName: sStageName ?? _sStageName,
    dDate: dDate ?? _dDate,
    tTime: tTime ?? _tTime,
    sNote: sNote ?? _sNote,
    sUser:sUser ?? _sUser,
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
  String? get sStageName => _sStageName;
  String? get dDate => _dDate;
  String? get tTime => _tTime;
  String? get sNote => _sNote;
  String? get sUser => _sUser;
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
    map['sStageName']=_sStageName;
    map['dDate']=_dDate;
    map['tTime']=_tTime;
    map['sNote']=_sNote;
    map['sUser']=_sUser;
    map['sVerificationRemarks'] = _sVerificationRemarks;
    map['iVerificationLevelLabel'] = _iVerificationLevelLabel;
    map['sActionText'] = _sActionText;
    map['bIsFulfilled'] = _bIsFulfilled;
    map['bIsSuccessful'] = _bIsSuccessful;
    map['dRequestedDate'] = _dRequestedDate;
    return map;
  }

}

/// iParameterID : "90"
/// iFieldTypeID : "1"
/// sFieldLabel : "HDL Cholesterol"
/// sFieldName : "FD-00090"
/// sParameterValue : ""
/// sParameterUnit : ""
/// iAddedBy : ""
/// sReference : "30-70"
class AServiceAttachedParameters {
  AServiceAttachedParameters({
    String? iIsPrimary,
    String? iParameterID,
    String? iFieldTypeID,
    String? sFieldTypeName,
    String? sFieldLabel,
    String? sFieldName,
    List<String>? aFieldOptions,
    String? sParameterValue,
    String? sParameterUnit,
    String? iSecondaryFieldTypeID,
    String? iHasSecondaryValue,
    String? sSecondaryFieldTypeName,
    String? sParameterSecondaryValue,
    List<String>? aSecondaryParamFieldOptions,
    List<String>? aAllUnits,
    String? iAddedBy,
    String? sReference,}){
    _iIsPrimary = iIsPrimary;
    _iParameterID = iParameterID;
    _iFieldTypeID = iFieldTypeID;
    _sFieldTypeName = sFieldTypeName;
    _sFieldLabel = sFieldLabel;
    _sFieldName = sFieldName;
    _aFieldOptions = aFieldOptions;
    _sParameterValue = sParameterValue;
    _sParameterUnit = sParameterUnit;
    _iSecondaryFieldTypeID = iSecondaryFieldTypeID;
    _iHasSecondaryValue = iHasSecondaryValue;
    _sSecondaryFieldTypeName = sSecondaryFieldTypeName;
    _sParameterSecondaryValue = sParameterSecondaryValue;
    _aSecondaryParamFieldOptions = aSecondaryParamFieldOptions;
    _aAllUnits = aAllUnits;
    _iAddedBy = iAddedBy;
    _sReference = sReference;
  }

  AServiceAttachedParameters.fromJson(dynamic json) {
    _iIsPrimary = json['iIsPrimary'];
    _iParameterID = json['iParameterID'];
    _iFieldTypeID = json['iFieldTypeID'];
    _sFieldTypeName = json['sFieldTypeName'];
    _sFieldLabel = json['sFieldLabel'];
    _sFieldName = json['sFieldName'];
    _aFieldOptions = json['aFieldOptions'] != null ? json['aFieldOptions'].cast<String>() : [];
    _sParameterValue = json['sParameterValue'];
    _sParameterUnit = json['sParameterUnit'];
    _iSecondaryFieldTypeID = json['iSecondaryFieldTypeID']?.toString();
    _iHasSecondaryValue = json['iHasSecondaryValue']?.toString();
    _sSecondaryFieldTypeName = json['sSecondaryFieldTypeName'];
    _sParameterSecondaryValue = json['sParameterSecondaryValue'];
    _aSecondaryParamFieldOptions = json['aSecondaryParamFieldOptions'] != null ? json['aSecondaryParamFieldOptions'].cast<String>() : [];
    _aAllUnits = json['aAllUnits'] != null ? json['aAllUnits'].cast<String>() : [];
    _iAddedBy = json['iAddedBy'];
    _sReference = json['sReference'];
  }
  String? _iIsPrimary;
  String? _iParameterID;
  String? _iFieldTypeID;
  String? _sFieldTypeName;
  String? _sFieldLabel;
  String? _sFieldName;
  List<String>? _aFieldOptions;
  String? _sParameterValue;
  String? _sParameterUnit;
  String? _iSecondaryFieldTypeID;
  String? _iHasSecondaryValue;
  String? _sSecondaryFieldTypeName;
  String? _sParameterSecondaryValue;
  List<String>? _aSecondaryParamFieldOptions;
  List<String>? _aAllUnits;
  String? _iAddedBy;
  String? _sReference;
  AServiceAttachedParameters copyWith({
    String? iIsPrimary,
    String? iParameterID,
    String? iFieldTypeID,
    String? sFieldTypeName,
    String? sFieldLabel,
    String? sFieldName,
    List<String>? aFieldOptions,
    String? sParameterValue,
    String? sParameterUnit,
    String? iSecondaryFieldTypeID,
    String? iHasSecondaryValue,
    String? sSecondaryFieldTypeName,
    String? sParameterSecondaryValue,
    List<String>? aSecondaryParamFieldOptions,
    List<String>? aAllUnits,
    String? iAddedBy,
    String? sReference,
  }) => AServiceAttachedParameters(  iIsPrimary: iIsPrimary ?? _iIsPrimary,
    iParameterID: iParameterID ?? _iParameterID,
    iFieldTypeID: iFieldTypeID ?? _iFieldTypeID,
    sFieldTypeName: sFieldTypeName ?? _sFieldTypeName,
    sFieldLabel: sFieldLabel ?? _sFieldLabel,
    sFieldName: sFieldName ?? _sFieldName,
    aFieldOptions: aFieldOptions ?? _aFieldOptions,
    sParameterValue: sParameterValue ?? _sParameterValue,
    sParameterUnit: sParameterUnit ?? _sParameterUnit,
    iSecondaryFieldTypeID: iSecondaryFieldTypeID ?? _iSecondaryFieldTypeID,
    iHasSecondaryValue: iHasSecondaryValue ?? _iHasSecondaryValue,
    sSecondaryFieldTypeName: sSecondaryFieldTypeName ?? _sSecondaryFieldTypeName,
    sParameterSecondaryValue: sParameterSecondaryValue ?? _sParameterSecondaryValue,
    aSecondaryParamFieldOptions: aSecondaryParamFieldOptions ?? _aSecondaryParamFieldOptions,
    aAllUnits: aAllUnits ?? _aAllUnits,
    iAddedBy: iAddedBy ?? _iAddedBy,
    sReference: sReference ?? _sReference,
  );
  String? get iIsPrimary => _iIsPrimary;
  String? get iParameterID => _iParameterID;
  String? get iFieldTypeID => _iFieldTypeID;
  String? get sFieldTypeName => _sFieldTypeName;
  String? get sFieldLabel => _sFieldLabel;
  String? get sFieldName => _sFieldName;
  List<String>? get aFieldOptions => _aFieldOptions;
  String? get sParameterValue => _sParameterValue;
  String? get sParameterUnit => _sParameterUnit;
  String? get iSecondaryFieldTypeID => _iSecondaryFieldTypeID;
  String? get iHasSecondaryValue => _iHasSecondaryValue;
  String? get sSecondaryFieldTypeName => _sSecondaryFieldTypeName;
  String? get sParameterSecondaryValue => _sParameterSecondaryValue;
  List<String>? get aSecondaryParamFieldOptions => _aSecondaryParamFieldOptions;
  List<String>? get aAllUnits => _aAllUnits;
  String? get iAddedBy => _iAddedBy;
  String? get sReference => _sReference;

  set sParameterSecondaryValue(String? value) {
    _sParameterSecondaryValue = value;
  }

  set sParameterValue(String? value) {
    _sParameterValue = value;
  }


  set sParameterUnit(String? value) {
    _sParameterUnit = value;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iIsPrimary'] = _iIsPrimary;
    map['iParameterID'] = _iParameterID;
    map['iFieldTypeID'] = _iFieldTypeID;
    map['sFieldTypeName'] = _sFieldTypeName;
    map['sFieldLabel'] = _sFieldLabel;
    map['sFieldName'] = _sFieldName;
    map['aFieldOptions'] = _aFieldOptions;
    map['sParameterValue'] = _sParameterValue;
    map['sParameterUnit'] = _sParameterUnit;
    map['iSecondaryFieldTypeID'] = _iSecondaryFieldTypeID;
    map['iHasSecondaryValue'] = _iHasSecondaryValue;
    map['sSecondaryFieldTypeName'] = _sSecondaryFieldTypeName;
    map['sParameterSecondaryValue'] = _sParameterSecondaryValue;
    map['aSecondaryParamFieldOptions'] = _aSecondaryParamFieldOptions;
    map['aAllUnits'] = _aAllUnits;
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


/// bLabResultApproved : false
/// bHasPendingRequest : true
/// iLastLevelVerified : 1
/// iActiveVerificationRequestID : 278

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
class ACultureTestExtras {
  ACultureTestExtras({
    String? sMethods,
    String? sTechnologyContent,
    String? sPincipleContent,
    String? sCulturalFindingsContent,}){
    _sMethods = sMethods;
    _sTechnologyContent = sTechnologyContent;
    _sPincipleContent = sPincipleContent;
    _sCulturalFindingsContent = sCulturalFindingsContent;
  }

  ACultureTestExtras.fromJson(dynamic json) {
    _sMethods = json['sMethods'];
    _sTechnologyContent = json['sTechnologyContent'];
    _sPincipleContent = json['sPincipleContent'];
    _sCulturalFindingsContent = json['sCulturalFindingsContent'];
  }
  String? _sMethods;
  String? _sTechnologyContent;
  String? _sPincipleContent;
  String? _sCulturalFindingsContent;
  ACultureTestExtras copyWith({  String? sMethods,
    String? sTechnologyContent,
    String? sPincipleContent,
    String? sCulturalFindingsContent,
  }) => ACultureTestExtras(  sMethods: sMethods ?? _sMethods,
    sTechnologyContent: sTechnologyContent ?? _sTechnologyContent,
    sPincipleContent: sPincipleContent ?? _sPincipleContent,
    sCulturalFindingsContent: sCulturalFindingsContent ?? _sCulturalFindingsContent,
  );
  String? get sMethods => _sMethods;
  String? get sTechnologyContent => _sTechnologyContent;
  String? get sPincipleContent => _sPincipleContent;
  String? get sCulturalFindingsContent => _sCulturalFindingsContent;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sMethods'] = _sMethods;
    map['sTechnologyContent'] = _sTechnologyContent;
    map['sPincipleContent'] = _sPincipleContent;
    map['sCulturalFindingsContent'] = _sCulturalFindingsContent;
    return map;
  }

}

/// sCommentsLabel : "Comments"
/// sCommentsContent : "Empiric therapy&nbsp;may be de-escalated based on susceptibility profile. Monitor for treatment response; consider debridement if needed for wound healing."
/// iIsEnabledComments : "1"
/// sCommentsContentType : "5"

class AComments {
  AComments({
    String? sCommentsLabel,
    String? sCommentsContent,
    String? iIsEnabledComments,
    String? sCommentsContentType,}){
    _sCommentsLabel = sCommentsLabel;
    _sCommentsContent = sCommentsContent;
    _iIsEnabledComments = iIsEnabledComments;
    _sCommentsContentType = sCommentsContentType;
  }

  AComments.fromJson(dynamic json) {
    _sCommentsLabel = json['sCommentsLabel'];
    _sCommentsContent = json['sCommentsContent'];
    _iIsEnabledComments = json['iIsEnabledComments'];
    _sCommentsContentType = json['sCommentsContentType'];
  }
  String? _sCommentsLabel;
  String? _sCommentsContent;
  String? _iIsEnabledComments;
  String? _sCommentsContentType;
  AComments copyWith({  String? sCommentsLabel,
    String? sCommentsContent,
    String? iIsEnabledComments,
    String? sCommentsContentType,
  }) => AComments(  sCommentsLabel: sCommentsLabel ?? _sCommentsLabel,
    sCommentsContent: sCommentsContent ?? _sCommentsContent,
    iIsEnabledComments: iIsEnabledComments ?? _iIsEnabledComments,
    sCommentsContentType: sCommentsContentType ?? _sCommentsContentType,
  );
  String? get sCommentsLabel => _sCommentsLabel;
  String? get sCommentsContent => _sCommentsContent;
  String? get iIsEnabledComments => _iIsEnabledComments;
  String? get sCommentsContentType => _sCommentsContentType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCommentsLabel'] = _sCommentsLabel;
    map['sCommentsContent'] = _sCommentsContent;
    map['iIsEnabledComments'] = _iIsEnabledComments;
    map['sCommentsContentType'] = _sCommentsContentType;
    return map;
  }

}

/// sNotesLabel : "Notes"
/// sNotesCotent : "Sample was properly collected and transported under sterile conditions."
/// iIsEnabledNotes : "1"
/// iNotesContentType : "2"

class AInterpretation {
  AInterpretation({
    String? sInterpretationLabel,
    String? sInterpretationCotent,
    String? iIsEnabledInterpretation,
    String? iInterpretationContentType,
  }) {
    _sInterpretationLabel = sInterpretationLabel;
    _sInterpretationCotent = sInterpretationCotent;
    _iIsEnabledInterpretation = iIsEnabledInterpretation;
    _iInterpretationContentType = iInterpretationContentType;
  }

  AInterpretation.fromJson(dynamic json) {
    _sInterpretationLabel = json['sInterpretationLabel'];
    _sInterpretationCotent = json['sInterpretationCotent'];
    _sInterpretationCotent =
        Utils.htmlToPlainText(_sInterpretationCotent ?? "");
    _iIsEnabledInterpretation = json['iIsEnabledInterpretation'];
    _iInterpretationContentType = json['iInterpretationContentType'];
  }

  String? _sInterpretationLabel;
  String? _sInterpretationCotent;
  String? _iIsEnabledInterpretation;
  String? _iInterpretationContentType;

  AInterpretation copyWith({
    String? sInterpretationLabel,
    String? sInterpretationCotent,
    String? iIsEnabledInterpretation,
    String? iInterpretationContentType,
  }) =>
      AInterpretation(
        sInterpretationLabel: sInterpretationLabel ?? _sInterpretationLabel,
        sInterpretationCotent: sInterpretationCotent ?? _sInterpretationCotent,
        iIsEnabledInterpretation:
        iIsEnabledInterpretation ?? _iIsEnabledInterpretation,
        iInterpretationContentType:
        iInterpretationContentType ?? _iInterpretationContentType,
      );

  String? get sInterpretationLabel => _sInterpretationLabel;
  String? get sInterpretationCotent => _sInterpretationCotent;
  String? get iIsEnabledInterpretation => _iIsEnabledInterpretation;
  String? get iInterpretationContentType => _iInterpretationContentType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sInterpretationLabel'] = _sInterpretationLabel;
    map['sInterpretationCotent'] = _sInterpretationCotent;
    map['iIsEnabledInterpretation'] = _iIsEnabledInterpretation;
    map['iInterpretationContentType'] = _iInterpretationContentType;
    return map;
  }
}

class ANotes {
  ANotes({
    String? sNotesLabel,
    String? sNotesCotent,
    String? iIsEnabledNotes,
    String? iNotesContentType,
  }) {
    _sNotesLabel = sNotesLabel;
    _sNotesCotent = sNotesCotent;
    _iIsEnabledNotes = iIsEnabledNotes;
    _iNotesContentType = iNotesContentType;
  }

  ANotes.fromJson(dynamic json) {
    _sNotesLabel = json['sNotesLabel'];
    _sNotesCotent = json['sNotesCotent'];
    _sNotesCotent = Utils.htmlToPlainText(_sNotesCotent ?? "");
    _iIsEnabledNotes = json['iIsEnabledNotes'];

    _iNotesContentType = json['iNotesContentType'];
  }

  String? _sNotesLabel;
  String? _sNotesCotent;
  String? _iIsEnabledNotes;
  String? _iNotesContentType;

  ANotes copyWith({
    String? sNotesLabel,
    String? sNotesCotent,
    String? iIsEnabledNotes,
    String? iNotesContentType,
  }) =>
      ANotes(
        sNotesLabel: sNotesLabel ?? _sNotesLabel,
        sNotesCotent: sNotesCotent ?? _sNotesCotent,
        iIsEnabledNotes: iIsEnabledNotes ?? _iIsEnabledNotes,
        iNotesContentType: iNotesContentType ?? _iNotesContentType,
      );

  String? get sNotesLabel => _sNotesLabel;
  String? get sNotesCotent => _sNotesCotent;
  String? get iIsEnabledNotes => _iIsEnabledNotes;
  String? get iNotesContentType => _iNotesContentType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sNotesLabel'] = _sNotesLabel;
    map['sNotesCotent'] = _sNotesCotent;
    map['iIsEnabledNotes'] = _iIsEnabledNotes;
    map['iNotesContentType'] = _iNotesContentType;
    return map;
  }
}