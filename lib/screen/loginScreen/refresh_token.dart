/// success : true
/// sToken : "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzTTZocVVndWF5RWwwMUZDT3VFOG1iIiwiaWF0IjoxNzMwODE0ODM5LCJuYmYiOjE3MzA4MTQ4MzksImV4cCI6MTczMDgxODQzOSwic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMTYiLCJ0eXBlIjoiYWNjZXNzX3Rva2VuIiwidG9rZW5faWQiOjQ1MzY3MH0.KlT7p4blnKsZNsn1NsCKJgw7hqpQ2Dvfhm4_fA6hyYg"

class RefreshToken {
  RefreshToken({
      bool? success, 
      String? sToken,}){
    _success = success;
    _sToken = sToken;
}

  RefreshToken.fromJson(dynamic json) {
    _success = json['success'];
    _sToken = json['sToken'];
  }
  bool? _success;
  String? _sToken;
RefreshToken copyWith({  bool? success,
  String? sToken,
}) => RefreshToken(  success: success ?? _success,
  sToken: sToken ?? _sToken,
);
  bool? get success => _success;
  String? get sToken => _sToken;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['sToken'] = _sToken;
    return map;
  }

}