/// sMessage : "success"

class ForgetPass {
  ForgetPass({
      String? sMessage,}){
    _sMessage = sMessage;
}

  ForgetPass.fromJson(dynamic json) {
    _sMessage = json['sMessage'];
  }
  String? _sMessage;
ForgetPass copyWith({  String? sMessage,
}) => ForgetPass(  sMessage: sMessage ?? _sMessage,
);
  String? get sMessage => _sMessage;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sMessage'] = _sMessage;
    return map;
  }

}