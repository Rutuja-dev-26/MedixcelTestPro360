/// success : true
/// data : {"totalRecordsLinked":0,"totalPatientsRegistered":6}

class AbhaLinkageReport {
  AbhaLinkageReport({
      bool? success,
    DataAbhaLinkageReport? data,}){
    _success = success;
    _data = data;
}

  AbhaLinkageReport.fromJson(dynamic json) {
    _success = json['success'];
    _data = json['data'] != null ? DataAbhaLinkageReport.fromJson(json['data']) : null;
  }
  bool? _success;
  DataAbhaLinkageReport? _data;
AbhaLinkageReport copyWith({  bool? success,
  DataAbhaLinkageReport? data,
}) => AbhaLinkageReport(  success: success ?? _success,
  data: data ?? _data,
);
  bool? get success => _success;
  DataAbhaLinkageReport? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }

}

/// totalRecordsLinked : 0
/// totalPatientsRegistered : 6

class DataAbhaLinkageReport {
  DataAbhaLinkageReport({
      num? totalRecordsLinked, 
      num? totalPatientsRegistered,}){
    _totalRecordsLinked = totalRecordsLinked;
    _totalPatientsRegistered = totalPatientsRegistered;
}

  DataAbhaLinkageReport.fromJson(dynamic json) {
    _totalRecordsLinked = json['totalRecordsLinked'];
    _totalPatientsRegistered = json['totalPatientsRegistered'];
  }
  num? _totalRecordsLinked;
  num? _totalPatientsRegistered;
  DataAbhaLinkageReport copyWith({  num? totalRecordsLinked,
  num? totalPatientsRegistered,
}) => DataAbhaLinkageReport(  totalRecordsLinked: totalRecordsLinked ?? _totalRecordsLinked,
  totalPatientsRegistered: totalPatientsRegistered ?? _totalPatientsRegistered,
);
  num? get totalRecordsLinked => _totalRecordsLinked;
  num? get totalPatientsRegistered => _totalPatientsRegistered;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['totalRecordsLinked'] = _totalRecordsLinked;
    map['totalPatientsRegistered'] = _totalPatientsRegistered;
    return map;
  }

}