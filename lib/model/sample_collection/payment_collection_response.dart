/// success : true
/// error : true
/// error_code : 400
/// message : "Please add some payment amount."
/// schedule_id : "564"
/// iBillID : 552
/// sBillNo : "CB-552"
/// dBillDate : "2024-11-14"
/// iGrandAmount : 3500
/// iDiscount : 0
/// iNetAmount : 3500
/// iTotalPaidAmount : 3500
/// iPendingAmount : 0
/// oItems : [{"iTestID":"8","sTestName":"LIPID PROFILE","iAmount":3500}]
/// oPayments : [{"iPaymentID":171,"dPaymentDate":"2024-11-14","iPaidAmount":10,"sPaymentMode":"Cash","sPaymentNotes":"collect Payment notes API"},{"iPaymentID":172,"dPaymentDate":"2024-11-14","iPaidAmount":1000,"sPaymentMode":"Cash","sPaymentNotes":"collect Payment notes API TWO"},{"iPaymentID":173,"dPaymentDate":"2024-11-14","iPaidAmount":10,"sPaymentMode":"Cash","sPaymentNotes":"collect Payment notes API TWO"},{"iPaymentID":174,"dPaymentDate":"2024-11-14","iPaidAmount":2480,"sPaymentMode":"Cash","sPaymentNotes":"collect Payment notes API last"}]

class PaymentCollectionResponse {
  PaymentCollectionResponse({
      bool? success, 
      bool? error, 
      num? errorCode, 
      String? message, 
      String? scheduleId, 
      num? iBillID, 
      String? sBillNo, 
      String? dBillDate, 
      num? iGrandAmount, 
      num? iDiscount, 
      num? iNetAmount, 
      num? iTotalPaidAmount, 
      num? iPendingAmount, 
      List<OItems>? oItems, 
      List<OPayments>? oPayments,}){
    _success = success;
    _error = error;
    _errorCode = errorCode;
    _message = message;
    _scheduleId = scheduleId;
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

  PaymentCollectionResponse.fromJson(dynamic json) {
    _success = json['success'];
    _error = json['error'];
    _errorCode = json['error_code'];
    _message = json['message'];
    _scheduleId = json['schedule_id'];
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
  bool? _success;
  bool? _error;
  num? _errorCode;
  String? _message;
  String? _scheduleId;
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
PaymentCollectionResponse copyWith({  bool? success,
  bool? error,
  num? errorCode,
  String? message,
  String? scheduleId,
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
}) => PaymentCollectionResponse(  success: success ?? _success,
  error: error ?? _error,
  errorCode: errorCode ?? _errorCode,
  message: message ?? _message,
  scheduleId: scheduleId ?? _scheduleId,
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
  bool? get success => _success;
  bool? get error => _error;
  num? get errorCode => _errorCode;
  String? get message => _message;
  String? get scheduleId => _scheduleId;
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
    map['success'] = _success;
    map['error'] = _error;
    map['error_code'] = _errorCode;
    map['message'] = _message;
    map['schedule_id'] = _scheduleId;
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

/// iPaymentID : 171
/// dPaymentDate : "2024-11-14"
/// iPaidAmount : 10
/// sPaymentMode : "Cash"
/// sPaymentNotes : "collect Payment notes API"

class OPayments {
  OPayments({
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
OPayments copyWith({  num? iPaymentID,
  String? dPaymentDate,
  num? iPaidAmount,
  String? sPaymentMode,
  String? sPaymentNotes,
}) => OPayments(  iPaymentID: iPaymentID ?? _iPaymentID,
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

/// iTestID : "8"
/// sTestName : "LIPID PROFILE"
/// iAmount : 3500

class OItems {
  OItems({
      String? iTestID, 
      String? sTestName, 
      num? iAmount,}){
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
OItems copyWith({  String? iTestID,
  String? sTestName,
  num? iAmount,
}) => OItems(  iTestID: iTestID ?? _iTestID,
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