import 'package:medixcel_test_pro360/common/utils.dart';

import '../labTechnician/verification_leveltwo_details.dart';

class Verificationlistresponse {
  Verificationlistresponse({
    bool? success,
    List<VerificationData>? data,
    num? recordsTotal,
  }) {
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
  }
  Verificationlistresponse.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(VerificationData.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<VerificationData>? _data;
  num? _recordsTotal;
  Verificationlistresponse copyWith({
    bool? success,
    List<VerificationData>? data,
    num? recordsTotal,
  }) =>
      Verificationlistresponse(
        success: success ?? _success,
        data: data ?? _data,
        recordsTotal: recordsTotal ?? _recordsTotal,
      );
  bool? get success => _success;
  List<VerificationData>? get data => _data;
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

class VerificationData {
  VerificationData({
    String? scheduleId,
    String? scheduleDate,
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
    AProfile? aProfileReport,
    AStatusDetails? aStatusDetails,
    OBill? oBill,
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
    List<ATestDetais>? aTestDetais,
  }) {
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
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
    _oBill = oBill;
    _aProfileReport = aProfileReport;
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
    _aTestDetais = aTestDetais;
  }

  set isNeedCheckBox(bool? value) {
    _isNeedCheckBox = value;
  }

  VerificationData.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _iSampleToBeCollectedAt = json['iSampleToBeCollectedAt'];
    _iPatientID = json['iPatientID'];
    _sPatientName = json['sPatientName'];
    _sPatientNo = json['sPatientNo'];
    _sAbhaID = json['sAbhaID'];
    _iTestID = json['iTestID'];
    _isCultureTest = json['isCultureTest'];
    _iGrowthNoGrowth = json['iGrowthNoGrowth'];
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
    _oBill = json['oBill'] != null ? OBill.fromJson(json['oBill']) : null;
    _aProfileReport = json['aProfileReport'] != null
        ? AProfile.fromJson(json['aProfileReport'])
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
    if (json['aTestDetais'] != null) {
      _aTestDetais = [];
      json['aTestDetais'].forEach((v) {
        _aTestDetais?.add(ATestDetais.fromJson(v));
      });
    }
    _oReport =
        json['oReport'] != null ? OReport.fromJson(json['oReport']) : null;
  }
  String? _scheduleId;
  String? _scheduleDate;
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
  OBill? _oBill;
  AProfile? _aProfileReport;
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
  List<ATestDetais>? _aTestDetais;
  VerificationData copyWith({
    String? scheduleId,
    String? scheduleDate,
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
    OBill? oBill,
    AProfile? aProfileReport,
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
    List<ATestDetais>? aTestDetais,
  }) =>
      VerificationData(
        scheduleId: scheduleId ?? _scheduleId,
        scheduleDate: scheduleDate ?? _scheduleDate,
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
        oBill: oBill ?? _oBill,
        aProfileReport: aProfileReport ?? _aProfileReport,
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
        aTestDetais: aTestDetais ?? _aTestDetais,
      );
  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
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
  OBill? get oBill => _oBill;
  AProfile? get aProfileReport => _aProfileReport;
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
  List<ATestDetais>? get aTestDetais => _aTestDetais;

  set iStatusID(String? value) {
    _iStatusID = value;
  }

  set aTestDetais(List<ATestDetais>? value) {
    _aTestDetais = value;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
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

    if (_oBill != null) {
      map['oBill'] = _oBill?.toJson();
    }
    if (_aProfileReport != null) {
      map['aProfileReport'] = _aProfileReport?.toJson();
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
    if (_aTestDetais != null) {
      map['aTestDetais'] = _aTestDetais?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// iBillID : 586
/// sBillNo : "CB-586"
/// dBillDate : "2024-11-07"
/// iGrandAmount : 1500
/// iDiscount : 75
/// iNetAmount : 1425
/// iTotalPaidAmount : 1000
/// iPendingAmount : 425
/// oItems : [{"iTestID":"214","sTestName":"CBC0001","iAmount":1000},{"iTestID":"26","sTestName":"Lipid profile","iAmount":500}]
/// oPayments : [{"iPaymentID":294,"dPaymentDate":"2024-11-07","iPaidAmount":1000,"sPaymentMode":"Cash","sPaymentNotes":"Cash"}]

class OBill {
  OBill({
    num? iBillID,
    String? sBillNo,
    String? dBillDate,
    num? iGrandAmount,
    num? iDiscount,
    num? iNetAmount,
    num? iTotalPaidAmount,
    num? iPendingAmount,
    List<OItems>? oItems,
    List<OPayments>? oPayments,
  }) {
    _iBillID = iBillID;
    _sBillNo = sBillNo;
    _dBillDate = dBillDate;
    _iGrandAmount = iGrandAmount;
    _iDiscount = iDiscount;
    _iNetAmount = iNetAmount;
    _iTotalPaidAmount = iTotalPaidAmount;
    _iPendingAmount = iPendingAmount;
    _oItems = oItems;
    _oPayments = oPayments;
  }

  OBill.fromJson(dynamic json) {
    _iBillID = json['iBillID'];
    _sBillNo = json['sBillNo'];
    _dBillDate = json['dBillDate'];
    _iGrandAmount = json['iGrandAmount'];
    _iDiscount = json['iDiscount'];
    _iNetAmount = json['iNetAmount'];
    _iTotalPaidAmount = json['iTotalPaidAmount'];
    _iPendingAmount = json['iPendingAmount'];
    if (json['oItems'] != null) {
      _oItems = [];
      json['oItems'].forEach((v) {
        _oItems?.add(OItems.fromJson(v));
      });
    }
    if (json['oPayments'] != null) {
      _oPayments = [];
      json['oPayments'].forEach((v) {
        _oPayments?.add(OPayments.fromJson(v));
      });
    }
  }
  num? _iBillID;
  String? _sBillNo;
  String? _dBillDate;
  num? _iGrandAmount;
  num? _iDiscount;
  num? _iNetAmount;
  num? _iTotalPaidAmount;
  num? _iPendingAmount;
  List<OItems>? _oItems;
  List<OPayments>? _oPayments;
  OBill copyWith({
    num? iBillID,
    String? sBillNo,
    String? dBillDate,
    num? iGrandAmount,
    num? iDiscount,
    num? iNetAmount,
    num? iTotalPaidAmount,
    num? iPendingAmount,
    List<OItems>? oItems,
    List<OPayments>? oPayments,
  }) =>
      OBill(
        iBillID: iBillID ?? _iBillID,
        sBillNo: sBillNo ?? _sBillNo,
        dBillDate: dBillDate ?? _dBillDate,
        iGrandAmount: iGrandAmount ?? _iGrandAmount,
        iDiscount: iDiscount ?? _iDiscount,
        iNetAmount: iNetAmount ?? _iNetAmount,
        iTotalPaidAmount: iTotalPaidAmount ?? _iTotalPaidAmount,
        iPendingAmount: iPendingAmount ?? _iPendingAmount,
        oItems: oItems ?? _oItems,
        oPayments: oPayments ?? _oPayments,
      );
  num? get iBillID => _iBillID;
  String? get sBillNo => _sBillNo;
  String? get dBillDate => _dBillDate;
  num? get iGrandAmount => _iGrandAmount;
  num? get iDiscount => _iDiscount;
  num? get iNetAmount => _iNetAmount;
  num? get iTotalPaidAmount => _iTotalPaidAmount;
  num? get iPendingAmount => _iPendingAmount;
  List<OItems>? get oItems => _oItems;
  List<OPayments>? get oPayments => _oPayments;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iBillID'] = _iBillID;
    map['sBillNo'] = _sBillNo;
    map['dBillDate'] = _dBillDate;
    map['iGrandAmount'] = _iGrandAmount;
    map['iDiscount'] = _iDiscount;
    map['iNetAmount'] = _iNetAmount;
    map['iTotalPaidAmount'] = _iTotalPaidAmount;
    map['iPendingAmount'] = _iPendingAmount;
    if (_oItems != null) {
      map['oItems'] = _oItems?.map((v) => v.toJson()).toList();
    }
    if (_oPayments != null) {
      map['oPayments'] = _oPayments?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// iPaymentID : 294
/// dPaymentDate : "2024-11-07"
/// iPaidAmount : 1000
/// sPaymentMode : "Cash"
/// sPaymentNotes : "Cash"

class OPayments {
  OPayments({
    num? iPaymentID,
    String? dPaymentDate,
    num? iPaidAmount,
    String? sPaymentMode,
    String? sPaymentNotes,
  }) {
    _iPaymentID = iPaymentID;
    _dPaymentDate = dPaymentDate;
    _iPaidAmount = iPaidAmount;
    _sPaymentMode = sPaymentMode;
    _sPaymentNotes = sPaymentNotes;
  }

  OPayments.fromJson(dynamic json) {
    _iPaymentID = json['iPaymentID'];
    _dPaymentDate = json['dPaymentDate'];
    _iPaidAmount = json['iPaidAmount'];
    _sPaymentMode = json['sPaymentMode'];
    _sPaymentNotes = json['sPaymentNotes'];
  }
  num? _iPaymentID;
  String? _dPaymentDate;
  num? _iPaidAmount;
  String? _sPaymentMode;
  String? _sPaymentNotes;
  OPayments copyWith({
    num? iPaymentID,
    String? dPaymentDate,
    num? iPaidAmount,
    String? sPaymentMode,
    String? sPaymentNotes,
  }) =>
      OPayments(
        iPaymentID: iPaymentID ?? _iPaymentID,
        dPaymentDate: dPaymentDate ?? _dPaymentDate,
        iPaidAmount: iPaidAmount ?? _iPaidAmount,
        sPaymentMode: sPaymentMode ?? _sPaymentMode,
        sPaymentNotes: sPaymentNotes ?? _sPaymentNotes,
      );
  num? get iPaymentID => _iPaymentID;
  String? get dPaymentDate => _dPaymentDate;
  num? get iPaidAmount => _iPaidAmount;
  String? get sPaymentMode => _sPaymentMode;
  String? get sPaymentNotes => _sPaymentNotes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iPaymentID'] = _iPaymentID;
    map['dPaymentDate'] = _dPaymentDate;
    map['iPaidAmount'] = _iPaidAmount;
    map['sPaymentMode'] = _sPaymentMode;
    map['sPaymentNotes'] = _sPaymentNotes;
    return map;
  }
}

/// iTestID : "214"
/// sTestName : "CBC0001"
/// iAmount : 1000

class OItems {
  OItems({
    String? iTestID,
    String? sTestName,
    num? iAmount,
  }) {
    _iTestID = iTestID;
    _sTestName = sTestName;
    _iAmount = iAmount;
  }

  OItems.fromJson(dynamic json) {
    _iTestID = json['iTestID'];
    _sTestName = json['sTestName'];
    _iAmount = json['iAmount'];
  }
  String? _iTestID;
  String? _sTestName;
  num? _iAmount;
  OItems copyWith({
    String? iTestID,
    String? sTestName,
    num? iAmount,
  }) =>
      OItems(
        iTestID: iTestID ?? _iTestID,
        sTestName: sTestName ?? _sTestName,
        iAmount: iAmount ?? _iAmount,
      );
  String? get iTestID => _iTestID;
  String? get sTestName => _sTestName;
  num? get iAmount => _iAmount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iTestID'] = _iTestID;
    map['sTestName'] = _sTestName;
    map['iAmount'] = _iAmount;
    return map;
  }
}

/// sName : ""
/// sUrl : ""
/// sUrl_2 : ""
/// sNotes : ""
/// sAddedBy : ""
/// dDateTime : ""

class AProfile {
  AProfile({
    String? sName,
    String? sUrl,
    String? sUrl2,
    String? sNotes,
    String? sAddedBy,
    String? dDateTime,
  }) {
    _sName = sName;
    _sUrl = sUrl;
    _sUrl2 = sUrl2;
    _sNotes = sNotes;
    _sAddedBy = sAddedBy;
    _dDateTime = dDateTime;
  }

  AProfile.fromJson(dynamic json) {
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
  AProfile copyWith({
    String? sName,
    String? sUrl,
    String? sUrl2,
    String? sNotes,
    String? sAddedBy,
    String? dDateTime,
  }) =>
      AProfile(
        sName: sName ?? _sName,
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

/// iDepartmentID : "4"
/// sDepartmentName : "Clinical Pathology"
/// iTestID : "273"
/// sTestCode : "-"
/// sTestName : "Total WBC count "
/// sTestNo : "TP2506100561"
/// sStatus : "Sample Accession"
/// iStatusID : "17"
/// aStatusDetails : {"bLabResultApproved":false,"bHasPendingRequest":false,"iLastLevelVerified":0,"iActiveVerificationRequestID":0}
/// iVerificationLevels : "2"
/// bAllowDirectLevel2Verification : true
/// aServiceAttachedParameters : [{"iParameterID":"487","iFieldTypeID":"1","sFieldTypeName":"Text Box","sFieldLabel":"Total WBC count","sFieldName":"FD-00487","aFieldOptions":[],"sParameterValue":"","sParameterUnit":"","aAllUnits":["cell/cumm"],"iAddedBy":"","sReference":"4000-11000"},{"iParameterID":"543","iFieldTypeID":"5","sFieldTypeName":"Select Box","sFieldLabel":"V.D.R.L","sFieldName":"FD-00543","aFieldOptions":["Reactive","Non Reactive"],"sParameterValue":"","sParameterUnit":"","aAllUnits":[],"iAddedBy":"","sReference":""},{"iParameterID":"544","iFieldTypeID":"5","sFieldTypeName":"Select Box","sFieldLabel":"Qualitative Rapid Detection of HCG","sFieldName":"FD-00544","aFieldOptions":["Positive","Negative"],"sParameterValue":"","sParameterUnit":"","aAllUnits":[],"iAddedBy":"","sReference":""}]
/// aResultApprovalActionHistory : [{"iStageId":"1","sStageName":"Workorder Registration","dDate":"19-06-2025","tTime":"12:51","sNote":"","sUser":"Saina LabManager","iUserID":"8","iDeleted":"1","iWorkflowInstanceCsId":"207000","sStageColorCode":"#bdbdbd"},{"iStageId":"16","sStageName":"Sample Collection","dDate":"19-06-2025","tTime":"12:51","sNote":"Auto Transition","sUser":"Saina LabManager","iUserID":"8","iDeleted":"1","iWorkflowInstanceCsId":"207007","sStageColorCode":"#bdbdbd"},{"iStageId":"17","sStageName":"Sample Accession","dDate":"19-06-2025","tTime":"12:51","sNote":"Auto Transition","sUser":"Saina LabManager","iUserID":"8","iDeleted":"0","iWorkflowInstanceCsId":"207014","sStageColorCode":"#bdbdbd"}]
/// oSampleData : {"iSampleTypeID":"52","iTestID":"273","sTestName":"Total WBC count ","sSampleType":"Whole Blood","iSampleCollectionInstanceID":"39221","iSampleRequestID":"80092","iSampleNo":"25061910002","dCollectionDatetime":"2025-06-19 12:51:25","iSampleToBeCollectedAt":"1","aSamplesImages":[],"sExternalSampleNo":"","collectedByID":"8","sCollectedByName":"Saina LabManager","bIsCollected":"1"}

class ATestDetais {
  ATestDetais({
    String? iDepartmentID,
    String? sDepartmentName,
    String? iTestID,
    String? sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    bool? isNeedCheckBox,
    String? iStatusID,
    num? fTestPrice,
    AStatusDetails? aStatusDetails,
    String? iVerificationLevels,
    bool? bAllowDirectLevel2Verification,
    List<AServiceAttachedParameters>? aServiceAttachedParameters,
    List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
    OSampleData? oSampleData,
    AInterpretation? aInterpretation,
    ANotes? aNotes,
  }) {
    _iDepartmentID = iDepartmentID;
    _sDepartmentName = sDepartmentName;
    _iTestID = iTestID;
    _sTestCode = sTestCode;
    _sTestName = sTestName;
    _sTestNo = sTestNo;
    _sStatus = sStatus;
    _isNeedCheckBox = isNeedCheckBox;
    _iStatusID = iStatusID;
    _fTestPrice = fTestPrice;
    _aStatusDetails = aStatusDetails;
    _iVerificationLevels = iVerificationLevels;
    _bAllowDirectLevel2Verification = bAllowDirectLevel2Verification;
    _aServiceAttachedParameters = aServiceAttachedParameters;
    _aResultApprovalActionHistory = aResultApprovalActionHistory;
    _oSampleData = oSampleData;
    _aInterpretation = aInterpretation;
    _aNotes = aNotes;
  }

  ATestDetais.fromJson(dynamic json) {
    _iDepartmentID = json['iDepartmentID'];
    _sDepartmentName = json['sDepartmentName'];
    _iTestID = json['iTestID'];
    _sTestCode = json['sTestCode'];
    _sTestName = json['sTestName'];
    _sTestNo = json['sTestNo'];
    _sStatus = json['sStatus'];
    _isNeedCheckBox = json['isNeedCheckBox'];
    _iStatusID = json['iStatusID'];
    _fTestPrice = json['fTestPrice'];
    _aStatusDetails = json['aStatusDetails'] != null
        ? AStatusDetails.fromJson(json['aStatusDetails'])
        : null;
    _iVerificationLevels = json['iVerificationLevels'];
    _bAllowDirectLevel2Verification = json['bAllowDirectLevel2Verification'];
    if (json['aServiceAttachedParameters'] != null) {
      _aServiceAttachedParameters = [];
      json['aServiceAttachedParameters'].forEach((v) {
        _aServiceAttachedParameters
            ?.add(AServiceAttachedParameters.fromJson(v));
      });
    }
    if (json['aResultApprovalActionHistory'] != null) {
      _aResultApprovalActionHistory = [];
      json['aResultApprovalActionHistory'].forEach((v) {
        _aResultApprovalActionHistory
            ?.add(AResultApprovalActionHistory.fromJson(v));
      });
    }
    _oSampleData = json['oSampleData'] != null
        ? OSampleData.fromJson(json['oSampleData'])
        : null;
    try {
      _aInterpretation = json['aInterpretation'] != null
          ? AInterpretation.fromJson(json['aInterpretation'])
          : null;
    } catch (e) {}
    try {
      _aNotes = json['aNotes'] != null ? ANotes.fromJson(json['aNotes']) : null;
    } catch (e) {}
  }

  String? _iDepartmentID;
  String? _sDepartmentName;
  String? _iTestID;
  String? _sTestCode;
  String? _sTestName;
  String? _sTestNo;
  String? _sStatus;
  bool? _isNeedCheckBox;
  String? _iStatusID;
  num? _fTestPrice;
  AStatusDetails? _aStatusDetails;
  String? _iVerificationLevels;
  bool? _bAllowDirectLevel2Verification;
  List<AServiceAttachedParameters>? _aServiceAttachedParameters;
  List<AResultApprovalActionHistory>? _aResultApprovalActionHistory;
  OSampleData? _oSampleData;
  AInterpretation? _aInterpretation;
  ANotes? _aNotes;

  ATestDetais copyWith({
    String? iDepartmentID,
    String? sDepartmentName,
    String? iTestID,
    String? sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    bool? isNeedCheckBox,
    String? iStatusID,
    num? fTestPrice,
    AStatusDetails? aStatusDetails,
    String? iVerificationLevels,
    bool? bAllowDirectLevel2Verification,
    List<AServiceAttachedParameters>? aServiceAttachedParameters,
    List<AResultApprovalActionHistory>? aResultApprovalActionHistory,
    OSampleData? oSampleData,
    AInterpretation? aInterpretation,
    ANotes? aNotes,
  }) =>
      ATestDetais(
        iDepartmentID: iDepartmentID ?? _iDepartmentID,
        sDepartmentName: sDepartmentName ?? _sDepartmentName,
        iTestID: iTestID ?? _iTestID,
        sTestCode: sTestCode ?? _sTestCode,
        sTestName: sTestName ?? _sTestName,
        sTestNo: sTestNo ?? _sTestNo,
        sStatus: sStatus ?? _sStatus,
        isNeedCheckBox: isNeedCheckBox ?? _isNeedCheckBox,
        iStatusID: iStatusID ?? _iStatusID,
        fTestPrice: fTestPrice ?? _fTestPrice,
        aStatusDetails: aStatusDetails ?? _aStatusDetails,
        iVerificationLevels: iVerificationLevels ?? _iVerificationLevels,
        bAllowDirectLevel2Verification:
            bAllowDirectLevel2Verification ?? _bAllowDirectLevel2Verification,
        aServiceAttachedParameters:
            aServiceAttachedParameters ?? _aServiceAttachedParameters,
        aResultApprovalActionHistory:
            aResultApprovalActionHistory ?? _aResultApprovalActionHistory,
        oSampleData: oSampleData ?? _oSampleData,
        aInterpretation: aInterpretation ?? _aInterpretation,
        aNotes: aNotes ?? _aNotes,
      );

  String? get iDepartmentID => _iDepartmentID;
  String? get sDepartmentName => _sDepartmentName;
  String? get iTestID => _iTestID;
  String? get sTestCode => _sTestCode;
  String? get sTestName => _sTestName;
  String? get sTestNo => _sTestNo;
  String? get sStatus => _sStatus;
  bool? get isNeedCheckBox => _isNeedCheckBox;
  String? get iStatusID => _iStatusID;
  num? get fTestPrice => _fTestPrice;

  set iStatusID(String? value) {
    _iStatusID = value;
  }

  AStatusDetails? get aStatusDetails => _aStatusDetails;
  String? get iVerificationLevels => _iVerificationLevels;
  bool? get bAllowDirectLevel2Verification => _bAllowDirectLevel2Verification;
  List<AServiceAttachedParameters>? get aServiceAttachedParameters =>
      _aServiceAttachedParameters;
  List<AResultApprovalActionHistory>? get aResultApprovalActionHistory =>
      _aResultApprovalActionHistory;
  OSampleData? get oSampleData => _oSampleData;
  AInterpretation? get aInterpretation => _aInterpretation;
  ANotes? get aNotes => _aNotes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iDepartmentID'] = _iDepartmentID;
    map['sDepartmentName'] = _sDepartmentName;
    map['iTestID'] = _iTestID;
    map['sTestCode'] = _sTestCode;
    map['sTestName'] = _sTestName;
    map['sTestNo'] = _sTestNo;
    map['sStatus'] = _sStatus;
    map['isNeedCheckBox'] = _isNeedCheckBox;
    map['iStatusID'] = _iStatusID;
    map['fTestPrice'] = _fTestPrice;
    if (_aStatusDetails != null) {
      map['aStatusDetails'] = _aStatusDetails?.toJson();
    }
    map['iVerificationLevels'] = _iVerificationLevels;
    map['bAllowDirectLevel2Verification'] = _bAllowDirectLevel2Verification;
    if (_aServiceAttachedParameters != null) {
      map['aServiceAttachedParameters'] =
          _aServiceAttachedParameters?.map((v) => v.toJson()).toList();
    }
    if (_aResultApprovalActionHistory != null) {
      map['aResultApprovalActionHistory'] =
          _aResultApprovalActionHistory?.map((v) => v.toJson()).toList();
    }
    if (_oSampleData != null) {
      map['oSampleData'] = _oSampleData?.toJson();
    }
    if (_aInterpretation != null) {
      map['aInterpretation'] = _aInterpretation?.toJson();
    }
    if (_aNotes != null) {
      map['aNotes'] = _aNotes?.toJson();
    }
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
