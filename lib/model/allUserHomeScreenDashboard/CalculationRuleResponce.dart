/// success : true
/// data : [{"id":"1591","service_id":"273","output_lab_parameter":"{FD-00487}","client_side_formula":"{FD-00487} = {FD-00421} + {FD-00422} ","server_side_formula":"{FD-00487} = {FD-00421} + {FD-00422} ","user_pov_formula":"Total WBC count (FD-00487) = Total Cholesterol (FD-00421) + LDL Cholesterol (FD-00422) "}]

class CalculationRuleResponce {
  CalculationRuleResponce({
      bool? success, 
      List<Data>? data,}){
    _success = success;
    _data = data;
}

  CalculationRuleResponce.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Data.fromJson(v));
      });
    }
  }
  bool? _success;
  List<Data>? _data;
CalculationRuleResponce copyWith({  bool? success,
  List<Data>? data,
}) => CalculationRuleResponce(  success: success ?? _success,
  data: data ?? _data,
);
  bool? get success => _success;
  List<Data>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : "1591"
/// service_id : "273"
/// output_lab_parameter : "{FD-00487}"
/// client_side_formula : "{FD-00487} = {FD-00421} + {FD-00422} "
/// server_side_formula : "{FD-00487} = {FD-00421} + {FD-00422} "
/// user_pov_formula : "Total WBC count (FD-00487) = Total Cholesterol (FD-00421) + LDL Cholesterol (FD-00422) "

class Data {
  Data({
      String? id, 
      String? serviceId, 
      String? outputLabParameter, 
      String? clientSideFormula, 
      String? serverSideFormula, 
      String? userPovFormula,}){
    _id = id;
    _serviceId = serviceId;
    _outputLabParameter = outputLabParameter;
    _clientSideFormula = clientSideFormula;
    _serverSideFormula = serverSideFormula;
    _userPovFormula = userPovFormula;
}

  Data.fromJson(dynamic json) {
    _id = json['id'];
    _serviceId = json['service_id'];
    _outputLabParameter = json['output_lab_parameter'];
    _clientSideFormula = json['client_side_formula'];
    _serverSideFormula = json['server_side_formula'];
    _userPovFormula = json['user_pov_formula'];
  }
  String? _id;
  String? _serviceId;
  String? _outputLabParameter;
  String? _clientSideFormula;
  String? _serverSideFormula;
  String? _userPovFormula;
Data copyWith({  String? id,
  String? serviceId,
  String? outputLabParameter,
  String? clientSideFormula,
  String? serverSideFormula,
  String? userPovFormula,
}) => Data(  id: id ?? _id,
  serviceId: serviceId ?? _serviceId,
  outputLabParameter: outputLabParameter ?? _outputLabParameter,
  clientSideFormula: clientSideFormula ?? _clientSideFormula,
  serverSideFormula: serverSideFormula ?? _serverSideFormula,
  userPovFormula: userPovFormula ?? _userPovFormula,
);
  String? get id => _id;
  String? get serviceId => _serviceId;
  String? get outputLabParameter => _outputLabParameter;
  String? get clientSideFormula => _clientSideFormula;
  String? get serverSideFormula => _serverSideFormula;
  String? get userPovFormula => _userPovFormula;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['service_id'] = _serviceId;
    map['output_lab_parameter'] = _outputLabParameter;
    map['client_side_formula'] = _clientSideFormula;
    map['server_side_formula'] = _serverSideFormula;
    map['user_pov_formula'] = _userPovFormula;
    return map;
  }

}