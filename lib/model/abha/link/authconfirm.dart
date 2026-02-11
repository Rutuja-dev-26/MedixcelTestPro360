/// success : true

class Authconfirm {
  Authconfirm({
      bool? success,}){
    _success = success;
}

  Authconfirm.fromJson(dynamic json) {
    _success = json['success'];
  }
  bool? _success;
Authconfirm copyWith({  bool? success,
}) => Authconfirm(  success: success ?? _success,
);
  bool? get success => _success;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    return map;
  }

}