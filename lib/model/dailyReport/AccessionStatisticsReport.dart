/// success : true
/// dataStatistics : [{"sTestStatus":"Workorder Registration","iTestCount":"910"}]

class AccessionStatisticsReport {
  AccessionStatisticsReport({
      bool? success, 
      List<DataStatistics>? dataStatistics,}){
    _success = success;
    _dataStatistics = dataStatistics;
}

  AccessionStatisticsReport.fromJson(dynamic json) {
    _success = json['success'];
    if (json['dataStatistics'] != null) {
      _dataStatistics = [];
      json['dataStatistics'].forEach((v) {
        _dataStatistics?.add(DataStatistics.fromJson(v));
      });
    }
  }
  bool? _success;
  List<DataStatistics>? _dataStatistics;
AccessionStatisticsReport copyWith({  bool? success,
  List<DataStatistics>? dataStatistics,
}) => AccessionStatisticsReport(  success: success ?? _success,
  dataStatistics: dataStatistics ?? _dataStatistics,
);
  bool? get success => _success;
  List<DataStatistics>? get dataStatistics => _dataStatistics;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_dataStatistics != null) {
      map['dataStatistics'] = _dataStatistics?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// sTestStatus : "Workorder Registration"
/// iTestCount : "910"

class DataStatistics {
  DataStatistics({
      String? sTestStatus, 
      String? iTestCount,}){
    _sTestStatus = sTestStatus;
    _iTestCount = iTestCount;
}

  DataStatistics.fromJson(dynamic json) {
    _sTestStatus = json['sTestStatus'];
    _iTestCount = json['iTestCount'];
  }
  String? _sTestStatus;
  String? _iTestCount;
DataStatistics copyWith({  String? sTestStatus,
  String? iTestCount,
}) => DataStatistics(  sTestStatus: sTestStatus ?? _sTestStatus,
  iTestCount: iTestCount ?? _iTestCount,
);
  String? get sTestStatus => _sTestStatus;
  String? get iTestCount => _iTestCount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sTestStatus'] = _sTestStatus;
    map['iTestCount'] = _iTestCount;
    return map;
  }

}