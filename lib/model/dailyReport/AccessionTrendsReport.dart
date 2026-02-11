/// success : true
/// datatrends : [{"sMonth":"August-2024","iAccessionCount":"5","iSampleCount":"5"},{"sMonth":"December-2024","iAccessionCount":"245","iSampleCount":"629"},{"sMonth":"November-2024","iAccessionCount":"421","iSampleCount":"841"},{"sMonth":"October-2024","iAccessionCount":"370","iSampleCount":"471"},{"sMonth":"September-2024","iAccessionCount":"105","iSampleCount":"175"},{"sMonth":"February-2025","iAccessionCount":"79","iSampleCount":"175"},{"sMonth":"January-2025","iAccessionCount":"317","iSampleCount":"749"}]

class AccessionTrendsReport {
  AccessionTrendsReport({
      bool? success, 
      List<Datatrends>? datatrends,}){
    _success = success;
    _datatrends = datatrends;
}

  AccessionTrendsReport.fromJson(dynamic json) {
    _success = json['success'];
    if (json['datatrends'] != null) {
      _datatrends = [];
      json['datatrends'].forEach((v) {
        _datatrends?.add(Datatrends.fromJson(v));
      });
    }
  }
  bool? _success;
  List<Datatrends>? _datatrends;
AccessionTrendsReport copyWith({  bool? success,
  List<Datatrends>? datatrends,
}) => AccessionTrendsReport(  success: success ?? _success,
  datatrends: datatrends ?? _datatrends,
);
  bool? get success => _success;
  List<Datatrends>? get datatrends => _datatrends;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_datatrends != null) {
      map['datatrends'] = _datatrends?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// sMonth : "August-2024"
/// iAccessionCount : "5"
/// iSampleCount : "5"

class Datatrends {
  Datatrends({
      String? sMonth, 
      String? iAccessionCount, 
      String? iSampleCount,}){
    _sMonth = sMonth;
    _iAccessionCount = iAccessionCount;
    _iSampleCount = iSampleCount;
}

  Datatrends.fromJson(dynamic json) {
    _sMonth = json['sMonth'];
    _iAccessionCount = json['iAccessionCount'];
    _iSampleCount = json['iSampleCount'];
  }
  String? _sMonth;
  String? _iAccessionCount;
  String? _iSampleCount;
Datatrends copyWith({  String? sMonth,
  String? iAccessionCount,
  String? iSampleCount,
}) => Datatrends(  sMonth: sMonth ?? _sMonth,
  iAccessionCount: iAccessionCount ?? _iAccessionCount,
  iSampleCount: iSampleCount ?? _iSampleCount,
);
  String? get sMonth => _sMonth;
  String? get iAccessionCount => _iAccessionCount;
  String? get iSampleCount => _iSampleCount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sMonth'] = _sMonth;
    map['iAccessionCount'] = _iAccessionCount;
    map['iSampleCount'] = _iSampleCount;
    return map;
  }

}