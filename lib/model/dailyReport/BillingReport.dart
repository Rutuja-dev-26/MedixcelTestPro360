/// success : true
/// data : {"oBillingStats":{"total":"4928.0","paid":"1159.0","unpaid":"3769.0"},"aPaidUnpaidWorkorderCount":{"totalUnpaid":0,"totalPaid":7,"totalPartialPaid":0}}
/// iTotalWorkorders : 16

class BillingReport {
  BillingReport({
      bool? success, 
      Data? data, 
      num? iTotalWorkorders,}){
    _success = success;
    _data = data;
    _iTotalWorkorders = iTotalWorkorders;
}

  BillingReport.fromJson(dynamic json) {
    _success = json['success'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
    _iTotalWorkorders = json['iTotalWorkorders'];
  }
  bool? _success;
  Data? _data;
  num? _iTotalWorkorders;
BillingReport copyWith({  bool? success,
  Data? data,
  num? iTotalWorkorders,
}) => BillingReport(  success: success ?? _success,
  data: data ?? _data,
  iTotalWorkorders: iTotalWorkorders ?? _iTotalWorkorders,
);
  bool? get success => _success;
  Data? get data => _data;
  num? get iTotalWorkorders => _iTotalWorkorders;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    map['iTotalWorkorders'] = _iTotalWorkorders;
    return map;
  }

}

/// oBillingStats : {"total":"4928.0","paid":"1159.0","unpaid":"3769.0"}
/// aPaidUnpaidWorkorderCount : {"totalUnpaid":0,"totalPaid":7,"totalPartialPaid":0}

class Data {
  Data({
      OBillingStats? oBillingStats, 
      APaidUnpaidWorkorderCount? aPaidUnpaidWorkorderCount,}){
    _oBillingStats = oBillingStats;
    _aPaidUnpaidWorkorderCount = aPaidUnpaidWorkorderCount;
}

  Data.fromJson(dynamic json) {
    _oBillingStats = json['oBillingStats'] != null ? OBillingStats.fromJson(json['oBillingStats']) : null;
    _aPaidUnpaidWorkorderCount = json['aPaidUnpaidWorkorderCount'] != null ? APaidUnpaidWorkorderCount.fromJson(json['aPaidUnpaidWorkorderCount']) : null;
  }
  OBillingStats? _oBillingStats;
  APaidUnpaidWorkorderCount? _aPaidUnpaidWorkorderCount;
Data copyWith({  OBillingStats? oBillingStats,
  APaidUnpaidWorkorderCount? aPaidUnpaidWorkorderCount,
}) => Data(  oBillingStats: oBillingStats ?? _oBillingStats,
  aPaidUnpaidWorkorderCount: aPaidUnpaidWorkorderCount ?? _aPaidUnpaidWorkorderCount,
);
  OBillingStats? get oBillingStats => _oBillingStats;
  APaidUnpaidWorkorderCount? get aPaidUnpaidWorkorderCount => _aPaidUnpaidWorkorderCount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_oBillingStats != null) {
      map['oBillingStats'] = _oBillingStats?.toJson();
    }
    if (_aPaidUnpaidWorkorderCount != null) {
      map['aPaidUnpaidWorkorderCount'] = _aPaidUnpaidWorkorderCount?.toJson();
    }
    return map;
  }

}

/// totalUnpaid : 0
/// totalPaid : 7
/// totalPartialPaid : 0

class APaidUnpaidWorkorderCount {
  APaidUnpaidWorkorderCount({
    int? totalUnpaid,
    int? totalPaid,
    int? totalPartialPaid,}){
    _totalUnpaid = totalUnpaid;
    _totalPaid = totalPaid;
    _totalPartialPaid = totalPartialPaid;
}

  APaidUnpaidWorkorderCount.fromJson(dynamic json) {
    _totalUnpaid = json['totalUnpaid'];
    _totalPaid = json['totalPaid'];
    _totalPartialPaid = json['totalPartialPaid'];
  }
  int? _totalUnpaid;
  int? _totalPaid;
  int? _totalPartialPaid;
APaidUnpaidWorkorderCount copyWith({  int? totalUnpaid,
  int? totalPaid,
  int? totalPartialPaid,
}) => APaidUnpaidWorkorderCount(  totalUnpaid: totalUnpaid ?? _totalUnpaid,
  totalPaid: totalPaid ?? _totalPaid,
  totalPartialPaid: totalPartialPaid ?? _totalPartialPaid,
);
  int? get totalUnpaid => _totalUnpaid;
  int? get totalPaid => _totalPaid;
  int? get totalPartialPaid => _totalPartialPaid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['totalUnpaid'] = _totalUnpaid;
    map['totalPaid'] = _totalPaid;
    map['totalPartialPaid'] = _totalPartialPaid;
    return map;
  }

}

/// total : "4928.0"
/// paid : "1159.0"
/// unpaid : "3769.0"

class OBillingStats {
  OBillingStats({
      String? total, 
      String? paid, 
      String? unpaid,}){
    _total = total;
    _paid = paid;
    _unpaid = unpaid;
}

  OBillingStats.fromJson(dynamic json) {
    _total = json['total'].toString();
    _paid = json['paid'].toString();
    _unpaid = json['unpaid'].toString();
  }
  String? _total;
  String? _paid;
  String? _unpaid;
OBillingStats copyWith({  String? total,
  String? paid,
  String? unpaid,
}) => OBillingStats(  total: total ?? _total,
  paid: paid ?? _paid,
  unpaid: unpaid ?? _unpaid,
);
  String? get total => _total;
  String? get paid => _paid;
  String? get unpaid => _unpaid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['total'] = _total;
    map['paid'] = _paid;
    map['unpaid'] = _unpaid;
    return map;
  }

}