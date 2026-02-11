/// success : true
/// data : [{"id":"1603","value":"CB-1603"},{"id":"1609","value":"CB-1609"}]

class BillNoResponce {
  BillNoResponce({
      bool? success, 
      List<BillNoData>? data,}){
    _success = success;
    _data = data;
}

  BillNoResponce.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(BillNoData.fromJson(v));
      });
    }
  }
  bool? _success;
  List<BillNoData>? _data;
BillNoResponce copyWith({  bool? success,
  List<BillNoData>? data,
}) => BillNoResponce(  success: success ?? _success,
  data: data ?? _data,
);
  bool? get success => _success;
  List<BillNoData>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : "1603"
/// value : "CB-1603"

class BillNoData {
  Data({
      String? id, 
      String? value,}){
    _id = id;
    _value = value;
}

  BillNoData.fromJson(dynamic json) {
    _id = json['id'];
    _value = json['value'];
  }
  String? _id;
  String? _value;
  BillNoData copyWith({  String? id,
  String? value,
}) => Data(  id: id ?? _id,
  value: value ?? _value,
);
  String? get id => _id;
  String? get value => _value;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['value'] = _value;
    return map;
  }

}