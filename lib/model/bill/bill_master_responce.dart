/// billData : [{"iBillID":"6898","sBillNo":"CB-6898","dBillDate":"03-04-2025","iScheduleID":"6903","iPatientID":"6138","sPatientName":"Aasha Shinde","sBillAmount":"","sPaidAmount":100,"sNetAmount":"1200","sDiscountAmount":0,"sPendingAmount":0,"sStatus":"Paid","oBillItems":[{"sItemype":"Test","iTestID":"275","sTestName":"Differential leukocyte count","iAmount":0,"sAccessionNo":"TP2504100011"}],"oPayment":[{"iPaymentID":2152,"dPaymentDate":"2025-04-03","iPaidAmount":100,"sPaymentMode":"Cash","sPaymentNotes":"Cash"}]},null]
/// recordsTotal : 1

class BillMasterResponce {
  BillMasterResponce({
      List<BillData>? billData, 
      num? recordsTotal,}){
    _billData = billData;
    _recordsTotal = recordsTotal;
}

  BillMasterResponce.fromJson(dynamic json) {
    if (json['data'] != null) {
      _billData = [];
      json['data'].forEach((v) {
        _billData?.add(BillData.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  List<BillData>? _billData;
  num? _recordsTotal;
BillMasterResponce copyWith({  List<BillData>? billData,
  num? recordsTotal,
}) => BillMasterResponce(  billData: billData ?? _billData,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  List<BillData>? get billData => _billData;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_billData != null) {
      map['data'] = _billData?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }

}

/// iBillID : "6898"
/// sBillNo : "CB-6898"
/// dBillDate : "03-04-2025"
/// iScheduleID : "6903"
/// iPatientID : "6138"
/// sPatientName : "Aasha Shinde"
/// sBillAmount : ""
/// sPaidAmount : 100
/// sNetAmount : "1200"
/// sDiscountAmount : 0
/// sPendingAmount : 0
/// sStatus : "Paid"
/// oBillItems : [{"sItemype":"Test","iTestID":"275","sTestName":"Differential leukocyte count","iAmount":0,"sAccessionNo":"TP2504100011"}]
/// oPayment : [{"iPaymentID":2152,"dPaymentDate":"2025-04-03","iPaidAmount":100,"sPaymentMode":"Cash","sPaymentNotes":"Cash"}]

class BillData {
  BillData({
      String? iBillID, 
      String? sBillNo, 
      String? dBillDate, 
      String? iScheduleID, 
      String? iPatientID, 
      String? sPatientName, 
      String? sBillAmount, 
      num? sPaidAmount, 
      String? sNetAmount, 
      num? sDiscountAmount, 
      num? sPendingAmount, 
      String? sStatus, 
      List<OBillItems>? oBillItems, 
      List<OPayment>? oPayment,}){
    _iBillID = iBillID;
    _sBillNo = sBillNo;
    _dBillDate = dBillDate;
    _iScheduleID = iScheduleID;
    _iPatientID = iPatientID;
    _sPatientName = sPatientName;
    _sBillAmount = sBillAmount;
    _sPaidAmount = sPaidAmount;
    _sNetAmount = sNetAmount;
    _sDiscountAmount = sDiscountAmount;
    _sPendingAmount = sPendingAmount;
    _sStatus = sStatus;
    _oBillItems = oBillItems;
    _oPayment = oPayment;
}

  BillData.fromJson(dynamic json) {
    _iBillID = json['iBillID'];
    _sBillNo = json['sBillNo'];
    _dBillDate = json['dBillDate'];
    _iScheduleID = json['iScheduleID'];
    _iPatientID = json['iPatientID'];
    _sPatientName = json['sPatientName'];
    _sBillAmount = json['sBillAmount'];
    _sPaidAmount = json['sPaidAmount'];
    _sNetAmount = json['sNetAmount'];
    _sDiscountAmount = json['sDiscountAmount'];
    _sPendingAmount = json['sPendingAmount'];
    _sStatus = json['sStatus'];
    if (json['oBillItems'] != null) {
      _oBillItems = [];
      json['oBillItems'].forEach((v) {
        _oBillItems?.add(OBillItems.fromJson(v));
      });
    }
    if (json['oPayment'] != null) {
      _oPayment = [];
      json['oPayment'].forEach((v) {
        _oPayment?.add(OPayment.fromJson(v));
      });
    }
  }
  String? _iBillID;
  String? _sBillNo;
  String? _dBillDate;
  String? _iScheduleID;
  String? _iPatientID;
  String? _sPatientName;
  String? _sBillAmount;
  num? _sPaidAmount;
  String? _sNetAmount;
  num? _sDiscountAmount;
  num? _sPendingAmount;
  String? _sStatus;
  List<OBillItems>? _oBillItems;
  List<OPayment>? _oPayment;
BillData copyWith({  String? iBillID,
  String? sBillNo,
  String? dBillDate,
  String? iScheduleID,
  String? iPatientID,
  String? sPatientName,
  String? sBillAmount,
  num? sPaidAmount,
  String? sNetAmount,
  num? sDiscountAmount,
  num? sPendingAmount,
  String? sStatus,
  List<OBillItems>? oBillItems,
  List<OPayment>? oPayment,
}) => BillData(  iBillID: iBillID ?? _iBillID,
  sBillNo: sBillNo ?? _sBillNo,
  dBillDate: dBillDate ?? _dBillDate,
  iScheduleID: iScheduleID ?? _iScheduleID,
  iPatientID: iPatientID ?? _iPatientID,
  sPatientName: sPatientName ?? _sPatientName,
  sBillAmount: sBillAmount ?? _sBillAmount,
  sPaidAmount: sPaidAmount ?? _sPaidAmount,
  sNetAmount: sNetAmount ?? _sNetAmount,
  sDiscountAmount: sDiscountAmount ?? _sDiscountAmount,
  sPendingAmount: sPendingAmount ?? _sPendingAmount,
  sStatus: sStatus ?? _sStatus,
  oBillItems: oBillItems ?? _oBillItems,
  oPayment: oPayment ?? _oPayment,
);
  String? get iBillID => _iBillID;
  String? get sBillNo => _sBillNo;
  String? get dBillDate => _dBillDate;
  String? get iScheduleID => _iScheduleID;
  String? get iPatientID => _iPatientID;
  String? get sPatientName => _sPatientName;
  String? get sBillAmount => _sBillAmount;
  num? get sPaidAmount => _sPaidAmount;
  String? get sNetAmount => _sNetAmount;
  num? get sDiscountAmount => _sDiscountAmount;
  num? get sPendingAmount => _sPendingAmount;
  String? get sStatus => _sStatus;
  List<OBillItems>? get oBillItems => _oBillItems;
  List<OPayment>? get oPayment => _oPayment;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iBillID'] = _iBillID;
    map['sBillNo'] = _sBillNo;
    map['dBillDate'] = _dBillDate;
    map['iScheduleID'] = _iScheduleID;
    map['iPatientID'] = _iPatientID;
    map['sPatientName'] = _sPatientName;
    map['sBillAmount'] = _sBillAmount;
    map['sPaidAmount'] = _sPaidAmount;
    map['sNetAmount'] = _sNetAmount;
    map['sDiscountAmount'] = _sDiscountAmount;
    map['sPendingAmount'] = _sPendingAmount;
    map['sStatus'] = _sStatus;
    if (_oBillItems != null) {
      map['oBillItems'] = _oBillItems?.map((v) => v.toJson()).toList();
    }
    if (_oPayment != null) {
      map['oPayment'] = _oPayment?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iPaymentID : 2152
/// dPaymentDate : "2025-04-03"
/// iPaidAmount : 100
/// sPaymentMode : "Cash"
/// sPaymentNotes : "Cash"

class OPayment {
  OPayment({
      num? iPaymentID, 
      String? dPaymentDate, 
      num? iPaidAmount, 
      String? sPaymentMode, 
      String? sPaymentNotes,}){
    _iPaymentID = iPaymentID;
    _dPaymentDate = dPaymentDate;
    _iPaidAmount = iPaidAmount;
    _sPaymentMode = sPaymentMode;
    _sPaymentNotes = sPaymentNotes;
}

  OPayment.fromJson(dynamic json) {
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
OPayment copyWith({  num? iPaymentID,
  String? dPaymentDate,
  num? iPaidAmount,
  String? sPaymentMode,
  String? sPaymentNotes,
}) => OPayment(  iPaymentID: iPaymentID ?? _iPaymentID,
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

/// sItemype : "Test"
/// iTestID : "275"
/// sTestName : "Differential leukocyte count"
/// iAmount : 0
/// sAccessionNo : "TP2504100011"

class OBillItems {
  OBillItems({
      String? sItemype, 
      String? iTestID, 
      String? sTestName, 
      num? iAmount, 
      String? sAccessionNo,}){
    _sItemype = sItemype;
    _iTestID = iTestID;
    _sTestName = sTestName;
    _iAmount = iAmount;
    _sAccessionNo = sAccessionNo;
}

  OBillItems.fromJson(dynamic json) {
    _sItemype = json['sItemype'];
    _iTestID = json['iTestID'];
    _sTestName = json['sTestName'];
    _iAmount = json['iAmount'];
    _sAccessionNo = json['sAccessionNo'];
  }
  String? _sItemype;
  String? _iTestID;
  String? _sTestName;
  num? _iAmount;
  String? _sAccessionNo;
OBillItems copyWith({  String? sItemype,
  String? iTestID,
  String? sTestName,
  num? iAmount,
  String? sAccessionNo,
}) => OBillItems(  sItemype: sItemype ?? _sItemype,
  iTestID: iTestID ?? _iTestID,
  sTestName: sTestName ?? _sTestName,
  iAmount: iAmount ?? _iAmount,
  sAccessionNo: sAccessionNo ?? _sAccessionNo,
);
  String? get sItemype => _sItemype;
  String? get iTestID => _iTestID;
  String? get sTestName => _sTestName;
  num? get iAmount => _iAmount;
  String? get sAccessionNo => _sAccessionNo;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sItemype'] = _sItemype;
    map['iTestID'] = _iTestID;
    map['sTestName'] = _sTestName;
    map['iAmount'] = _iAmount;
    map['sAccessionNo'] = _sAccessionNo;
    return map;
  }

}