/// success : true
/// aPaymentModes : [{"iPaymentModeID":"1","sPaymentMode":"Cash"},{"iPaymentModeID":"2","sPaymentMode":"UPI"},{"iPaymentModeID":"3","sPaymentMode":"Card"}]

class PaymentModel {
  PaymentModel({
      bool? success, 
      List<APaymentModes>? aPaymentModes,}){
    _success = success;
    _aPaymentModes = aPaymentModes;
}

  PaymentModel.fromJson(dynamic json) {
    _success = json['success'];
    if (json['aPaymentModes'] != null) {
      _aPaymentModes = [];
      json['aPaymentModes'].forEach((v) {
        _aPaymentModes?.add(APaymentModes.fromJson(v));
      });
    }
  }
  bool? _success;
  List<APaymentModes>? _aPaymentModes;
PaymentModel copyWith({  bool? success,
  List<APaymentModes>? aPaymentModes,
}) => PaymentModel(  success: success ?? _success,
  aPaymentModes: aPaymentModes ?? _aPaymentModes,
);
  bool? get success => _success;
  List<APaymentModes>? get aPaymentModes => _aPaymentModes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_aPaymentModes != null) {
      map['aPaymentModes'] = _aPaymentModes?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iPaymentModeID : "1"
/// sPaymentMode : "Cash"

class APaymentModes {
  APaymentModes({
      String? iPaymentModeID, 
      String? sPaymentMode,}){
    _iPaymentModeID = iPaymentModeID;
    _sPaymentMode = sPaymentMode;
}

  APaymentModes.fromJson(dynamic json) {
    _iPaymentModeID = json['iPaymentModeID'];
    _sPaymentMode = json['sPaymentMode'];
  }
  String? _iPaymentModeID;
  String? _sPaymentMode;
APaymentModes copyWith({  String? iPaymentModeID,
  String? sPaymentMode,
}) => APaymentModes(  iPaymentModeID: iPaymentModeID ?? _iPaymentModeID,
  sPaymentMode: sPaymentMode ?? _sPaymentMode,
);
  String? get iPaymentModeID => _iPaymentModeID;
  String? get sPaymentMode => _sPaymentMode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iPaymentModeID'] = _iPaymentModeID;
    map['sPaymentMode'] = _sPaymentMode;
    return map;
  }

}